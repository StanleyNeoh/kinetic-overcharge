# 20: Play the Hacker loadout

**What to build:** As a Hacker player, I want to switch between the two provisional Hacker roles during pursuit, so that I can compare medium-range and close engagements.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 20

## Acceptance criteria

- [x] Make both handoff slots selectable with readable state, hit feedback and uninterrupted traversal. Use host-confirmed results.
- [x] Exercise swapping and reloading while gliding and wall running. Compare identical grounded and airborne inputs and log encounter duration.

## Comments

- 2026-12-16. Both Hacker slots scored a gliding hit in the rules test. The host reported slot and ammo changes and accepted reload with wings deployed. The HUD shows hit, reload and recovery state. Wall runs and timed ground comparisons remain unmeasured.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). match_acceptance verified Hacker swap and reload during gliding and wall runs. delayed_kits used the same 3 m attack on the ground and in the air. The tap resolved at tick six and laser at tick five (100 and 83 ms at 60 Hz). The 18-tick observation window confirmed one hit per target.
