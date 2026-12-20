# Flight lines · Compact arena proposals

21 December 2026 · V2.2 · Study 02 · Awaiting feedback

**[Explore the ten plans](index.html)** · [Ten-page review PDF](flight-lines.pdf) · [Study-01 paintings](../../../../concepts/round-2/maps/README.md) · [Previous prototype](../arenas/README.md) · [Study schema](../../../../../docs/agents/schemas/art-study.md)

## What to review

The agreed direction is a smaller district with free flight, usable streets at multiple heights and a practical reason for every landing. The exact dimensions, landmarks and hill locations below are proposals. The V2 launcher still opens the earlier large prototype. This study has no effect on it or on V1.

Start with **[Neon District](index.html#neon-district)**. A commuter arriving from the train walks onto the market roof at +62 m. A courier delivering to that same building reaches the wholesale entrance at −168 m. A pilot leaving the stalls sees a bright cinema entrance at +106 m across the gap. Once inside, a service route descends to the cooling plant while the roof meets the uphill shopping street. The entrances let an opponent predict where a chase might emerge.

Compare **[Velocity](index.html#velocity)** and **[Reactor](index.html#reactor)** next. Velocity uses a long loading run with a lower return lane. Reactor wraps most of its travel around a single shaft and offers two ways to reach the column. If those routes feel equally useful, the other arenas can borrow their approach to long sightlines and tight vertical turns.

## Reading the plans

Open the HTML file locally with the repository folders together. Use the tabs, arrow keys or 1 through 0 to change arenas. Select a number or landmark to isolate its links. Select it again to restore the whole district. The flight line and hill markers can be hidden independently. Print all ten for the full set.

- Each grid square measures 100 m. North is up. Numbered shapes outline groups of structures. An open courtyard, split building or ring reserves space for a passage. The rings in Orbit and Overcharge stand upright across the approach.
- Gold marks roofs above +195 m, teal marks roofs above +50 m through +195 m, and lavender marks the lower roofs. The diagram unfolds the six sites in number order on a common height scale. Zero is a reference altitude. The lowest accessible street can be hundreds of metres below it.
- Solid links show infrastructure. Its listed height is the access level at both ends. Only dots mark entrances in the height diagram. Stairs, lifts, ramps or internal passages connect levels within each site. The grey outlines and washes behind the buildings indicate terrain, rails, channels and other context.
- Yellow dashes trace one fast flight in plan view. A crossing can be an underpass or an overflight. The positions and widths of openings, the bank needed to clear them and the actual flight boundaries remain open for testing.
- A, B and C mark candidate sites for one moving hill. The letters locate the host building. The named surface and elevation on the sheet locate the fight within it.

## Scale and encounter distance

The [V1 catalogue](../../../../../v1/game/arena_catalog.gd) uses different limits per arena. Overcharge has an 800 m half-width, giving a 1,600 m span. The proposal uses 880 × 720 m there, about one quarter of that reference area. Velocity retains an 880 m straight while reducing its second dimension to 570 m. These dimensions cover the district. Occupied height is the difference between the lowest access and highest roof. Sky, distant terrain and space to pull out of dives need separate treatment.

All measurements are in metres. The two transfers are A to B and B to C in a proposed **A → B → C → B** rotation. They use the horizontal centres of the host buildings and the named surface elevations, rounded to the nearest metre.

| Arena | Width × depth | Occupied height | Transfers | Possible hill sites |
| --- | ---: | ---: | ---: | --- |
| [Overcharge](index.html#overcharge) | 880 × 720 | 524 | 244 / 321 | Brake house roof → Bearing bridge → Lab yard |
| [Vertigo](index.html#vertigo) | 720 × 680 | 692 | 230 / 267 | Pool terrace → Reception arcade → Departure canopy |
| [Freefall](index.html#freefall) | 890 × 800 | 668 | 349 / 307 | Bath court → Inner arch → Mill yard |
| [Velocity](index.html#velocity) | 880 × 570 | 475 | 294 / 304 | Inspection yard → Repair mezzanine → Sorting street |
| [Rift](index.html#rift) | 820 × 920 | 596 | 297 / 379 | Loading lip → Toll square → Crane court |
| [Reactor](index.html#reactor) | 620 × 660 | 622 | 251 / 271 | Gantry landing → Upper collar → Crane throat |
| [Undertow](index.html#undertow) | 900 × 700 | 500 | 327 / 304 | Helipad → Drill floor → Unloading shed |
| [Avalanche](index.html#avalanche) | 820 × 880 | 694 | 318 / 378 | Sample yard → Beacon roof → Shelter entrance |
| [Orbit](index.html#orbit) | 900 × 760 | 576 | 266 / 305 | Freight collar → Customs box → Garden entrance |
| [Neon District](index.html#neon-district) | 740 × 660 | 678 | 382 / 229 | Food street → Box office → Shopping street |

The shortest and longest transfers are 229 m and 382 m. At a steady 180 m/s, the [V1 soft speed limit](../../../../../v1/game/pilot.gd), these are roughly 1.3 and 2.1 seconds of unobstructed flight. Actual travel depends on acceleration, altitude, cover and the approach angle. A pilot can exceed the soft limit. These estimates do not measure time to find another player.

For a first comparison, try free flight and a single active hill on the same district. Start with a 40-second hold and an eight-second preview of the next location. The return through B avoids a long reset from C to A. Keep the hill on a usable roof, street or yard with two approaches and a protected exit. If B monopolises combat, compare a second rotation through the opposite side of the district. No game mode has been changed.

## Before adding detail

The plan review should settle whether the open spaces feel large enough to accelerate, whether each destination makes sense away from the main landmark and whether the repeat visit to B is desirable. After review, a scale test can measure time to first contact, time to rejoin, failed landings and time spent on each level in small and full teams. Compare the first approach with a protected alternative and check sightlines from the tallest roof.

All 60 site envelopes fit their district bounds without overlapping one another. All 68 connections fall within the listed heights of both endpoints. Each district forms a connected network. These are drawing checks. Wide and pilot-scale captures of the proposed layouts, full-speed clearance, standable surfaces, grapple edges, team contrast, ability visibility and combat balance remain pending. No new revision has been selected.

## Plan data

[plans.js](plans.js) holds the figures for this review. Each site lists its name, east and south offsets from the northwest corner, width, depth, lower entrance, roof, plan symbol and purpose. Links list two one-based site numbers, their shared level and use. The course gives three site numbers in order. Each matching entry in the detail table gives a surface name and height. The flight curve uses the same horizontal coordinates as the plan. [review.js](review.js) draws the sheets from this data. The Blender and Godot tools do not read these files.
