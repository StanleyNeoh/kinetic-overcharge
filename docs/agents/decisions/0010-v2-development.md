# DR 0010 · Develop in V2

**Scope and standing** — Repository-wide. Accepted by the owner on 24 December 2026.

## Context

The repository still directed playable game work to V1 after [Ink became playable](0008-ink-worlds.md). Both projects have similarly named scripts and tests, and their [game rules differ](0009-ink-flight-routes.md).

## Decision

Use [V2.2 Ink](../../../v2/game/README.md) for new development, verification and documentation. Keep V1 in place for historical reference and comparisons. Make changes to V1 only when the owner explicitly requests them. Each game must be able to run, test and build without the other version’s folder.

## Consequences and evidence

Run [Ink checks](../../../v2/game/README.md#verify) against `v2/game` and record findings in [Round 2 studies](../../../v2/docs/round-2/studies/README.md). V1 test results describe the older game.

Keep the folder layout from [DR 0006](0006-field-kits.md). The [Ink scripts](../../../v2/scripts/) own setup, launch and packaging. Their [template checksums and export helpers](../../../v2/tooling/shared/) live in V2. Both projects can reuse the local Godot cache in `.tools/`. See the [independent build checks](../../../v2/docs/round-2/studies/build-process/standalone.md) for the procedure and results.
