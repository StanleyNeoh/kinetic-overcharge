# 02: Make wing steering and braking predictable

**What to build:** As a pilot, I want to steer through perpendicular and backwards glides, so that a camera flick never silently reverses my flight.

**Blocked by:** 01 Repeatable movement tuning runs

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 2

## Acceptance criteria

- [ ] At 0° and 180° give identical lift and drag. Test recovery at 89° and 91°, no spontaneous rotation at 90° unlocked, and a deterministic locked tie.
- [ ] Test 170° view offset requests a 10° correction. Releasing lock preserves residual turning during recovery.
- [ ] Compare broadside braking with and without the air brake. Verify retraction eliminates lift, opening uses the cursor and the alignment meter follows the resulting motion.
- [ ] Show a hollow full arc during free-fall and limit controls to air strafing until deployment.

## Comments
