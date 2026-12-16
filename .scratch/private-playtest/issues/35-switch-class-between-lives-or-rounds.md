# 35: Switch class between lives or rounds

**What to build:** As a player, I want to adapt my class during legal selection windows, so that I can change strategy without refreshing cooldowns.

**Blocked by:** 23 Redirect the Rogue through a chase, 25 Freeze and release a moving opponent, 26 Disrupt a group with EMP, 27 Commit to a route with Armor Overcharge, 29 Trial the second Operator ability, 32 Spend shared respawns exactly once, 34 Play round-based Elimination

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 35

## Acceptance criteria

- [x] Allow changes only during a reserved return or between Elimination rounds. Apply the selected class on spawn and show it to both teams.
- [ ] Remember cooldown and resource progress per player and class across switches. Rejoining cannot create an extra selection window.
- [ ] Exercise both Hacker cooldowns, a partially spent Rogue charge pool and Operator recovery through a switch away and back.

## Comments

- 2026-12-16. Live selection is restricted to a Reserved respawn or the Elimination break. An Operator selection survived a reservation reconnect and appeared on return. Another reconnect granted no new window. Cooldowns and charge progress need a complete switch-away-and-back comparison.
