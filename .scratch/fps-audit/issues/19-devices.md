# 19 · Remove keyboard-only instructions from critical states

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Source and frames

## Evidence and player impact

Course shortcuts adapt to pad in some contexts. Death, break and result prompts still say Tab and Fire to cycle. The controller input map has no roster action. The menu can be an indirect route in a team session. Room code has a pad keyboard path while the callsign field only has a normal text editor.

[Evidence](../frames/sniped.png) · [controls.gd:27](../../../game/controls.gd#L27) · [main.gd:283](../../../game/main.gd#L283) · [settings.gd:27](../../../game/settings.gd#L27) · [hud.gd:587](../../../game/hud.gd#L587)

## Proposed change

Resolve every prompt from device and current action. Give controller players an explicit path to roster, rematch, comfort and identity editing. Restore focus when a controller is lost. Test glyph width rather than shortening away meaning.

## Acceptance test

Complete join, name edit, settings, respawn class change and rematch without touching a keyboard. Hot-swap at each step and check visible hints, stale held inputs and focus.

## Comments
