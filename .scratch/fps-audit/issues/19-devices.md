# 19 · Remove keyboard-only instructions from critical states

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Source and frames

## Evidence and player impact

Course shortcuts adapt to pad in some contexts. Death, break and result prompts still say Tab and Fire to cycle. The controller input map has no roster action. The menu can be an indirect route in a team session. Room code has a pad keyboard path while the callsign field only has a normal text editor.

[Evidence](../frames/sniped.png) · [controls.gd:27](../../../game/controls.gd#L27) · [main.gd:283](../../../game/main.gd#L283) · [settings.gd:27](../../../game/settings.gd#L27) · [hud.gd:587](../../../game/hud.gd#L587)

## Proposed change

Resolve every prompt from device and current action. Give controller players an explicit path to roster, rematch, comfort and identity editing. Restore focus when a controller is lost. Test glyph width rather than shortening away meaning.

## Acceptance test

Complete join, name edit, settings, respawn class change and rematch without touching a keyboard. Hot-swap at each step and check visible hints, stale held inputs and focus.

## Comments

2026-12-18 — Added a remappable roster action on the unused left shoulder button. Keyboard Tab remains reserved. Older layouts with LB already assigned keep their binding and take a free gameplay button for the roster. UI controls retain priority in menus on shared buttons. Recap, break, rematch, roster, comfort and back prompts follow the device. Settings opens the existing pad keyboard for callsigns. An explicit right neighbor from Display reaches Callsign. Disconnect discards the unconfirmed draft, restores the field, ends pad binding capture and clears held actions.

game/tests/gamepad.gd failed on the absent callsign keyboard in build/overnight/gamepad.PIwHdWtd and on directional focus in SswpjNmd. After both fixes, p442XXJE and OdTqa7GJ passed. The standalone script exercises room-code editing, callsign save and cancellation, settings and comfort, disconnect and reconnect, the pad grid minimum size, an older LB layout, role selection through a 180-tick respawn, break prompt width, result focus and a rematch. first_flight.7KBGDBuM, rematch.sU3uBRHJ and round_results.PkLucEV9 passed. The separate loopback room fixture hangar.y2TsQpZm passed creation and join. These runs use synthetic inputs and some direct focus setup. A physical controller-only room join and unplug at every screen remain unverified.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Menu navigation and synthetic pad remapping passed on Windows. Physical hot-swap remains open.
