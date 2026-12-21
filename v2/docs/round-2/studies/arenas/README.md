# Flight lines · Arena graphics

21 December 2026 · V2.2 · High and Low comparison · [Study schema](../../../../../docs/agents/schemas/art-study.md) · [Round 2 studies](../README.md)

This study covers the compact previews. For the playable layouts and their collision checks, open the [current atlas](../arena-plans/README.md) or [browse all 50 courses](../arena-plans/index.html#flights).

**[Compare all ten paintings and Godot captures](index.html)** · [Editable maps](../../../../concepts/round-2/maps/README.md) · [Source credits](../../../../concepts/round-2/maps/materials/README.md)

The [playable game](../../../../game/README.md) has [new arenas](../arena-plans/index.html). This page documents the earlier Blender preview.

The [compact plans](../arena-plans/compact.html) drive 79 landmark collections and 94 connections. The V2 preview loads Blender exports with matching flight data. It supports free flight, walking and level selection. Combat, scoring and networking remain outside this preview.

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
| Tab | Step through the tested flight path. |
| P | Toggle the deployed Ink 02 Rogue in a fixed chase view for scale. Walking hides the reference. |
| F3 | Open Arena graphics. Use Esc to close it and resume flight. |
| R, H | Return to the landmark view or hide the control guide. |

## Graphics settings

High is the initial preset. Click **Graphics** or press **F3** to choose Low, Medium or High. Changing one switch produces a custom profile. The preview saves the choices across maps and sessions in `user://arena-graphics.cfg`. There is no network dependency. The capture and audit commands ignore this profile.

| Control | Effect |
| --- | --- |
| Architectural detail | Load `detail.glb` for the equipment, signs, planting and other decorative meshes. The solid map remains in `arena.glb`. |
| Distant scenery | Show background buildings, terrain, the ocean and other non-playable surroundings. Some background meshes require architectural detail. |
| Scanned materials, Animated surfaces | Enable the shared scans, panel finishes and relief. Animate energy, water and cloud surfaces. The dense water mesh also requires the scanned material and distant scenery. |
| Local lighting, Cast shadows | Enable pools of coloured light and directional shadows independently. |
| Distance haze, Volume smoke and mist | Adjust aerial perspective and separate, depth-clipped banks of drifting vapour. |
| Weather and particles, Detailed sky | Toggle local rain or snow where present. Show the detailed sky, including the planet in Orbit and the cloud bank under Freefall. |
| Contact shading, Ink outlines, Bloom, Screen reflections | Enable screen effects individually. Reflections apply to horizontal surfaces in selected arenas. Off-screen objects cannot appear in reflections. |
| 4× anti-aliasing | Smooth geometric edges using multisampling. |

Low disables every optional effect and releases the detail model and image textures. Medium keeps architectural detail, distant scenery, scans, haze, detailed sky, local lights and outlines. High enables every switch. The same sites, bridges and collisions are active on every preset.

## Views and flight lines

Each link opens the comparison at that arena. Compare High against the painting or Low. Flight and Wide share the landmark camera. Approach looks down the first route segment. Return looks back into the route from the last waypoint. Second stop shows the next objective candidate at eye level. In Flight, Rogue is attached to the review camera and can intersect scenery. First person starts at the first hill candidate. Overview looks down across the district, inside the containment roof in Reactor.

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

The [headless checks](../../../../tooling/preview/arenas/check.gd) cover 348 entrance positions, 94 bridge midpoints, painted mesh attributes, shader parameters, weather, walking, jumping, map controls and all ten flight lines. A sphere of 2 m radius sweeps each straight segment on the Tab route. A second pass creates temporary shapes for the optional artwork to catch visual obstructions. Earlier tests intersected the core support in Overcharge, the second hoop crossing in Orbit and the broken truss in Rift. The revised lines go below both supports and over the truss. The gallery contains 70 High and 70 Low captures at 1600 × 900. See the [review record](graphics.md) for visual scores and timings.

The on-screen map shows bridge spans and the tested route. The field kit flight curves show longer suggested approaches. Decorative lights, water effects and distant scenery have no collision. These are draft models. The checks do not certify every street entrance, full-speed turns, grapple contacts, team contrast, ability visibility, frame budgets or multiplayer balance.

## Run and verify from the repository root

```powershell
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
& $godot --path v2/tooling/preview '--' freefall
& $godot --headless --path v2/tooling/preview --import
& $godot --headless --path v2/tooling/preview --quit-after 1400 --script res://arenas/check.gd
```

Expect `Arenas 216 passed, 0 failed`. The [graphics audit](../../../../tooling/preview/arenas/graphics_check.gd) also checks preset changes, single switches, collision identity and settings persistence in a scratch profile. Review captures before replacing the gallery images with ImageMagick 7.

```powershell
& $godot --path v2/tooling/preview --windowed --resolution 1280x720 --audio-driver Dummy --disable-vsync --quit-after 4000 --script res://arenas/graphics_check.gd '--' --audit "$PWD/build/arenas/bench"
& $godot --path v2/tooling/preview --windowed --resolution 1600x900 --audio-driver Dummy '--' --capture "$PWD/build/arenas/high" pilot angles
& $godot --path v2/tooling/preview --windowed --resolution 1600x900 --audio-driver Dummy '--' --capture "$PWD/build/arenas/low" pilot angles low
magick mogrify -path v2/docs/round-2/studies/arenas/captures -format webp -quality 90 build/arenas/high/*.png
magick mogrify -path v2/docs/round-2/studies/arenas/captures/low -format webp -quality 90 build/arenas/low/*.png
```

[Rebuild and verify the Blender assemblies](../../../../concepts/round-2/tools/arenas/README.md)
