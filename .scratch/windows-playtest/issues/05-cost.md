# Operator card gives the wrong HP cost

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Medium

## Observation

Compare Operator on Home and in the flight brief with the in-game HUD. Both descriptions say “Halve HP”. game/pilot.gd sets ARMOR_COST to 30. The team rules suite checks 100 → 70 before drain, 61 → 31, and the last-HP protection at 30.

[Screen reference](../evidence/invalid.png)

## Suggested check

Use the shared cost in both descriptions. Include the 30 HP minimum and the ongoing drain.

## Comments

17 December 2026, ko-23. The card and briefing now derive activation cost, resistance and drain from Pilot constants. The hangar test checks the 30 HP text.
