# Tactical states for V2 bots

**Pilot tactics · 24 December 2026** · [Design](../../bot-tactics.md) · [Team plays and retreats](../../team-coordination.md#multi-stage-plays-by-mode) · [Research](README.md) · [Future modes](extensions.md)

[Hill](#king-of-the-hill) · [Hammer](#capture-the-hammer) · [Deathmatch](#deathmatch) · [Last Team Standing](#last-team-standing) · [Elimination](#elimination) · [Sandbox](#team-sandbox)

Each row describes the intended behavior of a choice in [the selector](../../../game/bot_tactics.gd). Numbers identify cases for [testing](../../../game/tests/bot_tactics.gd). The tests exercise selection and interruption of all 120 choices. The examples include goals that depend on geometry, support and timing. A selected tactic may be interrupted before it succeeds. Related tactics share movement and combat code. Every row inherits the [knowledge, safety and equipment rules](../../bot-tactics.md). A route prediction permits pre-aiming. Shooting a pilot still requires a fair target.

## King of the Hill

The circle has a 24 m radius and scores between 0 and 8 m in height. Only one team can be present for its time to count. An ally flying above it cannot relieve the holder. [Scoring rules](../../../game/team_match.gd#L500)

**Read the opposition.** A low entry followed by a delayed dive suggests a coordinated attack. Keep cover inside and watch the landing. If the high pilot instead waits outside, deny the sightline and make them enter. Against a team packed inside, attack from separated heights.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| H01 Race to center | Neutral opening, clear air route | Glide low to the near scoring edge | Inside, settle behind cover |
| H02 Covered entry | Enemy watches the open crossing | Approach by ramp under cover | Watcher moves or contest becomes urgent |
| H03 Anchor | Only friendly pilot scoring | Hold a protected spot inside and watch one entry | Relief arrives or enemies enter |
| H04 Guard the second entrance | Ally covers the main lane | Face a different opening from inside | First holder falls or lane is bypassed |
| H05 High overwatch | Another holder is safe | Fly to a ledge with cover and a quick descent | Holder comes under pressure |
| H06 Catch a dive | Repeated high entries | Pre-aim the landing through the longest clear lane | Pilot breaks away or lands |
| H07 Deny a point | Enemy alone and time is short | Take the fastest survivable path below the ceiling | Contest confirmed |
| H08 Clear the last rival | One known opponent blocks scoring | Force them out while remaining inside | Scoring resumes or another enters |
| H09 Break a crossfire | Both enemy angles cover the approach | Block one view with terrain or smoke, rush the other | First angle breaks or route closes |
| H10 Dislodge a group | Multiple defenders hold one side | Coordinate splash or a dive from a different side | Defenders split or ally aborts |
| H11 Attack the observer | Off-point fire pins a stable friendly holder | Rotate above or behind the firing position | Observer leaves or holder needs relief |
| H12 Relieve the holder | Friendly holder is withdrawing or threatened | Enter before the ally exits | Presence confirmed and ally disengages |
| H13 Recover behind a teammate | Wounded with relief inside | Break sight and heal near re-entry | Relief fails or safe to return |
| H14 Stagger a return | Teammates respawning, time permits | Wait in cover for a joint surge | Allies arrive or waiting loses the window |
| H15 Cut reinforcements | Zone secure, opponent approaching again | Block the shortest observed return lane | Zone contested or route changes |
| H16 Move inside the circle | Current cover is exposed | Shift to another protected angle within bounds | New angle holds or incoming path changes |
| H17 Remove area denial | Revealed Sentry covers the only timely entrance | Disable it from outside its main arc | Cleared or another route opens |
| H18 Protect a late lead | Contest alone preserves the win | Stay within bounds and evade behind cover | Forced out or scoring becomes necessary |
| H19 Turn a deficit | Denial alone loses | Coordinate a fast removal, then hold for the required seconds | Lead changes or removal no longer suffices |
| H20 Retake after a wipe | Team loses all presence together | Split the next entry between a low route and a high diversion | First ally contests or split becomes unsafe |

## Capture the Hammer

A carrier can swing or throw. A locked ring cannot score until the team's own hammer returns. A defender wins simultaneous touches on a dropped hammer. Death returns a carried hammer. [Capture rules](../../../game/team_match.gd#L426)

**Read the opposition.** Repeated fast solo grabs call for an early interceptor. An escort moving ahead calls for a second defender covering the carrier's next turn. If a fight pulls everyone off the home deck, keep one pilot behind until the real theft route is known.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| C01 Scout the deck | Enemy defense unknown | View both approaches from an offset flight path | Identify an opening or attract fire |
| C02 Distract defenders | Ally poised on opposite side | Show briefly on a plausible attack route | Defenders turn or ally cancels |
| C03 Slip through | Defenders committed elsewhere | Take a covered lane, check the return path | Reach pickup range or get spotted |
| C04 Break deck defense | Sentry or sniper blocks entry | Remove the obstacle from a side angle | Safe access opens |
| C05 Steal and turn | Enemy hammer available | Approach with momentum facing a legal exit | Pickup confirmed or denied |
| C06 Carry home | Holding hammer, clear ground path | Run a verified ramp route and preserve momentum | Route blocked or ring reached |
| C07 Escape a blockade | Carrier pinned at an obstacle | Super jump from the floor or use a wall route | Clear the blocker or seek a throw |
| C08 Defend the carry | Opponent closes inside hammer reach | Turn for a swing without abandoning the return | Threat clears or throw is safer |
| C09 Pass to safety | Carrier trapped, ally can reach a landing | Throw to a clear area away from defenders | Confirm pickup or pursue the loose hammer |
| C10 Throw to score | Ring unlocked and a throw beats walking | Aim a clear arc through the scoring volume | Score, lock or miss |
| C11 Wait in the ring | Home hammer missing, ring defensible | Hold protected scoring space and face the entry | Unlock or imminent lethal pressure |
| C12 Hide the carry | Ring locked and exposed | Keep the hammer behind nearby cover | Return imminent or defense collapses |
| C13 Screen ahead | Friendly carrier has a route | Fly to the next corner and clear it before arrival | Carrier changes path or reaches cover |
| C14 Cover the rear | Ally already screens ahead | Guard the carrier's blind side without body blocking | Pursuit ends or front collapses |
| C15 Defend the base | Home hammer present and others attacking | Hold an offset angle covering the pickup and exit | Theft confirmed or another defender takes over |
| C16 Intercept a thief | Fresh sighting of enemy carrier | Fly to a reachable ground choke ahead of them | Sighting expires or thief turns |
| C17 Search after contact loss | Home hammer stolen, trail stale | Check likely exits with allies on separate lanes | Fresh evidence or hammer returns |
| C18 Return a drop | Our hammer landed | Reach the legal touch point ahead of pickup | Returned or stolen again |
| C19 Recover the attack | Enemy hammer loose | Secure it before defender contact or automatic return | Pickup, return or loss of access |
| C20 Break a standoff | Both hammers away | Leave protection with the carrier, send spare pilots to retrieve ours | Either hammer returns or numbers change |

## Deathmatch

Enemy kills score and pilots return after three seconds. Value the difference between likely kills and deaths over the next exchange. [Match rules](../../../game/team_match.gd#L51)

**Read the opposition.** Fast return fire from a second pilot suggests a pair. Break their shared sightline before dueling. A sniper rotating after each shot calls for watching an exit instead of chasing the previous perch.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| D01 Find first contact | No recent sightings | Probe a crossing with a protected exit | Contact or lane cleared |
| D02 Support a duel | Ally fighting within reach | Fly to a second firing angle before the duel ends | Ally wins, falls or disengages |
| D03 Trade a loss | Recent friendly death, attacker still exposed | Take the brief return shot from cover | Window closes or kill confirmed |
| D04 Finish a wounded rival | Earned health readout and safe pursuit | Cut off their nearest exit | Health evidence expires or escort appears |
| D05 Refuse bait | Rival retreats toward unobserved cover | Stop at the corner and hold their return | Rear lane cleared or new threat |
| D06 Split a pair | Two opponents share a firing lane | Use solid cover to expose only one | Second angle opens or first falls |
| D07 Hold a crossing | Repeated travel through a gap | Watch the far side where aim is easier | Enemy reroutes or position revealed |
| D08 Counter a sniper | Long-range fire pins a lane | Use a low covered flank to approach a different elevation | New line opens or sniper relocates |
| D09 Attack a landing | Visible pilot has few exits | Pre-aim ground beside the projected touchdown | Target changes trajectory |
| D10 Dive on isolation | Lone target below, exit clear | Make one descending pass, retain escape speed | Pass ends or another threat appears |
| D11 Reverse pursuit | Pursuer commits to an overshoot | Brake or turn behind cover and take their trailing angle | Advantage gained or escape required |
| D12 Fight while retreating | Pursuer inside weapon range | Fold wings and fire back while coasting toward support | Safety, lost sight or unsafe turn |
| D13 Disengage wounded | Low survival chance and no clean trade | Break sight, conserve HP and recover | Safe to rejoin or chased |
| D14 Reset the weapon | Reload would lose an open duel | Break behind cover or change to a viable secondary | Ready or rushed |
| D15 Deny a return lane | Enemy eliminated, next approach predictable | Cover the contested crossing away from spawn | Return takes another path |
| D16 Free a pinned ally | Ally trapped by deployed equipment | Attack the revealed equipment from outside its arc | Ally clears or enemy rushes |
| D17 Regroup after respawn | Team split by repeated deaths | Join the nearest viable pair via a safe route | Mutual cover restored |
| D18 Defend a lead | One friendly loss risks a tie | Compress toward safe overlapping angles | Score changes or enemy closes |
| D19 Force an equalizer | Behind with one exchange left | Concentrate fire on the most reachable kill | Tie reached or contact lost |
| D20 Break a tie | Next exchange likely decides the game | Set a crossfire around an exposed route and avoid trading | One side scores or time forces a push |

## Last Team Standing

Track living pilots, reserved returns and the shared pool separately. At tied timeout, sudden death removes the pool. Account for any returns already reserved. [Life counts](../../../game/team_match.gd#L82) · [Resolution](../../../game/team_match.gd#L514)

**Read the opposition.** If a team keeps pressing before a respawn, draw it into a returning ally's lane. If it protects a life lead by avoiding contact, shorten its escape options. An exposed straggler could be drawing the team away from that lead.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| L01 Open as a pair | Pool intact, enemy spread unknown | Move through mutually covered lanes | Contact reveals numbers |
| L02 Survey from height | No one can see the far approach | Use a short aerial pass with a safe return | Route identified or exposed |
| L03 Spend a reserve deliberately | Favorable multi-kill opportunity with lives to spare | Push with another pilot covering the trade | Reserve disappears or odds reverse |
| L04 Protect the final reserve | Only one shared return left | Rotate vulnerable pilots behind cover | Pool changes or enemy overextends |
| L05 Cover a wounded ally | Teammate visibly escaping under fire | Interpose a firing angle across the pursuer's path | Ally safe or another attacker joins |
| L06 Withdraw to heal | Own health poor, time available | Take a protected detour and avoid unnecessary paid Boosts | Recovered or pursued |
| L07 Wait for a reserved return | Ally due back soon, locally outnumbered | Keep sight from safety and avoid a solo fight | Reinforcement arrives or location compromised |
| L08 Meet a return | Respawning ally risks isolation | Glide across a gap to cover their route outward | Pair reunited |
| L09 Press a temporary advantage | Local numbers favor us briefly | Overload one angle before enemy returns | Reinforcement appears or target retreats |
| L10 Deny a regroup | Enemies separated by terrain | Watch the connection between them | They reconnect or choose different lanes |
| L11 Collapse on a straggler | Isolated rival and escape route known | Send one pilot ahead and a second behind | Enemy support appears or contact fades |
| L12 Fight a retreat | Forced back with a pursuer | Fold wings to cover the retreat through a sheltered corridor | Ally takes the angle or turn required |
| L13 Escape a collapse | Attackers closing from both sides | Use a Launch channel or high exit outside both lines | Ground route safe again |
| L14 Defend a life lead | More effective lives near timeout | Maintain separation with mutual support | Score equalizes or safe route lost |
| L15 Recover a deficit | Time running out, fewer effective lives | Force a synchronized fight against a separated enemy | Parity reached or target unavailable |
| L16 Set up sudden death | Tied near timeout | Take defensible ground accessible to returning allies | Tie breaks or sudden death begins |
| L17 Hunt the last opponent | No enemy returns possible, numerical advantage | Check complementary exits while staying within support | Fresh contact or advantage lost |
| L18 Survive alone | Last active pilot with no returns | Use narrow turns to isolate one attacker at a time | Duel won or flank detected |
| L19 Commit to a trade | Confirmed one-for-one would end the match in our favor | Take the close fight with teammate covering | Arithmetic changes or target escapes |
| L20 Break a siege | Repeated losses on one exit | Synchronize a low escape and a distinct aerial distraction | Secure alternate ground or regroup |

## Elimination

One life each per round. First to five rounds wins the series. At timeout compare surviving pilots. A tied round replays. Clear actual contacts at each break. [Round logic](../../../game/team_match.gd#L385)

**Read the opposition.** Classify openings separately from late play. A repeated early rush warrants a deeper hold. A patient opening after two rushes lowers confidence. Keep one escape watched while checking whether the opponent has changed its timing.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| E01 Probe the opening | First round or weak evidence | Learn which lane is occupied from cover | Contact or first safe crossing |
| E02 Counter a rush | Fast pushes in prior rounds | Hold deeper with an escape and overlapping weapons | Rush passes or fails to appear |
| E03 Punish a slow opening | Opponents have repeatedly yielded space | Occupy a forward angle with a covered retreat | First pressure or flank threat |
| E04 Change the opening | Previous route punished | Vary lane, altitude or timing while retaining support | New contact or arrival |
| E05 Fake a rotation | Defender repeatedly moves after a sighting | Show at one entrance and turn behind cover | Defender rotates or refuses |
| E06 Establish a crossfire | Two pilots can cover one route | Take separated positions with overlapping fire | Either angle is bypassed |
| E07 Watch the flank | Main lane covered, rear open | Face the uncovered approach and avoid chasing | Flanker arrives or team rotates |
| E08 Take a first pick | Enemy commits without visible support | Attempt one prepared shot from cover | Miss, kill or second opponent |
| E09 Cover a peek | Ally about to expose themselves | Hold the counter-peek at a different height | Ally retreats or defender fires |
| E10 Trade immediately | Teammate falls to a still-visible attacker | Engage before the attacker can reset | Target takes cover or another angle opens |
| E11 Punish a spent attack | Observed dash, miss or weapon change | Close through cover during the plausible recovery | Opponent ready sooner than expected |
| E12 Preserve numbers | One pilot ahead | Keep pairs close enough to punish a rush | Advantage changes |
| E13 Separate a stronger team | Outnumbered | Fly across a gap or turn through a door to split pursuers | One isolated duel opens |
| E14 Stalk a lone opponent | Last rival unseen | Cover exits while another pilot checks likely cover | Sighting or loss of mutual support |
| E15 Protect a one-on-one lead in position | Final duel with a safe lane | Pre-aim the longer exposure and avoid a blind push | Opponent relocates or time pressure rises |
| E16 Reset a losing duel | Enemy has a better angle | Break sight and reopen from another height | Fresh advantage or opponent follows |
| E17 Counter a rooftop hold | Enemy watches the obvious ascent | Rotate under cover and rise from a different edge | Landing exposed or clear shot opens |
| E18 Run down the clock | More survivors near timeout | Give ground safely while guarding the escape | Count equalizes or escape closes |
| E19 Force the last duel | Fewer survivors near timeout | Choose quickest reachable isolated rival | Numbers equalize or target lost |
| E20 Secure a replay | Tied near timeout and only a poor attack available | Deny the free kill and watch for an enemy gamble | Favorable opportunity or round break |

## Team sandbox

There is no match score. Use this as a place to experience believable, varied opposition with normal class rules. Let the pilot play out a useful engagement. Avoid farming a fresh spawn. [Practice rules](../../../game/team_match.gd#L406)

**Read the opposition.** A pilot repeatedly flying the same route may be practicing an approach. Offer a recognizable counter and leave room to adjust. An opponent holding a doorway may be practicing aim. Vary the height and speed of the next crossing. These are tentative interpretations.

| ID and state | Enter when | Commitment | Change when |
| --- | --- | --- | --- |
| S01 Find a sparring lane | No recent exchange | Visit a visible shared route away from spawn | Contact or route exhausted |
| S02 Offer a ground duel | Opponent fights on foot | Use cover and ordinary weapon spacing | They take off or disengage |
| S03 Challenge a high pilot | Rival repeatedly crosses overhead | Gain altitude from a safe launch and meet obliquely | Contact changes height |
| S04 Follow a flight route | Rival strings together aerial turns | Track the visible route with separation | Sight expires or next turn unsafe |
| S05 Lead an aerial chase | Rival pursues consistently | Fly a readable route with several possible turns | Rival falls behind or cuts ahead |
| S06 Attempt a Reversal | Pursuer closes too quickly | Trade speed for a turn and try to pursue them | Advantage gained or attempt fails |
| S07 Defend while chased | Pursuer holds steady range | Fold wings and return fire while falling | Escape or blind corner |
| S08 Intercept a repeat route | Same exit observed repeatedly | Take a shortcut to the likely landing | Route prediction fails or contact returns |
| S09 Hold a doorway | Rival pushes through one interior | Take a protected offset angle | Rival enters elsewhere or angle exposed |
| S10 Break a held doorway | Same defender stops repeated entry | Approach through a window or opposite floor | Defender moves or attack resolves |
| S11 Contest a rooftop | Rival has high ground | Land outside their sightline and approach from cover | Position exchanged or lost |
| S12 Pressure a distant shooter | Long shots dominate the lane | Chain cover to force a closer fight | Reach useful range or sniper relocates |
| S13 Kite a close fighter | Rival keeps rushing | Maintain spacing across a turn with an exit | Rival breaks off or corners the bot |
| S14 Counter equipment | A revealed deployable shapes play | Approach from its weak side and disable it | Device removed or pilot closes |
| S15 Investigate smoke | A contact disappears into smoke | Cover a possible exit and consider a decoy | Smoke clears or new evidence arrives |
| S16 Join a teammate | Ally already in a fight | Take a complementary angle, leave an escape | Ally disengages or opponent falls |
| S17 Separate a crowd | Too many pilots on one line | Switch to an adjacent route at another height | Independent engagement opens |
| S18 Recover between exchanges | Low HP or empty magazine | Use a safe nearby pocket to heal or reload | Ready or challenged |
| S19 Give spawn space | Fresh return in view | Leave the spawn approach and occupy the next neutral lane | Opponent advances into play |
| S20 Change the exercise | Several identical exchanges | Change range, height or approach with the same class | New exchange starts or mode changes |
