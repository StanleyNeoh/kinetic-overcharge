# Freefall · The hollow crown

21 December 2026 · Revised V2.2 arena · Review build

[Concept painting](../../../../../concepts/round-2/maps/freefall/study-01.png) · [Original plan](../compact.html#freefall) · [Arena source](../../../../../game/district/worlds/freefall.gd)

The old [compact layout](../../../../../../docs/agents/decisions/0007-arena-plans.md) turned limestone, mill and shrine into stacked floors with similar silhouettes. This revision follows the water. Look up from the pool and see sky through a broken colonnade, the red roof of the mill to the west and a shelf of bamboo over the spring to the east. Crumbling white pilasters, hanging chains, streaks of turquoise and a deep cloud bank take their cues from the painting.

## Walk the island

All coordinates give east, height and south in metres, relative to the orchid bed. North is at the top. A full crossing works on foot. The optional upper islands reward flight.

```
                     Launch pond  ↑
                      Ember fins
               north rim /    \ spring court
    falling water       /      \  bath house
    fern tunnel    —  orchid bed — willow roots — bell island
    shell grotto        \      /
    mill wheel + mill    \    / south rim
                       Volt roots
```

- **Volt** starts at (0, 12, 96) among flared fig roots. **Ember** starts at (0, 12, −96) among dark basalt fins. Exit around either end of the screen and follow the pale stone shoulder downhill. Broken terrain on the sides gives early cover.
- **King of the Hill** centres on the flat, dry orchid bed. A 24 m radius stays walkable. Low plants around the rim give way to a high dive from the open crown. The west cascade screens the approach through a roofed fern passage. Axle ends and broken arch piers are grapple targets.
- **Capture the Hammer** has a continuous ground return via the stone shoulders. Launch channels on the two flanks give unburdened pilots a way back up. Keep the water curtains passable and step-free.
- **Crown Dive** starts on the lip of the high pond. Fly through the open central eye into the mist, climb past the southern rim and bank east around the shrine. Chains terminate outside the dive. The return looks into the mouth of the spring.
- **Solo loop** starts in the south. Follow the red roof to the wheel, pass the shell grotto and go behind the falls. Cross to the towel cave and leave through the tea ledge. The eastern causeway ends under the bell. The two concealed rooms each have two open routes.

## What belongs in each place

| Place | Work and fittings |
| --- | --- |
| Mill receiving bay | A sack trolley, hoist rope, sling, stacked sacks and floor slats explain the transfer from path to mill. |
| Grinding room | The axle of the exterior wheel drives a toothed gear over paired grinding stones. Flour dust collects by the feed. A gauge board faces the miller. |
| Wheelwright’s shop | A narrow bench, hand tools, spare paddle blanks, chair and a river survey sit near the wheel. |
| Granary | Partitioned cedar bins hold seed. A small spill leads to a dark mouse hole. |
| Weigh house | A counter and working scale face the customer door. A chair, open accounts, tally sticks and pots sit on the inside. |
| Miller’s refuge | A hammock, straw mat, hanging paper birds and lamp fill the concealed sleeping space. |
| Spring gate | A handwheel and pressure panel service the head pipe. Blue bands follow the bamboo gutter to a wash channel. |
| Baths | Low mineral basins flank a clear aisle. Water, bowls and raised paving distinguish wet and dry sides. |
| Bamboo court | Large planters, leaves and an overhead spout screen a seat. |
| Towel cave | Slatted changing screens enclose baskets, towels and a long bench near the entry. |
| Tea ledge | A low table, stools, pot, cups and charcoal stove make a resting place after the baths. |
| Glow nursery | A damp specimen chamber shelters luminous fungi, seed trays, a stool and a slate. |

<details><summary>Ten finds · clues and answers</summary>

| Clue | Where to look |
| --- | --- |
| A trail with three toes | Follow the prints by the Volt fig to a tiny lizard on its root. |
| A strange wind chime | Look up between the basalt fins at Ember to find shells strung by size. |
| An iridescent nest | Search beneath the orchid leaves on the west bank for a nest lined with silver spoons. |
| Who owns the overturned boat? | Look under the canoe in the shell grotto for a family of clay turtles. |
| No bolt hole in this paddle | Walk behind the upright paddle in the wheelwright’s shop to see a miniature river chart. |
| A draught among the sacks | The rear gap beside the weighing table leads to the miller’s hammock. The second exit is behind the grinding equipment. |
| A mushroom in the changing room | Round the reed screen in the towel cave to find the nursery. The second way out is beside the baths. |
| Tea for a visitor | Inspect the stools at the tea ledge for a frog in a straw hat. |
| The bell never rings | Look up inside the bronze skirt for a smiling seedpod hanging where the clapper belongs. |
| Twin moons | A pair of pearl shells rests beside the launch pond. Stand at the split timber to line up the two discs. |

</details>

All discoveries are physical objects or rooms. Walking through a secret adds no ability or score. A cold playtest should check whether a first-time pilot can find the wheel from both spawns, distinguish spray from stone, read both team uniforms against the ferns and carry a hammer home without flight. The proposed rooms and route remain open for review.

## Geometry checks

The isolated [world test](../../../../../game/tests/world.gd) on Godot 4.8 passed with 11,500 parts, 681 solid shapes, 15 named stops, 12 gates and four approaches on 21 December 2026. The test checks the gate centre line and footing along the sampled walks. It does not check the full wingspan or the time needed to make each turn.

A separate sweep through the mill and bath exposed a narrow approach around the towel screen and contact with a mineral lip. The screen now ends earlier and the stone sits farther from the opening. A 0.42 m sphere at 0.91 m and 1.33 m, with floor samples at intervals of at most one metre, then cleared both routes and the full fern tunnel. The signed paths below are local east and south offsets in metres from the named floor centres, all at height zero.

<details><summary>Reproduce the two interior sweeps</summary>

- Mill origin (−82, 45). Follow (−12, 13), (−12, 6), (−5, 6), (−5, 3), (−2.8, 3), (0, 4), (3.4, 3.5), (3.4, 1.1), (0, 0.84), (0, −6), (12, −6), (12, −14).
- Spring origin (77, −44). Follow (−27, −5), (−12, −5), (−10, −1.61), (−7.1, −1.71), (−7.1, −6), (0, −6), (0, 1.19), (3.8, 1.19), (3.8, 4), (0, 4), (0, 16).
- The fern tunnel runs at east −60 from south −25 to south 28.

</details>
