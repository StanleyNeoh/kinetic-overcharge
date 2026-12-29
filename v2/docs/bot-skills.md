# How bots use class abilities

**V2 controller and tactical examples · 26 December 2026**

[Current controller](bot-tactics.md) · [Team plans](team-coordination.md) · [Mode playbooks](studies/bot-tactics/playbooks.md) · [Combat rules](../game/team_combat.gd)

The [pilot controller](../game/practice_bot.gd) now chooses a class action alongside its current team job and movement. The table below describes what runs in the game. The 85 opportunities and team plays that follow are design examples for evaluating those decisions. Some need further work, particularly deliberate feints and precise timing between several pilots.

[Smoke decoy](#smoke-decoy) · [Beacon round](#beacon-round) · [Deploy sentry](#deploy-sentry) · [Lock-on](#lock-on) · [Dash slash](#dash-slash) · [Ricochet Coin](#ricochet-coin) · [Six modes](#how-the-objective-changes-the-decision) · [Team combinations](#plays-to-try) · [Tests](#how-to-tell-whether-it-works)

## In the game

| Planner | How the pilot spends an ability | When the pilot holds back |
| --- | --- | --- |
| [Hacker](../game/bot_hacker.gd) | Tries a screen at the current position or a short approach, then aims the decoy separately from the escape. Looks for a surface covering blind routes and can recall a beacon when the fight moves. An exposed pilot can justify a direct round | Accounts for nearby allies and their movement, a friendly sentry's aim, planned attacks, existing coverage, the current job and the clock |
| [Operator](../game/bot_operator.gd) | Compares nearby stands using the real deployment footprint, bullet clearance, time to first shot and exposure from low and high approaches. Can watch another entrance, retrieve an empty gun and reload. Projects a missile target through the lock delay | Drops an unsafe site, keeps the minigun for a close rush and can break a lock if an ally moves into danger. A visible or revealed hostile beacon can make guidance unreliable |
| [Rogue](../game/bot_rogue.gd) | Checks stopping space and a second exit before a swerve. Can dash for a contest, an attack or an aligned recovery. Simulates coin arcs, including a possible wall bounce, then tracks the actual coin and checks both shot paths | Preserves a last charge in ordinary duels. Rejects blocked or unsafe exits, avoids dashing out of a scoring hold, and drops speculative shots as reports age. A refund can occur without damage |

The [roster](../game/bot_roster.gd) shares team radar, Beacon Round contacts and Mark for Death contacts, including those supplied by humans. An expired scan stops updating immediately. A separate radar sample may still exist. The bot can aim at a remembered corner or its own visible coin. A direct shot at a pilot requires the bot's own sighting and reaction time.

Bots reserve a location, target or lane while preparing an action. The roster resolves simultaneous choices in stable slot order after assigning jobs. A partner can see a reservation and avoid a duplicate action or a conflicting cloud. Humans receive no orders. A planned sentry or a pilot busy setting up a shot cannot satisfy a request for covering fire. Recovery and hammer restrictions take precedence.

The planners search local geometry. They do not compute routes across the entire map, guarantee that a target will follow a predicted path or coordinate every step of a multi-class sequence. See [the checks and short matches](studies/bot-tactics/README.md#class-ability-checks).

## Weapon choices and finite state machines

At launch, the first bot of each class on each side uses the following equipment. The second bot takes the other option in each slot, alternating by stable roster slot. Offline bot practice uses the sandbox combination. Human choices and scripted targets stay separate.

| Class | Usual pair | Mode adjustment |
| --- | --- | --- |
| Hacker | Marksman rifle and Mirage | Sniper for hill surveillance. Pump shotgun for smoke on Hammer routes |
| Operator | Demolisher and Autocannon | Rocket launcher for Elimination. Minigun for Deathmatch |
| Rogue | Twin Fang and Flashpoint | Katana for hill contests. Frontier for Elimination |

Each class planner exposes its current `state`. A new life or equipment revision replaces the planner. The pilot controller arbitrates firing, weapon changes, movement and recovery. The host resolves all effects.

| Sequence | Entry and follow-through | When it changes |
| --- | --- | --- |
| Mark for Death | Recognize a bracketed target, reserve it, start the lock and keep the rifle out. Ordinary rounds can fire during tracking | A lock works with an empty magazine. A broken lock costs nothing. The 8-second recharge permits overlapping 20-second marks on different pilots. Save the mark when a scan already covers the target |
| Mirage | Switch to the SMG inside 20 m, deploy the second body and control spread at the longer end of its range | Switch to a healthier or loaded grounded body when the job allows. Reacquire from its viewpoint. Return to the rifle outside 25 m |
| Proximity Mine | Lead a visible pilot’s route by flight time and the half-second arming delay. Find exposed ground 11–55 m away, reserve the target and launch | Skip unsafe or overlapping placements. A visible, wounded pilot hit by a mine can draw focus fire |
| Barrier dome | Check the floor, allies' existing domes and planned placements. Deploy for a close fight or an exposed position and shoot outward | Keep the dome while an ally uses it. Recall when the Operator has moved on and the recall delay has elapsed |
| Flashpoint | Flash an opponent seen facing the Rogue. Choose a lateral Afterimage with room to land | A blocked route, an assigned crossing or a landing outside a held hill can veto the move |
| Twin Fang | Check both arcs past a visible pilot. Reserve one crossing. Try a catch against a pilot facing the Rogue, then vault | Keep a safe landing and braking space. Use alternating strikes inside 7 m. Stay with an escort or hold a contested hill |
| Frontier | Track an eligible coin for a single redirect. A visible, marked pilot can justify a three-round direct fan | Drop the fan before release if sight or a safe firing lane is lost. Keep aiming once the fan starts |

See the [weapon checks](studies/bot-tactics/README.md#weapon-and-focus-fire-checks) for the difference between a planned action, a launch and a hit.

## One hill, three different decisions

An Operator holds the circle. A long ramp leads into it. A second entrance is concealed by a column. A third route drops from above. Twice, a rival has used the column to reach the holder unseen.

1. The **Operator** walks to a recessed corner and deploys a sentry looking across the column exit. Someone approaching can see the gun only after rounding the column. The Operator moves to a different angle inside the circle to watch the ramp.
2. The **Hacker** plants a beacon on the protected face of the column. The scan reveals a second pilot waiting behind it. The Hacker watches the upper landing. Smoking the column now would hide that scan contact and cut the sentry's fire.
3. The **Rogue** waits behind the opposite corner. As the contact approaches, the Rogue tosses a coin just outside cover. If the coin clears the corner and the shot is ready, the Rogue shoots the coin. If the rival rushes past, the Rogue abandons the trick and guards or dashes across the rush.
4. An enemy sniper takes the far ramp. The Hacker can now cross to the **edge** of the hill, put smoke between the sniper and the holder and leave the gun's lane clear. The decoy runs up the ramp while the real Hacker cuts back inside. If that position is unreachable in time, the Hacker holds the shot instead.
5. The attackers switch to high entries. The team stops investing in the old corner. The Operator can lock a flier, the Hacker watches the landing, and the Rogue keeps a charge for the interception. Someone must remain within the scoring volume throughout.

The key decision is which **space** the team needs to see, deny or cross, and for how long. Often the best move is to leave a working setup alone.

## How to choose

Every option competes with the ordinary weapon shot, movement to the objective, waiting, taking cover and saving the skill. Give each candidate a purpose, a position, a facing, an earliest useful time, an exit route and an observable success condition.

| Check | What the bot should establish |
| --- | --- |
| Evidence | Use personal sightings, team radar, genuine allied beacon contacts, public score and possession, own hit or incoming indicators and nearby geometry. Record how old a report is. A repeated approach raises its likelihood. It cannot identify a hidden pilot's current location |
| Legality | Check class, abilities setting, possession, available ammo and charges, reload, slot, tool, status and actual cooldown. A hammer carrier cannot use any of these six skills. Switching can cancel a charge or lock and takes time before the next shot |
| Reachability | Include movement to the casting spot, body clearance, turn time, weapon change, reaction, windup, flight time and the next landing. Reject a play that cannot affect the fight before the relevant deadline |
| Position | Compare the current spot, nearby covered alternatives and the next objective entrance. Look from both standing and airborne approach heights. Check exposure on the way in, during the cast and on the way out |
| Team value | Estimate extra objective time, survival, information, damage and crossfire the team gains. Subtract lost friendly visibility, travel, exposure, spent resources, duplicate coverage and the value of the next likely use |
| Commitment | Declare what the team may count on. A planned turret supplies no cover until deployed, armed, facing a usable lane and able to fire. A scan supplies information. It cannot satisfy a covering-fire obligation |
| Interruption | Recheck before spending. A fall, lost angle, new occupant, close rush, pickup, emergency contest, failed handoff or teammate crossing the shot can invalidate the plan. Keep a safe fallback and stop retrying the same failed placement every tick |
| Review | Compare the intended effect with what happened. Was a route crossed safely, an enemy revealed early or the point held? Distinguish bad placement, poor timing, failed aim and an opponent switching tactics |

**A useful comparison.** A sentry that can threaten only a fast fly-by may never finish turning. At half a turn away, rotation alone can take one second. Facing the crossing when deploying can make the same corner worthwhile. Similarly, a Rogue with one charge left may have a good kill opportunity but no way to recover from a missed dash. Compare the full sequence with taking an ordinary shot.

Keep the current aim drift, turn limits, reaction delay, health costs and ammunition rules. Easier bots can consider fewer alternatives. All difficulty levels should understand fatal falls, blocked paths and friendly exposure. No bot gets a guaranteed hit, a fake cooldown, or a preview of an opponent's next input.

## Hacker

### Smoke decoy

**Rules.** [Smoke](../game/team_combat.gd#L1419) starts at the caster, has a 15 m radius and lasts six seconds. The decoy lasts four seconds. Cooldown is 20 seconds. On the ground the decoy sprints along the horizontal aim heading before jumping into Glide. In air it leaves along the view direction. [Visibility](../game/team_combat.gd#L1567) exempts the owner. Allies can be blinded too. A wall can shield someone from the cloud. Smoke provides visual concealment and bullets can still pass through it. The 15 m radius also extends vertically, so an airborne cast can hide an upper sightline while leaving the floor clear.

**Place the Hacker first.** Compare possible cast positions along the actual route. For each one count the enemy lines it cuts, the friendly lines it cuts and who will be inside as the cloud forms. Check the decoy's first few metres and give the real Hacker a different exit. A cloud placed at the edge of a 24 m hill can screen one approach while leaving another open.

| Opportunity | Proposed action | Hold or cancel when |
| --- | --- | --- |
| 1. Deny an enemy entrance | Reach the near lip of a choke and obscure the defender's view as the entry pilot crosses behind the cloud | The entry pilot must run through the dense center |
| 2. Protect a scoring holder | Screen the line from a sniper perch to the holder from outside the holder's immediate position | The holder, its firing angle or a key sentry would be blinded |
| 3. Take a contested point | Enter from cover, smoke one half of the contest and use the shotgun against an isolated close defender | An open lane already gives the team a superior crossfire |
| 4. Win the final seconds | Make a late solo contest hard to track while staying inside the scoring height and radius | Contest alone still loses and smoke would prevent teammates clearing the point |
| 5. Break a lock | Put the cloud across the hostile tracking line during acquisition or guidance, then move off the last trajectory | The missile is already too close. Smoke cannot stop a ballistic projectile |
| 6. Cross a turret lane | Screen the muzzle-to-crossing line before the exposed teammate moves | The gun can still see around the cloud or a second lane remains lethal |
| 7. Cover a hammer pickup | Hide the approach from one defender and have the decoy run toward a plausible alternate exit | Smoke would blind the runner at the pickup or conceal a home hammer recovery |
| 8. Screen a carrier | Cast beside the return path, separating a pursuer from the next corner | The carrier is about to enter the cloud. Protect the next crossing instead |
| 9. Break pursuit | Send the decoy along the obvious retreat and turn into a side route. Use the time to reload or recover | The enemy can cover both exits with splash or has already seen the turn |
| 10. Give a wounded ally an exit | Wait until the ally passes a corner, smoke the pursuer's sightline, then verify the ally has cleared it | The covering teammate still needs the obscured lane. Arrange another angle first |
| 11. Fake an aerial attack | Cast in flight so the decoy continues high while the real pilot brakes or dives behind cover | The pilot needs that heading to recover or the fake immediately hits a ceiling |
| 12. Defeat a scan | Hide a threatened pilot from beacon detection while crossing a scanned zone, accounting for the pilot's own loss of vision | The pilot can bypass the radius more safely or allies need to see targets inside the cloud |
| 13. Bait a committed response | Send a credible decoy out of a choke before a delayed second entrance. Watch for a turn, spent shot or reposition | The defender ignores it. Never treat a decoy launch as proof that the opening exists |
| 14. Counter a coordinated push | Separate the first attacker from supporting fire after they commit. Keep one friendly sightline on the isolated attacker | The split helps a close-range attacker reach the holder unseen |

**Fair deception.** A visible double competes for attention with the same range, view cone, occlusion and reaction checks as a pilot. A live beacon report far enough away can contradict its position. A double cannot score, carry a hammer or receive an actual missile lock. Inferring deception from a series of misses remains a design goal.

### Beacon round

**Rules.** The [next sniper shot](../game/team_combat.gd#L906) consumes ammunition. A direct enemy hit eliminates the target and anchors a beacon at that position. A surface hit plants it there. An empty sky shot can waste the round. One beacon per Hacker covers a 60 m sphere. [Scanning](../game/team_combat.gd#L1477) reaches through geometry, with smoke suppressing contacts inside it. After five seconds of accumulated in-range exposure an opponent can learn the beacon position. The owner can recall after 15 seconds. Destruction costs 30 seconds of rebuild time. A hostile beacon also [slows a guided missile and removes its tracking](../game/team_combat.gd#L1195).

**Choose what to reveal.** Search reachable impact surfaces. Sample likely enemy routes in three dimensions, including the approach before the corner and the exit after it. Score advance warning in seconds, concealed route length, independent coverage, protection from easy return fire and whether a teammate can exploit the warning. A beacon can sit on the safe face of a wall. A sentry at that same spot might be useless.

| Opportunity | Proposed placement or decision | Evidence of value |
| --- | --- | --- |
| 1. Blind corner | Hit the near face of a corner and hold the far exit from offset cover | A scan gives enough lead to turn before the peek |
| 2. Fork or T junction | Cover multiple branches before they merge | Teammates can distinguish a committed route from a feint |
| 3. Vertical stack | Place between an upper perch and a lower tunnel | A pilot can tell whether to watch the landing, ramp or underpass |
| 4. Obstructed hill | Hide the beacon behind the central obstruction, covering the concealed side and an entry | The holder can face one approach without losing warning on the other |
| 5. Defend a base | Cover the last hidden approach and a likely exit, keeping the core off the visible pickup | The defender can intercept before theft or meet the return route |
| 6. Recover a stolen hammer | Scan the fork between possible escape routes | A genuine new contact redirects the intercepting pilot. Without one, search both plausible paths |
| 7. Scout a push | Plant from cover before teammates expose themselves | The squad discovers a stacked defense soon enough to rotate |
| 8. Protect a back line | Cover the unobserved flank behind a sniper or sentry | The team gains warning outside its existing field of view |
| 9. Guard a retreat | Cover the next bend and reveal continued pursuit | A retreating pair can decide whether to turn or keep leaving |
| 10. Deny missile guidance | Cover a predictable missile corridor close to the defended position | Incoming missiles lose guidance early enough to sidestep |
| 11. Take a decisive shot | Prefer a credible direct hit against a carrier, exposed holder or last survivor. Seek a useful wall behind the target | A hit swings the objective, or a miss still reveals a useful route |
| 12. Catch an airborne pilot | Exploit a readable apex or landing with a safe backdrop | A hit can leave a suspended sensor covering a high approach |
| 13. Extend team information | Choose a second blind route outside an ally's existing useful coverage | The second sensor gives information the first cannot supply |
| 14. Recall and relocate | When legal, reclaim a bypassed, discovered or obsolete beacon and plant at the next fight | The new area is worth the loss of old coverage and another sniper round |

The team uses the same contacts that [the minimap displays](../game/minimap.gd#L139). A live scan can guide a rotation, a pre-aim or a coin setup. When it ends, stop updating the contact. An empty scan provides weak evidence when smoke or an alternate route could hide a threat. A direct weapon still needs a legitimate firing path.

## Operator

### Deploy sentry

**Rules.** [Deployment](../game/team_combat.gd#L1011) uses the minigun. It tests a point 1.6 m ahead, searches up to 4 m down for a suitable surface and places the gun 1 m above that floor. The gun inherits the remaining minigun ammunition. The Operator returns to the launcher. [Targeting](../game/team_combat.gd#L1058) has a 65 m range, a 15-tick initial delay, a turn rate of 180° per second and a nine-tick shot interval. It chooses targets automatically. Enemies who see it can mark it for their team. Pickup requires a clear path within 3 m. A destroyed gun takes 30 seconds to rebuild.

**Solve for the gun, then the pilot.** Find surfaces beside a corner, recessed behind a lip, on a side ledge or overlooking a landing. For each desired muzzle position, work backwards to a reachable stance and yaw. Test the real placement result, including floor and wall clearance. Evaluate the gun's firing lane from its muzzle and the enemy's discovery angle from the entire approach. The best corner often hides the gun until an opponent is committed to crossing its fire. A gun completely hidden from the crossing cannot defend it.

| Opportunity | Proposed location or action | Reject when |
| --- | --- | --- |
| 1. Prepare a neutral hill | Set up as soon as a stable foothold and useful lane exist, before first contact | The detour would lose the first point |
| 2. Conceal a crossing shot | Recess just inside the corner facing across the mouth of the entrance | The wall also blocks the first useful shot |
| 3. Guard a second entrance | Face the gun toward one lane and personally watch the other | Both have the same blind side or can be hit by one splash |
| 4. Cover a landing | Face the expected low-speed pullout or touchdown | A fast fly-by will outrun the gun's turn and firing window |
| 5. Punish a drop | Place under an overhang facing the floor where dive attackers must recover | The ceiling or rail clips the muzzle or shields the landing |
| 6. Break a guarded front | Cover a flank so an enemy guarding the Operator must turn to face the gun | The gun is in the same frontal arc as the Operator |
| 7. Protect home | Look across the hammer pickup and first escape lane from off the pedestal | A distant attacker can remove the gun before approaching |
| 8. Help a steal | Establish an exit crossfire before the runner commits | The Operator is the only timely runner or is already carrying |
| 9. Guard a dropped hammer | Cover the defender's likely touch path and keep the Operator free to recover it | An immediate legal touch is better than placing the gun |
| 10. Cover a withdrawal | Deploy facing the pursuit route and move only after a teammate or the gun has a usable angle | Setup exceeds the safe crossing window. Never count an unready gun as covering fire |
| 11. Hold a life advantage | Defend an exit from behind cover, denying a chase into the final pair | The enemy can simply wait and win on time |
| 12. Establish a forward position | Cover the flank of a planned attack while the Operator uses rockets from a separate angle | The fight is already moving past the site |
| 13. Combine two guns | Stagger their reveal angles, approach heights and targets. Leave room for one to survive a blast | A second gun covers the same space with no independent benefit |
| 14. Service or move the gun | Pick up a nearby dry gun, reload, then redeploy. Retrieve a bypassed gun only when the trip is safe | Leaving would abandon the score, expose the carrier or interrupt active defense |
| 15. Keep the minigun | Stay mobile with the weapon in hand for a close rushing duel, unstable floor or rapid rotation | A durable unattended second angle becomes more useful |

Estimate useful fire by taking the time the lane is visible, subtracting time until the gun can first fire and checking whether bullets can arrive before the crossing ends. Initial spin and turning can overlap. Penalize smoke, railings, frequent target switching, a nearer low-priority target, imminent destruction and a dangerous pickup route. Recheck the actual gun after the deployment request.

### Lock-on

**Rules.** [Acquisition and tracking](../game/team_combat.gd#L1513) require the launcher, available ammunition, a visible target within the acquisition cone and a sustained lock. The acquisition and tracking half angles are 25° and 35°. Windup takes 12 ticks. Launch costs a rocket and starts a four-second cooldown. A lost lock has a shorter penalty. A direct hit deals 45 base damage and the blast radius is 8 m. Smoke, cover and hostile beacons can spoil guidance. Both blades reflect a frontal missile during the first second of guard. Continued guard halves frontal damage.

| Opportunity | Proposed use | Reason to save the missile |
| --- | --- | --- |
| 1. Fast lateral crossing | Track a flier whose movement makes an unaided rocket unlikely to land | They will pass behind a wall before acquisition finishes |
| 2. Slow turn or landing | Acquire while a glider turns and pressure the pullout | A predictable floor shot gives a faster, better result |
| 3. Chase a carrier | Lock a visible runner before a broad crossing | Another pilot is closer to the center of the lock cone |
| 4. Force a dodge | Time arrival with the partner's ground entry or a teammate's held angle | The partner is delayed or the dodge opens a safe exit |
| 5. Attack a group | Aim at a visible pilot near clustered defenders with exposed splash paths | A friendly player is in the predicted blast area with friendly damage enabled |
| 6. Protect an ally | Threaten a pursuer before they reach the carrier or a wounded teammate | The ally crosses the missile path or the target is already in melee |
| 7. Finish a fight | Spend a rocket when earned damage feedback makes a finish plausible | The enemy has broken sight or the last round is needed for a more urgent objective |
| 8. Use weapon recovery | Start a legal lock during launcher recovery, preserving aim until it resolves | A reload, slot change, manual shot or charge will cancel the lock |
| 9. Lead an ambush | Face a scanned exit and start acquisition only after a real target emerges | The sensor has no usable direct line |
| 10. Counter a guard | Wait for the defender to turn or keep guard raised long enough to drain the meter | Lowering guard restores charge, so a brief pause can earn another reflect or catch |
| 11. Cover a vertical retreat | Track a rising or descending enemy in open space where ground splash is unavailable | A known hostile beacon lies on the path or the missile cannot turn in time |
| 12. Deliberately abandon a lock | Break off for emergency flight, lost line of sight or immediate lethal pressure | Preserve a viable cast through ordinary aim wobble instead of repeatedly switching weapons |

## Rogue

Match bots carry Frontier. They toss Ricochet Coins with Ability and use Fire for a single precision shot. Flashpoint pairs a directional flash with a 9 m sidestep that recharges in one second. A flash interrupts bot tracking for 1.15 seconds, including the 0.35-second fade.

### Twin Fang

[Rogue](../game/bot_rogue.gd) projects a visible opponent’s motion, then checks the capsule path, allies and stopping distance on both sides. At the minimum speed of 40 m/s the vault travels 20 m in 30 ticks. At its midpoint the Rogue is 3 m to one side and 3.5 m above the forward path. The vault can hit each opponent within 5 m once on crossing. A wall can shield an opponent even when the Rogue clears it. Up to three vaults can follow one another. One charge returns every 120 ticks (2 seconds).

Against a pilot facing the blades, the bot can hold guard until it catches a frontal shot or the meter reaches half. A catch adds one 45-damage strike to the next 60-damage vault. Normal attacks alternate every ten ticks within 7 m and deal 45 damage. The slower katana deals 55 per strike or 110 on a heavy cut. Both primaries allow flight and slot 3 Grapple.

The guard meter holds 60 ticks. Each raised tick spends one unit and each lowered tick restores one. Twin Fang catches frontal shots and the katana reflects them while powered. An empty guard still halves frontal damage. A brief release restores some protection immediately.

### Dash slash

**Rules.** [Dash](../game/team_combat.gd#L1385) replaces velocity along the aimed direction. Speed is at least 48 m/s and can be higher with existing momentum. The attack window lasts 15 ticks. The next redirect is available after 18 ticks. Up to three charges replenish sequentially at one per three seconds. A [swept hit](../game/team_combat.gd#L977) deals 70 base damage once per enemy per dash. It can be guarded. A deployed pilot's wing axis follows the dash.

**Plan where the Rogue will finish.** Test the swept body, the landing, the next braking or turning opportunity and the route after a miss. At 48 m/s, constant speed for 15 ticks would cover 12 m. Use the [actual movement simulation](../game/pilot.gd) to check friction, wing steering and collision before relying on that estimate. At high entry speed the same input can overshoot a point. Test intermediate headings the pilot can actually reach at its turn speed. Model the time between dashes. A swerve needs an open second path and another charge.

| Opportunity | Proposed maneuver | What must stay safe |
| --- | --- | --- |
| 1. Close a short gap | Dash through a visible target and finish on a useful side for a katana follow-up | The endpoint and a miss both leave a viable exit |
| 2. Cross a charging enemy | Lead diagonally across the projected rush, timing the swept hit | The enemy can still change direction. Avoid a wall behind them |
| 3. Sidestep a precision shot | Redirect across a watched line toward cover after an observed shot or clear warning | Use the opponent's visible cues. Never read their trigger input |
| 4. Make a quick S-turn | Dash sideways, turn toward a second exit during recovery and redirect when legal | The second route must still be open. Abort the second dash if the first already solved the problem |
| 5. Feint an entry | Show one shoulder of an entrance, draw attention and cut toward the less watched route | A partner is ready to exploit the turn or the alternate route has value alone |
| 6. Evade a missile | Cross its approach toward a wall that can break guidance, then reassess | An early sideways dash in open air may be tracked. Compare the initial reflect, sustained guard and hard cover |
| 7. Turn in flight | Redirect rising or gliding momentum across a pursuer's tracking line | A clean Glide, safe altitude and room to pull out remain after the turn |
| 8. Recover from a fall | Aim upward and toward a clear shelf when a dash can replace an expensive Boost | Headroom, remaining speed and the landing are verified. A ceiling can waste the last charge |
| 9. Reach a scoring boundary | Dash tangentially into the near edge of the hill before the next score | End within the scoring height and radius. The last holder cannot dash straight through and out |
| 10. Steal or recover | Cross the last exposed metres toward a hammer or legal touch | The next movement must still work after a pickup disables class skills and flight |
| 11. Peel for a teammate | Cut across the pursuer's path and pass to the side of the ally | Avoid body collision and the ally's firing lane, especially with friendly damage |
| 12. Strike a line of enemies | Take a path that can intersect multiple visible pilots in one sweep | Do not invent a second target behind cover or dive into a losing group |
| 13. Leave a losing fight | Use a charge on a covered fallback, turn to protect the next mover and switch to the revolver if needed | The team may count the Rogue as cover only after arrival and weapon readiness |
| 14. Break a frontal guard | Dash obliquely to make the target choose between the Rogue and a partner | A dash directly into a facing guard can be blocked. Avoid spending both charges with no exit |
| 15. Conserve the last charge | Prefer walking, Glide, a wall route, guard or an ordinary shot when the next crossing is hazardous | Spend the reserve for a decisive score, an essential save or a better survival chance |

A dash that only dodges can be a success. Measure whether the Rogue reaches cover, stays in the hill or rejoins a teammate. Record missed slashes separately from failed movement.

### Ricochet Coin

**Rules.** The Rogue carries up to three [coins](../game/team_combat.gd). Each inherits the pilot's velocity at release. Steep throws peel to the right. Walls and ceilings can deflect a coin. Landing closes the shot window and clears its history. Coins recharge one at a time every two seconds.

The blue ring appears after 12 flight ticks (0.2 seconds). A moving coin can then be hit from any direction, including straight up. Each hit within the 12 cm radius refunds one round. A single shot renews the three-second lifetime and kicks the coin right, left or up in sequence, relative to its original throw. Each kick includes the pilot's velocity at release.

Fan fire checks the crosshair against the coin before applying spread to direct shots. Every round must intersect the coin again. Aim follows its displayed position as both pilot and coin move. The coin keeps its arc, lifetime and blue ring throughout the fan.

The ricochet selects the nearest visible enemy head within 28 m of the coin. Cover and smoke block the shot. A single redirect crits. A fan redirect deals base damage even though it aims at the head.

| Revolver fire | Body | Ricochet | Direct headshot (3×) |
| --- | ---: | ---: | ---: |
| Single shot | 45 | 90 | 135 |
| Fan round | 35 | 35 | 105 |

Hold Aim to queue rounds and release to fan along the crosshair. The rounds stay queued if the coin lands or hits an enemy while Aim is held.

**The safe corner shot has two separate sightlines.** Measure the shot from the Rogue's eye to the coin, then from the coin to a likely enemy head position. The direct line from the Rogue to the enemy can remain blocked. A wall bounce can put the coin into position, but the revolver round still needs to reach it.

```text
Top view of a possible shot

     Rogue ●─────────────● Coin outside the corner
           ╲             │
            ╲  ███████   │
               █ wall█   │  Clear second path, at most 28 m
               ███████   │
                       ╲ │
                         ● Expected enemy position

The diagonal is blocked. Both legs of the corner shot are open.
```

1. Establish a plausible enemy area from an active friendly scan, a recent team sighting, the last visible trajectory or a repeated entrance. A habit alone can justify setting up a toss. Require fresh evidence for a speculative shot. Never query the hidden pilot to check the prediction.
2. Try direct tosses, a moving toss, an elevated arc and a single wall bank. Add the pilot's velocity to the toss once at release. Project the pilot and coin separately. Apply gravity to the coin, check for collisions and stop at the floor. Discard any arc that needs the pilot to turn faster than allowed or leaves no time to shoot after a weapon change.
3. For each remaining shot window, check the exposed body, the eye-to-coin path, possible second paths, competing targets, smoke, enemy access to the coin and the value of keeping cover. Use the estimated area to score possibilities. Only the combat system resolves the actual recipient.
4. Watch the real coin after release. Fire only while the blue ring is visible and both paths remain useful. If it bounces differently, the enemy doubles back, a teammate crosses or a better direct shot appears, change the plan. Never use the engine's historical hit tolerance as perfect timing.
5. A refund confirms contact with the coin. It says nothing about enemy damage. Check hit feedback before deciding to shoot the rising coin again, change angle, draw the katana or leave.

| Opportunity | Proposed shot | Why it might fail |
| --- | --- | --- |
| 1. Blind corner | Toss beyond the edge while keeping the Rogue behind it | The coin can see the opponent but the Rogue cannot see the coin |
| 2. Low parapet | Toss high enough to clear the lip and shoot near the useful part of the arc | The aperture is too small or an overhead beam ends the arc |
| 3. Opposite side of a pillar | Pop the coin to the side the enemy is moving toward | The target doubles back or another opponent becomes the nearer recipient |
| 4. Recessed doorway | Bank off a side wall to bring the coin back into view just outside the door | The bank sends it to the floor or behind a second obstruction |
| 5. Below a ledge | Toss off the lip while standing back from the fall | The lip blocks the first leg before the coin clears the second |
| 6. Above a balcony | Use a rising coin to expose a high pilot's landing | The coin never reaches the required height or distance |
| 7. Difficult tracking shot | Use a close, predictable coin arc against a rapidly strafing opponent | A direct revolver shot would land earlier or has a better chance |
| 8. Pursuit | Toss along an escape path, turn from cover and shoot the coin as the pursuer commits | A late turn costs the escape. The pursuer can stop short |
| 9. Guard bypass | Place the second leg outside a visible katana guard's frontal arc | The target can turn toward the coin, and block half the damage |
| 10. Support an entry | Time the ricochet with a teammate's crossing so the defender must react to another angle | Smoke blocks the ricochet or a partner blocks the revolver shot |
| 11. Interrupt an objective | Pressure a holder, thief or enemy near a dropped hammer from a protected angle | A closer eligible opponent can take the shot instead. Take the objective directly if time is too short |
| 12. Follow a successful hit | Track the kicked coin to finish a wounded pilot or hit a second enemy | The next kick moves into cover, the target leaves or the coin is destroyed |
| 13. Change the side of attack | Strafe or Glide before release to send the coin past the obstacle, then reverse into cover | Moving back can block the Rogue's view of the coin. Recheck both sightlines before firing |
| 14. Use a second coin | Open another height or angle if the first flight becomes unusable and the fight merits it | A second coin may intercept the intended shot or consume the escape opportunity |
| 15. Decline the trick | Use a direct shot, guard or dash against a close attacker, or wait when the evidence is stale | A forced coin sequence can leave the Rogue staring upward while being rushed |

### A worked corner shot

Consider a horizontal slice through cover, with positions in metres. The Rogue is at **(0, 0)**. A recent scan placed the opponent near **(5, 9)**. A rectangular obstruction covers **x = 1 to 4** and **z = 2 to 7**. The diagonal crosses the obstruction. A coin near **(5, 0)** gives the Rogue a clear first leg along z = 0. The second leg follows x = 5 for about 9 m, inside the 28 m limit.

If the coin reaches only **(3, 0)**, the second leg cuts through the obstruction. Wait for a wider arc or abandon the shot. If a second eligible enemy is nearer to the coin, the game can redirect to that pilot instead. The [Rogue test](../game/tests/bot_rogue.gd) recreates the corner in the physics simulation. The clear throw on tick 76 hit on tick 115. The banked throw on tick 72 hit on tick 110. Both left a full-health enemy at 10 HP while the Rogue stayed behind cover. A [separate test](../game/tests/bot_skills.gd) supplies the location through a teammate's real beacon.

## How the objective changes the decision

Each cell gives a reason to spend that skill in the mode. The tactical choice still depends on who is alive, current score, gear, geometry and time. These apply to the [six bot modes](studies/bot-tactics/playbooks.md).

| Mode | Smoke decoy | Beacon round | Sentry | Lock-on | Dash slash | Ricochet Coin |
| --- | --- | --- | --- | --- | --- | --- |
| King of the Hill | Cut one entrance during a contest | Watch behind the central obstruction | Cover a different entrance from the holder | Force a dive to turn early | Contest or intercept within bounds | Reach the far side of the pillar |
| Capture the Hammer | Conceal the next return crossing | Reveal the fork after theft | Guard the pickup and exit | Pressure a visible carrier | Reach a loose hammer before the opponent | Attack a guard from the side of the deck |
| Deathmatch | Deny a trade after a kill | Warn of a repeated flank | Secure a fallback behind a pair | Finish a tagged flier | Break a lethal crossfire | Win an angle without offering a return shot |
| Last Team Standing | Protect an exposed final life | Detect pursuit during a reserved return | Defend a regroup route | Isolate one enemy while numbers favor the team | Preserve a charge to escape | Pressure a pursuer from safety |
| Elimination | Split a synchronized opening | Test a route used in prior rounds | Cover an unattended lane | Force an isolated pilot off a perch | Feint before a partner's peek | Punish a repeated corner hold |
| Team sandbox | Vary a retreat or fake a high entry | Practice reading an occluded route | Cover an active lane away from spawn | Practice following a flier | Practice changes of height and direction | Try moving throws and banks without camping spawn |

**Clock and score.** When ahead in a survival mode, value a safe exit more than a speculative kill. When behind in Hill, obscuring the room may deny time without earning any. When the ring is locked, rescuing the home hammer can be more useful than escorting the carrier. A score that can happen now outranks an elaborate setup that completes after the clock expires.

## Plays to try

| Team situation | Sequence | Required confirmation and fallback |
| --- | --- | --- |
| Solo Operator | Place a hidden crossing gun, take a different angle, lock an exposed flier | No gun can occupy the hill. Stay inside or give up the setup |
| Hacker and Operator | Scan the concealed entrance. Point the sentry across its exit. Smoke the other entrance only when needed | Verify the muzzle lane remains clear. Shift or skip smoke if it blinds the gun |
| Hacker and Rogue | Reveal a pilot around a bend and set up a coin. Dash only after the rival commits | A fading scan widens uncertainty. A cloud on that bend can ruin both scan and ricochet |
| Operator and Rogue | Time a missile with a lateral dash or a coin from another angle | Wait for a real lock and a safe exit. A broken lock ends the assumed distraction |
| Three on a retake | Hacker screens one approach. Rogue enters low. Operator pressures the high escape before taking over the hill | Recheck actual entry and scoring height. A pilot forced into recovery cannot replace a holder |
| Four on a steal | Leave one defender. Open the route with a scan or gun, send the runner and reserve a mobile escort | On pickup, cancel the runner's class actions. On a home theft, redirect a spare pilot to interception |
| Duplicate classes | Separate sentry angles, distribute beacon coverage, stagger smoke and locks, retain one available dash | Spend twice only when different routes, time windows or urgent threats justify it |
| Human and bots | Treat a human on the hill, a deployed gun or a human carrying the hammer as an observed contribution | Never assume a human will fire, wait or turn. Preserve their current sightline and do not issue them a job |
| Larger simulated groups | Reserve key locations and time windows across groups, then let each group coordinate locally | Avoid several groups spending the same skill on one entrance. The playable limit stays at four per side |

### Combinations that can backfire

- **Smoke and everything else.** A friendly cloud can block a sentry, lock, coin path, scan or human sniper. Predict the crossing times. A six-second cloud can outlast the whole push.
- **Sentry and rocket.** Aim from separate angles. Do not stand on the gun or send a friendly pilot through the predicted splash area. An automatic gun may switch targets when a closer pilot appears.
- **Beacon and direct fire.** A scan locates a pilot through a wall. It does not make the wall penetrable. Use it to choose where to watch, where a coin could reach or when to leave.
- **Dash and cover.** A Rogue turning or dashing away cannot also promise a revolver angle. Hand off before leaving. A teammate in the swept path matters when friendly fire is on.
- **Several threats at once.** Distraction is useful only if a defender actually turns or gives up space. Do not spend a second scarce ability merely because the first was requested.

## How to tell whether it works

Use normal pilot controls and the authoritative combat and scoring rules. Start with isolated geometry, then reproduce on real maps. Pair each enabling case with one change that should reverse the decision. Keep a no-cast or ordinary-weapon comparison, use identical aim settings and record what the opponent could see.

| Skill | Positive scenario | Change only this | What to measure |
| --- | --- | --- | --- |
| Smoke | Screen a sniper during a hill handoff | Move a friendly covering angle into the proposed cloud | Hostile view blocked during crossing, allied blind time, score and survival |
| Beacon | Scan an approach behind a wall | Add existing allied coverage, then remove the target from scanning range | New information, warning time, stale-contact expiry, life of the core and shots spent |
| Sentry | Prepare a recess before the first attack | Block the muzzle with a rail, drain the gun, or move the only holder outside | Time to useful fire, exposure before detection, rounds used, denial and actual point time |
| Lock | Track an open-air target while a partner enters | Break line of sight or reveal a hostile beacon on the route | Locks started, actual launches, forced changes of course, damage and rockets saved |
| Dash | Evade across a clear platform and redirect | Remove the landing, leave one charge or place an ally in the sweep | Safe endpoint, charges remaining, hits, missed-dash survival and lost objective time |
| Coin | Keep the Rogue hidden with both legs open | Block each leg independently, move a nearer enemy into range, then let the coin settle | Exposure, valid firing windows, refunds, confirmed damage, unintended recipients and aborts |

**Fairness checks.** Run two versions with identical legal evidence and different hidden enemy positions. The bot must choose the same setup and inputs until an observable event differs. The actual ricochet may resolve differently. Repeat with a plausible decoy and a real target following the same visible route. Check disabled abilities, hammer pickup, death, team changes, respawn, friendly fire, failed equipment requests and emergency flight during setup.

**Next check.** Compare timed team combinations across all six modes with and without each setup. Keep a record of the chosen plan, rejected alternative, actual cost, interrupted step and objective outcome. A larger count of ability requests alone is not evidence of better play.
