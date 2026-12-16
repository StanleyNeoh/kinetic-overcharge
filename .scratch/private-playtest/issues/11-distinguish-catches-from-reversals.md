# 11: Distinguish catches from reversals

**What to build:** As a playtester, I want to review chase events on both peers, so that I can tell a genuine reversal from a reset.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 11

## Acceptance criteria

- [x] Start with a clear 2 m catch radius. Test occlusion, sustained overlap, separation and re-entry, fast crossing and role swaps.
- [x] Record host-confirmed catches, manual swaps, resets and deaths separately. Allow observed reversals and disengagements to be annotated with time and route.
- [x] Both peers show matching roles and counts after a reset or mode change. Never infer a reversal from a catch alone.

## Comments

- Linux headless Godot 4.8 on `6614da8` with PLAY.md edits. `scripts/test.sh` passed 70 movement checks, both network configurations and both recovery cases. The direct host and guest recorded the same ordered events (catch, reset, catch, catch, swap, death, free, tag), finishing with the guest chasing and zero tags.
- [Network exercise](../../../game/tests/network.gd) drove the guest forward for 32 frames then reset. The original host missed the scripted opposing 80 m/s pass at 1.95 m. The swept check scored once. A wall blocked a 1.8 m overlap. Re-entry clear of the wall scored once, sustained contact across a swap added none. Online boundary expiry returned the host to spawn even with impacts disabled. Guest-only damage flags left dedicated play unchanged.
- [Observation instructions](../../../PLAY.md#review-a-two-pilot-chase) use the trial sheet for manual review. Loopback supplies no evidence of genuine reversals.
