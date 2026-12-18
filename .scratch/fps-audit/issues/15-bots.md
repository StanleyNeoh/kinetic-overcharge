# 15 · Teach bots to exercise both halves of a kit

Status: ready-for-agent
Claimed by: Codex (spawn)
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Measured and source

## Evidence and player impact

Normal Ember won every Overcharge pairing. In eight arenas Volt won six of nine with the same matchup pattern. The practice bot starts with slot 1 and never selects a secondary, so normal encounters omit Stall, blue flame and the blade. Its 90 m perception also excludes spawn sniping. Easy had no decision within 30 seconds in nine Overcharge runs.

[Evidence](../matchups.csv) · [practice_bot.gd:21](../../../game/practice_bot.gd#L21) · [practice_bot.gd:42](../../../game/practice_bot.gd#L42) · [team_combat.gd:145](../../../game/team_combat.gd#L145)

## Proposed change

Add scripted situations for each class to choose a secondary, escape, take cover and pursue the objective. Mirror paths, initial facing and bot identifiers. Vary spawn side separately from skill. Keep reaction limits and deliberate misses.

## Acceptance test

Record selection, ability use, time to contact, stuck time and engagement distance across sides. Require evidence each kit can execute its signature response. Repeat with human opponents before changing competitive damage.

## Comments

2026-12-17 — The original bot failed 40 checks in build/overnight/bot_kit.d5C4tqut/run.log. Added range-based slot choices, guard during blade recovery, smoke or dash, armor and vent, beacon into Stall, and retries when ready instead of single-tick ability windows. Close-range steering uses kit reach. Bot stats record contact ticks, distance sum, first contact, slot time, sidestep ticks, command eligibility, requests and blocked reasons. Requests measure action submission, not successful hits.

build/overnight/bot_kit.6elqCHqc/run.log passed mirrored stationary encounters under Godot 4.8 with hard difficulty, seed 0. On each side the Hacker used beacon, Stall and laser at 18 m. Operator used armor and blue flame at 10 m and vented after separation to 50 m. Rogue guarded and slashed at 3 m, dashed at 9 m, and used smoke while declining lethal Boost at 12 HP. Each kit retained primary at 50 m and could deal secondary damage at 3 m with abilities disabled. See overnight 04 for limitations. Keep open for live mobility, objective and human counterplay checks. No competitive damage changes.

2026-12-17 — The original probe produced 23 same-role timeouts versus 10 total originally. Every mixed pairing finished. See [underpass finding](../../overnight/issues/10-underpass.md) for the rejected waypoint and retained fix. The campaign and tests now cover both grounded and airborne movement. Leave human kit acceptance open.

2026-12-18 — Isolated headless checks in build/overnight/objective.* using the original fixed seed 0. 6ikt2xz7 and WbsZTLWP showed mutual Stall blocked 1020 ticks on Overcharge and 1494 on Velocity. Bots stopped all weapon decisions even though players can still fire. Restricted only the frozen actions, including guard and dash. Rogue mirrors repeatedly exchanged 85 damage and healed under smoke. Bots now scope at range and wait for a charged shot with low lateral drift against the sampled contact. An earlier version without drift control missed five charged shots in the Overcharge underpass (RJ1rKD24). No damage or freeze rules changed.

The map 0 and 3 regression in game/tests/bot_objective.gd passed in 1W6tmR1j. Expanded map coverage uZqsfK0L and Easy/Hard Overcharge zSvmQC60 finished all 24 Hacker and Rogue mirrors, including the original 23 timeouts. Of 24 runs, 23 drew, with a Volt win in Normal Orbit Rogue. These symmetric duels are diagnostics, not independent balance data. Isolated kit, route, sight, motion and identity checks passed in ohEvSz6x, T77FGuOx, GmvisWiy, R4nkgqXa and mZzzgYl8 respectively. Compare mixed encounters and play against people before judging class balance or accepting the new ranged behavior.

Follow-up — The two remaining 1800-tick timeouts in the integrated diagnostic were Easy Hacker against Rogue in both orders on Overcharge. objective.4nULYQgF recorded first contact at tick 612, 28 and 34 Hacker shots, and two smoke deployments by each Rogue. Breaking sight let the Rogue recover from 12 HP to full on the first trace. With the same controllers, map and positions, extending only the harness ceiling to 7200 ticks in objective.4BxbQdXa produced Rogue wins at tick 2112 as Ember and 1989 as Volt. The historical 30-second results remain timeouts. There is no evidence of a persistent jam in these cases.

2026-12-18 — Different-seed Rogue pair 17 and 1014 on Overcharge timed out twice at 10,860 ticks in extend000100. Tracing the first leg put one Rogue below the street at (6.94, -5.1, 2.08) on tick 960. Every unseen patrol step chose the same tunnel midpoint. The Rogue circled underground while the opponent patrolled above. The bot now keeps the far exit ramp as its waypoint after crossing the midpoint. The route uses the bot's own position, with visible contacts still taking priority. CTF routing is unchanged. In game/tests/bot_underpass.gd both directions failed to exit within 480 ticks before the fix and both reached the street at tick 249 after. Isolated reruns with the original leg settings finished at ticks 2442 and 1421, respectively. The first still exceeds the short 1800-tick sample. The separate bot_objective test passed.

2026-12-18 · Same 1,800 tick Linux sample fell from 23 to two timeouts. Normal Hacker/Rogue and Easy Rogue/Rogue ended at ticks 2049 and 1931 on extension. Ten-map results vary by bot identity. Human comparisons pending. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 · See [mutual flag recovery](../../overnight/issues/12-ctf-stalemate.md) and [Overcharge deck routes](../../overnight/issues/13-deck-recovery.md). The completed 4v4 seed 1 pair reproduced exactly on replay. Extended games and remaining scoreless draws do not establish human balance.

18 December · On Overcharge both previously timed-out pilots continued moving, damaging, breaking sight and regenerating. The same cases finished at 2,049 and 1,931 ticks. The new 288-case comparison varies controller order, team, level, seed and map. See [abilities on](../../overnight/rogue-order.csv) and [abilities off](../../overnight/rogue-disabled.csv). Rogue won 41/72 against Hacker and 48/72 against Operator with abilities, falling to 16 and 39 respectively without. The effect varies by arena. There were no timeouts at 3,000 ticks in this sample. These results do not justify treating bot win rates as human balance.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows bot kit, motion, route and objective checks passed. No human opponent data or tuning changes.
