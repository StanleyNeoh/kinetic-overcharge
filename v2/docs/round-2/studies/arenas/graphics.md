# Arena graphics review

21 December 2026 · V2.2 · [Study schema](../../../../../docs/agents/schemas/art-study.md) · [Controls and reproduction](README.md) · [Site plans](../arena-plans/index.html)

## What the review covered

The goal was to keep each Study-01 landmark legible from the flight route, two candidate objective decks and above the district. In the [comparison viewer](index.html), choose an arena and switch between the painting, Low and High. Flight includes Rogue for scale. Wide uses the same camera without the character. First person, Second stop, Approach, Return and Overview add five more sightlines. The final captures are 1600 × 900 from the standalone Godot preview.

An independent visual reviewer compared each High set with its painting. Each of the five categories carries up to two points. One point means the cue reads in a draft, and two points mean it is consistently polished across the reviewed views. The acceptance threshold is **9.0 per arena**. These are subjective still-image assessments. The score does not measure timing, combat balance or collision.

| Arena | Architecture and theme | Surface detail | Light and air | Spatial depth | Flight readability | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [Overcharge](index.html#overcharge) | 1.9 | 1.8 | 1.8 | 1.7 | 1.8 | 9.0 |
| [Vertigo](index.html#vertigo) | 1.9 | 1.7 | 1.8 | 1.8 | 1.8 | 9.0 |
| [Freefall](index.html#freefall) | 1.8 | 1.8 | 1.7 | 1.8 | 1.9 | 9.0 |
| [Velocity](index.html#velocity) | 1.9 | 1.8 | 1.7 | 1.7 | 1.9 | 9.0 |
| [Rift](index.html#rift) | 1.9 | 1.8 | 1.8 | 1.8 | 1.8 | 9.1 |
| [Reactor](index.html#reactor) | 1.8 | 1.8 | 1.9 | 1.8 | 1.7 | 9.0 |
| [Undertow](index.html#undertow) | 1.8 | 1.8 | 1.9 | 1.8 | 1.8 | 9.1 |
| [Avalanche](index.html#avalanche) | 1.8 | 1.7 | 1.8 | 1.8 | 1.9 | 9.0 |
| [Orbit](index.html#orbit) | 1.9 | 1.8 | 1.7 | 1.8 | 1.8 | 9.0 |
| [Neon District](index.html#neon-district) | 1.8 | 1.8 | 1.9 | 1.8 | 1.8 | 9.1 |

## Findings that changed the maps

| Arena | First High score | Revision to inspect |
| --- | ---: | --- |
| Overcharge | 7.3 | The launch tunnel now looks through the open side of the ring. Conduits break up the vent stacks around the illuminated core. |
| Vertigo | 7.4 | The arcade has a clear entrance under the chandelier, planted ledges and warm reflections on the concourse. |
| Freefall | 6.7 | Stone channels feed separate streams past the broken aqueducts. The mist leaves the lower routes visible. One distant waterfall still meets the cloud layer in a straight edge left of centre in Overview. |
| Velocity | 7.6 | Cargo rides under a working span with anchored legs. Numbered bays open onto solid freight docks. |
| Rift | 6.4 | A sandstone saddle frames the crossing. The start aims toward the ore lift and the return shows the lower galleries through the dust. Adjusting the shadow bias removed stripes on the sunlit sand. |
| Reactor | 6.3 | The overview is inside the roof. Fans, lit service decks and steam distinguish the shaft from the dark grating. |
| Undertow | 6.6 | The waterline has wave displacement, corroded piles and spray with open space under the rig. |
| Avalanche | 5.9 | Continuous ridges replace disconnected peaks. The approach climbs above the transfer cables and their suspended cars. |
| Orbit | 7.2 | Violet segments and solar hardware separate the docking rings from Overcharge. The planet uses a continuous cloud pattern over the blue limb. |
| Neon District | 8.0 | Lit food stalls, broken reflections and a cyan cinema tunnel mark different routes through the rain. |

## Runtime evidence

The [flight checks](../../../../tooling/preview/arenas/check.gd) passed 216 checks including all 348 landing samples and 94 bridge centres. The two-metre clearance test runs against the base collision and a temporary physics layer containing the optional artwork. This caught a core trim intersection, a bridge light, a suspended container and an arch edge that were invisible to ordinary collision queries. The extra layer is removed with the test scene. The Blender verifier reopened all ten assemblies.

The [settings audit](../../../../tooling/preview/arenas/graphics_check.gd) passed 1,402 checks in a GPU run. It switches between all presets in each arena, checks that Low keeps the same collision objects and releases the extra model and scans, toggles all 15 features individually in Freefall, Undertow and Neon District, and reloads a saved custom profile. The [graphics menu](captures/graphics.webp) also works with the pointer released.

The table reports one short local run of the audit on an NVIDIA GeForce RTX 2060, driver 560.94, Godot 4.8 Compatibility, 1280 × 720, VSync disabled. Each sample covers a 44-frame camera pan after warm-up. The times are wall-clock intervals between frame callbacks with capture writes excluded. Draw calls are from the last frame. These short measurements illustrate the cost difference between presets on this machine. They exclude map loading and cannot predict sustained multiplayer frame rates.

| Arena | High median / p95 (ms) | Low median / p95 (ms) | Draws High / Low |
| --- | ---: | ---: | ---: |
| Freefall | 2.78 / 6.44 | 1.28 / 2.14 | 264 / 48 |
| Reactor | 2.75 / 6.86 | 1.35 / 1.98 | 228 / 47 |
| Neon District | 2.82 / 4.52 | 1.01 / 1.73 | 153 / 37 |

The preview uses [shared local scans and sky imagery](../../../../concepts/round-2/maps/materials/README.md). Reflections have access only to the current frame. The atmosphere uses bounded volume shaders. Detailed props have no collision, so solid flight outside the tested lines can pass through them. Grapple contact, effects during combat, multiplayer visibility, team colours and lower-end hardware still need in-game tests.
