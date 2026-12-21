# Vertigo · A matinée above the clouds

V2.2 · 21 December 2026 · Revised design for review · [Ink study](../../../../../concepts/round-2/maps/vertigo/README.md) · [Previous plan](../compact.html#vertigo) · [Study schema](../../../../../../docs/agents/schemas/art-study.md)

The previous [compact plan](../../../../../../docs/agents/decisions/0007-arena-plans.md) repeated glass towers with connecting decks. The play review called for real rooms and different silhouettes. Keep the sunrise, brass, marble, open lobby, funicular and winter garden. Cut a single open-air opera district into a cliff. A raked auditorium faces the velvet proscenium in the south. Across the orchestra floor the two wings of a crescent hotel taper into the clouds. Look west for the red carriage, east for citrus trees and the sheer drop.

## Plan at street level

```text
                           N
                Hotel flight exit
 Mountain       ╭── SKY LOBBY ──╮      Rooms
    ╲           │  Ember taxi   │      Breakfast
     ╲          ╰──────┬────────╯      Winter garden
      ╲    ╔═══════════╪═══════════════╗  High crossing
       ╲   ║           │               ║
       Rail stop  ╲    │    ╱          ║
       ↓           ╲   │   ╱          Drop
     Tram road  ◇   COMPASS   ◇       Drop
       ↓           ╱   │   ╲          Drop
       Organ      ╱    │    ╲     Royal boxes
       cavern   Red auditorium aisles
                ╭──────┴────────╮      Makeup
                │  Volt stage   │      Scene dock
                ╰─── CURTAIN ───╯      Fly gallery
                           S
```

The centre of the brass compass is the origin, with +X east and +Z south. The hill uses the existing 24 m radius. Volt starts on the stage at (0, 12, 96), Ember on the hotel forecourt at (0, 12, −96). Leave either screen on foot via the two side aisles. The main slope falls 12 m over 42 m from each foyer, meeting a flat floor. Hammer carriers have a continuous return. Low fountain rims and the stone gallery corners protect the turn. Launch channels flank the compass. Follow warm lamps to the hotel, red velvet to the stage, and the copper pipes down to the tram.

The longer ground flank descends from the west ends of both foyers to the tram street, passing under the gallery. A high traverse crosses the district once. A player can also scale the toothed track from the tram terminus. Race from the summit lip down under the high traverse, across the crown of the audience, out past the east cliff and back through the hotel's tall arrivals hall. The brass pilasters mark the aperture against peach reflections. Leave the flight path above the compass clear for Pursuit.

## Follow the staff

| Stop | Work and contents | Route |
| --- | --- | --- |
| Summit and cable line | A scarlet carriage sits over a rack rail. Look inside for bench seating, controls, printed destinations and the conductor’s station. | Trace the rail down the mountainside to the covered tram route. |
| Lower street | A stationary tram, platform lamps and stop boards lead to a cave full of copper organ flues. The heavy pipes stand directly on stone. | Walk the length of the car or use the sheltered footway to the south ramp. |
| Opera | The overhead brass arch and hanging scenery frame the stage. Fanned rows of velvet seats follow the slope. The moon set hides a crew passage. | Walk into the east wing from the stage or enter on the loading side. |
| Costumes and scene shop | Lit mirrors sit above tables with tools, stools and masks. The scene dock holds painted scenery, spares, ropes and crates. | Follow the central aisle around the scenery wall into the fly gallery. |
| Fly gallery | Hand levers, counterweights and rope drops align with the stage curtain. The crew has a rehearsal nook off the working path. | Return past the rigging controls or walk through makeup. |
| Hotel arrivals | A taxi waits near the entrance. The marble atrium has luggage, seating and counters along its edges. | Follow the gold line through the atrium or take the right turn at the desk. |
| Guest wing | Numbered keys hang behind the desk. A breakfast room overlooks citrus trees. The suite has a bed, reading chair and writing table. Linen cupboards and hampers occupy the housekeeping bay. | Walk the staff aisle back from the suite or leave through the service door. |
| Winter garden | Brass ribs spring above citrus groves, irrigation and café tables. | Return on foot to the taxis or dive along the balcony. |

## Ten discoveries

All are physical set dressing or passages. No inventory, reward or partner is required. Follow this circuit at walking speed before trying to spot them from the air.

<details>
<summary>Show the clues and locations</summary>

1. **A quiet conductor.** Check the driver’s end of the scarlet funicular. A little pigeon wears the uniform cap.
2. **An impossible terminus.** The lower tram’s destination board is ordinary. Its spare board below a seat reads MOON, ONE WAY.
3. **The opening phrase.** Read the notes marked on four of the great pipes in the organ grotto.
4. **Fish in evening dress.** Walk around the painted sea in the scene dock to see the orchestra drawn as fish.
5. **An extra face.** Inspect the fourth dressing mirror. One of the masks has a moustache.
6. **The prompter’s retreat.** Trace the red tassel through the gap beside the scenery into a private box with a little chair, score and lamp. Leave around the moon set on the other side.
7. **A reserved seat.** A small opening-night ticket is tucked under the taxi visor.
8. **The lost luggage room.** Follow the bell cord behind reception. A concealed sorting table, postcards and hatboxes lead back through hanging laundry.
9. **The missing passenger.** A miniature bird perched on the suite's open diary matches the conductor.
10. **An odd lemon.** Search the low bough above a watering can in the winter garden. One fruit has a brass clapper.

</details>

## Review in motion

Check the crest of each ramp with the Power hammer. Enter both hidden rooms from each end. Look back for the illuminated door from behind each screen. Test the balcony edge, team silhouettes against peach glass and ability visibility in the dark terminal. The initial routes are design choices pending gameplay review.

### Geometry check · 21 December 2026

The isolated Godot check passed for both bases, the compass, two launch channels, 19 stops and 11 gate segments. The walking samples include both main aisles, the tram ramps and a through route for each hidden room. The check used the collision shapes and a 0.42 m sweep. Timing, combat balance and uncoached discovery remain open.

Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File v2/tooling/check-world.ps1 vertigo` from the repository root.
