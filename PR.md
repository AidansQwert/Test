# Nebula v7.1 — own UI library, audited registry, public support board

## Summary

Replaces the third-party Starlight dependency with a self-contained library,
turns the feature registry into audited data with per-feature status, and makes
support public instead of implicit.

- **Dependency removal.** `lib/nebula-ui.lua` ships in-repo and is served from
  `/ui.lua`. Nothing loads from `raw.nebulasoftworks.xyz` any more.
- **Library features.** Animated window, mouse and touch drag, hide button plus
  floating reopen bubble plus RightShift, search, notifications, toggles,
  sliders, buttons, inputs, dropdowns, keybinds, colour pickers, config
  auto-save.
- **Loop discipline.** Every repeating task goes through `once(key, ...)`. The
  hitbox expander stores original sizes and restores them on disable.
- **Registry split.** `lib/registry.lua` holds the modules, `loader.lua` holds
  the engine. Sniper Arena, BedWars and Blox Fruits are deep modules; the rest
  are baseline.
- **Honesty layer.** Each feature carries `v` (verified) or `b` (best effort),
  rendered in the UI, the README fragility table and the public board.
- **Reports.** `POST /api/report` files a break report into KV; the board has a
  report button on every card; admins read and clear reports from the page.

## Files

| File | Change |
| --- | --- |
| `lib/nebula-ui.lua` | new — interface library |
| `lib/registry.lua` | new — audited registry |
| `loader.lua` | rewritten — registry-driven, teardown fixed |
| `worker.js` | rewritten — `/ui.lua`, `/registry.lua`, report routes |
| `index.html` | rewritten — support board, report form, admin reports |
| `README.md` | rewritten — deploy order, route table, fragility list |
| `AGENTS.md` | new — roster and merge gate |
| `wrangler.jsonc` | new — KV binding, observability |
| `.gitignore` | new — `node_modules`, `.wrangler`, `.dev.vars` |

## Verify

1. `npx wrangler kv namespace create KEYS`, paste the id, deploy.
2. Load a supported place, toggle Killaura five times, confirm one loop runs
   (check that swings do not speed up).
3. Toggle Hitbox Expander on then off, confirm part sizes return.
4. Hide with the topbar button, reopen with the bubble, confirm accent intact.
5. Re-execute, confirm config restores and only one Gui exists.
6. Open the board on a phone, expand a card, file a report, read it under Admin.
7. Teardown: zero console errors, place still playable.

## Rollback

`git revert` the merge. The worker keeps serving from KV if an asset was pushed
through `/api/admin/*`, so also `POST` the previous file or wait for the 300s
edge cache to expire.

## Checklist

- [ ] Every `[B]` feature appears in the README fragility table
- [ ] No `while true` outside `once()`
- [ ] Every disable path restores state
- [ ] Report route validates the slug against `GAME_SLUGS`
- [ ] Admin routes require the bearer token
- [ ] Mobile 390px pass captured
