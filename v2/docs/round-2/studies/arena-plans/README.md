# Ink · Ten playable arenas

21 December 2026 · V2.2 · [Play Ink](../../../../game/README.md) · [Open the atlas](index.html) · [Find a flight course](index.html#flights) · [Print ten sheets](atlas.pdf) · [Concept paintings](../../field-kit/gallery.html#arenas) · [DR 0009](../../../../../docs/agents/decisions/0009-ink-flight-routes.md)

## Start with a walk

Choose **Explore → Choose arena** from the home screen. Each world has 30 physical discoveries, including concealed rooms and objects tucked into the new upper levels. In the pause menu, **Show a clue** offers a single prompt. **Next clue** turns the page. Nothing is timed, counted or locked. The last prompt lets you hide the list again.

For a first visit, look for a landmark you can recognise from the ground. Try getting underneath it. Stand in the water mill and follow the grain bags back to the weighing room. On the ship, look for the crew’s sleeping quarters, then head upstairs and compare the view from the helm with the view through the broken hull.

## Choose a route

The first column opens a playable plan. The last column links to the individual brief with room functions, movement choices, clues and optional answers. Stops mark places to stand at every altitude. Walking routes are tested in both directions. Each brief links to all five timed courses. In [Flight courses](index.html#flights), search by arena or route name and filter by difficulty. Select a race to inspect its gate sequence and altitude profile. Copy the address to share that race.

| Arena | What to follow | Stops | Walks | Gates | Design notes |
| --- | --- | ---: | ---: | ---: | --- |
| [Overcharge](index.html#overcharge) | Follow the wind tunnels beneath the salt flats. Ride the launch sled or climb the service tower beside the orange rocket. | 47 | 10 | 55 | [The aircraft in the ceiling](worlds/overcharge.md) |
| [Vertigo](index.html#vertigo) | Step backstage at the opera and take the tram below the hotel. Cross the luthiers’ quarter to climb the giant organ. | 38 | 29 | 54 | [A matinée above the clouds](worlds/vertigo.md) |
| [Freefall](index.html#freefall) | Follow the mill stream through the falls to the baths. The potters’ stair leads to a porcelain teapot above the clouds. | 30 | 6 | 55 | [The hollow crown](worlds/freefall.md) |
| [Velocity](index.html#velocity) | Explore the postal train and its inspection pit. Ride the rack railway or head for the theatre and the raised drawbridge. | 25 | 15 | 54 | [Last freight](worlds/velocity.md) |
| [Rift](index.html#rift) | Follow the river through the sandstone arch. The old mine hides a vault and apricot markets climb the canyon wall. | 26 | 19 | 55 | [Last water at Red Needle](worlds/rift.md) |
| [Reactor](index.html#reactor) | Find the side tunnels beneath the containment drum. Climb past the roof to the lightning collector. | 41 | 14 | 51 | [The midnight shift](worlds/reactor.md) |
| [Undertow](index.html#undertow) | Go below deck on the stranded ship. Follow the fish road to a storm station tethering an enormous manta kite. | 25 | 31 | 58 | [The last sounding](worlds/undertow.md) |
| [Avalanche](index.html#avalanche) | Walk the blue gallery through the glacier. Follow the mountain mail service up to the courier balloon. | 21 | 14 | 54 | [The last chair](worlds/avalanche.md) |
| [Orbit](index.html#orbit) | Walk the Moth from bridge to engine room. Orbit an orchard, a rescue hangar and a listening station shaped like a whale. | 41 | 16 | 55 | [The survey ship Moth](worlds/orbit.md) |
| [Neon District](index.html#neon-district) | Duck into the night market and the cinema. Follow the canal lights or climb past the bell pavilion to the moon observatory. | 27 | 5 | 58 | [Last train to Lantern Square](worlds/neon-district.md) |

## Scale and upper routes

Each world has twice its former horizontal flight area. The playable boundary moved outward by √2 on each axis. Furniture, doors, the pilot capsule and team coordinates keep their sizes. The marked footprint below encloses all courses, stops, Launch channels and walking paths on the horizontal plane. It includes the space between routes. The highest stop is a named landing or room, measured from the hill.

The comparison uses the playable worlds at `e22796e`. Pieces count placed geometry, including individual legs, keys, rails, dishes and branches. A single furnished workstation can contain many pieces. The 30 authored discoveries per arena are counted separately. [The integration check](../../../../game/tests/ink.gd) compares both measures against each original map.

| Map | Marked footprint | Area change | Highest stop | Launch channels | Pieces | Piece count change |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Overcharge | 1249 × 874 m | 5.82× | 304 m | 20 | 36,692 | 3.05× |
| Vertigo | 636 × 412 m | 3.45× | 372 m | 11 | 48,145 | 3.57× |
| Freefall | 534 × 437 m | 2.43× | 400 m | 12 | 35,745 | 3.09× |
| Velocity | 460 × 578 m | 2.80× | 204 m | 13 | 39,419 | 3.05× |
| Rift | 595 × 566 m | 4.17× | 401.75 m | 12 | 46,736 | 3.45× |
| Reactor | 559 × 331 m | 4.16× | 315 m | 19 | 36,919 | 3.32× |
| Undertow | 549 × 493 m | 3.04× | 240 m | 8 | 36,868 | 3.19× |
| Avalanche | 672 × 342 m | 3.14× | 320 m | 10 | 37,386 | 3.39× |
| Orbit | 632 × 415 m | 4.37× | 312 m | 5 | 37,671 | 3.26× |
| Neon District | 340 × 322 m | 2.46× | 188 m | 7 | 37,718 | 3.04× |

## Read the atlas

Open [index.html](index.html) locally with its folders in place. Switch between photographs and overhead plans. The number keys 1–0 select maps in the order above. Arrow keys switch maps. **Esc** returns to the collection.

- Drag the map to pan and use the wheel to zoom. Toggle objectives, walks, race gates and place numbers separately. **Fit map** returns to the initial view.
- Choose **Ground**, **Highest stop** or **All levels** to change altitude quickly. Lower **Cut height** to peel away roofs. **Inspect rooms & landmarks** includes spoilers. A stop name or **Show on plan** under an interior photograph centres the view near the floor and turns off the route overlays.
- The chart below the plan shows the elevation at each gate and the distance between centres. Select a race under **Time Trials** to show its line and elevation profile. Use **Print plans** while viewing a course to print its route in green on that arena’s sheet. The other sheets and the downloadable PDF show each arena’s first route. Every sheet lists all five gate counts.
- Open a clue to reveal the answer. The game offers the short prompts one at a time. The atlas keeps the answers behind individual disclosures.
- The [survey schema](schema.md) explains the cutaway approximations. Terrain, tapered objects, walls spanning multiple floors and overlapping roofs can obscure interior details. The game and the eye-level photos show their actual shapes.

## Shared rules

The world origin is the centre of the 24 m hill. Volt and Ember start 96 m south and north of it, respectively, on floors 12 m up. Each arena has its own approaches and cover around these V1 coordinates. The team spawn screen is removed for races and solo exploration. Racers get a dedicated start and gate sequence. Training keeps the V1 drills. Every mode allows class weapons. Pursuit scores catches and Time Trial records elapsed time. In Explore the minimap marks nearby launch sites and the top left panel shows altitude.

## Verification

Godot 4.8 on Windows x64, 21 December 2026. [Run the game checks](../../../../game/README.md#verify) against a fresh profile. For the full bot run use `--script res://tests/bot_modes.gd -- --all` with the same project and editor.

| Check | Observed result | Limit |
| --- | --- | --- |
| [Geometry](../../../../game/tests/world.gd) | All ten maps passed spawn, floor, launch, walking and gate centre checks. All 117 Launch channels passed vertical clearance. | Tests the built world. A separate [surface check](../../../../game/tests/surfaces.gd) covers pilots, rifle fire, rockets and grapples against bars, thin panels, hoops, falling water and the open sea. |
| [Walking](../../../../game/tests/walk.gd) | 159 routes in both directions, 318 successful runs in 258,214 controller ticks with a Power hammer. A standing pilot rose at least 26 m from each of 117 pads. | Uses planned turns. A person can choose other routes. |
| [Access](../../../../game/tests/access.gd) | A connected path from the hill to all 321 surveyed stops and a clear approach to all 549 gates in 50 races using the upright 1.8 m pilot capsule. | Allows flight. Rises one metre at launch before following the gate centres. Checks geometry, without simulating acceleration or timing. |
| [Bot matches](../../../../game/tests/bot_modes.gd) | Six modes across all ten maps passed. Bots use the ramp shoulders to avoid the open gaps in Reactor, Undertow and Orbit. | Short deterministic samples can end in a draw. A pickup does not guarantee a capture. |

The first room check placed the Rift marker too close to the cistern pool. Moving it 0.8 m west put the marker on dry ground. The first full bot run missed hammer pickups on three maps and had no shots in the Reactor hill sample. Routing objective approaches onto the two ramps fixed these cases. For human review, check readability from the first spawn, unexpected collisions at speed, the time to find a concealed room and each team's return journey with the hammer.

## Sources and earlier studies

[World scripts](../../../../game/district/worlds/) · [Shared geometry and furniture](../../../../game/district/site.gd) · [Material sources and credits](../../../../concepts/round-2/maps/materials/README.md) · [Rebuild the atlas](schema.md#rebuild)

The [compact plans](compact.html), [their original measurements](compact.md), [PDF](districts.pdf) and [Blender preview](../arenas/README.md) preserve the previous design. They still share [plans.js](plans.js). The new game builds its levels independently of those exports.
