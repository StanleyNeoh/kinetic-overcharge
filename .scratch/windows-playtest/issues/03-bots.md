# Changing modes silently discards the bot roster

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: High

## Observation

Fill both teams, switch to Time trial and switch straight back to Last team standing. The probe counted zero remaining bots. game/main.gd room_action removes each bot when selecting a mode outside BOT_MODES, before launch.

[Screen reference](../evidence/full.png)

## Suggested check

Restore team, class and difficulty when returning to a compatible mode, or warn before removing the roster. Verify both Time trial and Pursuit.

## Comments

17 December 2026, ko-23. Team slots, difficulty and classes are restored on returning to a team mode where seats remain free. The hangar test covers two consecutive mode changes.
