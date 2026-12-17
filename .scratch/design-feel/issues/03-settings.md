# 03 · Make comfort and sound available before play

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

Settings offers graphics, callsign, FOV, Reduced effects and Controls. Audio, flashes, shake and HUD live with the roster. Free World pause offers no Teams button, the pad has no Tab action and School consumes Tab. Reduced effects and Less intel both change options.reduced, which affects outlines and visual feedback.

[Reference frame](../frames/settings.png) · [settings.gd:31](../../../game/settings.gd#L31) · [flight_panel.gd:7](../../../game/flight_panel.gd#L7) · [session_menu.gd:388](../../../game/session_menu.gd#L388) · [training_range.gd:151](../../../game/training_range.gd#L151) · [team_view.gd:446](../../../game/team_view.gd#L446)

## Proposed change

Expose one shared set of preferences from Home and Pause. Use Display, Controls, Audio and Accessibility sections. Keep roster shortcuts. Explain exactly which effects and enemy information change. Separate visual comfort from tactical information where the rules allow it.

## Acceptance check

With keyboard and with pad alone, set flashes, shake, volume and minimal UI before entering any arena. Reopen during practice and after restart. Values and labels must agree across entry points.

## Comments
