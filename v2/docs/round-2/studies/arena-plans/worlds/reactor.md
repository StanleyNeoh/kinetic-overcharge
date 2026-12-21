# Reactor · The midnight shift

21 December 2026 · V2.2 · Arena revision for review

[Containment painting](../../../../../concepts/round-2/maps/reactor/study-01.png) · [Compact plan](../compact.html#reactor) · [Arena source](../../../../../game/district/worlds/reactor.gd) · [Layout decision](../../../../../../docs/agents/decisions/0007-arena-plans.md)

In the painting you can follow a single amber rail all the way around the blue column. The compact plan pulled the seven sites apart enough to lose that continuous turn. Bring them into one drum, about 270 m across. Wrap one climbing service road around its inner wall. Pull the broad bottom of the shaft up to twenty metres below the hill so the pumps feel like part of the fight. Break the column at the hill itself. Stand under the suspended ceramic head and you can see in every direction.

## Getting around

The diagram looks north. Heights are relative to the crown of the lower vessel.

```
                  Ember +12  —  Dispatch
         Turbine       ╲  ╱       Transfer lock
                         ↑
   West spiral  —  heat exchanger    Fuel crane
                     ↘   ○   ↙
            pumps    Core jacket     pumps
                         ↓
                       ╱  ╲
       Night mess  —  Volt +12
                   Spiral foot −20
```

- **Capture the Hammer** starts on two loading floors centred at (0, 12, ±96). Go around either end of the barrier. Two inclined belts flank an open service cut. Follow the white lines down to the round lid, then follow the opposite colour home. The 12 m descent takes 52 m. No jump is required.
- **King of the Hill** holds the central 24 m radius. The low blocks near the survey marks give a quick Vault. Duck behind a larger pump or take either side slope down into the noisy return gallery. The cold pipes here run below the fighting. Follow them back to the vessel, up a side slope or out to the wall.
- **Pursuit** starts on the central lid. Break east or west past the valve blocks to a Launch channel. The crane beam, fan casings and insulated rings give Grapple targets at progressively greater heights.
- **Exploration** begins behind the loading drums. Visit the mess, follow a service duct, then cross to Dispatch. Take a side ramp down from the hill and follow the floor markings through the exchanger and loading bays. The spiral starts at the south wall on the lowest floor. Its work lamps repeat at each turn. Any landing offers a shorter Glide back into the shaft.

## Spaces and materials

| Sector | What to find |
| --- | --- |
| Core jacket | Counter-rotating blue arcs rise between porcelain collars and dark compression bands. The lower drum carries the hill. Inspection stripes and locking bolts pick out its edge. |
| Exhaust stacks | High, amber-lit fan rotors spin behind steel bars. The upper service road runs past wall conduits, number boards and hanging supports. |
| Turbine hall | A cutaway axial machine exposes its copper windings, inspection rings and bearing blocks on the lower west floor. Look down from the race lip above it. |
| Heat exchanger | An aisle between fin banks opens at both ends. Follow the pipe joints to the gauges and sample bench. |
| Fuel crane | A trussed yellow girder carries a hoist, slung canister, inspection deck and trolley above the east approach. Bank under the girder to change sides. |
| Transfer lock | A roofed unloading lane leads past shielded fuel flasks, cargo and a check station. Use either end to circle the crane. |
| Coolant pumps | Ribbed housings and hand wheels flank the southern turn. The discharge lines run back towards the vessel. |
| Dispatch | A bank of consoles faces a wall diagram. Shift notes, a clock, lockers and spare headsets give the operators a place to work. |
| Night mess | A galley counter, hot plates, stools, tables and a sleeping corner face the shift board. Look past the lockers for a shortcut. |
| Radio hide | Two low maintenance openings connect the recorder and its tape reels to Dispatch. Amber lamps mark the way out. |
| Seed bank | Two short passages from the mess lead to a humid little garden with ceramic growing troughs, hoses, specimen labels and a potting table. |

## Flight line

**Core Spiral** starts at the high western inspection lip. Leave the wall, skirt the blue collar on the north, lose height under the crane and follow the outside of the southern bend. The last turn brings the turbine back into view.

<details>
<summary>Ten things to look for on the midnight shift</summary>

1. **Who clocked in early?** A brass wind-up mouse guards the time clock in Dispatch.
2. **Find a second pair of ears.** Through either duct behind Dispatch, a headset on a ceramic skull listens to the tape machine in the radio hide.
3. **Order the special.** Tiny fried eggs orbit a blue cup on a plate in the mess.
4. **Which seed grew a light?** The hidden garden behind the mess has one luminous blue fruit with a brass crown.
5. **The smallest shift worker needs a helmet.** A hard-hatted yellow duck sits on a pump beside the hill.
6. **Check the coolant sample.** A gold fish with a fan tail lives in the jar on the exchanger bench.
7. **Find the flask with feet.** A little six-legged cargo robot waits between the fuel flasks in the transfer lock.
8. **Look for a white sail.** A folded metal boat rides the cold pipe beneath the hill.
9. **Which bearing needs winding?** A giant brass key sticks out of the western turbine casing.
10. **Why did the crew take the long walk upstairs?** A brass telescope and a mug sit on the last southern spiral landing, aimed at the live core.

</details>

All discoveries are scenery. Both hidden rooms have two exits and need no key. Check whether the amber doorways stay legible against the blue arcs in a moving first-person view and whether a defender on the crane can cover both hammer lanes.

## Geometry checks

The [isolated Godot 4.8 check](../../../../../game/tests/world.gd) passed on 21 December 2026 with 11,106 parts, 588 collision shapes, 17 stops, two Launch channels and 13 gates. Both sides of both loading floors have a continuous walk to the hill.

The first wider sweep clipped the crane brace. Shortening it cleared a 10 m sphere at every gate and along each straight segment between gates. The initial drop from the lip uses pilot clearance. A separate local check found an exposed end face at one spiral joint. Extending the inclined plates over the upper lips gave continuous footing along the centre of all 32 slopes.

Additional pilot sweeps passed through both entrances to each concealed room, along both service aisles and down both side slopes. Both Launch channels cleared a 10 × 12 m footprint at metre intervals to 26 m above the pad. On the lower floor, the two marked lanes at east ±52 m run south between the pump pairs and the supply stacks. The walk from south 31 m to 103 m passed after placing the cable drums, barrel pallets and fork trucks.

These checks cover geometry. Flight timing, the view from inside each turn and team balance still need a playtest.
