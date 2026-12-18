# 42: Validate an experienced 4v4 session

**What to build:** As a playtester, I want to complete both modes with friends, so that we can judge the entire arena and class set together.

**Blocked by:** 31 Exercise all six equipment roles online, 36 Maintain match state across departures, 38 Configure a private rematch, 39 Make the arena readable at speed, 40 Read class motion and audio in pursuit, 41 Adjust comfort and feedback

**Status:** ready-for-human

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 42

## Acceptance criteria

- **Moved to #45.** Complete private 4v4 sessions on both modes with all three classes represented. Check repeated spawns for immediate threats and ensure a fair exit route.
- **Moved to #45.** Report airborne and grounded travel, encounters and outcomes, spawn failures, class usage and reversals. Compare both halves of the arena.
- **Moved to #45.** Record frame time, network cost, accessibility issues and corrections with build and settings. Prioritise observed problems without inventing balance targets.

## Comments

- 2026-12-16. The [eight-pilot exercise](../README.md#local-evidence) reached live play and rejoined in both modes. It stops before a complete match. No experienced group assessed spawn safety, routes, Reversals or comfort. Host timings do not establish player frame time.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). All four eight-pilot loopback configurations passed. The Windows report records host tick cost and snapshot volume. No experienced group was present to evaluate both modes.

- 2026-12-18. [Split attack checks](../../fps-audit/issues/02-spawn.md) now pass using sheltered ground returns. In the experienced trial, cover both faces of the wall, then move one attacker onto each ground flank. Record survival, routes back to the objective and whether the returning player can orient in time. Include the narrow waterside exit on Undertow and the tunnel on Overcharge.
