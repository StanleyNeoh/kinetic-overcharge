# DR 0006 · Game versions and concept rounds

**Accepted** by the owner on 20 December 2026. Extends [DR 0003](0003-documentation.md).

## Context

The earlier V2.1 directory held Studio and Ink together. Files in the local build tree also contained comparisons that could disappear on a clean checkout.

## Decision

Group each game and its documentation under a top-level version folder. Keep the [V1 project](../../../v1/game/README.md) beside [its documentation](../../../v1/docs/README.md). Keep [V2 sources](../../../v2/concepts/README.md) beside [the concept rounds](../../../v2/docs/README.md). V2.0 preserves the original worlds, V2.1 preserves Studio and V2.2 holds the current Ink direction.

The V2 folder already identifies the major version. Use `round-0`, `round-1` and `round-2` under both `v2/docs/` and `v2/concepts/`. Show V2.0, V2.1 and V2.2 in guides and field kits.

Separate art direction, storyboards, studies and field kits. Store the original art once in the matching concept round. Give early studies a descriptive name, such as [Rogue Ink 01](../../../v2/docs/round-2/studies/rogue-ink-01/index.html), so their place in the sequence is clear.

Each version owns its field kit. The [master field kit](../../index.html) links them. Keep shared procedures in [agents](../README.md).

## Consequences and evidence

The [build scripts](../../../v1/scripts/) and [tooling](../../../v1/tooling/tests/README.md) belong to V1. Run commands from the checkout root so both games can use the local editor cache and build directory. V2 review scripts use their own [preview project](../../../v2/tooling/preview/project.godot).

Earlier commits through `83c8f04` called the combined art folder `docs/v2.1`. Follow the [build catalogue](../../../v2/docs/round-2/studies/build-process/README.md) for the split, shared inputs and durable comparisons. Keep scratch renders local. Store the evidence needed to explain a choice with the version studied.
