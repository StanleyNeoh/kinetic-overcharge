# Undertow · The last sounding

21 December 2026 · V2.2 · [Storm pier painting](../../../../../concepts/round-2/maps/undertow/study-01.png) · [Compact plan](../compact.html#undertow) · [Playable harbour](../../../../../game/district/worlds/undertow.gd)

## A ship caught above the tide

The offshore plan gave the supply ship a clear approach but sent pilots past it on the way to a drilling rig. Here the ship *Petrel* has already come ashore. Her copper bottom towers above two launch slips. The opening through her middle frames the sea from the hill. Across the harbour, a salvage crane holds the diving bell over the moon pool. On the western headland a lighthouse shines through an old stone archipelago.

Keep the [compact plan’s](../../../../../../docs/agents/decisions/0007-arena-plans.md) short transfers between working surfaces. Move shelter and communications into the vessel, put the repair slips at the team starts and trade the drilling rig for a working foredeck. The original painting sets the colour key. Cyan lights mark the water and dark passage mouths. Gold light picks out high decks and lifeboats. Look for a black waterline, rust running down lap joints, cream window frames, blue steel plate, concrete sea walls and weed on the rocks.

## Routes

East is +X and south is +Z. Heights are in metres above the graving dock. The pilot is 1.8 m tall and walks at 8 m/s. A Power hammer carrier can reach the other base without crossing an air gap.

| Approach | View and route |
| --- | --- |
| North at Z −96, height 12 | Rescue gear and the ship’s pointed bow. Pass the barrier on either side. Follow the twin inclined ways to the dock, using the shoulders to break sightlines. |
| South at Z 96, height 12 | Cable drums, a repair cradle and the blunt stern. Pick either rail of the slip or fly to the open cargo hatch. |
| King of the Hill | A brass compass rose at the origin fills the 24 m zone. Equipment at the edges gives cover. Look east through the hull or west through the crane. Two Launch channels beside the ship give access to the high deck. |
| Solo circuit | Cross the moon pool by its rim, visit the lighthouse footing and come back under the hook. Enter the ship through the breach and head north to the engines. Double back past the cabins, walk the switchback to the weather deck and find the bridge above the forward hold. |
| Time trial | Drop east from the lantern balcony. Aim between the crane legs, level over the compass and hold steady through the transverse tunnel. Bank right into open water, follow the buoys south, then skim west through a sea arch. The last turn brings the lighthouse back into view. |

## Room and asset schedule

| Place | Furnishings and connections |
| --- | --- |
| Bell gantry | Splayed legs, pulley wheels, lattice boom, suspended copper bell and a dripping umbilical. The dry rim wraps both sides of the water. |
| Keeper’s workshop | The path from the quay leads under the lantern to the low store. Spare lenses, tools and a table sit behind the service wall. |
| Breach | Steel ribs and cyan lamps lead through a 30 m wide cross passage. Openings on the north and south sides join the two halves of the hold. |
| Forward engine hall | Twin boilers, manifolds, valve wheels, pressure gauges and a listening room tucked behind the plant. |
| Aft accommodations | Visit the cook’s stove and laid table, stacked bunks with numbered lockers and the dive bench with its brass helmet. A passage links the doors. |
| Cargo incline | A double ramp doubles back beneath an open hatch. Rails and striped edges lead up to the boats. |
| Weather deck | Lifeboats, funnels, signal halyards, cable drums and the anchor windlass give short hops between solid perches. |
| Wheelhouse | Enter through either wing, look out over the bow from the spoked helm, check the chart table and follow the radar trace. |

<details>
<summary>Ten clues, with locations and the two hidden rooms</summary>

1. **Which gull has a job here?** Find the bird wearing a yellow hard hat on a bollard at the north rescue slip.
2. **An apprentice built the smallest vessel in port.** A toy sailing boat is tucked into the south repair cradle.
3. **Who took the salvage diver’s lunch?** A red crab guards a sandwich on the southern rim of the moon pool.
4. **One spare lens sees stars.** Walk under the lighthouse and around the partition from either end to find the keeper’s hidden workshop. A constellation fills a spare brass lens.
5. **Who answers the engines?** Follow the blue pulses behind the forward boilers. Enter the hidden hydrophone room from the side aisle or the end beside the hull. A tiny whale floats above the acoustic display.
6. **Count the legs on the soup.** A pink octopus peeks out of the galley pot.
7. **A sailor packed a friend.** A stuffed bear is tucked against the pillow of an upper bunk.
8. **The last dive went somewhere tropical.** Look through the diver’s faceplate on the aft workbench for a striped orange fish.
9. **Which boat is ready for a picnic?** A basket of oranges sits inside a rescue boat on the weather deck.
10. **The navigator cheats.** On the wheelhouse chart a red X marks a brass coin under the plotted course.

</details>

## Checks

On 21 December 2026 the isolated Godot 4.8 survey passed 15 race segments, 14 stops, two Launch channels and seven walking paths, including the two ways into each secret room and a complete ascent to the wheelhouse. It counted 11,261 parts and 692 colliders. The water is a visual surface at −5 m, with reduced swell inside the breakwaters. Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File v2/tooling/check-world.ps1 undertow` from the repository root. The isolated test checks sampled walking paths, pilot clearance, race segments, Launch channels and named stops. Live racing, combat balance and finding the secrets without a guide need a playtest.
