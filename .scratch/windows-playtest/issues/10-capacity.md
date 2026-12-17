# Join Team 2 stays enabled at four pilots

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Medium

## Observation

Fill a 4v4 lobby. Both Add bot buttons are disabled but Join Team 2 remains enabled. Activating it returned “Team full” and left the host on Team 1. See game/session_menu.gd refresh_roster.

[Screen reference](../evidence/full.png)

## Suggested check

Apply the capacity check to team switching too and re-enable the action when a seat opens.

## Comments

17 December 2026, ko-23. Both join and add-bot actions follow the host’s team capacity. The hangar test fills four slots and checks re-enabling after removal.
