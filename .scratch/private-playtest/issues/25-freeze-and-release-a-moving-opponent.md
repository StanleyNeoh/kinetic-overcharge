# 25: Freeze and release a moving opponent

**What to build:** As a Hacker player, I want to interrupt a pursuit with targeted stall, so that I can force an interception without permanent loss of control.

**Blocked by:** 16 Choose a class and recognise opponents

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 25

## Acceptance criteria

- [ ] Warn during 0.6 s tracking. Cover cancels with two-second retry. Freeze ground and air targets for 1.5 s with 70% look sensitivity, movement disabled and ordinary attacks available.
- [ ] Preserve wings and wing vector, resume with 50% velocity and restore look sensitivity. Verify recovery from a dive, a 12 s cooldown and three seconds of immunity.
- [ ] Show a recognisable suspended pose and readable timers. Repeated stalls cannot extend immunity indefinitely.

## Comments

- 2026-12-16. The test observed warning, immobilisation, an Operator activation while frozen and release during EMP. The host stores velocity and restores half on release. Ground and dive comparisons, tracking cancellation and repeated immunity timing were not all exercised.
