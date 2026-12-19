/**
 * Nebula Keys API v5.2 — Cloudflare Worker
 * Bindings: KV "KEYS" | Secrets: ADMIN_TOKEN, TURNSTILE_SECRET (optional)
 * Routes: /api/* (key flow), /api/health, /api/version,
 *         /loader.lua, /assets/* (KV first, repo second)
 */

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type,Authorization",
  "Access-Control-Expose-Headers": "Retry-After,X-RateLimit-Remaining"
};

const REPO_RAW = "https://raw.githubusercontent.com/AidansQwert/Test/main/";
const VERSION = "5.2";
const KEY_TTL = 60 * 60 * 24;
const SESSION_TTL = 60 * 30;
const MIN_GAP = 8;
const GRACE = 1500;               // ms of slack so a fast click never trips 425
const TOTAL_STEPS = 3;
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

const POLICY = {
  start:      { burst: 6,   burstTtl: 60, sust: 30,   sustTtl: 3600, lock: 120 },
  checkpoint: { burst: 20,  burstTtl: 60, sust: 120,  sustTtl: 3600, lock: 300 },
  claim:      { burst: 8,   burstTtl: 60, sust: 40,   sustTtl: 3600, lock: 300 },
  validate:   { burst: 60,  burstTtl: 60, sust: 600,  sustTtl: 3600, lock: 120 },
  admin:      { burst: 15,  burstTtl: 60, sust: 150,  sustTtl: 3600, lock: 300 },
  asset:      { burst: 120, burstTtl: 60, sust: 1200, sustTtl: 3600, lock: 60 }
};

const json = (o, s = 200, extra = {}) =>
  new Response(JSON.stringify(o), { status: s, headers: { "Content-Type": "application/json", ...CORS, ...extra } });

const ipOf = req => req.headers.get("CF-Connecting-IP") || "0.0.0.0";

function genKey() {
  const block = () => Array.from(crypto.getRandomValues(new Uint8Array(4)))
    .map(b => ALPHABET[b % ALPHABET.length]).join("");
  return [block(), block(), block(), block()].join("-");
}

async function guard(env, route, ip) {
  const p = POLICY[route];
  if (!p) return null;
  const lockKey = `lock:${route}:${ip}`;
  const lock = await env.KEYS.get(lockKey);
  if (lock) return { retryAfter: Math.max(1, +lock || p.lock), reason: "locked_out" };

  const burstKey = `b:${route}:${ip}`, sustKey = `s:${route}:${ip}`;
  const burst = +(await env.KEYS.get(burstKey)) || 0;
  const sust = +(await env.KEYS.get(sustKey)) || 0;

  if (burst >= p.burst) {
    await env.KEYS.put(lockKey, String(p.burstTtl), { expirationTtl: p.burstTtl });
    return { retryAfter: p.burstTtl, reason: "burst_exceeded" };
  }
  if (sust >= p.sust) {
    await env.KEYS.put(lockKey, String(p.sustTtl), { expirationTtl: p.sustTtl });
    return { retryAfter: p.sustTtl, reason: "sustained_exceeded" };
  }
  await env.KEYS.put(burstKey, String(burst + 1), { expirationTtl: p.burstTtl });
  await env.KEYS.put(sustKey, String(sust + 1), { expirationTtl: p.sustTtl });
  return null;
}

const limited = g => json(
  { error: g.reason === "locked_out" ? "Locked out, try again shortly" : "Rate limit reached", reason: g.reason },
  429, { "Retry-After": String(g.retryAfter) }
);

async function verifyTurnstile(env, token, ip) {
  if (!env.TURNSTILE_SECRET) return true;
  const fd = new FormData();
  fd.append("secret", env.TURNSTILE_SECRET);
  fd.append("response", token || "");
  fd.append("remoteip", ip);
  const r = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", { method: "POST", body: fd })
    .catch(() => null);
  if (!r) return false;
  return (await r.json()).success === true;
}

const isAdmin = (req, env) => env.ADMIN_TOKEN && req.headers.get("Authorization") === "Bearer " + env.ADMIN_TOKEN;

/** KV first, repo second, edge cached */
async function serveFile(req, env, kvKey, file, type, ttl) {
  const cache = caches.default;
  const hit = await cache.match(req);
  if (hit) return hit;

  let body = await env.KEYS.get(kvKey, "arrayBuffer");
  if (!body) {
    const r = await fetch(REPO_RAW + file).catch(() => null);
    if (!r || !r.ok) return new Response("Not found", { status: 404, headers: CORS });
    body = await r.arrayBuffer();
  }
  const res = new Response(body, {
    headers: { "Content-Type": type, "Cache-Control": `public, max-age=${ttl}`, ...CORS }
  });
  await cache.put(req, res.clone());
  return res;
}

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    const p = url.pathname;
    if (req.method === "OPTIONS") return new Response(null, { headers: CORS });
    const ip = ipOf(req);

    /* ---------- health & version ---------- */
    if (p === "/api/health") {
      const t0 = Date.now();
      let kv = "ok";
      try { await env.KEYS.get("meta:ping"); } catch { kv = "down"; }
      return json({ ok: kv === "ok", kv, latencyMs: Date.now() - t0, version: VERSION, ts: Date.now() });
    }
    if (p === "/api/version") {
      const kvLoader = !!(await env.KEYS.get("loader"));
      return json({ version: VERSION, loaderSource: kvLoader ? "kv" : "repo", ts: Date.now() });
    }

    /* ---------- static ---------- */
    if (p === "/loader.lua") {
      const g = await guard(env, "asset", ip);
      if (g) return limited(g);
      return serveFile(req, env, "loader", "loader.lua", "text/plain; charset=utf-8", 300);
    }
    if (p.startsWith("/assets/")) {
      const g = await guard(env, "asset", ip);
      if (g) return limited(g);
      const name = p.slice(8);
      if (!/^[a-z0-9_-]+\.png$/.test(name)) return new Response("Bad asset", { status: 400, headers: CORS });
      return serveFile(req, env, "icon:" + name.replace(/\.png$/, ""), "assets/" + name, "image/png", 86400);
    }

    /* ---------- start ---------- */
    if (p === "/api/start" && req.method === "POST") {
      const g = await guard(env, "start", ip);
      if (g) return limited(g);
      const sid = crypto.randomUUID();
      await env.KEYS.put("s:" + sid, JSON.stringify({ step: 0, ip, t: Date.now() }), { expirationTtl: SESSION_TTL });
      return json({ sessionId: sid, step: 0, total: TOTAL_STEPS, wait: MIN_GAP });
    }

    /* ---------- checkpoint ---------- */
    if (p === "/api/checkpoint" && req.method === "POST") {
      const g = await guard(env, "checkpoint", ip);
      if (g) return limited(g);
      const { sessionId, index, token } = await req.json().catch(() => ({}));
      const raw = await env.KEYS.get("s:" + sessionId);
      if (!raw) return json({ error: "Session expired, restarting", reason: "no_session" }, 410);
      const s = JSON.parse(raw);
      if (index !== s.step) return json({ error: "Out of order", reason: "order", step: s.step }, 409);
      if (Date.now() - s.t < MIN_GAP * 1000 - GRACE) return json({ error: "Too fast", reason: "too_fast" }, 425);
      if (!(await verifyTurnstile(env, token, ip))) return json({ error: "Verification failed", reason: "turnstile" }, 403);
      s.step++; s.t = Date.now();
      await env.KEYS.put("s:" + sessionId, JSON.stringify(s), { expirationTtl: SESSION_TTL });
      return json({ ok: true, step: s.step });
    }

    /* ---------- claim ---------- */
    if (p === "/api/claim" && req.method === "POST") {
      const g = await guard(env, "claim", ip);
      if (g) return limited(g);
      const { sessionId } = await req.json().catch(() => ({}));
      const raw = await env.KEYS.get("s:" + sessionId);
      if (!raw) return json({ error: "Session expired, restarting", reason: "no_session" }, 410);
      const s = JSON.parse(raw);
      if (s.step < TOTAL_STEPS) return json({ error: "Checkpoints incomplete", reason: "incomplete", step: s.step }, 409);
      const key = genKey(), exp = Date.now() + KEY_TTL * 1000;
      await env.KEYS.put("k:" + key, JSON.stringify({ hwid: null, exp, created: Date.now() }), { expirationTtl: KEY_TTL });
      await env.KEYS.delete("s:" + sessionId);
      return json({ key, expiresAt: exp });
    }

    /* ---------- validate ---------- */
    if (p === "/api/validate" && req.method === "POST") {
      const g = await guard(env, "validate", ip);
      if (g) return limited(g);
      const { key, hwid } = await req.json().catch(() => ({}));
      const k = String(key || "").toUpperCase();
      const raw = await env.KEYS.get("k:" + k);
      if (!raw) return json({ valid: false, reason: "not_found" });
      const d = JSON.parse(raw);
      if (Date.now() > d.exp) return json({ valid: false, reason: "expired" });
      if (!d.hwid) {
        d.hwid = hwid || null;
        await env.KEYS.put("k:" + k, JSON.stringify(d), { expirationTtl: Math.ceil((d.exp - Date.now()) / 1000) });
      } else if (hwid && d.hwid !== hwid) {
        return json({ valid: false, reason: "hwid_mismatch" });
      }
      return json({ valid: true, expiresAt: d.exp });
    }

    /* ---------- admin ---------- */
    if (p === "/api/admin/generate" && req.method === "POST") {
      if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
      const g = await guard(env, "admin", ip);
      if (g) return limited(g);
      const { count = 1 } = await req.json().catch(() => ({}));
      const n = Math.min(Math.max(+count || 1, 1), 200);
      const keys = [], exp = Date.now() + KEY_TTL * 1000;
      for (let i = 0; i < n; i++) {
        const k = genKey();
        await env.KEYS.put("k:" + k, JSON.stringify({ hwid: null, exp, created: Date.now() }), { expirationTtl: KEY_TTL });
        keys.push(k);
      }
      return json({ keys, expiresAt: exp });
    }

    if (p === "/api/admin/stats" && req.method === "GET") {
      if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
      const list = await env.KEYS.list({ prefix: "k:", limit: 1000 });
      let active = 0, bound = 0, expired = 0;
      const now = Date.now();
      for (const item of list.keys) {
        const raw = await env.KEYS.get(item.name);
        if (!raw) continue;
        const d = JSON.parse(raw);
        if (now > d.exp) expired++; else { active++; if (d.hwid) bound++; }
      }
      return json({ active, bound, expired, sampled: list.keys.length, truncated: !!list.cursor });
    }

    if (p === "/api/admin/loader" && req.method === "POST") {
      if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
      const body = await req.text();
      if (!body || body.length < 200) return json({ error: "Body too short" }, 400);
      await env.KEYS.put("loader", body);
      await caches.default.delete(new URL("/loader.lua", url).toString());
      return json({ ok: true, bytes: body.length, version: VERSION });
    }

    /** upload one icon: POST /api/admin/icon?id=bloxfruits  (body = raw PNG) */
    if (p === "/api/admin/icon" && req.method === "POST") {
      if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
      const id = (url.searchParams.get("id") || "").toLowerCase();
      if (!/^[a-z0-9_-]+$/.test(id)) return json({ error: "Bad id" }, 400);
      const buf = await req.arrayBuffer();
      if (buf.byteLength < 200) return json({ error: "Image too small" }, 400);
      await env.KEYS.put("icon:" + id, buf);
      await caches.default.delete(new URL(`/assets/${id}.png`, url).toString());
      return json({ ok: true, id, bytes: buf.byteLength });
    }

    if (p === "/api/admin/icons" && req.method === "GET") {
      if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
      const list = await env.KEYS.list({ prefix: "icon:", limit: 1000 });
      return json({ ids: list.keys.map(k => k.name.slice(5)), truncated: !!list.cursor });
    }

    return json({ error: "Not found" }, 404);
  }
};
