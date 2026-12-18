/# Player ESP

Halaman key + API di Cloudflare Workers (`src/worker.js`), script di `src/script.lua`.

## Deploy

1. `npm i -D wrangler`
2. `npx wrangler login`
3. `npx wrangler kv namespace create KEYS` lalu tempel `id` hasilnya ke `wrangler.jsonc`
4. `npx wrangler deploy`

## Keyless

Set `const KEYLESS = true;` di `src/worker.js`.

## Setting

`KEY_TTL`, `MAX_USES`, `RL_MAX` di `src/worker.js`.# Player ESP

Halaman key + API di Cloudflare Pages (`_worker.js`).

## Deploy
1. Push repo ke GitHub.
2. Cloudflare -> Workers & Pages -> Create -> Pages -> Connect to Git.
3. Build command kosong, output directory `public`.
4. Settings -> Functions -> KV namespace bindings -> variable `KEYS`.
5. Deployments -> Retry.

## Keyless
Set `const KEYLESS = true;` di `public/_worker.js`.

## Setting
`KEY_TTL`, `MAX_USES`, `RL_MAX` di `public/_worker.js`.
