const KEYLESS = false;
const KEY_TTL = 60 * 60 * 24;
const MAX_USES = 5;
const RL_WINDOW = 60;
const RL_MAX = 8;
const AI_LIMIT = 60;
const GEMINI_MODEL = "gemini-4-hydrogen";
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const SCRIPT_PATH = "/script.lua";

let scriptCache = null;
async function getScript(request, env) {
  if (scriptCache) return scriptCache;
  const res = await env.ASSETS.fetch(new URL(SCRIPT_PATH, request.url));
  if (!res.ok) throw new Error("asset script.lua tidak ketemu");
  scriptCache = await res.text();
  return scriptCache;
}

const SYS = `Kamu generator script Lua untuk executor Roblox (Delta/Wave/Swift/Xeno). Dari konteks DataModel + contoh argumen remote, tulis SATU chunk Lua mandiri.

ATURAN KERAS:
- Hanya pakai API Roblox publik + global executor: getgenv, task, fireproximityprompt, getrawmetatable, newcclosure, getnamecallmethod, setclipboard, request.
- Helper siap pakai: local U = getgenv().__SANHUB.util (U.hrp(), U.tp(v), U.prompts(filter), U.findRemote(pat), U.notify(t,m)). Kalau nil, sediakan fallback lokal sendiri.
- Setiap loop WAJIB: while not getgenv().__SANHUB_AI_STOP do ... task.wait(x) end
- Bentuk argumen remote HARUS sama dengan contoh di konteks. Tidak ada contoh = pakai bentuk paling umum, dan tandai di komentar.
- Prioritaskan ProximityPrompt (fireproximityprompt) kalau keduanya ada.
- Bungkus semua remote call dengan pcall. Simpan connection di getgenv().__SANHUB_AI_JOBS.
- Jangan bikin GUI. Komentar singkat bahasa Indonesia.
- Kalau goal mustahil dari sisi client, baris pertama: -- CATATAN: alasan
- Maksimal 120 baris, tanpa blok markdown.`;

function json(data, status, cors, extra) {
  return new Response(JSON.stringify(data), {
    status: status || 200,
    headers: Object.assign({ "content-type": "application/json; charset=utf-8" }, cors || {}, extra || {}),
  });
}

function randBlock(n) {
  const b = new Uint8Array(n);
  crypto.getRandomValues(b);
  let o = "";
  for (let i = 0; i < n; i++) o += ALPHABET[b[i] % ALPHABET.length];
  return o;
}

async function generate(env, ip, cors) {
  const rlKey = "rl:" + ip;
  const hits = parseInt((await env.KEYS.get(rlKey)) || "0", 10);
  if (hits >= RL_MAX) {
    return json({ ok: false, error: "Kebanyakan generate. Tunggu " + RL_WINDOW + " detik.", retryAfter: RL_WINDOW }, 429, cors, { "retry-after": String(RL_WINDOW) });
  }
  await env.KEYS.put(rlKey, String(hits + 1), { expirationTtl: RL_WINDOW });
  const key = "ESP-" + randBlock(4) + "-" + randBlock(4) + "-" + randBlock(4);
  await env.KEYS.put("key:" + key, JSON.stringify({ created: Date.now(), uses: 0, hwid: null }), { expirationTtl: KEY_TTL });
  return json({ ok: true, key: key, expiresIn: KEY_TTL, maxUses: MAX_USES }, 200, cors);
}

async function peekKey(env, key) {
  if (!/^ESP-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}$/.test(key)) return { ok: false, error: "Format key tidak valid." };
  const record = await env.KEYS.get("key:" + key);
  if (!record) return { ok: false, error: "Key tidak ditemukan atau sudah expired." };
  const data = JSON.parse(record);
  const remaining = KEY_TTL - Math.floor((Date.now() - data.created) / 1000);
  if (remaining <= 0) return { ok: false, error: "Key sudah expired." };
  if (data.uses >= MAX_USES) return { ok: false, error: "Batas pemakaian key sudah habis." };
  return { ok: true, remaining: remaining, uses: data.uses, maxUses: MAX_USES };
}

async function checkKey(env, key, hwid) {
  const peek = await peekKey(env, key);
  if (!peek.ok) return peek;
  const data = JSON.parse(await env.KEYS.get("key:" + key));
  if (data.hwid && data.hwid !== hwid) return { ok: false, error: "Key ini terikat ke perangkat lain. Pakai Reset HWID di web." };
  data.uses += 1;
  data.hwid = data.hwid || hwid;
  await env.KEYS.put("key:" + key, JSON.stringify(data), { expirationTtl: peek.remaining });
  return { ok: true, remaining: peek.remaining, uses: data.uses, maxUses: MAX_USES };
}

function buildLoader(origin, key) {
  if (KEYLESS) {
    return 'getgenv().__SANHUB_ORIGIN = "' + origin + '"\ngetgenv().__SANHUB_KEYLESS = true\nloadstring(game:HttpGet("' + origin + '/raw"))()';
  }
  return (
    'getgenv().__SANHUB_ORIGIN = "' + origin + '"\ngetgenv().__SANHUB_KEY = "' + key + '"\n' +
    'local h = "unknown" pcall(function() h = game:GetService("RbxAnalyticsService"):GetClientId() end)\n' +
    'loadstring(game:HttpGet("' + origin + "/raw?key=" + key + '&hwid=" .. h))()'
  );
}

async function verify(request, env, cors) {
  let body = {};
  try { body = await request.json(); } catch {}
  const key = String(body.key || "").trim().toUpperCase();
  const origin = new URL(request.url).origin;
  let script;
  try { script = await getScript(request, env); } catch (e) { return json({ ok: false, error: e.message }, 500, cors); }

  if (KEYLESS) {
    return json({ ok: true, keyless: true, remaining: 0, uses: 0, maxUses: 0, script: script, loader: buildLoader(origin) }, 200, cors);
  }
  const result = await peekKey(env, key);
  if (!result.ok) return json(result, 403, cors);
  return json({
    ok: true, keyless: false,
    remaining: result.remaining, uses: result.uses, maxUses: result.maxUses,
    script: script, loader: buildLoader(origin, key),
  }, 200, cors);
}

async function reset(request, env, cors) {
  let body = {};
  try { body = await request.json(); } catch {}
  const key = String(body.key || "").trim().toUpperCase();
  const peek = await peekKey(env, key);
  if (!peek.ok) return json(peek, 403, cors);
  const data = JSON.parse(await env.KEYS.get("key:" + key));
  data.hwid = null;
  await env.KEYS.put("key:" + key, JSON.stringify(data), { expirationTtl: peek.remaining });
  return json({ ok: true, message: "HWID di-reset. Key bisa dipakai di perangkat lain." }, 200, cors);
}

async function raw(request, url, env) {
  const headers = { "content-type": "text/plain; charset=utf-8", "cache-control": "no-store" };
  let script;
  try { script = await getScript(request, env); } catch (e) { return new Response('error("' + e.message + '")', { status: 200, headers }); }
  if (KEYLESS) return new Response(script, { headers });

  const key = (url.searchParams.get("key") || "").trim().toUpperCase();
  const hwid = (url.searchParams.get("hwid") || "unknown").slice(0, 64);
  const result = await checkKey(env, key, hwid);
  if (!result.ok) return new Response('error("' + result.error + '")', { status: 200, headers });
  return new Response(script, { headers });
}

async function ai(request, env, cors) {
  if (!env.GEMINI_KEY) return json({ ok: false, error: "GEMINI_KEY belum di-set." }, 500, cors);

  let body = {};
  try { body = await request.json(); } catch {}
  const key = String(body.key || "").trim().toUpperCase();
  const goal = String(body.goal || "").trim().slice(0, 600);
  const context = String(body.context || "").slice(0, 14000);
  if (!goal || !context) return json({ ok: false, error: "goal atau context kosong." }, 400, cors);

  if (!KEYLESS) {
    const peek = await peekKey(env, key);
    if (!peek.ok) return json(peek, 403, cors);
    const rlKey = "ai:" + key;
    const hits = parseInt((await env.KEYS.get(rlKey)) || "0", 10);
    if (hits >= AI_LIMIT) return json({ ok: false, error: "Kuota AI key ini habis (" + AI_LIMIT + "/jam)." }, 429, cors);
    await env.KEYS.put(rlKey, String(hits + 1), { expirationTtl: 3600 });
  }

  const model = env.GEMINI_MODEL || GEMINI_MODEL;
  const endpoint = "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent?key=" + env.GEMINI_KEY;
  const payload = {
    systemInstruction: { parts: [{ text: SYS }] },
    contents: [{ role: "user", parts: [{ text: "Tujuan: " + goal + "\n\nKonteks game:\n" + context }] }],
    generationConfig: {
      temperature: 0.2,
      maxOutputTokens: 8192,
      responseMimeType: "application/json",
      responseSchema: { type: "OBJECT", properties: { code: { type: "STRING" } }, required: ["code"] },
    },
  };

  let r;
  try {
    r = await fetch(endpoint, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(payload) });
  } catch {
    return json({ ok: false, error: "Gagal menghubungi Gemini." }, 502, cors);
  }
  if (!r.ok) {
    const t = await r.text();
    return json({ ok: false, error: "Gemini " + r.status + ": " + t.slice(0, 180) }, 502, cors);
  }

  const d = await r.json();
  const txt = (d.candidates?.[0]?.content?.parts || []).map((p) => p.text || "").join("").trim();
  if (!txt) return json({ ok: false, error: "Gemini balas kosong." }, 502, cors);

  let code = txt;
  try { code = JSON.parse(txt).code || txt; } catch {}
  code = code.replace(/^```[a-z]*\s*/i, "").replace(/```\s*$/, "").trim();
  if (!code) return json({ ok: false, error: "Kode kosong." }, 502, cors);
  return json({ ok: true, code: code, model: model }, 200, cors);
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
    if (url.pathname === "/api/reset" && request.method === "POST") return reset(request, env, cors);
    if (url.pathname === "/api/ai" && request.method === "POST") return ai(request, env, cors);
    if (url.pathname === "/raw") return raw(request, url, env);

    return env.ASSETS.fetch(request);
  },
};
