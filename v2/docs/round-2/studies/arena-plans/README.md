# Ink · Ten playable arenas

21 December 2026 · V2.2 · [Play Ink](../../../../game/README.md) · [Open the atlas](index.html) · [Print ten sheets](atlas.pdf) · [Concept paintings](../../field-kit/gallery.html#arenas) · [DR 0008](../../../../../docs/agents/decisions/0008-ink-worlds.md)

## Start with a walk

Choose **Explore → Choose arena** from the home screen. Each world has a trail of ten physical details, including two concealed spaces. In the pause menu, **Show a clue** offers a single prompt. **Next clue** turns the page. Nothing is timed, counted or locked. The last prompt lets you hide the list again.

For a first visit, look for a landmark you can recognise from the ground. Try getting underneath it. Stand in the water mill and follow the grain bags back to the weighing room. On the ship, look for the crew’s sleeping quarters, then head upstairs and compare the view from the helm with the view through the broken hull.

## Choose a route

The first column opens a playable plan. The last column links to the individual brief with room functions, movement choices, clues and optional answers. Stops are surveyed points on the ground. One walk is tested in both directions. Gate counts include all courses.

| Arena | What to follow | Stops | Walks | Gates | Design notes |
| --- | --- | ---: | ---: | ---: | --- |
| [Overcharge](index.html#overcharge) | The wreck interrupts a salt runway. Two wind tunnels cross underneath the test ring. Trace a cable through the brake house and look up at the cockpit. | 21 | 4 | 31 | [The aircraft in the ceiling](worlds/overcharge.md) |
| [Vertigo](index.html#vertigo) | Descend through the open theatre, pass the dressing mirrors and cross the ravine by tram. Breakfast is laid out above the garden. | 19 | 8 | 11 | [A matinée above the clouds](worlds/vertigo.md) |
| [Freefall](index.html#freefall) | Follow water from the broken crown to the wheel and mineral baths. The fern tunnel stays out of sight beneath the limestone. | 15 | 4 | 12 | [The hollow crown](worlds/freefall.md) |
| [Velocity](index.html#velocity) | Walk the length of a working postal train. Follow a parcel from receiving to X-ray, then descend beneath the tracks into the axle pit. | 10 | 8 | 12 | [Last freight](worlds/velocity.md) |
| [Rift](index.html#rift) | Leave the canyon river for an abandoned rail mine, a toll fort and the Copper Pan. Try flying below the fractured railway. | 13 | 4 | 12 | [Last water at Red Needle](worlds/rift.md) |
| [Reactor](index.html#reactor) | Climb the continuous spiral inside the containment drum. Take a side slope to the pumps or follow the crew to Dispatch and the night mess. | 17 | 4 | 13 | [The midnight shift](worlds/reactor.md) |
| [Undertow](index.html#undertow) | Enter the stranded Petrel through the breach, walk the cabin passage and find the way to the wheelhouse. Use the lighthouse to orient offshore. | 14 | 7 | 15 | [The last sounding](worlds/undertow.md) |
| [Avalanche](index.html#avalanche) | Ski tracks meet on a frozen tarn. Head uphill beneath the chairlift or take the blue gallery through the glacier to the rescue station side. | 10 | 4 | 12 | [The last chair](worlds/avalanche.md) |
| [Orbit](index.html#orbit) | Follow the survey probe through three decks of the Moth. The outward flight threads the hoops. The return skims the keel. | 18 | 11 | 12 | [The survey ship Moth](worlds/orbit.md) |
| [Neon District](index.html#neon-district) | Follow the night delivery from the ice hall to the noodle counter. Cross Lantern Square into the cinema and find out who runs the projector. | 13 | 2 | 16 | [Last train to Lantern Square](worlds/neon-district.md) |

## Read the atlas

Open [index.html](index.html) locally with its folders in place. Switch between photographs and overhead plans. The number keys 1–0 select maps in the order above. Arrow keys switch maps. **Esc** returns to the collection.

- Drag the map to pan and use the wheel to zoom. Toggle objectives, walks, race gates and place numbers separately. **Fit map** returns to the initial view.
- Lower **Cut height** to peel away roofs. **Inspect rooms & landmarks** includes spoilers. A stop name or **Show on plan** under an interior photograph centres the view near the floor and turns off the route overlays.
- The chart below the plan shows the elevation at each gate and the distance between centres. Overcharge has three routes. **Sky Dive** is the default printed view. **Underpass** and **Hub Circuit** are selectable on screen.
- Open a clue to reveal the answer. The print sheets show three prompts per arena. The game contains only the short prompts.
- The [survey schema](schema.md) explains the cutaway approximations. Terrain, tapered objects, walls spanning multiple floors and overlapping roofs can obscure interior details. The game and the eye-level photos show their actual shapes.

## Shared rules

The world origin is the centre of the 24 m hill. Volt and Ember start 96 m south and north of it, respectively, on floors 12 m up. Each arena has its own approaches and cover around these V1 coordinates. The team spawn screen is removed for races and solo exploration. Racers get a dedicated start and gate sequence. Training keeps the existing V1 drills and geometry.

## Verification

Godot 4.8 on Windows x64, 21 December 2026. [Run the game checks](../../../../game/README.md#verify) against a fresh profile. For the full bot run use `--script res://tests/bot_modes.gd -- --all` with the same project and editor.

| Check | Observed result | Limit |
| --- | --- | --- |
| [Geometry](../../../../game/tests/world.gd) | All ten maps passed spawn, floor, launch, walking and gate centre checks. There are 22 launch channels. | Samples static collision. Small decorations may be visual only. |
| [Walking](../../../../game/tests/walk.gd) | 56 routes in both directions, 112 successful runs in 99,272 controller ticks with a Power hammer. | Uses planned turns. A person can choose other routes. |
| [Access](../../../../game/tests/access.gd) | A connected path from the hill to all 150 surveyed stops and a clear approach to all 146 gates using the upright 1.8 m pilot capsule. | Allows flight. Rises one metre at launch before following the gate centres. Checks geometry, without simulating acceleration or timing. |
| [Bot matches](../../../../game/tests/bot_modes.gd) | Six modes across all ten maps passed. Bots use the ramp shoulders to avoid the open gaps in Reactor, Undertow and Orbit. | Short deterministic samples can end in a draw. A pickup does not guarantee a capture. |

The first room check placed the Rift marker too close to the cistern pool. Moving it 0.8 m west put the marker on dry ground. The first full bot run missed hammer pickups on three maps and had no shots in the Reactor hill sample. Routing objective approaches onto the two ramps fixed these cases. For human review, check readability from the first spawn, unexpected collisions at speed, the time to find a concealed room and each team's return journey with the hammer.

## Sources and earlier studies

[World scripts](../../../../game/district/worlds/) · [Shared geometry and furniture](../../../../game/district/site.gd) · [Material sources and credits](../../../../concepts/round-2/maps/materials/README.md) · [Rebuild the atlas](schema.md#rebuild)

The [compact plans](compact.html), [their original measurements](compact.md), [PDF](districts.pdf) and [Blender preview](../arenas/README.md) preserve the previous design. They still share [plans.js](plans.js). The new game builds its levels independently of those exports.
