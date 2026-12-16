# 36: Maintain match state across departures

**What to build:** As a player, I want to rejoin my match without changing team resources, so that a dropped connection cannot mint lives.

**Blocked by:** 09 Recover a private room after disconnects, 32 Spend shared respawns exactly once, 34 Play round-based Elimination

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 36

## Acceptance criteria

- [ ] Rejoin the same slot in either mode with health, team, eligibility and reservation restored. Test a departure during a pending return and after elimination.
- [ ] Handle permanent departures and host exit with visible results and no stranded match. Record the provisional reconnect grace used.

## Comments
