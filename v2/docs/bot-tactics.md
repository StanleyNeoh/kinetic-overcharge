# How a bot chooses a fight

**V2 controller and design goals · 26 December 2026**
[Team coordination](team-coordination.md) · [Mode playbooks](studies/bot-tactics/playbooks.md) · [Try a hill decision](studies/bot-tactics/hill.html) · [Research and tests](studies/bot-tactics/README.md) · [Current controller](../game/practice_bot.gd)

## In the game

V2 combines a team state machine with a utility selector. Both offline practice and hosted matches use the same controllers. They produce normal pilot inputs and weapon requests. Difficulty still controls observation intervals, reaction, turn rate and aim error.

1. [The roster](../game/bot_roster.gd) collects reports before any pilot turns or acts. Each [team coordinator](../game/bot_coordinator.gd) assigns jobs, checks whether pilots can still take part and advances any scheduled push or retreat.
2. [Each pilot](../game/practice_bot.gd) keeps a sampled contact separate from its destination. A report can direct movement toward an entrance. Direct fire at a pilot requires personal contact and reaction time. A visible smoke double can draw the same response. A health-based finish requires the shooter's own hit readout.
3. [Tactic selection](../game/bot_tactics.gd) compares eligible choices from the mode's 20 states every 12 ticks and on interruptions. The current choice gets a small bonus while valid. A scheduled departure, handoff or forced ground route takes priority over a local preference. Inspect `tactics.state`, `bids`, `runner_up` and the final `intent` separately.
4. [Position selection](../game/bot_position.gd) compares nearby firing angles, cover, weapon distance and the target's apparent motion. A missed precision shot or return fire can prompt a move. Up to 12 observations of entrances inform a prediction that fades with time. A fresh match clears that history.
5. [Weapon choices and class state machines](bot-skills.md#weapon-choices-and-finite-state-machines) can change the next stance, facing, weapon or movement. Teammates share live scans, reserve placements and attack lanes, and [focus fire](team-coordination.md#focus-fire) on a marked pilot or a visible pilot wounded by a mine. A Rogue can use a scan to line up a ricochet while staying hidden.
6. [Flight control](../game/bot_flight.gd) checks clearance, momentum, the next surface and the cost of climbing. A dangerous fall can interrupt combat or equipment tracking. It can steer clear of a ceiling, use a Launch channel, Boost, Grapple, Glide, brake and land. A hammer carrier stays subject to the normal movement restrictions.

When a pilot stops making progress towards a waypoint, it can check both sides of the obstacle for a way around. It keeps steering towards the chosen corner as it turns. Under a wide roof, a pilot searching for an opening can continue past the point directly below its destination.

On Overcharge, pilots leaving the wind tunnel follow the maintenance incline and skirt the opening on their way back to the hub. Hammer carriers can walk the same route. A pilot with an assignment inside the tunnel stays below ground. Pilots trapped under the apron can leave through a side opening. See the [navigation checks](studies/bot-tactics/README.md#navigation-checks-on-25-december-2026).

In survival modes, when each team has one life left and radar is empty, a pilot out of contact for eight seconds can sweep both sides of the ring.

The sections below describe design goals and examples. The current implementation uses local collision checks, route landmarks and approximate arrival times. A global route search, learned play values, persistent personalities and exact forecasts of the outcome of a fight remain design ideas. See the [measured scope](studies/bot-tactics/README.md).

## Example

A player beats a Hacker twice by flying over the left ramp. On the third approach the Hacker has moved back from the crest. It watches the landing, where the player has fewer directions to dodge. Its teammate still covers the other ramp. The player can fool them by turning early. The Hacker will lose time checking the wrong exit.

That is the kind of intelligence to aim for. **Change the fight a bot chooses while keeping its aim imperfect.** A pilot should be able to explain what the bot noticed, what it tried to do and how to counter it.

## What changes with the mode

Each [playbook](studies/bot-tactics/playbooks.md) offers 20 tactical states. A state is a job that lasts until something observable changes. Flying, aiming and reloading can all happen during one job. The same flight controller serves every mode.

| Mode | What matters most | When to fly | When to stay low |
| --- | --- | --- | --- |
| King of the Hill | Gain uncontested seconds or deny enemy seconds | Beat an opponent to the circle or break a crossfire from above | The last holder must stay inside the scoring volume |
| Capture the Hammer | Complete a legal score or stop the next one | Fly ahead of a carrier to cover the *next* corner | Plan the trip home before pickup. The carrier loses flight |
| Deathmatch | Improve the expected kill difference | Join a teammate before a duel becomes a loss | A risky chase can give the other team the equalizer |
| Last Team Standing | Preserve the lead in effective lives | Escape across a gap to meet a returning ally | Spending health on a skyline crossing can cost the last return |
| Elimination | Win this round with one life, adapt over the series | Move behind an occupied firing lane when a teammate can cover the landing | A lone pilot can separate two attackers at a door |
| Team sandbox | Sustain varied, credible practice fights | Follow a pilot across levels or force a Reversal | Leave a protected spawn and offer a new approach |

Pursuit and Time Trial have [separate extension designs](studies/bot-tactics/extensions.md). [Lobby rules](../game/main.gd#L125) currently exclude bots from both. Explore stays solo and training keeps its scripted lessons.

## How the bot decides

Use a small **hierarchical state machine** for commitments and interruptions, **utility scoring** to compare legal choices, and **short movement sequences** to carry them out. Keep the existing weapon actions and player physics. A single state for every possible combination of role, weapon, tactic and movement would duplicate the same decisions across modes.

| Layer | Question | Output on Orbit |
| --- | --- | --- |
| Perception and memory | What could I know right now? | Our holder just fell. The last sighting was on the west ramp |
| Team plan | Which jobs must somebody cover? | The closest pilot must contest. A second pilot covers the west exit |
| Pilot tactic | Which job can I finish in time? | Enter the near edge before the enemy scores again |
| Position and route | Where can I fight from, and how do I get there? | Glide across the gap, descend inside the circle, face the ramp |
| Execution | What controls do I use this tick? | Steer, fold wings on approach, pre-aim, fire only after recognition |
| Review | Did my action work? | The hill is contested. Move behind cover inside it |

**Interruptions.** Inactive, dead and round-break pilots give no controls. A dangerous fall or imminent collision takes control of movement and aim immediately. It can cancel a shot. Ordinary combat can continue during a rotation when it leaves the route viable. A new threat, a score, a dropped hammer, a teammate's death or a blocked exit can invalidate the plan. Release the old job and firing position, cancel held actions safely, preserve actual equipment cooldowns and pick again. After recovery, reconsider the objective from the new position.

**Timing assumptions for the first prototype.** Check safety and steer at the simulation's 60 Hz. Retain the existing difficulty-specific perception and reaction delays. Compare tactics at 5 Hz and team assignments at 2 Hz, staggered across pilots, plus relevant events. Give a valid tactic 0.6 s to develop and require a challenger to lead by 0.08 on a unit scale. A missed deadline or invalid job bypasses both limits. Measure indecision and late reactions before tuning.

## How a team changes its mind

The [team coordinator](team-coordination.md) compares complete assignments, protects essential duties and decides when a shared play can start. It matches arrival times so a Glide and a ground push can put pressure on the same defenders together. A blocked route can change the plan for the whole team. [Try delaying the airborne pilot](studies/bot-tactics/teamwork.html).

A pilot's request for help can trigger [individual relief, a partial retreat or a full withdrawal](team-coordination.md#coordinated-retreats). A pilot who reaches cover may still be reloading. The outgoing defender checks that the replacement can actually protect the crossing before leaving.

- **Alone** — Choose a job a single pilot can finish. Never wait for an escort or assume someone else will contest.
- **Two pilots** — Pair a holder with a pilot covering the most dangerous entrance. Exchange jobs when the holder is hurt and cover overlaps.
- **Three or four** — Add a second angle, interception or a reserve according to evidence. Leave the other lane covered when two pilots chase the same threat. Release redundant jobs.

Share public objectives, intended jobs and the same sightings available to allies. Keep private hit feedback local. Human movement suggests intent but carries no promise. A human leaving the hill immediately reopens the holder job.

### Building a play from several jobs

Compose a short plan from the [numbered states](studies/bot-tactics/playbooks.md). Start from the desired result and work backward. Identify the necessary job, which teammate can make it possible and what observable event signals the handoff. Compare a direct attempt with a supported alternative. For a simultaneous push, [check that the effects overlap](team-coordination.md#synchronize-the-effect). For a relay, wait for the handoff. Keep the next decision open until the expected signal actually happens.

| Mode | One possible sequence | If the other team reads it |
| --- | --- | --- |
| Hill | H05 watches from above while H03 scores. As a dive begins, H06 covers the landing. H12 enters before the wounded holder exits | A low rush leaves no time to relieve. The nearest pilot switches to H07 immediately |
| Hammer | C02 draws attention east while C03 approaches west. On C05 pickup, the decoy flies ahead as C13 and checks the first corner | If nobody turns, cancel the steal and use C04 against the revealed defender |
| Deathmatch | D12 draws a pursuer past D07's covered crossing. The retreating pilot turns into D11 only after support can fire | If the pursuer stops short, keep the angle or use D13 to heal |
| Last Team Standing | L07 holds out until L08 brings back a partner. Switch to L09 while the attackers are still separated | When opponents withdraw together, take L14 if leading. Avoid a blind chase |
| Elimination | E05 shows a familiar opening. A second pilot takes E07 while the first rotates to form E06 | If the defender keeps both lanes covered, abandon the fake and use E01 to gather fresh evidence |
| Sandbox | S05 invites a chase, S07 keeps the pursuer visible, S06 punishes an overshoot | If the pursuer cuts ahead, take S18 behind cover when hurt or S20 to try another approach |

A successful play raises confidence in its timing on that route. A failed attempt should have a specific consequence. A blocked crossing invalidates that connection for the current approach. A missed shot lowers confidence in the shot. Only observed changes in enemy behaviour should change the route prediction.

### Recognizing a strategy

Keep several possible explanations for recent events. Count each **distinct approach** once. Record the observed entrance, altitude, timing relative to another pilot, outcome and confidence. Separate an individual habit from a coordinated team play. A single observation can justify checking a lane. Repeated independent evidence can justify moving a defender.

**Starting assumptions.** Give a confirmed approach one vote, halve its weight after 20 s, and add one prior vote to each plausible route. Ignoring decay for this example, with two routes and two fresh left approaches, the left estimate is 3/4. A right approach changes it to 3/5. These numbers are beliefs about the *next route*, never coordinates. Do not count a route as unused unless someone could observe it. Forget tactical positions on death. Retain only broad habits between Elimination rounds, discount them at the break and clear them after the series.

| Observation | Possible explanation | Response | What would change the read |
| --- | --- | --- | --- |
| Repeated high entries just as a ground pilot arrives | Coordinated hill dive | Keep a holder low and watch the landing | High pilot passes through twice without support |
| Two attackers draw defenders away before a hammer goes missing | Diversion | Keep one defender within return distance | Actual thief appears on the bait route |
| Same shooter fires from a ledge and returns after every miss | Repeated peek | Cover its exit from a second angle | A shot comes from a different height |
| A wounded rival keeps retreating through one doorway | A partner may cover it | Stop short and probe from the side | A fresh sighting puts that partner elsewhere |

**Fairness.** Read [team sightings](../game/team_match.gd#L580), revealed sensors, public match information, the pilot's own view and earned hit feedback. Apply smoke, occlusion, view limits, sighting expiry and spawn identity before reasoning. An incoming hit indicates direction. A missing hammer identifies a job. Neither grants a live enemy position. An unseen opponent could take several paths. A bot can pre-aim a doorway, but reacquisition still takes time. Never consult hidden health, exact cooldowns, future inputs or the real location of a lost target. Treat a plausible decoy as evidence until observations contradict it.

## When a kill is worth the detour

Compare complete alternatives such as **hold and shoot**, **rotate and cut off**, **pursue**, and **withdraw**. First discard actions the pilot cannot perform, routes it cannot clear, and actions that concede a certain loss when a timely alternative exists. Always include staying put when safe.

For each remaining choice, estimate the likely outcomes before the next decisive event. Weight those outcomes by the bot's confidence. Value changes relative to continuing the current plan.

| Mode | Value a successful action by | Charge the action for |
| --- | --- | --- |
| Hill | Friendly seconds gained plus enemy seconds denied | Uncovered time, travel and an exposed landing |
| Hammer | Increased chance of scoring or preventing a capture | Leaving the ring open, a lost return route or a bad throw |
| Deathmatch | Enemy deaths gained minus friendly deaths risked | A delayed trade or an isolated respawn |
| Last Team Standing | Change in effective life advantage | Giving away the last reserve or splitting before reinforcements arrive |
| Elimination | Chance the surviving team wins the round | An untradeable death or letting an outnumbered opponent isolate a duel |
| Sandbox | Chances for both pilots to react, exchange fire and move | Repetition, spawn pressure and dead time |

Use consistent units within a mode. A kill that opens the hill is worth the seconds it creates. Counting a second reward for that same kill would encourage needless chases. Convert expected values to a common scale within that decision for switching. Near a deadline, compare win, draw and loss before incremental benefits. Apply style preferences only to close choices. Log the runner-up and what would have made it win.

**Worked example.** With four seconds left and a one-point lead, the last holder sees a wounded opponent leave. If another opponent enters, a three-second chase might lose the lead. The holder watches the entrance from inside. With a teammate already inside, that same pilot can instead intercept an approaching threat. If the team trails by one, contesting alone cannot produce a win. The bot must also create enough uncontested time to score. [Try these choices](studies/bot-tactics/hill.html).

## How a weaker shot wins through position

**Estimate the shot the bot can actually make.** Start with seeded practice duels for each class, range, relative movement and difficulty. Estimate the chance of landing a useful hit before the target can get back behind cover. Update cautiously from confirmed hits and misses in comparable situations. Separate accuracy from reaction time. Repeated misses on crossing targets should make an exit, a landing or a shorter lane more attractive. Keep the original aim error, turn rate and weapon spread.

For example, a pilot crossing a gap may be visible for only 0.4 s. A Normal bot newly seeing that pilot needs at least 52 ticks to react. A fresh sniper shot is implausible. It can follow the flight visually, turn to the exit behind cover and wait. Losing sight still invokes the normal recognition rule. A previously identified target staying visible gives a different opportunity. See [reaction and aim](../game/practice_bot.gd#L6).

**Hold an angle as a sequence.**

1. Identify an entrance, the path beyond it and the expected height of a pilot arriving on foot or by Glide. Include overhead and rear threats.
2. Find a protected waiting spot, a firing spot and an escape. Check the pilot capsule, line of fire from the weapon, exposed head and torso, and other plausible enemy lanes. Discard a spot with a blocked shot or no timely retreat.
3. Pick the sightline that gives this weapon enough time to react and hit. Favor a narrow opening for a predictable entry, or a view down the length of a lane for a slower shooter. Avoid stacking teammates behind the same cover.
4. Pre-aim where a visible pilot is likely to be after the reaction delay. Keep still when it helps. Peek briefly to refresh evidence, then return to cover. Respect blind corners.
5. After a miss, reload or return fire, reconsider the peek. If the enemy has the angle, change height or side, or lure them into a teammate's lane. Leave when the job expires or another route becomes urgent.

| Pilot | Create an easier shot | Respond when countered |
| --- | --- | --- |
| Hacker | Watch a landing or the far end of a corridor from cover. Place a Beacon Round to clarify a contested fork | After a revealed sniper position, use a different elevation. Trade for shotgun and smoke against a close push |
| Operator | Place a Sentry over a second approach while grounded. Aim a rocket at a visible floor or wall near a likely landing, respecting splash risk | Switch to the minigun for a sustained lane. Guide a rocket only from safety because guidance immobilizes the pilot |
| Rogue | Hold a short blind corner, let the enemy commit, then close with Dash slash. Settle a revolver shot across a predictable exit | Guard on approach, take a side passage, or use a Ricochet Coin when direct aim is poor and a valid redirect is plausible |

Abilities, ammunition, friendly fire and class restrictions gate these choices. An aggressive Rogue can still be the only defender. A cautious Hacker can still be the fastest pilot to contest. The [class guide](bot-skills.md) describes current decisions, possible combinations and tests for all six skills.

## Choosing and executing flight

**Plan to a useful destination.** Start with [walks, gates and Launch channels](../game/district/site.gd), then add firing positions, ramps, ledges, safe landings, open air corridors and Grapple anchors. A race gate is a hint. Check every connection against actual solid geometry, including rails, props and water. Store directional connections and the speed, height, clearance and resources needed to enter and leave them. A drop may be one-way.

Compare a protected ground path, a low Glide, a high crossing and a mixed route where available. Estimate arrival time, time visible to likely threats, health spent, shot quality on arrival and whether there is an exit. Plan to the far landing even when the next steering point is close. Prefer a longer path through cover if the shorter crossing gives a known sniper a free shot. Prefer air if a ground detour misses the contest deadline.

**Fly through normal controls.** Use the [pilot model](../game/pilot.gd#L239) to predict a few short trajectories. Carry forward velocity, wing alignment, gravity, current view, turn limits and health. Sweep the full capsule along the best candidates. Execute the first part, observe the actual result and predict again. Budget expensive checks across pilots. Reuse stable paths and invalidate them after a collision, sudden velocity change or failed arrival.

- Trade height for speed in clear space, pull up before a turn, use Air brake when the exit would be overshot, and land with room to fight.
- The wings and weapon share one view. Facing a pursuer directly behind the pilot stalls the wings. Fold them to shoot back if there is room to fall. Otherwise keep facing the escape route.
- Estimate a safe number of Boosts using current HP, modifiers and the true cost of the next pulse. Account for delayed healing and the Terrain bonus. Protect an exit reserve when entering a risky fight. Do not assume future healing.
- A Power hammer carrier uses ground routes, super jumps, air strafing and wall movement. If stranded, evaluate a legal throw to score, hand off or save the hammer, then check that equipment has returned before attempting flight.

### Recovery from a fall

Predict the next reachable surface and whether the pilot can return to the job from there. A planned dive, tunnel or low race gate may be safe. Orbit's lower barrier can report ground contact while the pilot is still stranded.

| Condition | Immediate decision | Leave this step when |
| --- | --- | --- |
| Crossing will miss the lip | Stop aiming at the opponent, turn toward a reachable landing and use existing momentum | A safe approach is predicted or more height is needed |
| Losing height with too little forward speed | Compare an upward Boost, a clear anchor, a reachable wall and a Launch channel. Do this even with no enemy | The descent is arrested or the chosen route fails |
| Under a platform | Move out from under its footprint before climbing. Test headroom and lateral clearance | A climb corridor opens |
| On the lower barrier | Find a clear climb, spend safe Boosts one at a time, then transition to a controlled Glide | A reachable landing has an onward route |
| No safe climb available | Choose the least exposed reachable shelf, ground detour or anchor. Wait for healing only if allowed and safe | A new route becomes affordable or the world changes |
| Approach stable | Check the landing, braking room and exit. Re-evaluate the team job | The bot can continue along a safe route |

Measure progress toward an exit, including altitude and predicted arrival. Running in circles at the bottom is failure even if the pilot is moving quickly. Do not rescue by teleport, free thrust or privileged resets.

## Personality and difficulty

Give each pilot a stable preference for pressure, caution, support or vertical movement. Use the match seed so a trace can be replayed. Vary close decisions within that preference. A player should learn that one rival likes the high entry and still catch them changing their mind after it fails.

Keep basic flight safety at every difficulty. Easy commits to familiar routes and notices patterns late. Normal compares alternatives and covers for a teammate. Hard considers an extra counter and times a rotation with support. During evaluation, hold motor skill constant across old and new tactics. Measure the value of strategy before touching aim. See [the staged plan and acceptance checks](studies/bot-tactics/README.md#limits-and-next-check).
