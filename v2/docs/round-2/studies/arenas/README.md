# Flight lines · Arena preview 01

21 December 2026 · V2.2 · Draft for review · [Study schema](../../../../../docs/agents/schemas/art-study.md) · [Round 2 studies](../README.md)

**[Compare all ten paintings and Godot captures](index.html)** · [Editable maps](../../../../concepts/round-2/maps/README.md) · [Source credits](../../../../concepts/round-2/maps/materials/README.md)

The preview explores how closely the [Study-01 paintings](../../field-kit/gallery.html#arenas) can guide a new environment around the V1 flight lines. Each arena has one editable Blender assembly, a GLB for Godot, and a snapshot of its original collision and course. Changes stay in V2. The preview has no combat simulation, scoring or network connection.

The gallery records the initial art pass. The launcher now opens the later [large district experiment](plans/neon-district.svg), with extra landings and bridges beyond those captures. The [ten compact district plans](../arena-plans/index.html) are separate proposals awaiting review.

## Explore the arenas

On Windows with the local editor installed, double-click [Preview Arenas.cmd](../../../../Preview%20Arenas.cmd). On any supported desktop, open [the V2 project](../../../../tooling/preview/project.godot) with Godot 4.8 Standard and press F5. The preview uses the local concept folders. Keep the checkout together.

| Control | Action |
| --- | --- |
| 1 through 9, then 0 | Select a map in the order below. Left and right arrows also cycle through them. |
| Click, mouse, Esc | Capture the pointer, look around and release the pointer. |
| W A S D, Q / E, Shift | Fly through the scene, descend or climb and move faster. Flight ignores collision for inspection. |
| V, G, Space | Start on the course deck, toggle walking from the current view and jump. |
| F | Toggle flight with collision. |
| M, B | Open the clickable map or move to an overview. |
| [ and ], Page Up and Page Down | Switch district and change landing level. |
| Tab | Advance through the V1 course viewpoints. The first stop looks down the course from the deck. |
| P | Toggle the deployed Ink 02 Rogue in a fixed chase view for scale. Walking hides the reference. |
| R, H | Return to the landmark view or hide the control guide. |

## Views and flight lines

Each link opens the comparison at that arena. Switch between Flight, Wide and First person. In Flight, Rogue is attached to the review camera and can intersect scenery. The original course deck can be far from the landmark.

| Key | Arena | Study-01 cues and route to inspect |
| --- | --- | --- |
| 1 | [Overcharge](index.html#overcharge) | Pass the lime runway lamps and follow the white ring to the truss bridge beneath the suspended core. |
| 2 | [Vertigo](index.html#vertigo) | Cross the marble lobby under the brass ribs and dive between lavender glass towers. |
| 3 | [Freefall](index.html#freefall) | Descend past the broken colonnade, waterfalls and chains into the gap in the crown. |
| 4 | [Velocity](index.html#velocity) | Follow the asphalt through the yellow loading frames and alongside the container stacks. |
| 5 | [Rift](index.html#rift) | Bank through the broken girders towards the sandstone arch at sunset. |
| 6 | [Reactor](index.html#reactor) | Trace the amber service galleries around the blue containment column. |
| 7 | [Undertow](index.html#undertow) | Skim the animated water past the cyan bands and look up through the pier braces. |
| 8 | [Avalanche](index.html#avalanche) | Follow the cable lift past the orange research station and the ribbed snow shed. |
| 9 | [Orbit](index.html#orbit) | Line up the lilac transfer hoops above the planet. |
| 0 | [Neon District](index.html#neon-district) | Cross the wet roof ledges between cyan and magenta signs in the rain. |

## Checks and limits

Godot 4.8 Standard on Windows, Compatibility renderer, GeForce RTX 2060. The [headless check](../../../../tooling/preview/arenas/check.gd) completed 106 checks with zero failures. It covered all 5,823 original collision shapes by count, mesh attributes, shader uniforms, weather setup, map cycling, the first route viewpoint, grounding, launch height, downward ray hits, jumping and return to the landmark camera. The first weather pass failed on the particle coordinate property. After correction, the final windowed run produced all 30 views at 1600 × 900 without reported engine or shader errors. All ten Blender files reopened with linked textures, metre UVs and vertex colours.

The capture review caught detached solar panel supports, a blocked view in Velocity and excessive snow brightness. The revised assemblies anchor the supports to the panel radius. The camera faces the open loading bay and the sun exposure preserves more of the snow texture. The height and placement of equipment, lamps, vegetation and weather remain art proposals.

Collision follows the V1 primitive shapes. Added cladding, railings, chains, machinery and sculpted cliff relief have no independent collision. The painted edge and collision surface can differ, especially on rock. The free camera and the walking capsule are inspection tools. Full-speed movement, grapple contacts, team contrast, abilities, browser performance and combat balance remain untested.

## Run and verify from the repository root

```powershell
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
& $godot --path v2/tooling/preview '--' freefall
& $godot --headless --path v2/tooling/preview --import
& $godot --headless --path v2/tooling/preview --quit-after 600 --script res://arenas/check.gd
```

The expanded district check returned `Arenas 176 passed, 0 failed`. The earlier 106 checks and captures above refer to the initial art pass. The expanded pass also checks added landings and bridges. For a new visual review, run the windowed command below. The final command uses ImageMagick 7 to replace the initial gallery captures after inspection.

```powershell
& $godot --path v2/tooling/preview --windowed --resolution 1600x900 --audio-driver Dummy '--' --capture "$PWD/build/arenas/gallery" pilot
magick mogrify -path v2/docs/round-2/studies/arenas/captures -format webp -quality 90 build/arenas/gallery/*.png
```

[Rebuild the Blender assemblies and refresh the V1 snapshot](../../../../concepts/round-2/tools/arenas/README.md)
