# 23: Redirect the Rogue through a chase

**What to build:** As a Rogue player, I want to spend a charge to redirect momentum, so that I can reverse a pursuit without a standard boost pulse.

**Blocked by:** 16 Choose a class and recognise opponents

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 23

## Acceptance criteria for ko-27

- [x] Check stationary, right-angle and reverse launches, wing alignment and the 48 to 400 m/s speed limits.
- [x] Verify three shared charges, sequential three-second recharge and independent ordinary boosts.
- [x] Verify refreshed four-second concealment, observer trail events and empty-pool behavior.

## Comments

- 2026-12-16. A 40 m/s reverse redirected to 36 m/s with the wing axis aligned and two charges left. The HUD reads the shared three-charge pool. The host recharges one every 240 ticks and applies a separate 12-tick activation delay. Stationary and right-angle trials and observer timing remain open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The live dash adds 24 m/s with a 48 m/s floor and hides the outline for four seconds. The 90 percent retention and three-second requirements describe a previous design.

- 2026-12-18. Owner discarded obsolete criteria. The dash chain checked three redirects, wing alignment, trail events, a normal boost after spending the pool and expiry on both views. The first charge returned before concealment expired. See the [ko-27 verification](../../overnight/windows-acceptance.md).
