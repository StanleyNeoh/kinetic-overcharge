# The Operator brief teaches the wrong secondary action

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Medium

## Observation

Read the default Operator brief, then enter with slot 1. RMB changes from Aim to Detonate on the HUD. game/team_view.gd excludes the launcher and katana from normal zoom.

[Screen reference](../evidence/brief.png)

## Suggested check

Derive the secondary input hint from the equipped slot. Check the Rogue guard, grapple reel and Operator armor variants too.

## Comments

17 December 2026, ko-23. Slot 1 now shows Detonate for Operator. Weapon-specific HUD prompts update on switching.
