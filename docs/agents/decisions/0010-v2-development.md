# DR 0010 · Develop in V2

**Scope and standing** — Repository-wide. Accepted by the owner on 24 December 2026.

## Decision

Use [V2](../../../v2/game/README.md) for new development, verification and documentation. Use **Kinetic Overcharge** as the game title and **V2** to distinguish it from V1. Keep V1 as a standalone game. Change V1 only at the owner’s request. Each game must run, test and build with the other version’s folder absent.

## Consequences and evidence

Keep each version’s scripts, export helpers, tests, game resources and networking defaults independent. Both can use the same local Godot installation under `.tools/`. Run the [isolation checks](../../../v2/docs/studies/standalone/README.md) after changes to those boundaries. Follow [DR 0006](0006-field-kits.md) for field kit navigation.
