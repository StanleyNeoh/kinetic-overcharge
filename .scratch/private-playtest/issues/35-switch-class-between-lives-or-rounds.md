# 35: Switch class between lives or rounds

**What to build:** As a player, I want to adapt my class during legal selection windows, so that I can change strategy without refreshing cooldowns.

**Blocked by:** 23 Redirect the Rogue through a chase, 25 Freeze and release a moving opponent, 27 Commit to a route with Armor Overcharge, 29 Trial the second Operator ability, 32 Spend shared respawns exactly once, 34 Play round-based Elimination

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 35

## Acceptance criteria for ko-27

- [x] Queue class changes for a reserved return or the next Elimination round and apply them on spawn.
- [x] Preserve live resources through sandbox switches and prevent an immediate live change on reconnect.
- [x] Check the Hacker beacon deadline, partial Rogue pool and Operator cooldowns and recovery across switches.

## Comments

- 2026-12-16. Live selection is restricted to a Reserved respawn or the Elimination break. An Operator selection survived a reservation reconnect and appeared on return. Another reconnect granted no new window. Cooldowns and charge progress need a complete switch-away-and-back comparison.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The switch loop retained the beacon deadline, Rogue recharge, Operator recovery, armor cooldown and missile timer for 30 ticks across six changes. departures checked reconnect selection.

- 2026-12-18. Owner discarded obsolete criteria. The active Hacker uses a beacon deadline and tracking. The old two-cooldown criterion was discarded. See the [ko-27 verification](../../overnight/windows-acceptance.md).
