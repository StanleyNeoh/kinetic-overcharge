# Controller help still directs the player to the keyboard

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Medium

## Observation

Inspect game/hangar.gd key, game/controls.gd help_keys and game/hud.gd combat_keys. The brief and help rows read keyboard bindings. In solo, switching to a pad explicitly labels Esc as Reset training, although Esc opens the menu.

[Screen reference](../evidence/controls.png)

## Suggested check

Use prompts for the active device. Distinguish opening the pause menu from executing a reset. Check with a real controller after simulated input coverage.

## Comments

17 December 2026, ko-23. Training, brief and flight prompts use the active controller layout and explain the restart menu. Checked with simulated input and captures.
