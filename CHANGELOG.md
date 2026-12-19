# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versions are worker `VERSION` values.

## 7.2

### Added
- Report severity: `low`, `medium`, `high`, defaulting to `medium`. Invalid
  values fall back instead of failing.
- `GET /api/admin/reports?severity=high` filter.
- Admin report list sorted by severity, then newest first.
- `scripts/check.mjs` — fails the build when the registry, `ICON_PID` and the
  public board disagree.
- This changelog.

### Changed
- Report modal picks severity before sending.
- README documents the check script and severity values.

## 7.1

### Added
- `POST /api/report` with a 30 day KV lifetime.
- `GET` and `DELETE /api/admin/reports`.
- "Report broken" button on every support card.
- `wrangler.jsonc` with the KV binding and observability.
- `.gitignore` for `node_modules`, `.wrangler`, `.dev.vars`.

### Changed
- Board cards gained a status chip and an expandable feature list.
- `GAME_SLUGS` validates reports against known modules only.

## 7.0

### Added
- `lib/registry.lua` — registry split out of the loader as audited data.
- Deep modules for Sniper Arena, BedWars and Blox Fruits.
- Per-feature status (`v` verified, `b` best effort) and per-module notes,
  rendered in the UI.
- `/registry.lua` route and `POST /api/admin/registry`.
- `AGENTS.md` roster with a merge gate.

### Changed
- `loader.lua` became an engine: detection, aim, ESP, hitbox and boot only.
- `build()` prefixes every control with its status.
- Hitbox expander takes a size parameter and restores original part sizes.
- Aim solver reads a selectable bone and an optional prediction factor.

### Removed
- Zombie Attack damage multiplier (could not be verified without remote hooks).

## 6.3

### Added
- `lib/nebula-ui.lua` — self-contained interface library.
- `/ui.lua` route and `POST /api/admin/ui`.
- Hide button, floating reopen bubble and RightShift toggle.
- Colour pickers and config auto-save.

### Changed
- Loader no longer depends on `raw.nebulasoftworks.xyz/starlight`.
- Every repeating task funnels through `once(key, ...)`; duplicate loops gone.
- Key validation boots in place instead of asking for a re-execute.

### Fixed
- Hitbox sizes grew without bound.
- `aimStop` left `AIM.silent` set.
- `FALLBACK_ICON` was `0`.
- `clickUI` assumed a `PlayerGui._UI` frame.

## 6.2

### Changed
- Claim flow issues a key in one press, checkpoints removed.
- Loader route no longer shares the icon rate-limit bucket.
- State table declared before the registry.
