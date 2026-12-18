# 34: Play round-based Elimination

**What to build:** As a team member, I want to play short no-respawn rounds, so that a surviving teammate can win a round.

**Blocked by:** 15 Run a private team sandbox, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 34

## Acceptance criteria

- [x] Start three-minute rounds with no returns. Show surviving players, spectator state and round wins. First to five wins the match.
- [x] On timeout compare survivors. Replay tied rounds without awarding a point. Verify simultaneous final losses and clean resets.

## Comments

- 2026-12-16. Elimination defaults to 180 seconds with no pool. The HUD shows survivors, spectator state and wins. The test reached five wins and also observed a tied round awarding no point. Full reset and simultaneous-loss coverage remains pending.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). match_acceptance verified a 180-second start, equal survivors at timeout, a simultaneous wipe and a 2-to-1 survivor win on the expiry tick. Each tie replayed after 300 ticks with healthy enabled pilots and no extra point. round_results confirmed first to five.
