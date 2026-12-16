# 05: Recover from boundaries and course failures

**What to build:** As a trainee, I want to resume at the last checkpoint in training, so that I can practise a difficult section without repeating the whole course.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 5

## Acceptance criteria

- [x] Pass all eight gates in order at speed. Missing a gate or crossing a wall beside it must not award progress.
- [x] On leaving the boundary warn for three seconds, then return training players to a safe checkpoint. Mark assisted runs separately from clean times.
- [x] Verify a clean restart, a lethal impact in normal play and a safe reset before the first gate.

## Comments

- Linux headless Godot 4.8, build `97bf870`, `scripts/test.sh --movement-only` passed all 70 movement checks, course, boost, packet loss, both tuning routes and arena routes.
- [Course scenario](../../../game/tests/course.gd) places the pilot 2 m before each hoop moving at 80 m/s. Approaches, an out-of-order crossing and a miss 5.75 m off centre no longer score. All eight forward centre crossings score. This verifies individual crossings, not continuous lap handling.
- Outside at X 150 the warning persisted for 179 ticks. At tick 180 training restored the runway or last gate at rest without a death. An assisted finish preserved the clean best after training was disabled. Restart cleared the clock and a 50 m/s normal landing returned the pilot to spawn.
- Integration check on `b371f1f` with the additional continuous lap in `tests/course.gd`. A scripted pilot launched from the runway, steered around the channel and finished all eight gates in 15.77 seconds without a death on baseline. This tests movement and course scoring, independent of controller hardware.
