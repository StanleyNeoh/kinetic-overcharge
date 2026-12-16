# 03: Tune boost chaining and sustained flight

**What to build:** As a pilot, I want to gain speed through precise boosts and wing timing, so that expert routes reward practice while basic flight stays accessible.

**Blocked by:** 01 Repeatable movement tuning runs

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 3

## Acceptance criteria

- [x] Compare 16 and 23.2 m/s base impulses with a shared 1.5 s cooldown and a 1.35× terrain bonus within 1 m of the pulse origin. Check both sides of the threshold.
- [x] Apply the same initial impulse for a given blast regardless of wing state. Measure drag separately after deployment and compare a return flick against remaining deployed.
- [x] Demonstrate sustained flight with basic boosts, a faster expert run and diminishing acceleration above 55 m/s with an 85 m/s limit.

## Comments

- Godot 4.8 Linux headless, build `21fc4a8`, `scripts/test.sh --movement-only` passed 34 movement checks, the boost and loss scenarios and both repeatable routes.
- The provisional pulse origin sits 0.5 m opposite propulsion, preserving the previous 1.5 m reach straight into a wall. On a diagonal approach, 0.99 m from the origin to the wall gave 21.6 and 31.32 m/s. At 1.01 m both blasts gave their base impulses of 16 and 23.2 m/s. The old ray missed the closer wall. Switching blasts on tick 89 buffered the second boost until tick 90 after correcting a one-tick cooldown overrun.
- Opening wings from rest previously cut impulses to 13.28 and 19.256 m/s and triggered a zero-vector error. Both now match free-fall. At 25 m/s, looking back for a forward blast, returning immediately and reopening after 10 ticks retained 48.18 m/s horizontally versus 47.96 with wings kept open. After another 250 ms of drag the speeds were 47.88 and 47.63 m/s.
- Over five seconds from rest at 60 m, four rear blasts spaced 90 ticks apart with wing lock at 0.05 radians up covered 165.52 m and finished at 64.82 m altitude. Flicking to the opposite view for forward blasts covered 223.10 m and finished at 66.71 m. Rear blasts at 38, 44, 54 and 79 m/s added 16, 15.86, 15.57 and 5.15 m/s horizontally, staying under 85 m/s. These are scripted flights in open space. Human timing remains untested.

- 2026-12-16. The scripted results above describe the earlier cooldown build. The [current tuning](../../../docs/prototype.md#movement) trades health for consecutive boosts. Repeat the flight comparisons before using the earlier timings to judge this build.
