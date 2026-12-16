# 32: Spend shared respawns exactly once

**What to build:** As a team member, I want to see our remaining effective lives, so that I know whether a death will leave me spectating.

**Blocked by:** 15 Run a private team sandbox, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 32

## Acceptance criteria

- [ ] Implement Last Team Standing with free initial spawns and five shared respawns per player. Reserve on death and return after three seconds with a visible countdown.
- [ ] Simultaneous deaths with one remaining reservation allocate it once. Include collisions and boundary deaths. Active players survive an empty pool.
- [ ] Synchronise living, reserved and available counts and end only when a team has no effective lives.
- [ ] Reject practice reset and damage-free controls in competitive rounds on both host and guest.

## Comments
