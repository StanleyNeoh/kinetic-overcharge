# 36: Maintain match state across departures

**What to build:** As a player, I want to rejoin my match without changing team resources, so that a dropped connection cannot mint lives.

**Blocked by:** 09 Recover a private room after disconnects, 32 Spend shared respawns exactly once, 34 Play round-based Elimination

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 36

## Acceptance criteria

- [ ] Rejoin the same slot in either mode with health, team, eligibility and reservation restored. Test a departure during a pending return and after elimination.
- [ ] Handle permanent departures and host exit with visible results and no stranded match. Record the provisional reconnect grace used.

## Comments

- 2026-12-16. The grace period is 1,800 ticks (30 s). Both modes retained the returning Rogue's team, slot and effective lives on loopback. The rules test covers a pending return, an overdue return and forfeit after grace. Health after reconnect, departure after elimination and host exit need broader checks.
