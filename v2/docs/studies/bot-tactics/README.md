# How to evaluate tactical bots

**Controller checks and research · 28 December 2026** · [Design](../../bot-tactics.md) · [Team coordination](../../team-coordination.md) · [Playbooks](playbooks.md) · [Hill example](hill.html) · [Study index](../README.md)

## Question

Can V2 bots win more useful fights through positioning, coordinated flight and recognition of opposing strategies while retaining the same imperfect aim? The [current controller](../../bot-tactics.md) combines a [shared roster](../../../game/bot_roster.gd), [team coordinator](../../../game/bot_coordinator.gd), [pilot tactics](../../../game/bot_tactics.gd) and [weapon planners](../../bot-skills.md). Earlier tactical checks compared V2 2.0.1 at `0f6b3d1a21f7` with V2 2.0.2. The evidence below comes from automated play. Human evaluation is still open.

## Evidence

### Weapon and focus fire checks

Can a team exploit a confirmed opening across different loadouts while each pilot still has to see and recognize the opponent? The current weapon checks ran from the V2 2.2.2 working tree on Linux x86-64, Godot 4.8 Standard, headless at 60 simulation ticks per second.

**Research and plan.** [Guerrilla's multiplayer FPS research](https://www.guerrilla-games.com/read/a-hierarchically-layered-multiplayer-bot-system-for-a-first-person-shooter) separates team, group and individual decisions. [Browning and colleagues](https://www.cs.cmu.edu/~mmv/papers/05STP-IEEE.pdf) describe how coordinated plays can coexist with short-lived local opportunities. V2 already had scheduled departures, handoffs and mode tactics. The missing information was the equipped weapon and the difference between a requested effect and a confirmed one.

1. Read weapon properties from [host combat](../../../game/team_combat.gd). The original class checks could wait for a sniper charge on a marksman rifle or send shotgun controls to Mirage.
2. Keep local sequences in the [class planners](../../bot-skills.md#weapon-choices-and-finite-state-machines). Reserve contested targets or placements during preparation. Verify each follow-up against the actual lock, projectile, clone, vault or magazine.
3. Run [focus fire](../../team-coordination.md#focus-fire) independently of the movement schedule. Use a confirmed mark or a visible pilot known to be wounded by a mine as evidence. Preserve each pilot's perception, reaction, steering and aim settings.

**Controlled checks.** The [fixed firing lane](../../../game/tests/bot_loadouts.gd) passed 54 checks. Two observers switched to a marked pilot and resumed independent targeting after the focus window. A hidden mark updated radar without authorizing a direct shot. A mine dealt 70 damage to a grounded pilot and prompted focus fire. Other checks covered visibility, an interrupted lock, body switch, friendly splash, domes, fan cancellation and ordinary fire with abilities off. The [coordination fixture](../../../game/tests/bot_coordination.gd) passed 3,114 checks. The [Rogue fixture](../../../game/tests/bot_rogue.gd) passed 53 checks, including choosing an open flank, saving room to brake and hitting a target during the vault.

**Match method.** Use `--loadouts` with [the scrimmage fixture](../../../game/tests/bot_modes.gd) to apply the launch equipment policy. These are Normal bots with a rotating class lineup, one short match per map and mode. The short fixture allows 30 seconds for most modes and 60 seconds for Hammer. Elimination covers one round. The [record definitions](schema.md) distinguish events, victims and pilot ticks. A focus order alone says nothing about simultaneous hits.

All 60 short 2v2 matches across ten arenas and all 12 short 4v4 matches on Overcharge and Velocity passed their mode checks. The following counts combine both teams.

| Sample | Marks | Mirages | Switches | Mines | Detonations | Domes | Vaults | Catches | Strikes | Flashes | Afterimages | Matches with focus orders |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2v2 | 99 | 50 | 4 | 169 | 43 | 86 | 17 | 3 | 69 | 91 | 23 | 47 of 60 |
| 4v4 | 29 | 23 | 2 | 57 | 13 | 29 | 11 | 2 | 25 | 38 | 15 | 11 of 12 |

**Interpreting the sample.** A detonation can miss. A successful catch can go unspent. These counts show that bots used the mechanics and leave the question of human counterplay open. The ten short 2v2 Hammer games produced 34 pickups and three captures. The two short 4v4 games produced eight pickups and one capture.

**Earlier Hammer checks.** Two separate ten-minute 2v2 matches produced 24 pickups each. Overcharge ended 0–1 with the first capture at 31.45 seconds. Velocity ended 0–2 with the first capture at 73.03 seconds. These results demonstrate completed returns under pressure. They do not establish a win-rate improvement or how the bots feel to human opponents.

### Navigation checks on 25 December 2026

The [navigation test](../../../game/tests/bot_navigation.gd) runs one pilot at a time against arena collisions with an idle rival out of reach. The controller at `110a01d` failed to reach the hill from the Overcharge wind tunnel crossover on all three difficulties. A hammer carrier was still underground after 1,800 ticks. The old route aimed for a point under solid decking.

With the maintenance incline route, all 26 checks passed in Godot 4.8 at 60 Hz. From the crossover, Easy, Normal and Hard reached the surface on tick 308 (5.1 s) and scored on tick 918 (15.3 s). The Normal carrier scored on tick 1,341 without flight or tools. A separate order kept the pilot underground. From behind the blocks along the tunnel wall, the pilot reached the surface on ticks 793 and 1,085.

Other starts cover both ducts, the apron, freight stacks, the lower stop on Vertigo, a passage on Velocity, the waterline and ship on Undertow, and the ramps on Neon District. A synthetic roof tests travel beyond the controller's 70 m search range. These scenarios check specific routes. The short matches below check team outcomes and can pass even if an individual pilot stalls.

### Controller checks on 24 December 2026

Windows x64, AMD Ryzen 7 4800H, Godot 4.8 Standard, headless at a fixed 60 Hz with an isolated test profile. The earlier controller lost both reference drops on Orbit. It could track equipment before considering flight and used the same goal for navigation and enemy motion estimates. The candidate separates these decisions and gives recovery priority on either path.

- [Flight](../../../game/tests/bot_flight.gd) passed 88 checks. From the airborne start the first hill point took 208, 289 and 271 ticks on Easy, Normal and Hard respectively. From the lower barrier it took 339, 328 and 323 ticks. Both starts also led to a landing in the other five modes on Normal. From the same Orbit berth the air pilot scored in 286 ticks with 179 ticks of Glide. The ground pilot scored in 329 ticks without deploying wings.
- [Positioning](../../../game/tests/bot_position.gd) passed 61 checks including changes of approach, missed precision shots, smoke, teammate clearance and the scoring boundary.
- [Team planning](../../../game/tests/bot_coordination.gd) passed 3,111 checks with synthetic reports for 1–16, 24 and 40 pilots. The playable cap remains four per side. The larger cases exercise job allocation and scheduling only.
- [Integrated tactics](../../../game/tests/bot_tactics.gd) passed 274 checks. Constructed situations cover selection and interruption of all 120 choices. Additional checks exercise actual air and ground departures, a covered retreat, a legal hammer pass and score, and a human taking or leaving the hill. A human carrier gets an escort while the ring is open. A lock redirects the only available bot to interception.
- [Eight-pilot timing](../../../game/tests/arena_audit.gd) sampled 1,200 ticks after 120 warm-up ticks. In one run, decision time in milliseconds at median, p95 and p99 changed from 0.282 / 0.534 / 0.738 to 0.908 / 1.945 / 2.871. Total time including simulation and one view changed from 1.845 / 3.070 / 4.008 to 2.669 / 4.604 / 5.986. These are local samples with different fight trajectories. They exclude rendering and network transport.

### Short matches before class planning

[Bot modes](../../../game/tests/bot_modes.gd) used Normal pilots with seeds assigned by slot starting at zero. Class rotation varies with map, pair and side. Each mode ran once per map in 2v2 on all ten maps and in 4v4 on Overcharge and Velocity. The runs stop after 30 seconds, after 60 seconds in Hammer, or at the first result or round break. All 72 scrimmages passed the existing mode checks. The table shows the 2v2 runs only. Each row combines ten maps.

| Mode | Distinct local choices out of 20 | Wing ticks / living pilot ticks | Wing share |
| --- | ---: | ---: | ---: |
| Team sandbox | 16 | 14,907 / 61,139 | 24.4% |
| Last Team Standing | 15 | 16,097 / 48,104 | 33.5% |
| Elimination | 12 | 8,564 / 17,976 | 47.6% |
| Capture the Hammer | 12 | 42,413 / 131,446 | 32.3% |
| Deathmatch | 16 | 14,568 / 60,359 | 24.1% |
| King of the Hill | 16 | 11,272 / 58,707 | 19.2% |

The earlier exploratory 2v2 sample had about 7% wing time on Hill and 27% on Deathmatch. The revised controller flew on every map in both modes. Flight time includes recovery. Neither flight time nor a selected tactic proves a successful play. All Hammer samples produced a pickup, but eight of ten 2v2 samples and one of two 4v4 samples ended scoreless. Turning pickups into captures against defenders remains a useful tuning target. These short runs cannot establish win rates, fairness or perceived intelligence.

### Class ability checks

The [class planners](../../bot-skills.md) were added after the tactical controller at `eb533a6`. The same Windows setup and timing rules apply. These checks exercise the host combat simulation. The Rogue and shared skill results below reflect the V2 coin timing and damage tested on 25 December 2026.

- [Hacker](../../../game/tests/bot_hacker.gd) passed 56 checks, including pre-placement on Overcharge, coverage through a wall, recall, an exposed direct hit, separate decoy and escape headings, and rejecting smoke across friendly lanes.
- [Operator](../../../game/tests/bot_operator.gd) passed 52 checks. A gun placed behind cover fired across an entrance while the holder kept scoring. Other cases cover retrieval, reload, mobile deployment and breaking a lock when a teammate enters the shot.
- [Rogue](../../../game/tests/bot_rogue.gd) passed 39 checks. A clear throw and a banked throw each spent a spare coin on tick 72 and hit a 100 HP target from cover on tick 110, leaving 10 HP. An evasive pair of dashes changed direction by about 73° on ticks 85 and 103. An unsafe downhill exit was rejected.
- [Shared skills](../../../game/tests/bot_skills.gd) passed 74 checks. The Rogue scored a ricochet crit for 90 damage on a hidden target revealed by a teammate's beacon while the direct shot stayed blocked. Moving the hidden owner of a visible double preserved inputs. The tests also cover stable placement priority, interrupted setups, a role change, a new life and escaping beneath the Overcharge ramp.
- The [offline match](../../../game/tests/practice.gd) exposed a stalled pilot under that ramp. Steering toward the side opening restored play and all 43 checks passed. [Integration](../../../game/tests/integration.gd) passed 4,307 checks.

The 60 short 2v2 and 12 short 4v4 samples all passed the mode checks after class planning. Counts below are observations of [actual combat events](schema.md) for both teams combined. They measure use. Confirm damage and scoring separately. For example, a spent missile can miss and a coin can refund a round without damaging a pilot.

| Sample | Smoke | Beacons | Sentries | Sentry rounds | Missiles | Dashes | Coins | Refunds |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| All 60 short 2v2 matches | 45 | 86 | 26 | 286 | 139 | 154 | 122 | 48 |
| Hill subset of 10 short 2v2 matches | 8 | 21 | 9 | 98 | 37 | 31 | 21 | 13 |
| All 12 short 4v4 matches | 8 | 48 | 25 | 295 | 70 | 42 | 55 | 13 |
| Hill subset of two short 4v4 matches | 4 | 11 | 5 | 87 | 13 | 5 | 9 | 3 |

**Hammer remains difficult.** Every short match in this mode had a pickup. All ten 2v2 samples ended scoreless, compared with eight previously. One of the two 4v4 samples had a capture. The mode test requires a pickup. A pass therefore gives little information about the ability to get home under pressure.

The separate `--full-hammer` run allows ten minutes or three captures. The remaining time affects tactical choices, so these are fresh games. The first score times are elapsed simulation ticks divided by 60. Scores are listed in team order.

| Map | Players | Pickups | First capture | Final score | Duration |
| --- | --- | ---: | ---: | ---: | ---: |
| Overcharge | 2v2 | 10 | 67.4 s | 0–3 | 317.4 s |
| Velocity | 2v2 | 4 | 61.5 s | 3–0 | 112.4 s |
| Overcharge | 4v4 | 48 | 369.8 s | 1–1 | 600 s |
| Velocity | 4v4 | 10 | 23.3 s | 2–3 | 130.6 s |

All four longer games produced captures. The contrast between the two 4v4 matches warrants investigating how teams protect the return route on Overcharge. Each result comes from one lineup per map and team size.

The eight-pilot audit with class planners measured 1.022 / 1.586 / 1.916 ms for decisions and 2.448 / 3.503 / 4.063 ms total at median, p95 and p99. As in the earlier audit, the simulated encounters differ. The sample measures local cost. It cannot establish a speedup.

### Reproduction

Use the [Linux](../../../../docs/agents/godot-linux.md) or [Windows setup](../../../../docs/agents/godot-windows.md) and an [isolated profile](../../../game/README.md#verify) from the repository root. Check exit status, the completion line and script errors for every command. The [output schema](schema.md) defines all four scrimmage record types. Keep each run in a separate log under `build/`. Omit `--loadouts` to run the earlier class-only fixture.

```powershell
foreach ($test in 'bot_coordination','bot_position','bot_flight','bot_navigation','bot_tactics','bot_identity','bot_objective','bot_hacker','bot_operator','bot_rogue','bot_skills','bot_loadouts','arena_audit') {
    & $godot --path v2/game --headless --fixed-fps 60 --script "res://tests/$test.gd"
    if ($LASTEXITCODE) { throw "$test failed" }
}
& $godot --path v2/game --headless --fixed-fps 60 --script res://tests/bot_modes.gd -- --loadouts --all --tactics --skills
& $godot --path v2/game --headless --fixed-fps 60 --script res://tests/bot_modes.gd -- --loadouts --full-teams --tactics --skills
& $godot --path v2/game --headless --fixed-fps 60 --script res://tests/bot_modes.gd -- --loadouts --full-hammer --tactics --skills
& $godot --path v2/game --headless --fixed-fps 60 --script res://tests/bot_modes.gd -- --loadouts --full-teams --full-hammer --tactics --skills
```

### External research and design implications

| Source | Relevant result or technique | Proposed use and limit |
| --- | --- | --- |
| [Tim Verweij, A Hierarchically-Layered Multiplayer Bot System for a First-Person Shooter](https://www.guerrilla-games.com/read/a-hierarchically-layered-multiplayer-bot-system-for-a-first-person-shooter) | Guerrilla describes a hierarchy coordinating teams, groups and individuals, evaluated in one mode | With up to four V2 pilots per side, use a shared list of jobs and local decisions. Test whether a second layer earns its cost |
| [Browning et al., Skills, tactics and plays for multi-robot control](https://www.cs.cmu.edu/~mmv/papers/05STP-IEEE.pdf#page=19) | Team plays specify roles, related changes of task and termination conditions in robot soccer | Use explicit handoffs and timeouts. V2 pilots already in flight need a safe route even if the team cancels a play |
| [Tobias Karlsson, Squad Coordination in Days Gone](https://www.gameaipro.com/GameAIProOnlineEdition2021/GameAIProOnlineEdition2021_Chapter12_Squad_Coordination_in_Days_Gone.pdf#page=8) | Section 6.3 describes groups moving to cover in turns while others protect them | Verify the next covering angle before releasing the previous one. In V2, threats may also arrive above or behind the team |
| [Guerrilla, Dynamic Procedural Tactics](https://www.guerrilla-games.com/read/killzones-ai-dynamic-procedural-tactics) and [position evaluation paper](https://cse.unl.edu/~choueiry/Documents/straatman_remco_killzone_ai.pdf#page=5) | Combine map facts with changing threats, filter occupied positions and verify the best candidate | Test covered waiting, firing and escape positions as a group. V2 also needs clearance above and below |
| [Mike Lewis, Choosing Effective Utility-Based Considerations](https://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter13_Choosing_Effective_Utility-Based_Considerations.pdf#page=2) | Response curves map raw inputs into comparable scores | Model the sharp decline in shot opportunity when exposure is shorter than recognition. Keep match outcomes and illegal actions explicit |
| [Craig Reynolds, Steering Behaviors for Autonomous Characters](https://www.red3d.com/cwr/steer/gdc99/) | Predictive pursuit, offset approaches and projected path following | Test interception and fly-bys. Use V2's actual Glide model for feasibility because gravity, alignment and turn authority matter |
| [Dereszynski et al., Learning Probabilistic Behavior Models in Real-Time Strategy Games](https://ojs.aaai.org/index.php/AIIDE/article/download/12433/12292/15961) | Sequences of observations can support uncertain forecasts of opponent behaviour in a strategy game | Test a simpler, per-match route estimate against opponents that change plans. Its value for V2 remains a hypothesis |
| [Google DeepMind, Capture the Flag](https://deepmind.google/blog/capture-the-flag-the-emergence-of-complex-cooperative-agents/) | Agents showed teammate following and base defense. Delayed agents still performed well with tagging rates comparable to humans | Measure objective actions and cooperation separately from shooting. These findings came from a learned system in a different game |
| [Durst et al., Learning to Move Like Professional Counter-Strike Players](https://research.nvidia.com/publication/2024-09_learning-move-professional-counter-strike-players) | Evaluated movement with player judgments and match statistics, including locations and lifetimes | Compare player-rated intent, landing patterns, time alive and where fights happen. Ground movement data cannot establish good flight |
| [Wetzel and Anderson, Player Perception of AI Opponents](https://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter04_Player_Perception_of_AI_Opponents.pdf) | Discuss how visible mistakes influence a player's impression of intelligence | Count conspicuous failures such as circling below a deck, even if teammates win |

## Findings

A common movement controller recovered from both reference falls. Reaching a chosen angle still depends on nearby terrain, movement resources and enemy pressure. Keep the existing host simulation and the pilot's single view direction. Team coordination should produce visibly different jobs. A player should be able to recognize a bait, a flank and a relief without a debug overlay.

Start with hand-authored tactics and measurable outcomes. A flat state machine spreads exceptions across many transitions. A full learned controller would need representative V2 play data and independent fairness tests. Selective learning can come later if recorded play reveals systematic errors in route choice or shot estimates.

## Limits and next check

The research informs design. It does not establish the best V2 tuning, how often pilots should fly or whether players will enjoy the result. The following evaluation plan retains broader acceptance criteria. The controller checks above identify which parts have run.

| Stage | Proposed change | Evidence needed before expansion |
| --- | --- | --- |
| 1. Establish a baseline | In [V2 tests](../../../game/tests/), capture current inputs and results through [step_roster](../../../game/main.gd#L830). Preserve the existing difficulty parameters | Reproduce the Orbit cases below. Replay a seed twice and compare decisions. Preserve [identity and respawn checks](../../../game/tests/bot_identity.gd) |
| 2. Recover reliably | Add a movement safety check to every active command, ahead of equipment tracking and combat | Recover both reference drops on all three levels with normal controls. No fatal paid Boosts, illegal carrier inputs, false emergency on a planned dive or repeated climb into a ceiling |
| 3. Prove one tactical loop | Build hill entry, anchor, second angle, relief, landing interception and late contest on Orbit. Compare with Overcharge's enclosed hub | Reverse the plan when ally presence or time changes. A scoring pilot stays within the height limit. Exercise both beneficial flight and deliberate ground movement |
| 4a. Coordinate a pair | Separate observation, job, route and aim data. Implement [cover transfer](../../team-coordination.md#who-moves-first) in a two-pilot retreat | A delayed replacement delays the outgoing pilot only while it is safe. An interrupted handoff cancels cleanly |
| 4b. Coordinate a team | Schedule an Orbit retake, then interrupt the play after the first pilot launches. Compare the same individual tactics with coordination enabled and disabled | See [team coordination](#team-coordination). Both sides can act independently. Human teammates can take a job without explicit commands |
| 5. Expand by mode | Complete Hill, then Hammer, Deathmatch, Last Team Standing, Elimination and sandbox. Reuse movement and combat actions | Every proposed state has a reachable entry, exit and interruption test. Verify one through four pilots per team, including asymmetric rosters and humans |
| 6. Test adaptation and style | Enable route estimates and stable pilot preferences. Compare with the same controller with prediction disabled | Better interception against repetition, abandonment of bad predictions after a switch, no privileged tracking and no collapse to one route |
| 7. Validate and tune | Sweep all ten arenas and run blind human sessions | Report failures by map, class, mode and difficulty. Require acceptable host timing and player evidence of improvement before changing defaults |

### First experiment on Orbit

Use [Windows headless setup](../../../../docs/agents/godot-windows.md) with an isolated profile, Godot 4.8 Standard and a fixed 60 Hz simulation. Start King of the Hill with a full-health Rogue and an idle opponent far from sight. Run each difficulty. Coordinates are metres in world X, Y, Z and velocities are metres per second. These specifications came from exploratory probes. The flight checks above exercise both starts. The fixed control sequences below establish physical reachability.

1. Start airborne between the ramps at `(0, 5, 62)` with velocity `(0, -6, 0)`. Observe six seconds. Success requires a valid hill point without touching the lower barrier. Compare with a control input of one upward Boost at 55° toward negative Z, then forward Glide with level pitch.
2. Start grounded at `(0, -97.1, 62)` at rest. Observe twelve seconds. Require leaving the barrier, returning to the playable deck and scoring. A control can spend four upward Boosts at ticks 0, 4, 8 and 12 at 89° pitch, open wings level at tick 130, descend toward the hill at tick 170 and land. Use controls only to verify reachability. The bot must solve the situation from observations.
3. Mirror the drop, vary horizontal momentum, add a blocked ascent, reduce HP below the next paid Boost cost and repeat with a visible enemy. Include a legitimate below-deck flight, permanent wings and a carrier in Hammer. Where the destination is unreachable, require a safe fallback and a recorded reason. Repeat recovery cases in the other bot modes without requiring a hill score.

### How to tell whether the tactics work

Run the candidate and baseline on identical starting positions, class combinations, perception delays and seeded aim errors. Swap sides and hold back fresh seeds. Start with 20 paired seeds per case. Separate 1v1, 2v2 and 4v4. Include mixed human and bot tests before acceptance. Report raw counts and paired differences with uncertainty across matches. Never count adjacent ticks as independent matches.

- **Fairness** — Move a hidden opponent to two different places while all observable inputs remain identical. The bot must issue identical commands until fresh evidence. Repeat with smoke, expired contacts, an unseen sensor, respawn and a decoy. Check reactions from first legal contact.
- **Strategy recognition** — Repeat a lane three times, switch twice, then randomize. Compare lane predictions and successful intercepts against a bot with no history. One human bait should not pull the entire team off the objective.
- **Flight** — Record reachable recoveries, time to regain a useful route, paid HP, collisions, missed approaches and useful arrival time. Measure wing deployment as a share of living ticks, split by travel, combat and recovery. A longer Glide is useful only if it improves a decision.
- **Aim and position** — Force identical target trajectories to check unchanged motor error and reaction. In free play measure how often a bot sees one enemy while exposed to several, gets the first useful shot, repeats a punished peek or leaves cover without an exit. Better shot selection may raise accuracy legitimately.
- **Objectives** — Count uncontested and denied seconds, uncovered departures, captures, denied scores, successful returns, kill differential, wasted lives and round outcomes. In sandbox check repeated spawn pressure, encounter variety and dead time. Compare outcomes with the same weapon settings.
- **Cost** — Extend [arena audit](../../../game/tests/arena_audit.gd) with median, p95 and p99 time per host tick for all eight pilots, geometry queries and route rebuilds. Compare with baseline on the same hardware. Defer low-priority searches before compromising safety checks.
- **Human judgment** — Randomize unlabeled A/B matches with identical aim settings. Ask what the opponent was trying to do, which action made it apparent, whether it felt fair and how the player countered it. Record failures and uncertainty using the [playtest format](../../../../docs/agents/schemas/playtest.md).

For each failed case retain the build, seed, starting facts, job, current and alternate tactic, predicted route, switch reason, controls and observed result. Keep exploratory logs under `build/`. Define a [local data schema](../../../../docs/agents/schemas/data.md) when introducing recurring measurement files.

### Team coordination

Use [the proposed team plays](../../team-coordination.md) and the [timing walkthrough](teamwork.html) as specifications. These cases include longer-term goals beyond the automated checks above. The walkthrough illustrates decisions without running the game.

**First check.** In two otherwise identical runs, delay the replacement's reload in only one. The covering pilot should leave later in that run if its own position stays safe. Then block the replacement's line of sight after it signals readiness. The covering pilot should cancel the handoff before stepping out. Watching both bots withdraw together once would not establish that either responded to the other.

| Case | Change one condition | Expected observable result |
| --- | --- | --- |
| Pair under pressure | Mover reaches cover while still reloading | They report clear. The original pilot continues covering until valid relief, independent safe exit or emergency |
| Broken handoff | Add smoke, loss of ammunition or a blocked crossing | Retract the cover promise. Choose a different angle, alternate exit or emergency separation |
| Trapped rear pilot | Make the original angle untenable before relief | That pilot leaves immediately. Remaining pilots route independently without waiting for a false handoff |
| Split timing | Increase airborne time by 0.5 s in the worked attack with all other windows fixed | The available overlap falls from 0.6 s to 0.2 s. Retime if safe or cancel the unsupported commitment |
| False opening | Keep the visible defender facing the actual entrance through the distraction | The flanker checks for evidence of an opening and takes the alternate landing if absent |
| Late contest | Leave one second to contest with a reachable ground entry | The ground pilot skips staging. A pilot above 8 m cannot take over the hill |
| Aerial recovery | Knock the airborne pilot under the ramp after takeoff | Cancel reliance on the missing angle. Recovery has immediate control. A returning pilot joins only a current job |
| Stale report | Kill, respawn, disconnect, change team or reset the round after readiness | Old reports cannot start a push or release a defender. Stable slot reuse alone never restores a promise |
| Human improvisation | Human unexpectedly takes the hill, leaves or attacks early | Fill the uncovered need without requiring a human signal or reading future commands |
| Hammer escape | Change from a clear return to a locked ring, then drop the hammer | Reassign the recovery job and preserve an escort when numbers allow. No carrier flight, Boost or Grapple |
| Smaller team | Remove one optional pilot, then a required one | Continue if every essential responsibility remains feasible. Otherwise simplify. A solo survivor never waits for a partner |
| Fairness and ordering | Reverse roster iteration, then move an unseen rival with all legal inputs unchanged | The same seeded assignments, departure decisions and controls should result |

For each matched run compare the **actual** time windows for useful pressure and objective entry, time exposed without cover during a planned crossing, abandoned jobs, pilots left behind, and the mode outcome. Report successful handoffs per attempted handoff. Separate forced independent escapes from avoidable failures. A bot turning toward a wall or firing after the crossing has ended earns no cover credit. Evaluate missed or late signals from simulation ticks, independently of rendering.

In blind playtests ask the player which pilot drew attention, which one made the decisive move, when the team changed its mind and whether they found a way to disrupt it. Compare against the same pilots, routes and aim with shared scheduling disabled. A polished pattern that opponents can exploit in exactly the same way every time needs further work.
