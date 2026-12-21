# Neon District · Last train to Lantern Square

21 December 2026 · V2.2 · [Rooftop gap painting](../../../../../concepts/round-2/maps/neon-district/study-01.png) · [Compact plan](../compact.html#neon-district) · [Playable market](../../../../../game/district/worlds/neon-district.gd)

## The minute after closing

The cinema is still running a midnight screening. At the opposite end of the street the cooks have left their soup to cool. The night shift is moving crates from the ice hall to the next morning’s fish auction. A visitor can follow the delivery all the way from the loading bay to a bowl on the counter.

The [compact plan](../../../../../../docs/agents/decisions/0007-arena-plans.md) gave the cinema a splendid approach but separated the kitchens, auction and food stalls by several flights. Bring those three places into the same block. Keep the market lip high and the public terraces low. Fold the broadcast mast into the market roof and put the neighbourhood’s play space in the cinema arcade. Give the longest views to the train and the cinema. A pilot at street level should be able to see a lantern, the next counter and a way back to the square.

Use the painting’s magenta takeoff, ice-blue tunnel, sodium lamps and indigo distance. Wet asphalt breaks up the coloured light in little streaks. Pick out black enamel, copper stockpots, white porcelain, waxed wood, striped tarpaulins and the silver edges of the ice beds at touching distance. Street signs use food, fish, film and game cabinet graphics with short names.

## Routes

East is +X and south is +Z. Heights are metres above the auction pavement. The pilot is 1.8 m tall with an 8 m/s walk and a 22 m/s Sprint. The Power hammer routes have no required jumps.

| Approach | Decisions and landmarks |
| --- | --- |
| North platform, Z −96 at height 12 | Leave the train and ticket machines. Pass either end of the barrier. Descend beside the lantern arch or turn below the tracks to break sight. |
| South loading bay, Z 96 at height 12 | Start between the wholesalers’ loads. Follow the ramp past the cargo island. The returns lane underneath connects the chiller to the back of the food street. |
| Lantern Square | The 24 m King of the Hill circle occupies the patterned intersection. Two rows of stalls and low counters protect the sides. The open middle gives a view of both approaches. |
| Roof chase | Follow the market incline or use a Launch channel. Cross the stall roofs, skim above the square and aim for the low cyan deck. Missing it puts the pilot at the cinema doors. The terraces lead back down to the street. |
| Time trial | Launch east from the high pink lip. Pass over the traders and line up the cyan tunnel before reaching the marquee. Bank north outside the rear portal, clear the station, then drop into the western delivery street. Return over the southern approach. |
| On foot | Take a lap from the auction through the kitchen, cross at the food carts and enter the cinema. Look for the projector, play the spectator at the arcade and follow the cooling pipes out to the delivery lane. Both hidden rooms have two entrances and need no key. |

## Room and asset schedule

| Place | Connections and details |
| --- | --- |
| Railway terminus | A parked train, lit windows and doors, station clock, canopy ribs, ticket machines, benches and platform warning strips. Cross under it from either side. |
| South freight stop | Box van, stacked consignments, wheels and tail lights. Inspect the cold chain below the ramp through the pipe gallery. |
| Night stalls | Follow strings of paper lanterns to striped valances, cooking carts, fruit trays, tea cups, skewers, menu signs and little stools. The stalls interrupt sightlines near the objective. |
| Ice hall | Look for the suspended fish. Shallow ice trays, fish, scales, crates and clerks’ desks mark the wholesale side. Continue through the shared opening to the kitchens. |
| Noodle lane | Open counter, occupied bowls, chopsticks, chilli jars, stools, burner pans and range hoods. Follow the pantry around its return wall. |
| Upper market | A row of food stalls opens onto a low promenade below the broadcast mast. Follow the high ramp to the illuminated takeoff. |
| Cinema | Walk beneath the film reels to the ticket desk and concession stand. An aisle through the red seats leads to a projected skyline and a gap at the back. The tunnel overhead opens both ways. |
| Coin arcade | Cabinet rows have distinct screen graphics, joysticks, buttons, coin slots and illuminated trim. Leave by the cooling yard or go back to the foyer. |
| Chiller yard | Fans, striped ducts and insulated supply pipes beside the southern service entrance. Use the covered lane to return west. |

<details>
<summary>Ten clues and their locations</summary>

1. **Who missed the last train?** A tiny sleeping orange cat occupies a platform bench.
2. **One box needs air holes.** A pair of white rabbit ears sticks out of the south freight consignment.
3. **Which lunch has a face?** A smiling triangular rice ball sits on a cart at Lantern Square.
4. **Which catch costs a fortune?** A gold fish lies among the silver ones on the auction ice.
5. **Who ordered a double?** Find the bowl with two eggs on the noodle counter.
6. **Follow the record sleeve.** Slip behind the pantry from the kitchen or the loading alley. The hidden listening bar has a gold record and a turntable.
7. **Which roof gets perfect reception?** A tiny red kite is caught on the market antenna above the launch lip.
8. **Watch the projectionist’s hands.** Enter the hidden cutting room from the back of the cinema or the rear alley. A strip of film curls across the bench beneath a pair of scissors.
9. **Who plays after closing?** A little blue robot waits at a joystick in the arcade.
10. **Which fan blows bubbles?** A yellow bath duck sits on the pipe beside the southern chiller fans.

</details>

## Verification

Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File v2/tooling/check-world.ps1 neon-district` from the repository root. This samples spawn floors, walking routes, stop clearance, Launch channels and the straight segments between race gates. A cold solo lap and team play are still needed to judge clue visibility, racing turns and combat balance.
