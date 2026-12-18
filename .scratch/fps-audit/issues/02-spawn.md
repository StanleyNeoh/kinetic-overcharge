# 02 · Remove immediate lethal sightlines at team spawns

Status: ready-for-agent
Claimed by: Codex (spawn)
Resolution: Closed

P0 · Measured

## Evidence and player impact

Controlled Rogue aim at the opposing spawn killed a full-health target on tick one in both directions on all ten team maps. Sampled eye-height rays were open across all 16 pairs per map. Fixed spawn coordinates repeat on respawn. A predictable angle rewards pre-aim and punishes loading or choosing a class.

[Evidence](../probes/balance.gd) · [team_match.gd:128](../../../game/team_match.gd#L128) · [team_combat.gd:548](../../../game/team_combat.gd#L548)

## Proposed change

Give each team at least two covered exits and map-specific safe starts. Score respawns by exposure, recent deaths, hostile travel time and teammate proximity. If using protection, indicate its expiry and cancel it on offensive action. Keep flag bases reachable.

## Acceptance test

Re-run the two actual lethal shots and all lane rays per arena. Verify no first-tick kill and no immobile spawn trap in 1v1 or 4v4. Compare time to first cover, center and objective from both teams with Boost and grapple.

## Comments
2026-12-17 — Linux baseline 20261217T180605Z-379520 confirmed all 20 directed lethal starts. Reproduce real shots, all occupied lanes, jump and flank routes, and removal outside team modes.

2026-12-17 — Added mirrored, jumpable 2.4 m cover six metres ahead of each team base on the common launch decks. Both shoulders remain walkable. Bots jump on approach. Cover follows the host phase and replicated state, including spectators, and clears for Pursuit, trials and offline transitions. Returning pilots prefer unoccupied deck slots away from their last death, visible enemies and imminent approaches. Custom practice spawns take precedence. No immunity or damage changes.

Linux evidence under build/overnight, Godot 4.8. The original team_spawn.XlIh4v2v had 20 lethal shots, 160 open lanes and 30 failed exits on disabled victims. With cover, team_spawn.W1h31AOX passed these checks but all 20 added camper checks failed. Explicit vector types fixed the subsequent GDScript compile error. The scorer passed team_spawn.uHaU0Ln9, and team_rules.E73idArK passed 438 checks. The unchanged balance probe 20261217T181026Z-383204 reported zero lethal starts out of 20.

The expanded game/tests/team_spawn.gd passed in team_spawn.pEIlloBf. All 160 occupied opposing pairs blocked, all 300 flank and jump traversals in 1v1 and 4v4 passed, all 20 camper checks passed, and Pursuit lanes reopened. On each side of each map, the Boost launch cleared the deck in 52 ticks and grapple plus jump in 86. From the final 11 m approach, flag pickup took 75–77 ticks on nine arenas and 149 on low-gravity Orbit, equal on opposite sides.

Keep open for full route timing to center and objectives, sustained crossfire against coordinated campers, rendered visibility and remote pilot checks. The terminal approach and individual traversal tests do not establish full match fairness or simultaneous 4v4 movement.

2026-12-18 — The new [spawn_routes.gd](../../../game/tests/spawn_routes.gd) test uses the host roster step with simultaneous mirrored CTF starts at slots 4 and 5. Recorded below are ticks at the last metre before the cover plane, crossing z = 0 and taking the opposing flag. Overcharge takes a path around the hub. These are reproducible routes, not fastest times. See [FPS 24](24-orbit-hoop.md) for the Orbit correction.

| Maps | Boost | Grapple and reel |
| --- | --- | --- |
| Overcharge | 38 / 311 / 699 | 20 / 351 / 741 and 739 |
| Vertigo, Velocity, Undertow, Neon District | 38 / 275 / 635 | 20 / 298 / 704 |
| Freefall, Rift, Reactor, Avalanche | 38 / 274 / 631 | 20 / 296 / 701 |
| Orbit | 38 / 260 / 701 | 20 / 369 and 370 / 874 |

The 4v4 test forces four simultaneous reserve returns on each side of each map. Four Rogues aim at assigned heads from opposite ends of the forward lip or from the rear deck. They fire on ticks 1, 49 and 97. In build/followup/spawn_routes.Xhl6W3u5 front attacks allowed all 80 departures. Rear attacks damaged or killed 50 of 80 on the first volley and prevented every departure. A separate test accounting error counted shots accumulated in earlier matches. The check now measures changes in each shooter's sequence.

When every free standard slot is exposed, _deck_spawn now also checks positions at |z| = 88.75 behind the opposite face of the wall. Only a covered fallback is eligible. Opening starts and custom practice positions are unchanged. In spawn_routes.3TokvHOz, 40 routes and 40 waves passed. All 160 reserves took no first-volley damage and crossed |z| = 85 alive within 120 ticks. The shooters fired 480 shots. This checks departure, not survival after leaving cover. Attackers stayed in place. Teams occupying both faces at once can still deny cover.

Also passed on Linux with Godot 4.8 and isolated XDG profiles under build/followup — team_spawn.AiH599LB, team_rules.m6wZRegz, bot_route.lbmQW9Wt, bot_objective.JSyESkTm, bot_underpass.rtxbJgd0, bot_identity.dBqMNBG2, trials.9phM9R1v and worlds.mT4qNNgY. Rendered visibility and remote pilot checks remain open.

2026-12-18 — [Split crossfire](../../../game/tests/spawn_split.gd) tests four simultaneous returns and four stationary Rogues covering both faces. The 252 waves cover both teams on ten maps with three shooter splits. Four maps repeat with a second layout centered on the flag. The shooters spread fire across visible heads and either fire every 48 ticks or wait until a target appears. The third case adds one defender using smoke on tick seven against sight-triggered shots. Returners sprint, jump the wall and do not shoot back. An exit means crossing |z| = 85 alive. Survival is measured on tick 150, before the next reserve wave.

The earlier rule rejected any exposed fallback. This trapped the whole wave in front of three rifles even when a single rifle covered the other face. The revised scorer considers the lip only when it exposes the pilot to **fewer** enemies than the preferred standard spot. For exposed alternatives it adds 16 risk points per hidden shooter who would see a point 5 m ahead at the same height, compared with 100 per immediate sightline. This is an estimate of a straight exit. The chosen position can still be lethal. Opening starts, custom starts, cover and damage rules are unchanged.

| Front / rear shooters | Returns | Immediate deaths before → after | Exits before → after | Alive at 150 before → after |
| --- | ---: | ---: | ---: | ---: |
| 1 / 3 | 336 | 222 → 84 | 114 → 252 | 0 → 148 |
| 2 / 2 | 336 | 168 → 168 | 168 → 168 | 0 → 0 |
| 3 / 1 | 336 | 84 → 84 | 243 → 243 | 0 → 0 |
| Total | 1008 | 474 → 336 | 525 → 663 | 0 → 148 |

Disposable comparisons in build/followup/split.uym73kpw rejected a rear wall that hindered exits, and a ramp wall that blocked 18 grapple routes and 20 rear-attack walks. Adding a fixed penalty of 10 to the lip allowed equally exposed returns to split between faces, worsening immediate deaths from 16 to 24 per 32 centered 2 / 2 returns in split.gn0i5g0x. The strict comparison retained 16 in split.y9n4wmnt. It also passed the original layouts in split.9t_xa786.

The integrated Linux test failed 252 assertions in split_gate.74JHHDDd before the change and passed in spawn_split.W2Xx6LtY. The full-route and one-face log in spawn_routes.SNZMpWdX matched spawn_routes.3TokvHOz byte for byte. team_spawn.TSuKoDwq, team_rules.pQl1lTAT and bot_objective.VHKv70Qn passed. Keep open for the symmetric split trap, actual counterfire, rendered visibility and remote pilot checks. These fixed-aim survival counts are stress cases, not estimates of human win rates.

18 December · [Return fire](../../overnight/return-fire.csv) adds an optional 12-tick defender response to the 252-wave split test. The same 336 pilots died immediately. With ideal aim in both directions the 150-tick survivors increased from 148 to 399. Of 336 returns for each formation, 236 survived one attacker in front, 68 survived two and 95 survived three. With no counterfire these counts were 148, 0 and 0. Immediate exposure remains a real risk. No invulnerability or map changes were introduced.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows arena regression passed 20 shots, 160 lane checks, 300 exits and 40 route waves. This does not resolve split attacks on a returning pilot. Keep the experienced defender comparison open.

- 2026-12-18. Rejected a mirrored ramp behind each base on maps 0 and 2. The prototype moved returning pilots to |z| = 110 behind 22 m wide ramps at |z| = 105. Across 72 matched control waves (288 pilots), immediate deaths fell from 96 to zero but exits fell from 190 to 162 and 150-tick survivors from 24 to 19. The prototype failed 21 exit checks. See local `build/accept-1c11a2f/ramp.gd` and `build/logs/windows/split-ramp.log`. Maps and respawn rules are unchanged.

- 2026-12-18. The [reserve selector](../../../game/team_match.gd) now considers sheltered ground beside the launch deck only if the best existing deck or lip choice remains exposed. It verifies floor support and excludes watched or occupied lanes. On Overcharge the first three experimental lanes stopped at a tunnel pillar, so the final positions clear the tunnel. Opening spawns, practice overrides, damage and immunity are unchanged.

- [Split attacks](../../../game/tests/spawn_split.gd) passed 252 waves in each of two runs with and without counterfire. Each had 1,008 exits, zero first-tick deaths and 948 survivors at tick 150. The earlier control had 336 immediate deaths. The initial test failed 108 assertions requiring snipers to fire through solid cover. Fixed volleys must still fire. Reactive snipers may hold only when they make no attempt. The test now requires no open head rays, no immediate deaths, every pilot outside the deck by the end and a grounded path past the tunnel for survivors at tick 80.

- The 20 original lethal shots, 160 lane checks, 300 exits, 40 timed routes and 40 single-face waves passed again. [Route tests](../../../game/tests/spawn_routes.gd) also cover repeated deaths, occupied lanes and guards on both flanks. [Rendered ENet guests](../../overnight/package_spawn.gd) saw the return and walked out on five maps. These complete the ticket’s spawn checks. A pilot can still be exposed if opponents cover every ground lane and both deck faces. Experienced-player fairness and live match results remain in [trial 42](../../private-playtest/issues/42-validate-an-experienced-4v4-session.md).

- 2026-12-18. All ten maps passed the [packaged guest checks](../../overnight/windows-acceptance.md#sheltered-returns) at 960×540. Confirmed full health, synchronized return and clear exit on both peers.
