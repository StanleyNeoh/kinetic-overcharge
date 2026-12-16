# 04: Connect slides, vaults and wall runs

**What to build:** As a runner, I want to carry speed between ground, walls and flight, so that a shallow landing opens another route.

**Blocked by:** 01 Repeatable movement tuning runs

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 4

## Acceptance criteria

- [x] Compare a slide to a normal landing, uphill and downhill carving, and chained jumps. A held jump alone never starts a wall run.
- [x] Clear a low obstacle without clipping a ceiling. Test wall detachment, a jump inside and outside the grace period and immediate wing deployment after each exit.
- [x] Show that speed controls wall-run duration and glancing contact preserves tangential speed without trapping the player.

## Comments

- Godot 4.8 Linux headless build `aed99b0` passed `scripts/test.sh --movement-only`, including 70 movement checks, both route presets and the arena. From 20 m/s after 12 ticks, ordinary landing retained 10.47 m/s, slide 19.57 and sharp carving 17.73. Checked both slope directions, chained jumps and wing deployment off an edge.
- At 12 m/s the capsule vaulted a 1 m lip and deployed wings. A low ceiling blocked the vault. Wall runs at 8 and 16 m/s lasted 31 and 110 ticks. Repressing jump after three ticks redirected away, ten ticks was too late. Glancing contact preserved travel and allowed immediate steering away.
- A boosted slide from 24 m/s previously missed the downhill ramp. Scaling the downward probe with slide speed restored the shortcut in both directions.
