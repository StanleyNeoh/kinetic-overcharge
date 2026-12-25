# Possible bot modes beyond team play

**Proposal · 24 December 2026** · [Current modes](playbooks.md) · [Design](../../bot-tactics.md)

These are independent extensions. The [lobby](../../../game/main.gd#L125) currently excludes bots here. Supporting them would also require lobby and role handling, host simulation, reset tests and separation of personal records. Keep both outside the initial implementation.

## Pursuit

The host sets roles and enables catches. The [catch check](../../../game/main.gd#L1428) requires a clear swept approach within 2 m after separation. A Reversal changes positional advantage. Only a host role swap changes who can score. Both pilots keep their class equipment.

**Read the opponent.** A pursuer repeatedly flying directly at the runner is vulnerable to an overshoot. A pursuer consistently cutting corners invites a delayed turn. A runner using the same Launch channel gives the hunter a predictable exit. Once the pattern breaks, check the other exits.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| P01 Search | Hunter has no contact | Check likely exits from the last observed route | Fresh sighting |
| P02 Follow | Runner changes direction frequently | Match turns at a safe distance | A stable vector emerges |
| P03 Lead | Clear, steady crossing | Aim the approach at a future meeting point | Runner breaks course |
| P04 Cut a bend | Runner commits to a long turn | Fly a clear diagonal inside the arc | Intercept closes or obstruction appears |
| P05 Cover a launch | Runner enters a known channel | Rise outside the column and meet the exit | Runner emerges or prediction expires |
| P06 Dive to close | Hunter above a visible runner | Trade height for speed with pull-out space | Reach braking distance |
| P07 Ground intercept | Runner enters a low passage | Fold wings and sprint to a visible junction | Route reopens |
| P08 Brake for a catch | Closing too quickly | Match speed for a clear close pass | Catch or runner escapes |
| P09 Recover an overshoot | Runner passes behind | Turn through a clear arc and reacquire | Contact restored or search needed |
| P10 Separate after a tag | Catch just registered | Clear the contact radius before reapproach | Separation confirmed |
| P11 Build a gap | Runner starts under pressure | Take the fastest clear line with a second exit | Gap safe or hunter cuts ahead |
| P12 Climb out | Hunter below, launch or Boost available | Gain height without stalling | Hunter follows or safe exit opens |
| P13 Dive through a gap | Pursuer higher with less turning room | Descend beneath an obstruction | Clear room to pull up |
| P14 Watch the hunter | Rear pressure likely | Fold wings for a brief look back over a clear lane | Need forward sight to turn or recover |
| P15 Force an overshoot | Hunter closing fast | Air brake and turn outside the catch radius | Hunter passes or slows |
| P16 Attempt a Reversal | Hunter overshoots | Turn onto their trailing side without exposing a catch | Advantage gained or lost |
| P17 Defend the escape | Hunter threatens a direct tag | Use a legal class action while maintaining flight | Line broken or firing risks collision |
| P18 Break prediction | Hunter repeatedly cuts ahead | Delay a turn or take a second exit | Hunter recommits |
| P19 Recover speed | Runner near stall | Descend into clear space or take a protected ground route | Steering authority returns |
| P20 Reset the chase | Roles change or catch scoring pauses | Clear the old intercept and obtain current role | Scoring active and role known |

## Time Trial

Use [ordered gate crossings](../../../game/arena.gd#L216) and the [race clock](../../../game/main.gd#L882). The objective is elapsed time through the final valid gate. A gate has a direction. Physical rims remain solid. A bot run must never overwrite a human best.

**Read the course.** Distinguish straights, alternating turns, blind rises and narrow exits. Learn where a fast split costs more time at the next turn. A visible rival taking a wide entry suggests a possible exit-speed advantage. Check feasibility from the bot's own velocity. Keep racing when a duel offers no time benefit.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| T01 Plan the start | Stationary at spawn | Inspect the first gate and its exit | Launch line chosen |
| T02 Accelerate on foot | Long clear start deck | Sprint toward takeoff | Reach safe jump point |
| T03 Launch from height | Elevated start or drop | Jump into a clear descent | Glide can carry the line |
| T04 Build speed | Low gate with open approach | Dive early with pull-out room | Target entry speed reached |
| T05 Coast a straight | Several aligned gates | Preserve wing alignment | Turn or climb approaches |
| T06 Set a wide entry | Sharp turn after gate | Approach near the legal outside edge | Exit opens |
| T07 Cut an apex | Inside path clear | Cross toward the next exit | Valid gate recorded |
| T08 Link alternating turns | Short zigzag ahead | Trade first-gate speed for the second turn | Final bend clears |
| T09 Brake for clearance | Predicted path clips the rim | Air brake and center the capsule | Collision margin restored |
| T10 Climb on momentum | Higher gate within reach | Convert speed to altitude | Clear crest or stall risk rises |
| T11 Use a channel | Vertical detour saves time | Enter the Launch channel and line up the exit | Launch registered |
| T12 Buy height | Climb fails without propulsion | Spend an affordable Boost on a clear vector | Height sufficient or budget depleted |
| T13 Cross a tunnel | Low ceiling ahead | Fly low or land before the opening | Clear the roof |
| T14 Swing around a turn | Verified anchor offers a shorter path | Grapple and release toward the next gate | Release point or anchor lost |
| T15 Avoid traffic | Another visible pilot occupies the line | Choose a separated crossing inside the gate | Space clears |
| T16 Recover a missed gate | Passed plane without credit | Return to the approach side and realign | Legal crossing registered |
| T17 Recover from impact | Lost speed or orientation | Stabilize, confirm active gate and rebuild speed | Path safe |
| T18 Protect a clean run | Narrow gate after repeated errors | Choose a wider clearance margin | Risky section ends |
| T19 Improve a split | Safer line established, time to gain | Try a faster validated entry | Split gained or exit worsens |
| T20 Finish | Last gate ahead | Spend remaining safe resources on a clean crossing | Finish confirmed, stop pursuit of gates |
