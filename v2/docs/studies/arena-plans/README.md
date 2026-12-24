# V2 · Ten playable arenas

[Play V2](../../../game/README.md) · [Open the atlas](index.html) · [Find a flight course](index.html#flights) · [Print ten sheets](atlas.pdf) · [Concept paintings](../../field-kit/gallery.html#arenas) · [DR 0009](../../../../docs/agents/decisions/0009-flight-routes.md)

## Start with a walk

Choose **Explore → Choose arena** from the home screen. Each world has 30 physical discoveries, including concealed rooms and objects tucked into the upper levels. In the pause menu, **Show a clue** offers a single prompt. **Next clue** turns the page. Nothing is timed, counted or locked. The last prompt lets you hide the list again.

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

The marked footprint encloses all courses, stops, Launch channels and walking paths on the horizontal plane. The highest stop is a named landing or room, measured from the hill.

| Map | Marked footprint | Highest stop | Launch channels |
| --- | ---: | ---: | ---: |
| Overcharge | 1249 × 874 m | 304 m | 20 |
| Vertigo | 636 × 412 m | 372 m | 11 |
| Freefall | 534 × 437 m | 400 m | 12 |
| Velocity | 460 × 578 m | 204 m | 13 |
| Rift | 595 × 566 m | 401.75 m | 12 |
| Reactor | 559 × 331 m | 315 m | 19 |
| Undertow | 549 × 493 m | 240 m | 8 |
| Avalanche | 672 × 342 m | 320 m | 10 |
| Orbit | 632 × 415 m | 312 m | 5 |
| Neon District | 340 × 322 m | 188 m | 7 |

## Read the atlas

Open [index.html](index.html) locally with its folders in place. Switch between photographs and overhead plans. The number keys 1–0 select maps in the order above. Arrow keys switch maps. **Esc** returns to the collection.

- Drag the map to pan and use the wheel to zoom. Toggle objectives, walks, race gates and place numbers separately. **Fit map** returns to the initial view.
- Choose **Ground**, **Highest stop** or **All levels** to change altitude quickly. Lower **Cut height** to peel away roofs. **Inspect rooms & landmarks** includes spoilers. A stop name or **Show on plan** under an interior photograph centres the view near the floor and turns off the route overlays.
- The chart below the plan shows the elevation at each gate and the distance between centres. Select a race under **Time Trials** to show its line and elevation profile. Use **Print plans** while viewing a course to print its route in green on that arena’s sheet. The other sheets and the downloadable PDF show each arena’s first route. Every sheet lists all five gate counts.
- Open a clue to reveal the answer. The game offers the short prompts one at a time. The atlas keeps the answers behind individual disclosures.
- The [survey schema](schema.md) explains the cutaway approximations. Terrain, tapered objects, walls spanning multiple floors and overlapping roofs can obscure interior details. The game and the eye-level photos show their actual shapes.

## Shared rules

The world origin is the centre of the 24 m hill. Volt and Ember start 96 m south and north of it, respectively, on floors 12 m up. Each arena has its own approaches and cover around these coordinates. The team spawn screen is removed for races and solo exploration. Racers get a dedicated start and gate sequence. Every mode allows class weapons. Pursuit scores catches and Time Trial records elapsed time. In Explore the minimap marks nearby launch sites and the top left panel shows altitude.

## Verification

Follow [V2 verification](../../../game/README.md#verify). The [world check](../../../game/tests/world.gd) checks floor, spawn, Launch channel and gate clearance. [Walk](../../../game/tests/walk.gd) runs both directions with a Power hammer. [Access](../../../game/tests/access.gd) tests paths with the upright capsule. Use [surfaces](../../../game/tests/surfaces.gd) for thin panels, water and openings. Run `--script res://tests/bot_modes.gd -- --all` for the full bot sample. Check race difficulty and visibility at speed in play.

## Sources

[World scripts](../../../game/district/worlds/) · [Shared geometry and furniture](../../../game/district/site.gd) · [Material sources and credits](../../../concepts/round-2/maps/materials/README.md) · [Rebuild the atlas](schema.md#rebuild)
