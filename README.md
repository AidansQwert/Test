# Player ESP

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
