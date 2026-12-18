# 03 · Make comfort and sound available before play

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Player impact and evidence

Settings offers graphics, callsign, FOV, Reduced effects and Controls. Audio, flashes, shake and HUD live with the roster. Free World pause offers no Teams button, the pad has no Tab action and School consumes Tab. Reduced effects and Less intel both change options.reduced, which affects outlines and visual feedback.

[Reference frame](../frames/settings.png) · [settings.gd:31](../../../game/settings.gd#L31) · [flight_panel.gd:7](../../../game/flight_panel.gd#L7) · [session_menu.gd:388](../../../game/session_menu.gd#L388) · [training_range.gd:151](../../../game/training_range.gd#L151) · [team_view.gd:446](../../../game/team_view.gd#L446)

## Proposed change

Expose one shared set of preferences from Home and Pause. Use Display, Controls, Audio and Accessibility sections. Keep roster shortcuts. Explain exactly which effects and enemy information change. Separate visual comfort from tactical information where the rules allow it.

## Acceptance check

With keyboard and with pad alone, set flashes, shake, volume and minimal UI before entering any arena. Reopen during practice and after restart. Values and labels must agree across entry points.

## Comments

2026-12-18 · Home and pause share persisted comfort and sound options. comfort checks saved values, mute and return focus. Physical pad path pending. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — Closed the automated acceptance check on Linux. game/tests/menu_navigation.gd drove arrows and Enter, then D-pad and A, through the real Home menu and option popups. Each device changed master volume, reduced shake, reduced flashes and Minimal HUD before entering an arena. The fixture destroyed the scene, loaded a fresh instance and checked the displayed and applied values from Home, a local lobby and paused Free World. The initial popup probe bypassed window routing. Routing events through Godot’s Input singleton fixed that fixture issue. build/overnight/menu_navigation.7ZbqO6FJ and comfort.ArvKauJF passed. Controller events were synthetic. Physical hardware remains untested.
