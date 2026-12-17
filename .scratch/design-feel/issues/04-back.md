# 04 · Make Back return one level consistently

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

In a local lobby, open Settings then Controls. With capture inactive, Escape left Controls visible. The in_lobby guard runs before the bindings cancel branch. Elsewhere Settings opens focused on Done, returning from Controls also focuses Done, and closing Settings from Home moves focus to the mode list.

[Reference frame](../frames/bindings.png) · [main.gd:252](../../../game/main.gd#L252) · [main.gd:312](../../../game/main.gd#L312) · [settings.gd:95](../../../game/settings.gd#L95) · [hangar.gd:203](../../../game/hangar.gd#L203)

## Proposed change

Handle the top visible dialog first. Remember its opener. Keep capture cancellation separate from closing Controls. Make unsaved edits explicit. Restore focus to the control that opened each view.

## Acceptance check

Test Escape and pad Cancel from Home, lobby and pause. From capture, successive cancels stop listening, return to Settings, then return to the opener. No input should launch, quit or fire.

## Comments
