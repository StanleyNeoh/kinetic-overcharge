# How bots coordinate a push and get out together

**Team controller and design goals · V2 2.2.2 · 26 December 2026**
[Walk through an Orbit retake](studies/bot-tactics/teamwork.html) · [Pilot decisions](bot-tactics.md) · [Mode playbooks](studies/bot-tactics/playbooks.md) · [Research and checks](studies/bot-tactics/README.md#team-coordination)

A Rogue starts a long Glide around the hill. An Operator waits behind the ramp until the Rogue can reach the far side, then steps out. Both threaten the defenders at once. If the Rogue gets knocked below the ramp, the Operator sees the attack has lost its second angle and backs off. A teammate watches the exit until the Operator is clear.

**The team agrees on an outcome, a time window and a way out. Each pilot still chooses its own controls.** The most important test is whether changing one teammate's situation changes another pilot's decision.

## What runs today

The lobby still supports **up to four pilots per side**. The [coordinator](../game/bot_coordinator.gd) reviews assignments every 30 ticks and responds to roster, objective and recovery changes. Readiness reports arrive every tick. Reports older than the 24-tick window or from a different order revision cannot authorize departure. [The roster](../game/bot_roster.gd) treats humans as observable allies. They never receive orders or promise future cover.

| Available bots | How duties change |
| --- | --- |
| One | Act independently. A solo pilot can carry, contest or intercept without waiting |
| Two | Pair movement with support. A nearby contact can trigger a timed air and ground split. In Hammer the second pilot can protect home, leaving the runner free to stop for a duel |
| Three or four | Keep essential duties covered and add a second attack angle, screening, relief or overwatch. A Hammer runner with a supporting attacker can keep moving while facing a defender |
| Five or more in the simulator | Divide bots into balanced groups of at most four. Five bots form groups of three and two. Nine form three groups of three. Groups share the objective and sightings. Each schedules its own movements |

Each group compares up to 24 complete assignments. A ready dome favours support, escort and relief. A ready Proximity Mine or Vaulting Cut favours interception and defense. A marksman can watch a lane. A wounded holder keeps the hill until someone is physically inside. A withdrawal needs a usable covering angle before the mover crosses. The guard checks the equipped weapon, range, splash near allies and opposing domes. A blocked path, loss of cover, casualty or timeout can cancel the handoff. Recovery removes a pilot from the available group until landing.

When a Hammer team has two living bots and is tied or behind in the last 30 seconds, the second pilot can leave home to support the runner. Losing the home hammer immediately brings back interception. A pair ahead on points keeps a defender.

### Focus fire

The [squad state machine](../game/bot_coordinator.gd) runs alongside the movement schedule. Its orders never restart a departure timer.

1. **Watch** for a teammate's confirmed Mark for Death or a visible pilot known to be wounded by a Proximity Mine. A planned shot alone gives no priority.
2. **Focus** on that life for at most 150 ticks (2.5 seconds). Each free observer favours the target when personally visible. A nearer threat can still win. The Hammer thief takes precedence. Cover, withdrawal, escort, interception and waiting orders remain binding.
3. **Reset** for 60 ticks after expiry or loss of the confirmed effect. A solo pilot, recovery, roster change or retreat can end the shared plan sooner.

The [loadout tests](../game/tests/bot_loadouts.gd) exercise target changes, the renewed reaction delay, live marks without a beacon, cover readiness and cancelled shots.

The following sections are the wider design. The current scheduler coordinates departures using approximate travel times. It does not guarantee overlapping fire or plan an entire match in advance. The [walkthrough](studies/bot-tactics/teamwork.html) illustrates the design. [Automated checks](studies/bot-tactics/README.md) exercise the controller itself.

## One plan per side

Give each side a coordinator on the host. It has no avatar, special vision or direct control of weapons. It picks one main play, reserves essential duties elsewhere and assigns the remaining pilots. A hammer defender can keep guarding home while two others try a steal. Solo pilots skip coordination.

A **play** specifies a goal, required and optional jobs, an entry condition, stages, deadlines, success evidence, a fallback and a place to regroup. A **job** assigns one pilot a responsibility for the current stage, such as covering a particular ramp until a teammate crosses. It draws on the existing [pilot states](studies/bot-tactics/playbooks.md). A bot can change from sprint to Glide without abandoning the job.

### How to choose a play

1. **Protect existing duties.** Account for the score, time, living pilots, reserved returns, possession and actual friendly presence. Keep the last scoring pilot in the hill if leaving would lose the lead. Reserve a legal return route for a carrier.
2. **Build alternatives.** Compare continuing, a direct attempt, a coordinated approach and a withdrawal. Vary the entrance, altitude, order and fallback. Generate alternatives from verified map connections. Reject plans that require the same pilot in two places, have no timely route or rely on unavailable equipment.
3. **Match pilots to responsibilities.** Each bot estimates arrival time, how long it can help, weapon readiness, risk and escape feasibility. For four pilots and four distinct jobs there are at most 24 full assignments per candidate. Compare complete assignments so the fastest pilot does not take a job another pilot could do while leaving an essential job vacant. Prefer keeping a working assignment, then break ties by stable slot.
4. **Value the whole outcome.** Use the [mode's scoring rules](bot-tactics.md#when-a-kill-is-worth-the-detour). Include the cost of waiting, an uncovered objective and failure on the return leg. Count the shared result once. Choose the simpler plan when a second route adds no meaningful advantage.
5. **Check what happened.** A delayed entry suggests a timing problem. Two pilots shot from the same window suggest a poor route split. A shot that missed after a good setup is evidence about aim. Change only the relevant part of the plan on the next attempt.

### What each pilot can promise

| Team | Coordination rule |
| --- | --- |
| One | Choose an independent route and exit. No waiting for fictional support |
| Two | One moves while the other covers. Exchange roles after a confirmed handoff |
| Three | Add a second attack angle or a pilot watching the exit, according to the biggest risk |
| Four | Use two pairs, or keep one pilot on the objective while three coordinate elsewhere |
| Human teammates | Count observable contributions already happening. Never require a human to acknowledge a job, wait for a cue, provide future cover or take a particular route |

A human inside the hill can let a bot rotate. A human flying over the hill cannot. If the human leaves, reopen the job immediately. A human rushing early offers an opportunity for support if a bot can arrive in time. Otherwise preserve the remaining route. Do not assume the human wants the whole team to follow.

## From preparation to handoff

| Stage | What the pilots do | Evidence needed to advance | When it goes wrong |
| --- | --- | --- | --- |
| Select | Assign essential jobs, fallback and exit coverage | Every essential job has a feasible owner | Remove optional work, pick a smaller play or act alone |
| Stage | Travel independently to safe starting positions | Required pilots report a usable route, arrival window and exit | Replace a delayed pilot or switch routes before the deadline |
| Commit | Schedule the first steps and recheck just before each departure | Effects can still overlap and the objective is still worth taking | Cancel departures that have become unsafe. Give pilots already moving a safe continuation |
| Engage | Apply pressure, enter, intercept or cover the predicted landing | Check actual entry, sightline, pickup or other intended effect | If the opening never appears, use the fallback |
| Consolidate | Transfer the objective to a holder, establish a second angle and free the outgoing pilot | Replacement has physically taken responsibility | Keep the original pilot if safe or enter the withdrawal procedure |
| Withdraw | Move in covered groups to a reachable fallback | Those moving are safe and the next cover is established | Reroute, split or escape independently if cover fails |
| Regroup | Check survivors, weapons, health, clock and enemy routes | A fresh plan beats continuing the retreat | Choose a smaller assignment when waiting costs the objective |

A play may end at any stage. A failed approach can switch immediately into withdrawal. A successful one normally proceeds from consolidation to a new hold. An enemy appearing in view alone does not cancel a push.

### Signals and stale orders

Use an internal team record. No voice chat, new network commands or human inputs are required. Each report carries the play revision, stage, job, stable pilot slot, spawn identity, simulation tick and expiry. A new assignment invalidates earlier acknowledgments.

| Signal | Meaning and consequence |
| --- | --- |
| Ready | I can enter the requested window with the needed view, equipment and exit. A pilot still climbing can report an estimate but cannot promise a shot through a wall |
| Delayed or blocked | My arrival changed or the action became impossible. Recalculate before releasing the other pilots |
| Cover set | I can protect the named crossing from the likely approach for the required time. Check line of fire, useful range, facing, ammunition, smoke and friendly clearance |
| Clear | I reached the stated safe side or broke the dangerous sightline. I may still be unable to provide cover |
| Taking over | I have actually replaced the holder or established the next firing angle. Release the outgoing pilot only for the duty I can cover |
| Abort or recover | Stop depending on me. Release my reservations and give immediate priority to collision avoidance or flight recovery |

**Prototype timing assumptions.** Use the [existing proposal's decision cadence](bot-tactics.md#how-the-bot-decides). Refresh readiness every 12 ticks and expire it after 24 ticks at 60 Hz. Check known invalidations each simulation tick. Death, changed possession, loss of the required angle, emergency recovery or an expired window cancel the relevant promise immediately. A held plan never survives a round reset. Every wait ends at the last useful departure or when the pilot loses safe cover, whichever comes first. For stages without a scoring deadline, start with a 2 s maximum wait after reaching cover. At expiry, take the best independent action or choose a different approach. Reissuing the same job cannot restart the wait.

**Repair the smallest part that failed.** Losing optional overwatch removes its expected protection. Continue only if the remaining plan still works. Losing a required holder reopens that job before any new chase. Replace just that pilot if the next one can take over in time. Otherwise change the play and cancel the old promises. Check the replacement's actual position before counting the job as filled.

### Host integration

In the [practice loop](../game/main.gd#L705) and [host loop](../game/main.gd#L897), gather filtered observations and capability reports for **all** active bots before generating controls. Resolve plans from that single snapshot, then let each pilot produce its usual command for [the roster simulation](../game/main.gd#L830). Evaluate actual results on the following snapshot. This prevents bot iteration order from deciding whose report was heard.

Use only public match information, legal team sightings and voluntary bot reports. Keep unearned enemy health, hidden positions, raw human inputs and private enemy cooldowns out of planning. Rechecking a promise cannot bypass perception or weapon reaction delays. Assigning a target lets a pilot watch its likely exit. It still has to see and recognize the target to shoot it. Leave scripted training and tutorial controls alone.

## Worked attack on Orbit

The enemy holds the [coupling table](studies/arena-plans/worlds/orbit.md). The team can afford a short setup. Check the actual geometry before choosing either ramp, a shoulder Launch channel or an airborne approach. These roles are examples. A different class can fill any job it can perform.

| Pilot | Preparation | During the attack | After entry |
| --- | --- | --- | --- |
| Operator | Find a protected view along the west ramp with a viable weapon | Pressure a visible defender or cover the exit. Avoid splash near allies | Watch a reinforcement lane or cover withdrawal |
| Ground Rogue | Stage near the scoring edge | Enter below the 8 m ceiling and contest | Hold inside until relieved |
| Airborne Rogue | Pick a clear approach from the other side and an alternate landing | Glide to threaten the defender's second angle | Land behind cover or leave by the planned exit |
| Hacker | Cover the exposed crossing from an offset position | Watch the likely defender rotation and signal if the exit becomes unsafe | Relieve the holder if feasible or protect the regroup route |

### Synchronize the effect

For every required job, estimate when its effect can first begin and the last useful time it can be sustained. Allow for turn time, movement, weapon preparation, recognition and uncertainty. Find a common interval long enough to matter. A ground attacker can wait behind cover. A fast airborne pilot may need to delay takeoff or choose another arc. Wings cannot hold a pilot stationary.

**Illustrative schedule.** The team has already staged. Times run from the first departure. The values are assumptions for a test. Actual travel and pressure durations still need measurement.

| Job | Start moving | Time to effect | Useful interval |
| --- | ---: | ---: | ---: |
| Airborne approach | 0.0 s | 2.0 s | 2.0–2.6 s |
| Operator pressure | 0.9 s | 0.8 s | 1.7–2.7 s |
| Ground entry | 1.4 s | 0.6 s | 2.0–3.0 s |

The shared interval is **2.0–2.6 s**. Start with 0.4 s of required overlap. The Hacker covers the exit throughout. The three departures create 0.6 s of joint pressure. Starting together could expose the ground pilot long before support arrives.

- **The Glide slips by 0.5 s before the ground pilot leaves.** The overlap shrinks to 0.2 s. Extend or retime the other jobs only if the clock, safe cover and actual weapon availability allow. Otherwise cancel the split and take the smaller supported entry.
- **The defender ignores the distraction.** Treat that entrance as guarded. The airborne pilot takes the alternate landing. The ground pilot waits only while it is useful or takes a covered contest.
- **Only one second remains to deny the point.** If the ground pilot can enter in 0.6 s, release that pilot immediately. The longer plan has already missed its deadline. Support the entry from the available angle.
- **A pilot falls under the ramp.** Revoke that pilot's job immediately. Recovery owns their movement and aim. The others reassess numbers and exit coverage. A recovered pilot requests a fresh assignment.

## Coordinated retreats

A withdrawal has a goal of its own. Get the exposed pilots clear, preserve the objective when possible and leave the team able to fight again. Decide **who needs to move** before asking the whole team to leave.

Compare how long the exposed pilot can plausibly stay effective with how long relief needs to reach them. Use observed incoming fire, lost cover, weapon availability and reachable exits. If a teammate needs 2 s to arrive and the current angle will be exposed in 1 s, seek a shorter handoff or a protected escape now. If relief is already inside the hill, rotate only the threatened pilot. Reconsider a failed push when fresh support arrives or the enemy moves. Do not immediately repeat it from the same exposed position.

| Situation | Call | Keep fighting where |
| --- | --- | --- |
| One pilot is hurt, out of ammunition or caught in a bad angle | Relieve that pilot | Keep the other jobs active |
| One side is exposed, but the team can still hold | Fold the exposed side back to a second angle | Keep a holder or carrier screen in place |
| An essential route or pair has collapsed and delay is affordable | Withdraw in two groups | Protect the crossing until everyone can leave |
| Both exits are under fire or the covering pilot is lost | Break contact by separate routes | Rejoin only at a newly verified safe point |
| Leaving would decide the match against us | Send the minimum viable contest or interception | Release only pilots who can still help in time. Flight safety always takes priority |

### Who moves first

Choose a fallback with cover from the likely threat, an approach each mover can actually use, a view of the next crossing and an onward exit. Name a second option outside the same firing lane. A retreat toward an unseen enemy, underneath a deck or onto an exposed skyline may be worse than holding. The Power hammer carrier needs a ground route.

1. **Assign movement and cover.** Move the carrier, wounded pilot or exposed pilot first. Give cover to the teammate with a usable angle, enough ammunition and an escape of their own. Separate the firing line from the escape route. Reserve separate landing spots.
2. **Establish cover.** Verify that the covering pilot can watch the pursuer's approach until the movers reach shelter. A pilot reloading, guiding a rocket, flying out of view or screened by smoke cannot promise that angle. No one must fire into empty space to count as cover.
3. **Move the first group.** Use a protected ground route or a short Glide toward the next corner. The covering pilots resist a tempting chase. A mover reports clear only after reaching actual protection.
4. **Transfer cover.** A capable mover turns back, checks the crossing and reports taking over. A wounded pilot still reloading may only report clear. In that case use another teammate, wait within the safe window or give the last pilot a protected independent exit.
5. **Bring the last group out.** Prior cover leaves after the handoff, or when everybody ahead is clear and their own route no longer needs protection. If their position is becoming fatal, they break away immediately and warn the others. Never strand a pilot to satisfy the sequence.
6. **Regroup or counter.** Confirm that the last pilot is clear, count available teammates, reload in turns and check the objective deadline. Counter a pursuer only if the retreating group is safe and a visible opponent has become isolated. Otherwise repair the formation and approach from another lane.

**Two-pilot example.** In Elimination, a Rogue has spent the dash and a Hacker can watch the doorway. The Rogue crosses behind the Hacker's sightline, breaks contact and reloads. The Hacker keeps watching. When the Rogue can cover the doorway with the revolver, the Hacker retreats. If an enemy blocks that view with smoke, both use short protected exits instead of assuming the handoff succeeded.

**Four-pilot example.** After a failed Hill retake, an injured ground Rogue and the airborne Rogue move to different sheltered positions. The Operator and Hacker watch separate approaches. The airborne Rogue lands, turns and covers the Operator's exit. The Operator moves first, then covers the Hacker if needed. The injured Rogue heals. The team reforms only if the score still allows another entry.

**Lost contact or blocked route.** If the pursuer disappears, maintain the exit watch only until the crossing is clear. If the fallback becomes unsafe, cancel that destination for everyone who has yet to cross. Pilots already sheltered stay there if they can. Give separated pilots independent exits and a new meeting point. Neither group waits for a dead, disconnected or recovering teammate.

## Multi-stage plays by mode

Each sequence uses the [existing state IDs](studies/bot-tactics/playbooks.md). The team supplies the timing and the handoffs. Start with these examples, then vary the positions, pilot assignments and timing to fit observed opponents.

| Mode | Set up and commit | Confirm and transition | Withdraw or adapt |
| --- | --- | --- | --- |
| King of the Hill | H20 splits the approach. H10 applies pressure while H07 enters low | Once the hill is contested, H08 clears the last rival. H03 holds and H04 watches the second entrance | H12 must enter before H13 departs. If a full retreat loses the lead, use H18. If behind, H19 must create scoring time |
| Capture the Hammer | C15 stays home. C02 draws attention. C03 crosses only on evidence of a gap | Confirm C05 pickup before converting the diversion into C13. C06 carries on foot and C14 covers the rear | The carrier moves first. If the ring locks, choose C11 or C12 and send a spare pilot to C16 or C18. A pass requires a reachable receiver. On a drop, C19 replaces the escort |
| Deathmatch | D07 holds a covered crossing. D12 draws a visible pursuer toward it | Only turn into D11 once the partner can fire. D02 closes a second angle | If the opponent stops short, do not chase. D13 heals while the partner covers. Swap cover for D14 and preserve a late lead with D18 |
| Last Team Standing | L05 protects L06. L07 waits safely for a reserved return, then L08 meets the returning pilot | Count actual bodies in support range before committing L09 against an isolated attacker | Fall back in pairs under L12. Preserve a lead with L14 or regroup quickly for L15 if behind. Recheck remaining returns at sudden death |
| Elimination | E05 shows a familiar opening while E07 watches the flank. Form E06 when the defender moves | E09 covers E08's peek. E10 trades only while the attacker remains exposed | E16 changes the losing angle. Use E12 when ahead or E20 for a favorable replay. With no returns, a lone survivor stops waiting for backup |
| Team sandbox | S16 joins an exchange. S17 shifts a crowded lane to a new height | S05 invites a chase and S07 watches for an opportunity to reverse with S06 | One pilot covers S18's reset. Give the next spawn space under S19 and vary the approach with S20 |

## Verification

The [pilot integration checks](../game/tests/bot_tactics.gd) exercise **cover, cross, take over, leave** with real movement. The [coordination checks](../game/tests/bot_coordination.gd) vary team size, timing and interruptions with synthetic reports. The [remaining evaluation cases](studies/bot-tactics/README.md#team-coordination) include human judgment of whether these plans are visible during play.
