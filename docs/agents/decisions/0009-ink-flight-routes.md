# DR 0009 · Ink exploration, race courses and collision

**Scope and standing** — Accepted for V2.2 on 21 December 2026. This extends [DR 0008](0008-ink-worlds.md) and supersedes the V1 equipment restriction for Ink. V1 keeps its existing rules.

## Owner direction

Double the size of each arena and triple the placed items and physical Easter eggs. Give players more to discover in the sky. Offer at least five timed flight routes per arena. Allow the normal class loadout in every mode, including Explore and Pursuit. The owner clarified that visible surfaces, including railings, decoration and water, must block pilots, shots and grapples.

## Implementation choices

Measure size as horizontal area. Preserve pilot scale, room proportions, the hill and the two team bases. Expand each flight boundary by a factor of √2 along each axis. Separately measure the rectangle containing the marked destinations and routes. Count placed geometry pieces as the reproducible measure of item density. The 30 discoveries per arena are individual authored details and have separate clues.

Keep the original course indices and personal record keys. A race gate is a guidance marker. The surrounding world, including physical hoops and launch pad trim, has collision. Use the sea surface as a solid waterline with moving shading. Separate the loadout from team scoring so Pursuit still scores catches and a trial still measures time.

## Evidence

See the [survey and tests](../../../v2/docs/round-2/studies/arena-plans/README.md) and [play instructions](../../../v2/game/README.md). Physical clearance can be tested automatically. Race difficulty, legibility and discovery pacing still need pilot feedback.
