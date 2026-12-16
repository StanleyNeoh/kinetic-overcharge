# 34: Play round-based Elimination

**What to build:** As a team member, I want to play short no-respawn rounds, so that a surviving teammate can win a round.

**Blocked by:** 15 Run a private team sandbox, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 34

## Acceptance criteria

- [x] Start three-minute rounds with no returns. Show surviving players, spectator state and round wins. First to five wins the match.
- [ ] On timeout compare survivors. Replay tied rounds without awarding a point. Verify simultaneous final losses and clean resets.

## Comments

- 2026-12-16. Elimination defaults to 180 seconds with no pool. The HUD shows survivors, spectator state and wins. The test reached five wins and also observed a tied round awarding no point. Full reset and simultaneous-loss coverage remains pending.
