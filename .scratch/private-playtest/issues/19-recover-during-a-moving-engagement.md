# 19: Recover during a moving engagement

**What to build:** As a defender, I want to read incoming hits and recover while moving, so that escaping pressure gives me another chance.

**Blocked by:** 15 Run a private team sandbox

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 19

## Acceptance criteria

- [x] Extend existing regeneration to a host-confirmed sandbox hit. At 1 HP recover in about seven seconds. Minor actual damage restarts the delay, blocked hits do not.
- [x] Show vertical and horizontal direction cues, distinct ordinary, critical, protected and elimination feedback, plus optional damage numbers. Hide exact enemy health.
- [x] Verify no camera kick or control penalty, including at low HP. Keep deployed wings outside damageable body bounds.
- [x] Make sandbox feedback testable with a repeatable practice event before introducing the class loadouts.

## Comments

- 2026-12-16. The sandbox practice action takes a fresh pilot to 1 HP and the rules test restores 100 HP in seven seconds. Only actual damage restarts healing. HUD messages use direction, altitude and hit category with optional amounts. Public team state omits HP. Low-health control and camera comparisons remain open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). class_clearance replayed the same forward and wing inputs for 30 ticks at full and low health. Velocity, position and camera transform matched. Deployed wings did not extend the damage capsule. peer_limits applied a 99 HP hit while aiming. Camera orientation held for twelve ticks at 1 HP and the shooter received the hit.
