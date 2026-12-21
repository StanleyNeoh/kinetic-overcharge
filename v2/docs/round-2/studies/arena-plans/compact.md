# Flight lines · District plans

21 December 2026 · V2.2 · Archived compact layout · [Decision 0007](../../../../../docs/agents/decisions/0007-arena-plans.md) · [Study schema](../../../../../docs/agents/schemas/art-study.md)

[Explore the ten plans](compact.html) · [Printable set](districts.pdf) · [Study-01 paintings](../../field-kit/gallery.html#arenas)

## Layout decisions

The 79 sites and 94 links keep the same outer dimensions as the first compact sketches. Each map reserves a fast route through a populated district and a sheltered return through buildings or terrain. The owner chose the direction and delegated the individual spacing decisions. The original drawings remain in Git at `25c4f66`.

| Arena | Footprint in metres | Landmarks | Strategic choice |
| --- | ---: | ---: | --- |
| [Overcharge](compact.html#overcharge) | 880 × 720 | 8 | Keep the bunker west of the runway. A high blast wall screens the observers’ yard, with exits toward the launch hall and ring. |
| [Vertigo](compact.html#vertigo) | 720 × 680 | 8 | Join the hotel and lobby at +146 m. Keep the full 220 m cross-street gap beneath the executive bridge for vertical escapes. |
| [Freefall](compact.html#freefall) | 890 × 800 | 8 | Keep the bell shrine. Its lower steps give the harbour a concealed way back to the spring without crossing the central waterfall. |
| [Velocity](compact.html#velocity) | 880 × 570 | 8 | Recess the weigh station behind the lane. Mark the customs shortcut in blue, with yellow ribs pointing down the long run. |
| [Rift](compact.html#rift) | 820 × 920 | 8 | Use the fort for the protected high crossing and the arch for a low ambush. Leave the broken span open for a risky direct dash. |
| [Reactor](compact.html#reactor) | 620 × 660 | 7 | Keep the exchanger against the west wall. Route the fuel bridge above the return and leave open air south of the collar for banking. |
| [Undertow](compact.html#undertow) | 900 × 700 | 8 | Keep a single covered walk to the wharf. Give the slip a second escape through the open boat bay at wave height, away from the crane. |
| [Avalanche](compact.html#avalanche) | 820 × 880 | 8 | Join the lab and rescue hangar. Keep the winch and lift cables on opposing slopes so neither cuts across the valley. |
| [Orbit](compact.html#orbit) | 900 × 760 | 7 | Set the airlock below the customs sightline. Keep both hoop centres on one axis and the drydock outside the arrival lane. |
| [Neon District](compact.html#neon-district) | 740 × 660 | 9 | Keep the auction below the rooftop jump. Connect the kitchens to the ice hall so a pilot can flank the cinema from the delivery street. |

## Using the plans

Open the HTML file in a browser from the checkout. Use 1–0 or the arrows to change arenas. Select a landmark to isolate its links. Each grid square is 100 m. The chart below the plan unfolds the sites in numerical order. Each horizontal line joins two doors at its endpoint dots. Zero is a reference altitude. Gold roofs are above +195 m, teal are above +50 m through +195 m and lavender are lower.

The yellow trace suggests an approach. The optional A, B and C pins identify three candidate locations for a single moving hill. A first playtest could move the hill A → B → C → B to limit long resets. Check time to first contact, route diversity, escape options from each site and whether the B location dominates. No mode or scoring change is included.

## Source data and checks

[plans.js](plans.js) stores a JSON array after the assignment. Site rows give name, east and south offsets from the northwest corner, width, depth, lowest accessible level, roof, symbol and purpose in metres. Links give one-based site numbers, level and use. The course lists the sites hosting the named stops in the detail record. The flight curves use the same horizontal coordinates as the drawing.

All footprints fit without interior overlaps. Each district is connected. Link levels lie inside both endpoints. These checks describe the plan. Playable flight clearance, grapple edges, team contrast, ability visibility and combat balance still require tests.
