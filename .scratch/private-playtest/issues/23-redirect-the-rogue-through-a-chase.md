# 23: Redirect the Rogue through a chase

**What to build:** As a Rogue player, I want to spend a charge to redirect momentum, so that I can reverse a pursuit without a standard boost pulse.

**Blocked by:** 16 Choose a class and recognise opponents

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 23

## Acceptance criteria

- [ ] Test a stationary start, a right angle and a 180° turn with 90% speed retention and a 16 m/s minimum. Realign deployed wings.
- [x] Show three charges, sequential four-second recharge and a 0.2 s activation interval independent of ordinary boosts.
- [ ] Refresh three seconds of outline suppression per use without stacking. Verify the visible trail, ordinary boost interaction and the visibility gap after stored charges run out.

## Comments

- 2026-12-16. A 40 m/s reverse redirected to 36 m/s with the wing axis aligned and two charges left. The HUD reads the shared three-charge pool. The host recharges one every 240 ticks and applies a separate 12-tick activation delay. Stationary and right-angle trials and observer timing remain open.
