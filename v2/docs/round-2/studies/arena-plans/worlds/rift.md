# Rift · Last water at Red Needle

21 December 2026 · V2.2 · Revised arena for review

[Painting](../../../../../concepts/round-2/maps/rift/study-01.png) · [Compact plan](../compact.html#rift) · [Arena source](../../../../../game/district/worlds/rift.gd) · [Layout decision](../../../../../../docs/agents/decisions/0007-arena-plans.md)

A snapped ore railway frames a pale natural arch, just as it does in the original painting. The compact drawing put the arch near the far edge. Bringing it to the opposite bank makes both crossings visible from the first step. The old workings now cut through a long spur of red rock. A rusty water main follows the last blue reach of the river to the pump village. On the other side of the hill, the channel has dried up around gravel, bones and ore wagons.

## Read the canyon

North is up. Coordinates use east, elevation and south in metres. The ochre beds, rose cliff faces and plum fractures catch the warm grazing light. Look for turquoise copper stains on machinery, cream bands high on the cliffs and amber lamps at human entrances.

```
     Crusher lip          Customs fort
           \              Ember terrace
         Mine mouth       Stone arch         Pump village
dry wash ---- rail bore ----- hill ----- shallow water ---->
         South portal     broken span        Crane
         Smelter                             Quarry lodge
                          Volt terrace
                          Roadhouse
```

- **Ember** starts by the toll fort at (0, 12, −96). **Volt** starts by the roadhouse at (0, 12, 96). Pass either end of the barrier. Both descents follow the sloping shoulders of the same eroded saddle. The ground falls 12 m over 52 m and never requires a jump.
- **King of the Hill** holds the 24 m radius at the broad ford. The main sightline passes between the arch feet. Retreat into the flanking rock clusters, Vault a low obstacle or turn through the west tunnel to break pursuit. Two Launch channels occupy vents on opposite banks.
- **Capture the Hammer** keeps both shoulders clear for the return. The high crossing is severed. Use the piers as Grapple targets on the way out and bring the Power hammer back through the wash.
- **Broken Crossing** starts high on the west crusher. Drop to the arch, dive through the snapped railway, coast past the roadhouse and bank east. Pass the quarry with the crane on the left, follow the far wall above the wet channel and swing back toward the fort.
- **Solo circuit** begins behind Volt at the cook's counter. Look up at the chimney, cross to the smelter and follow the narrow tracks north. Traverse the workings, double back into the assay room, then leave by the north portal. Walk under the arch and follow the main to the pump. Continue past the crane to the lodge. The high shelves are optional flight destinations. Both concealed rooms have two ground entrances.

## Rooms and landmarks

| Stop | What to look for |
| --- | --- |
| Customs fort | A parapet above the north trail shelters a toll clerk's desk, scales, bound ledgers and an iron strongbox. Pass through to the rear lookout. |
| Roadhouse | A long counter, enamel cups, stove, skillets, stools, dining benches and hanging lights sit under a sun-bleached canopy. A rear door opens to the badlands. |
| Ore crusher | The elevated hopper, geared rollers and braced hoist stand over the west mine. A short loading lip faces the course. |
| Old workings | Rail sleepers, suspended cables, oil lamps, rockfall braces and loaded wagons mark the through tunnel. A side passage turns into the sample vault. |
| Sample vault | A concealed cutting room has specimen racks, a work light, small hammer and green crystal seam. Walk back into the bore farther along the track. |
| Smelter | A banded furnace and tall stack feed a glowing casting trough. A sorting bench and moulds line the cooler side. |
| Pump village | The pump shed straddles the water main. Follow the copper elbows past the flywheel, valve wheels, gauges and inspection table. |
| Hidden cistern | A second space behind the pipes holds a tiled pool, rolled towels and changing bench. Two offsets connect back to the pump room. |
| East abutment | A lattice crane suspends an ore bucket beside a splintered steel girder. Cross ties and slumped cables hang over open air. |
| Quarry lodge | Bunks, rolled blankets, reading lights, lockers, a woven rug and a card table occupy the miners' house. Pass through from the crane to the south trail. |

<details><summary>Ten finds · clues and answers</summary>

1. **Who takes the toll at midnight?** A little owl in a brass crown guards the strongbox in the fort.
2. **Read the breakfast special twice.** A tiny stack of copper pancakes with a golden bolt sits behind the roadhouse counter.
3. **A hat without a miner.** Find the horned skull wearing a prospecting hat in the gravel west of the hill.
4. **One wheel has a passenger.** Look into the south ore wagon for a scarlet crab among the stones.
5. **Follow the green chips.** Behind the western tunnel wall, two side cuts lead to the sample vault and a suspended crystal heart.
6. **Check the last mould.** The smelter cast a copper fish with fins and an eye.
7. **A nest with a view.** Land on the crown of the natural arch to see three turquoise eggs in a ring of twigs.
8. **The gauge points to a bath.** Look behind the pump manifold for the hidden cistern. A yellow duck floats there. Take the other opening to the shed.
9. **Five aces.** Count the cards at the lodge table and look for the extra ace tucked under a mug.
10. **What is the crane fishing for?** Peer into the suspended bucket for a gold telescope aimed skyward.

</details>

All finds are scenery. The route needs no key or interaction. The proposed changes leave scoring and pilot abilities intact. A cold playtest should check whether the arch reads at speed, the two uniforms separate from the cliffs at sunset and the ore spur offers enough cover against fire from the bridge.

## Geometry checks

The isolated [Godot 4.8 world check](../../../../../game/tests/world.gd) passed with 13,533 parts, 513 collision shapes, 13 stops and 12 gates on 21 December 2026. The canyon floor, spires and arch share one triangulated collision surface. The plan viewer represents them with coarse samples of the relief. Use the game geometry to judge headroom and sightlines.

The four ground approaches follow x = ±13.5 between the barrier ends and the toes of the slopes. A separate headless check swept the same 0.42 m sphere at 0.91 and 1.33 m above the floor and sampled footing every metre or less along these additional paths. Coordinates below give east and south. All paths passed.

| Place | Route in metres |
| --- | --- |
| Old workings | At east −82.7 from south −58 to 58. Branch east at south −3 to east −57. |
| Sample vault | (−82.7, −13) → (−94, −13) → (−94, 5) → (−82.7, 5) |
| Pump | At east 75 from south −53 to −33. |
| Cistern | (75, −47) → (88, −47) → (88, −39) → (75, −39) |
| Lodge and smelter | East 74 from south 56 to 78. East −77 from south 61 to 80. |
| Fort and roadhouse | At elevation 12 and east zero, south ±104 to ±128 on each bank. |

A 10 m sphere cleared each gate and the straight segments between gates. The initial drop from the crusher uses the ordinary pilot clearance test. Both Launch channels cleared the pilot sweep at metre intervals across a 10 × 12 m footprint to 26 m above ground. These checks leave actual turn timing and combat balance to a playtest.
