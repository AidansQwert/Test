/**
 * Nebula Keys API v7.2 — Cloudflare Worker
 * Binding: KV | Secret: ADMIN_TOKEN | Optional: TURNSTILE_SECRET
 * POST /api/claim issues a key immediately. POST /api/report files a break report.
 * /loader.lua, /ui.lua and /registry.lua serve assets on the loader bucket.
 */

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,HEAD,OPTIONS,DELETE",
  "Access-Control-Allow-Headers": "Content-Type,Authorization",
  "Access-Control-Expose-Headers": "Retry-After"
};

const REPO_RAW = "https://raw.githubusercontent.com/AidansQwert/Test/main/";
const VERSION = "7.2";
const KEY_TTL = 60 * 60 * 24;
const REPORT_TTL = 60 * 60 * 24 * 30;
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const SEVERITY_RANK = { high: 3, medium: 2, low: 1 };

const ICON_PID = {
  sniperarena: 13557707560, bedwars: 6872265039, zombieattack: 12448937508,
  rivals: 17621369855, arsenal: 286090429, murdermystery: 142823291,
  doors: 6516141723, solsrng: 15532962292, growagarden: 126884695634066,
  stealabrainrot: 109983668079237, tds: 3260590327, adoptme: 920587237,
  fisch: 16732694052, bloxfruits: 2753915549, petsim99: 8737899170,
  bluelock: 18691926863
};

const GAME_SLUGS = new Set([...Object.keys(ICON_PID), "universal"]);

const POLICY = {
  claim:    { burst: 3,   burstTtl: 60, sust: 12,   sustTtl: 3600, lock: 90 },
  validate: { burst: 60,  burstTtl: 60, sust: 600,  sustTtl: 3600, lock: 120 },
  admin:    { burst: 15,  burstTtl: 60, sust: 150,  sustTtl: 3600, lock: 300 },
  loader:   { burst: 120, burstTtl: 60, sust: 1200, sustTtl: 3600, lock: 30 },
  asset:    { burst: 600, burstTtl: 60, sust: 6000, sustTtl: 3600, lock: 30 },
  report:   { burst: 10,  burstTtl: 60, sust: 40,   sustTtl: 3600, lock: 120 }
};

const json = (o, s = 200, extra = {}) =>
  new Response(JSON.stringify(o), { status: s, headers: { "Content-Type": "application/json", ...CORS, ...extra } });

const text = (body, s = 200, extra = {}) =>
  new Response(body, { status: s, headers: { "Content-Type": "text/plain; charset=utf-8", ...CORS, ...extra } });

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
  const lock = await env.KV.get(lockKey);
  if (lock) return { retryAfter: Math.max(1, +lock || p.lock), reason: "locked_out" };

  const burstKey = `b:${route}:${ip}`, sustKey = `s:${route}:${ip}`;
  const burst = +(await env.KV.get(burstKey)) || 0;
  const sust = +(await env.KV.get(sustKey)) || 0;

  if (burst >= p.burst) {
    await env.KV.put(lockKey, String(p.burstTtl), { expirationTtl: p.burstTtl });
    return { retryAfter: p.burstTtl, reason: "burst_exceeded" };
  }
  if (sust >= p.sust) {
    await env.KV.put(lockKey, String(p.sustTtl), { expirationTtl: p.sustTtl });
    return { retryAfter: p.sustTtl, reason: "sustained_exceeded" };
  }
  await env.KV.put(burstKey, String(burst + 1), { expirationTtl: p.burstTtl });
  await env.KV.put(sustKey, String(sust + 1), { expirationTtl: p.sustTtl });
  return null;
}

const limited = g => json(
  { error: g.reason === "locked_out" ? "Locked out, try again shortly" : "Rate limit reached", reason: g.reason },
  429, { "Retry-After": String(g.retryAfter) }
);

async function verifyTurnstile(env, token, ip) {
  if (!env.TURNSTILE_SECRET) return true;
  if (!token) return true;
  const fd = new FormData();
  fd.append("secret", env.TURNSTILE_SECRET);
  fd.append("response", token);
  fd.append("remoteip", ip);
  const r = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", { method: "POST", body: fd })
    .catch(() => null);
  if (!r) return false;
  return (await r.json()).success === true;
}

const isAdmin = (req, env) => env.ADMIN_TOKEN && req.headers.get("Authorization") === "Bearer " + env.ADMIN_TOKEN;

/** KV -> repo. Returns null when the file is absent so callers can chain fallbacks. */
async function serveFile(req, env, kvKey, file, type, ttl) {
  const cache = caches.default;
  const hit = await cache.match(req);
  if (hit) return hit;

  let body = await env.KV.get(kvKey, "arrayBuffer");
  if (!body) {
    const r = await fetch(REPO_RAW + file).catch(() => null);
    if (!r || !r.ok) return null;
    body = await r.arrayBuffer();
  }
  const res = new Response(body, {
    headers: { "Content-Type": type, "Cache-Control": `public, max-age=${ttl}`, ...CORS }
  });
  await cache.put(req, res.clone());
  return res;
}

async function handle(req, env) {
  const url = new URL(req.url);
  const p = url.pathname;
  if (req.method === "OPTIONS") return new Response(null, { headers: CORS });
  const ip = ipOf(req);

  if (p === "/api/health") {
    const t0 = Date.now();
    let kv = "ok";
    try { await env.KV.get("meta:ping"); } catch { kv = "down"; }
    return json({ ok: kv === "ok", kv, latencyMs: Date.now() - t0, version: VERSION, ts: Date.now() });
  }
  if (p === "/api/version") {
    const src = async key => (await env.KV.get(key)) ? "kv" : "repo";
    return json({ version: VERSION, loaderSource: await src("loader"), uiSource: await src("ui"),
      registrySource: await src("registry"), ts: Date.now() });
  }

  if (p === "/" || p === "/index.html") {
    const g = await guard(env, "asset", ip);
    if (g) return limited(g);
    const res = await serveFile(req, env, "page:index", "index.html", "text/html; charset=utf-8", 300);
    if (res) return res;
    return text("index.html missing from repo", 500);
  }

  // loader-bucket assets: counted but never blocked, a 429 body breaks loadstring
  for (const [route, kvKey, file, type] of [
    ["/loader.lua", "loader", "loader.lua", "text/plain; charset=utf-8"],
    ["/ui.lua", "ui", "lib/nebula-ui.lua", "text/plain; charset=utf-8"],
    ["/registry.lua", "registry", "lib/registry.lua", "text/plain; charset=utf-8"]
  ]) {
    if (p === route) {
      await guard(env, "loader", ip);
      const res = await serveFile(req, env, kvKey, file, type, 300);
      if (res) return res;
      return text("-- " + file + " missing from repo", 500);
    }
  }

  if (p.startsWith("/assets/")) {
    const g = await guard(env, "asset", ip);
    if (g) return limited(g);
    const name = p.slice(8);
    if (!/^[a-z0-9_-]+\.png$/.test(name)) return text("Bad asset", 400);
    const id = name.replace(/\.png$/, "");
    const res = await serveFile(req, env, "icon:" + id, "assets/" + name, "image/png", 86400);
    if (res) return res;

    const pid = ICON_PID[id];
    if (pid) {
      const redirect = new Response(null, {
        status: 302,
        headers: {
          Location: `https://www.roblox.com/asset-thumbnail/image?assetId=${pid}&width=420&height=420&format=png`,
          "Cache-Control": "public, max-age=3600",
          ...CORS
        }
      });
      await caches.default.put(req, redirect.clone());
      return redirect;
    }
    return text("Not found", 404);
  }

  if (p === "/api/claim" && req.method === "POST") {
    const g = await guard(env, "claim", ip);
    if (g) return limited(g);
    const { token } = await req.json().catch(() => ({}));
    if (!(await verifyTurnstile(env, token, ip))) return json({ error: "Verification failed", reason: "turnstile" }, 403);
    const key = genKey(), exp = Date.now() + KEY_TTL * 1000;
    await env.KV.put("k:" + key, JSON.stringify({ hwid: null, exp, created: Date.now() }), { expirationTtl: KEY_TTL });
    return json({ key, expiresAt: exp });
  }

  if (p === "/api/validate" && req.method === "POST") {
    const g = await guard(env, "validate", ip);
    if (g) return limited(g);
    const { key, hwid } = await req.json().catch(() => ({}));
    const k = String(key || "").toUpperCase();
    const raw = await env.KV.get("k:" + k);
    if (!raw) return json({ valid: false, reason: "not_found" });
    const d = JSON.parse(raw);
    if (Date.now() > d.exp) return json({ valid: false, reason: "expired" });
    if (!d.hwid) {
      d.hwid = hwid || null;
      await env.KV.put("k:" + k, JSON.stringify(d), { expirationTtl: Math.ceil((d.exp - Date.now()) / 1000) });
    } else if (hwid && d.hwid !== hwid) {
      return json({ valid: false, reason: "hwid_mismatch" });
    }
    return json({ valid: true, expiresAt: d.exp });
  }

  if (p === "/api/report" && req.method === "POST") {
    const g = await guard(env, "report", ip);
    if (g) return limited(g);
    const body = await req.json().catch(() => ({}));
    const game = String(body.game || "").toLowerCase();
    if (!GAME_SLUGS.has(game)) return json({ error: "Unknown game" }, 400);
    const features = Array.isArray(body.features)
      ? body.features.slice(0, 12).map(f => String(f).slice(0, 60))
      : [];
    if (!features.length) return json({ error: "Pick at least one feature" }, 400);
    const severity = SEVERITY_RANK[body.severity] ? body.severity : "medium";
    const note = String(body.note || "").slice(0, 500);
    const id = `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
    const record = { game, features, severity, note, ip: ip.slice(0, 24), version: VERSION, at: Date.now() };
    await env.KV.put("r:" + id, JSON.stringify(record), { expirationTtl: REPORT_TTL });
    return json({ ok: true, id, severity });
  }

  if (p === "/api/admin/reports" && req.method === "GET") {
    if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
    const want = url.searchParams.get("severity");
    const list = await env.KV.list({ prefix: "r:", limit: 200 });
    const reports = [];
    for (const item of list.keys) {
      const raw = await env.KV.get(item.name);
      if (raw) reports.push(JSON.parse(raw));
    }
    const filtered = want ? reports.filter(r => r.severity === want) : reports;
    filtered.sort((a, b) =>
      (SEVERITY_RANK[b.severity] || 0) - (SEVERITY_RANK[a.severity] || 0) || b.at - a.at);
    const counts = { high: 0, medium: 0, low: 0 };
    for (const r of reports) if (counts[r.severity] !== undefined) counts[r.severity]++;
    return json({ reports: filtered, count: filtered.length, total: reports.length,
      counts, truncated: !!list.cursor });
  }

  if (p === "/api/admin/reports" && req.method === "DELETE") {
    if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
    const list = await env.KV.list({ prefix: "r:", limit: 200 });
    for (const item of list.keys) await env.KV.delete(item.name);
    return json({ ok: true, cleared: list.keys.length });
  }

  if (p === "/api/admin/generate" && req.method === "POST") {
    if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
    const g = await guard(env, "admin", ip);
    if (g) return limited(g);
    const { count = 1 } = await req.json().catch(() => ({}));
    const n = Math.min(Math.max(+count || 1, 1), 200);
    const keys = [], exp = Date.now() + KEY_TTL * 1000;
    for (let i = 0; i < n; i++) {
      const k = genKey();
      await env.KV.put("k:" + k, JSON.stringify({ hwid: null, exp, created: Date.now() }), { expirationTtl: KEY_TTL });
      keys.push(k);
    }
    return json({ keys, expiresAt: exp });
  }

  if (p === "/api/admin/stats" && req.method === "GET") {
    if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
    const list = await env.KV.list({ prefix: "k:", limit: 1000 });
    let active = 0, bound = 0, expired = 0;
    const now = Date.now();
    for (const item of list.keys) {
      const raw = await env.KV.get(item.name);
      if (!raw) continue;
      const d = JSON.parse(raw);
      if (now > d.exp) expired++; else { active++; if (d.hwid) bound++; }
    }
    return json({ active, bound, expired, sampled: list.keys.length, truncated: !!list.cursor });
  }

  for (const [route, kvKey, target] of [
    ["/api/admin/loader", "loader", "/loader.lua"],
    ["/api/admin/ui", "ui", "/ui.lua"],
    ["/api/admin/registry", "registry", "/registry.lua"]
  ]) {
    if (p === route && req.method === "POST") {
      if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
      const body = await req.text();
      if (!body || body.length < 200) return json({ error: "Body too short" }, 400);
      await env.KV.put(kvKey, body);
      await caches.default.delete(new URL(target, url).toString());
      return json({ ok: true, bytes: body.length, version: VERSION });
    }
  }

  if (p === "/api/admin/icon" && req.method === "POST") {
    if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
    const id = (url.searchParams.get("id") || "").toLowerCase();
    if (!/^[a-z0-9_-]+$/.test(id)) return json({ error: "Bad id" }, 400);
    const buf = await req.arrayBuffer();
    if (buf.byteLength < 200) return json({ error: "Image too small" }, 400);
    await env.KV.put("icon:" + id, buf);
    await caches.default.delete(new URL(`/assets/${id}.png`, url).toString());
    return json({ ok: true, id, bytes: buf.byteLength });
  }

  if (p === "/api/admin/icons" && req.method === "GET") {
    if (!isAdmin(req, env)) return json({ error: "Unauthorized" }, 401);
    const list = await env.KV.list({ prefix: "icon:", limit: 1000 });
    return json({ ids: list.keys.map(k => k.name.slice(5)), truncated: !!list.cursor });
  }

  if (p.startsWith("/api/")) return json({ error: "Not found" }, 404);
  const g = await guard(env, "asset", ip);
  if (g) return limited(g);
  const page = await serveFile(req, env, "page:index", "index.html", "text/html; charset=utf-8", 300);
  return page || text("Not found", 404);
}

export default {
  async fetch(req, env) {
    if (req.method !== "HEAD") return handle(req, env);
    const res = await handle(new Request(req.url, { method: "GET", headers: req.headers }), env);
    return new Response(null, { status: res.status, headers: res.headers });
  }
};
