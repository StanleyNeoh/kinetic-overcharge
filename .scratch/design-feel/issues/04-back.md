# 04 · Make Back return one level consistently

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Player impact and evidence

In a local lobby, open Settings then Controls. With capture inactive, Escape left Controls visible. The in_lobby guard runs before the bindings cancel branch. Elsewhere Settings opens focused on Done, returning from Controls also focuses Done, and closing Settings from Home moves focus to the mode list.

[Reference frame](../frames/bindings.png) · [main.gd:252](../../../game/main.gd#L252) · [main.gd:312](../../../game/main.gd#L312) · [settings.gd:95](../../../game/settings.gd#L95) · [hangar.gd:203](../../../game/hangar.gd#L203)

## Proposed change

Handle the top visible dialog first. Remember its opener. Keep capture cancellation separate from closing Controls. Make unsaved edits explicit. Restore focus to the control that opened each view.

## Acceptance check

Test Escape and pad Cancel from Home, lobby and pause. From capture, successive cancels stop listening, return to Settings, then return to the opener. No input should launch, quit or fire.

## Comments

2026-12-17 — Controls cancellation now precedes the lobby guard. Settings stores the opener and restores Controls focus after binding edits. pilot_feedback covers capture, Settings, lobby and restored focus. Check pad and unsaved-edit treatment manually.

2026-12-18 · Focus restoration and nested Settings dismissal on launch and host loss passed locally. Hardware cancellation path still pending. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — Closed the automated keyboard and pad check. build/overnight/menu_navigation.lwp7H94A showed three pad cancellation conflicts. In brwZbsRp the fixture reassigned Air Brake first, freeing B. Pressing B during Fire capture then changed the draft instead of cancelling. The expanded test also exposed missing discard feedback, for nine failures across Home, local lobby and Free World pause. Controls now prioritizes the active Cancel action during capture, names the pad button and explains how Save and Cancel handle drafts.

game/tests/menu_navigation.gd now checks that consecutive cancels leave capture, discard only the draft, restore the Controls opener and return to the original Settings opener without launching, quitting or firing. build/overnight/menu_navigation.7ZbqO6FJ, gamepad.69cTdQWI, pilot_feedback.auQxyDBZ and the configure and fly runs in controlsnav.xdK0wX71 passed. No physical pad was connected.
