# 36: Maintain match state across departures

**What to build:** As a player, I want to rejoin my match without changing team resources, so that a dropped connection cannot mint lives.

**Blocked by:** 09 Recover a private room after disconnects, 32 Spend shared respawns exactly once, 34 Play round-based Elimination

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 36

## Acceptance criteria

- [x] Rejoin the same slot in either mode with health, team, eligibility and reservation restored. Test a departure during a pending return and after elimination.
- [x] Handle permanent departures and host exit with visible results and no stranded match. Record the provisional reconnect grace used.

## Comments

- 2026-12-16. The grace period is 1,800 ticks (30 s). Both modes retained the returning Rogue's team, slot and effective lives on loopback. The rules test covers a pending return, an overdue return and forfeit after grace. Health after reconnect, departure after elimination and host exit need broader checks.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). restore_slots retained 37 HP for the survivor and zero for the eliminated pilot with unchanged teams, slots and eligibility. team_rules verified pending and overdue reservations, 1,800-tick grace and forfeit. peer_rematch verified host loss clears nested preferences. The native Windows client reported Host disconnected on WSL shutdown.
