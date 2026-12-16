# 02: Make wing steering and braking predictable

**What to build:** As a pilot, I want to steer through perpendicular and backwards glides, so that a camera flick never silently reverses my flight.

**Blocked by:** 01 Repeatable movement tuning runs

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 2

## Acceptance criteria

- [x] At 0° and 180° give identical lift and drag. Test recovery at 89° and 91°, no spontaneous rotation at 90° unlocked, and a deterministic locked tie.
- [x] Test 170° view offset requests a 10° correction. Releasing lock preserves residual turning during recovery.
- [x] Compare broadside braking with and without the air brake. Verify retraction eliminates lift, opening uses the cursor and the alignment meter follows the resulting motion.
- [x] Show a hollow full arc during free-fall and limit controls to air strafing until deployment.

## Comments

- Godot 4.8 Linux headless, build `ebcc233`, `scripts/test.sh --movement-only` passed 34 checks and both repeatable routes. At 34 m/s the perpendicular glide held its heading for eight ticks. Previously it drifted sideways. The locked tie now matches dominant component signs so opposite views produce identical motion.
- A 45° opening previously started correcting before the first frame. It now points at the cursor and reads 70–75% after motion. Retraction with brake, lock and right strafe produced only gravity and air strafing. The full hollow arc uses two outlines. Its appearance still needs visual inspection.
- Rendered the free-fall HUD at 1280×720 on Linux using Mesa software rendering at `259768a`. Both white outlines span the arc with a dark gap. The flight-path marker remains separate.
