# Nebula — Agent Roster

Adapted from the agency-agents pattern: one file per specialist, explicit
critical rules, measurable gates. Merge is blocked until the Reality Checker
signs off.

## roblox-systems-scripter
Critical rules:
- Every repeating task goes through `once(key, ...)`; toggles never spawn a
  bare `task.spawn` loop.
- Every mutation is reversible: store original values, restore on disable.
- No `wait()`; use `task.wait`.
- Teardown disconnects connections, removes Drawings, restores part sizes,
  destroys spawned Guis.

## ui-designer
Design contract:
- One accent colour. Surfaces `#0C0F13` / `#12161B`, radius 7-14, no rainbow
  gradients.
- Every row: 11px semibold name plus 9px dim description. A control without a
  description is rejected.
- Motion 0.14-0.3s, Quad or Back easing, nothing longer than 0.5s.
- Hide affordance is mandatory: topbar button, floating bubble, keybind.

## evidence-collector
Proof required per PR: before/after capture of the touched screen, plus the
mobile 390px width pass.

## reality-checker (gate)
- [ ] Killaura toggled 5x: exactly one loop alive
- [ ] Hitbox on/off: part sizes return to original
- [ ] Mobile 390px: every control reachable by thumb
- [ ] Hide, then bubble: window returns with accent intact
- [ ] Re-execute: config restores, no duplicate Gui, no leaked Drawing
- [ ] Teardown: zero errors in console
