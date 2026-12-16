# 26: Disrupt a group with EMP

**What to build:** As a Hacker player, I want to temporarily disable equipment in a moving group, so that I can interrupt multiple glides while they retain recovery options.

**Blocked by:** 16 Choose a class and recognise opponents

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 26

## Acceptance criteria

- [x] Warn for 0.4 s, then sample once within 18 m. Exclude allies, covered players and later arrivals.
- [x] Preserve momentum, retract wings, suppress outlines and new class actions for three seconds. Allow ordinary boosts and buffer redeployment towards the current cursor.
- [ ] Show the recovery countdown, verify 18 s cooldown and three seconds of subsequent EMP immunity. Recharge continues.

## Comments

- 2026-12-16. The host warns for 24 ticks and samples exposed opponents once within 18 m. The wall case blocked the pulse. The overlap test verified wing retraction and buffered redeployment after shutdown. The cooldown and immunity timers are exposed, with a full recharge and immunity timing run still pending.
