# Velocity · Last freight

21 December 2026 · V2.2 · Proposed replacement for the [compact freight terminal](../compact.html#velocity) after the arena review · [Concept painting](../../../../../concepts/round-2/maps/velocity/study-01.png) · [Playable layout](../../../../../game/district/worlds/velocity.gd)

## One shift, two levels

A mail train is held in customs. Across the yard a locomotive awaits its replacement axle. Below it, a scale operator has left the cage open for a cat. Follow a parcel from the yellow loading ramps into a rail carriage, read its X-ray, then find where the night sorter sleeps. Follow a wheelset the other way from the marshalling fan into the jack pit.

The [compact baseline](../../../../../../docs/agents/decisions/0007-arena-plans.md) kept customs, service and power on elevated parcels. Here the train itself houses customs. The floor beneath the weighing track becomes a working trench. The curve and the turntable are the dominant shapes. Asphalt runs east to west beneath two gold crane booms, with pale retaining walls and blue doors in the shadows. Use the black bogies, grooved ramps and staggered sleepers to judge speed.

## Movement and sightlines

All coordinates use metres from the turntable. East is +X, south is +Z. The V1 pilot walks at 8 m/s and sprints at 22 m/s. A Power hammer carrier can walk either team route without jumping. The trains and machinery stay parked. The discovery route needs no switch, ability or score.

| Location | What the pilot sees | Ways through |
| --- | --- | --- |
| Volt, south at Z 96, height 12 | A coach wash, wet tyre tracks and blue light | Take either side of the blast shield, follow the sloping approach to Z 48 or cut across under the high track. |
| Ember, north at Z −96, height 12 | A diesel service pen, pipes and fuel gauge | Turn left or right at the shield. The shallow incline ends at Z −48. The low service passage crosses under the upper end. |
| Turntable, origin | A flush circular track around the 24 m hill, two sets of buffers, parked forklifts and paired cable drums | Cross the static rail slots on foot. Break a long sightline behind the outer equipment, then exit at either end of the straight. |
| Postal train, northwest | Five connected cars, sliding doors, yellow wheel ramps and a blue inspection sign | Enter from the low loading aprons. Walk end to end between the buffers, cross through the open doors or explore the tucked-away mail annex. |
| Weigh tunnel, southeast | Low amber strip lights under the sorting train | Drop down the west slope, pass the scales, continue through the service bay and climb the east ramp. |
| Switch curve, east | Canted track, large warning ribs and stopped cab | A banking turn around the locomotive leads into the long south return. |

For the race, start on the west railhead. Dive between gold trusses along the turntable axis. Use the first striped gantry as a height reference. Pass beneath the east lift beam, carry speed around the wide bank and skim the long southern return. The straight has clear air while side cranes and the high rail give grapple edges. Launch channels on opposite shoulders feed the straight from ground level.

## Room schedule

| Space | Workstation and props | Circulation |
| --- | --- | --- |
| Intake wagon | A pallet trolley, sealed cartons, slatted pallets and a checker’s board | Side ramp and end vestibule |
| Waybill office | Sliding paper pigeonholes, swivel chair, service desk, terminal and stamped mail | Through aisle beside the desk |
| Inspection wagon | Conveyor, glowing scan panel, lamps, parcel and side curtain | Ramp down to the main line, end vestibules |
| Bonded cargo | Steel mesh, locked cases, hanging inventory tags and shelf trays | Keep the middle aisle free |
| Release counter | Label roll, paperwork, chair, stamped dispatch boxes | Rear loading ramp and gangway |
| Weigh station | Digital readout, load plate, chair and hydraulic scale indicators | The west cut and east repair bay |
| Wash station | Sink, bearings, drain, tool bins and suspended hoses | Beside the service lane |
| Axle and lathe bay | Guarded spindle, suspended wheelset, vice, machining tools and inspection panel | Follow the flanking workbenches toward the side entrance |
| Jack bed | Paired lift posts, safety lines, power pack, repair console and steel shelving | Exit east up the ramp or west through the tunnel |

<details>
<summary>Ten hidden details and how to reach both secret rooms</summary>

1. **Read the signal backwards.** Look on the far side of the west gantry for a racing chequerboard behind the light housing.
2. **Who sorts at night?** Follow an envelope beside the office shelves to the unlisted sleeping car. Its second entrance returns behind the scanner. The cot, photograph and mug belong to the missing sorter.
3. **What failed inspection?** Look at the scanner screen in the middle wagon for the outline of a teapot carrying a toy train.
4. **A track too small.** A working yard in miniature runs into a mouse hole by the sorting buffers.
5. **The hungry engine.** Walk around Ember’s fuel bowser and inspect the expression drawn at empty.
6. **The missing trophy.** A tiny gold cup sits on the parked locomotive’s dashboard.
7. **Spare badges.** Follow the brass emblem beside the lift to the tool annex. Use the gap behind the red lathe curtain as the second exit. A row of obsolete metal dies hangs over a bench.
8. **The floating bearing.** A rubber duck has joined the rings in the repair wash basin.
9. **An unofficial weigh-in.** A board beneath the scale readout charts a yard cat’s weight over twelve months.
10. **No clean paws.** Wet paw prints at the coach wash disappear into a small cardboard shelter.

</details>

## Verification

On 21 December 2026 the isolated Godot 4.8 check passed all 12 race segments, 10 named stops, two Launch channels and eight walking routes, including the two entrances to each secret room. Reproduce from the repository root with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File v2/tooling/check-world.ps1 velocity`. The check samples footing and body clearance. Navigation by a first-time visitor, live Power hammer play, team visibility and combat balance still need playtesting.
