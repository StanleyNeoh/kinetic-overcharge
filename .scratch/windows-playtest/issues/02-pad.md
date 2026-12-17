# Training ignores the mapped boost triggers

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: High

## Observation

In Solo training, send a full right trigger. Godot reported rear_blast pressed, but input_frame returned zero flags. After six physics frames the player was stationary at 100 HP. The same input in a fresh trial produced 19.23 m/s and 84 HP. game/main.gd skips both blast actions and reset in team mode. game/controls.gd also lacks pad defaults for fire, slots, reload and ability.

[Test evidence](../evidence/probe.txt)

## Suggested check

Make essential training actions reachable on a controller or state the supported modes before entry. Check that a mapped trigger boosts exactly once in training and still works in trials. Cover this mode in game/tests/gamepad.gd.

## Comments

17 December 2026, ko-23. Triggers now boost in both modes. X fires, R3 performs the secondary action, D-pad directions select slots and use abilities, and Y reloads in combat. The simulated gamepad test checks Stall and a training boost at 84 HP.
