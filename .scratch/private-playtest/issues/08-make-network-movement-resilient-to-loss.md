# 08: Make network movement resilient to loss

**What to build:** As a guest, I want to keep moving when inputs or snapshots arrive late, so that packet loss does not freeze me in midair.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 8

## Acceptance criteria

- [ ] Compare a clean run to a repeatable 100 ms round trip with jitter and 2% loss during boosts, wing toggles, falls and landings.
- [ ] Continue gravity and cooldowns during missing commands. Reject duplicate actions and implausible commands. Stop stale movement after a bounded interval.
- [ ] Count corrections and compare final health, velocity and position after recovery. No duplicate boosts, catches or deaths.
- [ ] Confirm the existing direct and dedicated sessions still register one catch per approach.

## Comments
