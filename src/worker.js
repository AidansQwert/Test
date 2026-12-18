import SCRIPT from "./script.lua";

const KEYLESS = false;
const KEY_TTL = 60 * 60 * 24;
const MAX_USES = 5;
const RL_WINDOW = 60;
const RL_MAX = 8;
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

function json(data, status, cors) {
  return new Response(JSON.stringify(data), {
    status: status || 200,
    headers: Object.assign({ "content-type": "application/json; charset=utf-8" }, cors || {}),
  });
}

function randBlock(n) {
  const bytes = new Uint8Array(n);
  crypto.getRandomValues(bytes);
  let out = "";
  for (let i = 0; i < n; i++) out += ALPHABET[bytes[i] % ALPHABET.length];
  return out;
}

async function generate(env, ip, cors) {
  const rlKey = "rl:" + ip;
  const hits = parseInt((await env.KEYS.get(rlKey)) || "0", 10);
  if (hits >= RL_MAX) {
    return json({ ok: false, error: "Terlalu banyak permintaan. Tunggu 1 menit." }, 429, cors);
  }
  await env.KEYS.put(rlKey, String(hits + 1), { expirationTtl: RL_WINDOW });

  const key = "ESP-" + randBlock(4) + "-" + randBlock(4) + "-" + randBlock(4);
  await env.KEYS.put("key:" + key, JSON.stringify({ created: Date.now(), uses: 0, hwid: null }), {
    expirationTtl: KEY_TTL,
  });

  return json({ ok: true, key: key, expiresIn: KEY_TTL, maxUses: MAX_USES }, 200, cors);
}

// validasi tanpa mutasi: dipakai halaman web
async function peekKey(env, key) {
  if (!/^ESP-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}$/.test(key)) {
    return { ok: false, error: "Format key tidak valid." };
  }
  const record = await env.KEYS.get("key:" + key);
  if (!record) return { ok: false, error: "Key tidak ditemukan atau sudah expired." };

  const data = JSON.parse(record);
  const remaining = KEY_TTL - Math.floor((Date.now() - data.created) / 1000);
  if (remaining <= 0) return { ok: false, error: "Key sudah expired." };
  if (data.uses >= MAX_USES) return { ok: false, error: "Batas pemakaian key sudah habis." };

  return { ok: true, remaining: remaining, uses: data.uses, maxUses: MAX_USES };
}

// validasi + bind HWID + hitung pemakaian: dipakai /raw
async function checkKey(env, key, hwid) {
  const peek = await peekKey(env, key);
  if (!peek.ok) return peek;

  const record = await env.KEYS.get("key:" + key);
  const data = JSON.parse(record);
  if (data.hwid && data.hwid !== hwid) {
    return { ok: false, error: "Key ini terikat ke perangkat lain." };
  }

  data.uses += 1;
  data.hwid = data.hwid || hwid;
  await env.KEYS.put("key:" + key, JSON.stringify(data), { expirationTtl: peek.remaining });

  return { ok: true, remaining: peek.remaining, uses: data.uses, maxUses: MAX_USES };
}

function buildLoader(origin, key) {
  if (KEYLESS) return 'loadstring(game:HttpGet("' + origin + '/raw"))()';
  return (
    'local h = "unknown" pcall(function() h = game:GetService("RbxAnalyticsService"):GetClientId() end)\n' +
    'loadstring(game:HttpGet("' + origin + "/raw?key=" + key +
    '&hwid=" .. h))()'
  );
}

async function verify(request, env, cors) {
  let body = {};
  try {
    body = await request.json();
  } catch {}

  const key = String(body.key || "").trim().toUpperCase();
  const origin = new URL(request.url).origin;

  if (KEYLESS) {
    return json(
      { ok: true, keyless: true, remaining: 0, uses: 0, maxUses: 0, script: SCRIPT, loader: buildLoader(origin) },
      200,
      cors
    );
  }

  const result = await peekKey(env, key);
  if (!result.ok) return json(result, 403, cors);

  return json(
    {
      ok: true,
      keyless: false,
      remaining: result.remaining,
      uses: result.uses,
      maxUses: result.maxUses,
      script: SCRIPT,
      loader: buildLoader(origin, key),
    },
    200,
    cors
  );
}

async function raw(url, env) {
  const headers = { "content-type": "text/plain; charset=utf-8", "cache-control": "no-store" };
  if (KEYLESS) return new Response(SCRIPT, { headers });

  const key = (url.searchParams.get("key") || "").trim().toUpperCase();
  const hwid = (url.searchParams.get("hwid") || "unknown").slice(0, 64);
  const result = await checkKey(env, key, hwid);

  if (!result.ok) return new Response('error("' + result.error + '")', { status: 200, headers });
  return new Response(SCRIPT, { headers });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const ip = request.headers.get("CF-Connecting-IP") || "0.0.0.0";
    const cors = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Headers": "content-type",
      "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
    };

    if (request.method === "OPTIONS") return new Response(null, { headers: cors });

    if (url.pathname === "/api/config") return json({ keyless: KEYLESS }, 200, cors);
    if (url.pathname === "/api/generate" && request.method === "POST") return generate(env, ip, cors);
    if (url.pathname === "/api/verify" && request.method === "POST") return verify(request, env, cors);
    if (url.pathname === "/raw") return raw(url, env);

    return env.ASSETS.fetch(request);
  },
};
