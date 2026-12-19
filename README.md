# Nebula Hub

One loader, 17 modules, one worker. Keys are issued in a single press and bind to
the first device that uses them. Every feature is labelled verified or best
effort on the public board, and every label can be reported broken with a
severity.

## Deploy order

Copy-paste in this exact order. Skipping a step leaves the loader pointing at a
file that does not exist yet.

1. `npm i -D wrangler`
2. `npx wrangler login`
3. `npx wrangler kv namespace create KEYS` — paste the returned `id` into
   `wrangler.jsonc` under `kv_namespaces[0].id`
4. `npx wrangler secret put ADMIN_TOKEN`
5. `npx wrangler deploy`
6. `node scripts/check.mjs` — must exit 0
7. Open the worker root, press **Get a Key**, copy the snippet, run it in the
   executor inside a supported game.

Optional: `npx wrangler secret put TURNSTILE_SECRET` to require a captcha token on
`/api/claim`. Without it, claims are open.

Keyless mode: set `const KEYLESS = true` in `worker.js` and re-deploy.

## Routes

| Route | Method | Bucket | Cache | Notes |
| --- | --- | --- | --- | --- |
| `/` `/index.html` | GET | `asset` | 300s | Status page, support board, report form |
| `/loader.lua` | GET | `loader` | 300s | Never 429s; a 429 body breaks `loadstring` |
| `/ui.lua` | GET | `loader` | 300s | Interface library |
| `/registry.lua` | GET | `loader` | 300s | Feature registry |
| `/assets/:id.png` | GET | `asset` | 86400s | KV first, then repo, then Roblox CDN 302 |
| `/api/health` | GET | — | — | KV probe plus latency |
| `/api/version` | GET | — | — | Reports KV or repo source per asset |
| `/api/claim` | POST | `claim` | — | Issues a 24h key |
| `/api/validate` | POST | `validate` | — | Binds HWID on first use |
| `/api/report` | POST | `report` | — | `{game, features[], severity, note}`, kept 30 days |
| `/api/admin/generate` | POST | `admin` | — | Bearer token, up to 200 keys |
| `/api/admin/stats` | GET | `admin` | — | Samples 1000 keys |
| `/api/admin/reports` | GET | `admin` | — | Severity first, then newest; `?severity=` filter |
| `/api/admin/reports` | DELETE | `admin` | — | Clears every report |
| `/api/admin/loader` `/ui` `/registry` | POST | `admin` | — | Pushes an asset into KV |
| `/api/admin/icon` | POST | `admin` | — | `?id=slug`, PNG body |
| `/api/admin/icons` | GET | `admin` | — | Lists KV icon ids |

Buckets are defined in `POLICY`. Each has a burst window, a sustained hourly
window and a lockout written on breach. `report` allows 10 bursts and 40 an hour
per IP, which is enough for a real session and cheap to abuse.

## Reports

`POST /api/report` accepts a slug that must exist in `GAME_SLUGS`, up to 12
feature names, a severity and a 500 character note. Records live under the `r:`
prefix for 30 days. Read them with `GET /api/admin/reports` (Ctrl+Shift+A on the
page), clear with `DELETE`.

Severity values:

| Value | Meaning |
| --- | --- |
| `high` | Never worked, or crashes the client |
| `medium` | Worked before and stopped (default) |
| `low` | Wrong label, missing description, cosmetic |

Invalid values fall back to `medium` rather than failing the request. A report is
a signal, not a verdict: three `high` reports on one feature is permission to
re-test and either fix it or demote it on the board.

## Checks

`node scripts/check.mjs` verifies that the registry, `ICON_PID`, `GAME_SLUGS` and
the public board agree: no duplicate module ids, no module missing an icon or a
note, no feature missing a status, no board card without a module. Errors exit 1;
warnings do not. Run it before every deploy.

## Cache invalidation

Every asset URL is cached 300s at the edge. The loader appends `?v=<os.time()>`
to `/ui.lua` and `/registry.lua`, so a fresh execute always reads the current
file. Two other paths bypass the cache:

- `POST /api/admin/<asset>` deletes the cached entry for that asset.
- `npx wrangler deploy` alone busts nothing; bump the client query or push
  through the admin route.

## Known fragile points

| Feature | Breaks when |
| --- | --- |
| Every `[B]` GUI automation | The game renames the button it clicks |
| Blox Fruits farm | `workspace.Enemies` moves or is renamed |
| Blue Lock ball modules | The ball model is renamed off `*ball*` |
| MM2 role ESP | Roles stop being represented as equipped tools |
| Hitbox expander | The game re-applies its own part sizes on a loop |
| Scaffold | The game validates placement server-side |
| Ammo refill | Ammo stops being an `IntValue` named `*ammo*` |

`[V]` features are client-side maths and only break with a camera or Humanoid
change.

## Assets

`assets/` is optional. Without it, `/assets/:id.png` 302s to the Roblox thumbnail
for the known place id, and the loader falls back to a built-in icon id.

## Licence

MIT.
