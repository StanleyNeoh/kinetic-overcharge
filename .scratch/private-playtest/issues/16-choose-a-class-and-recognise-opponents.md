# 16: Choose a class and recognise opponents

**What to build:** As a player, I want to pick Hacker, Operator or Rogue and identify the other pilots, so that I can anticipate their movement options.

**Blocked by:** 15 Run a private team sandbox

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 16

## Acceptance criteria

- [x] Allow duplicates and both teams to select every class. Start with 100 HP and the shared traversal controls.
- [x] Display distinct placeholder silhouettes, team symbols and through-wall outlines with a reduced-information test option.
- [x] Replay the same route and body clearances across classes. Wings never take damage or snag scenery.

## Comments

- 2026-12-16. The sandbox accepts duplicate classes without a team restriction and spawns the shared Pilot at full health. Flight suits use class-specific geometry, team symbols and a depth-independent rim. Less intel hides rims. Identical clearance runs across classes remain outstanding.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). class_clearance reproduced the first-gate route tick by tick across all three classes and checked one shared 0.38 m radius, 1.8 m tall collider. A deployed wing did not extend the projectile capsule at offsets of 0.39 m and 1 m.
