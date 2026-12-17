# A live match advertises a rejected practice action

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Medium

## Observation

Launch a local Last team standing game with bots. Help shows P for Practice hit. The practice action returns “Practice only” in the live phase. game/hud.gd combat_keys uses a practice default when offline lobby games have no chat.

[Screen reference](../evidence/match.png)

## Suggested check

Only advertise practice hits in sandbox. Show a relevant action in local competitive play. Verify with H and a rebound practice key.

## Comments

17 December 2026, ko-23. Live local combat now lists the menu action in place of Practice hit. Confirmed in the 4v4 capture.
