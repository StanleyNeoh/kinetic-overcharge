# Comfort controls are hard to discover from Settings

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Polish

## Observation

Compare game/settings.gd with Tab in training. Tab exposes wind, cues, reduced flashes, HUD density and sniper zoom. Settings exposes a smaller set and does not point to Tab. The two FOV controls also use different increments.

[Screen reference](../evidence/tab.png)

## Suggested check

Link to Comfort from Settings and keep the current FOV readable when a value falls between presets. Verify a value set on Tab survives reopening Settings.

## Comments

17 December 2026, ko-23. Settings points to Tab for Comfort. The FOV picker represents every whole degree from 60 to 110.
