# Overnight improvement specification

**Goal** — Make a complete session of Kinetic Overcharge fairer, more legible and more repeatable, backed by reproducible Linux simulations and independent review. Follow the [Astra handoff](../../ASTRA_HANDOFF.md) for the eight-hour ceiling, 80% usage stop and operating procedures. The budget includes every reviewer, retry and resumed session.

## Original scope

The [FPS audit](../fps-audit/spec.md) and [design and feel audit](../design-feel/spec.md) describe the findings. The original work queue is in [Git history](open.md#historical-evidence).

## Priority and acceptance

1. Establish the baseline. Reproduce each P0 case, add a regression and fix fire cadence, mirrored flag scoring, rematch and spawn exposure. Start with the shortest reproducible case. Track the 80% stop continuously. Keep the existing rules suite green except for intentionally revised behavior with a documented new test.
2. Repair mouse scaling, lethal Boost feedback, flight state, death HUD and Back navigation. Check inputs on both sides of a scene transition.
3. Build the simulator and bot coverage while improving the game. Pick a battle-supported change after each significant comparison. When a tuning decision lacks evidence, continue with independently reproducible fixes. Address gameplay and presentation together when a rule changes.
4. Review remaining P1 and P2 findings, especially class counterplay, kit descriptions, pause and settings, lobby authority, spectators, warnings, voice control, controls and the first playable minute. Add narrowly scoped improvements when reviewers identify a real need. Avoid changing match identity, public services, monetization or release packaging.
5. Run the relevant checks again and reconcile results. A successful test launch is not evidence of improved player experience. Record remaining human, hardware and real-network tests in [final playtest #45](../private-playtest/issues/45-final-playtest.md).

## Simulation contract

Maintain two distinct tracks. Preserve the original [108-row bot baseline](../fps-audit/matchups.csv) and [diagnostic probes](../fps-audit/probes/). Extend coverage in a separate harness. Do not overwrite old measurements to hide a regression.

| Stage | Minimum useful comparison | Expansion if useful |
|---|---|---|
| Control | Reproduce the same scenario twice, then alter one factor | Compare previous and candidate builds on identical inputs |
| Duel | All three same-class and three mixed pairings, both sides | Repeat in all ten arenas, across skill, starting HP 100 and 84, short and long sightlines |
| Counterplay | Test a counter available and unavailable against the same threat | Beacon destruction, broken Stall, smoke, vent, grapple, parry, charge and shield windows |
| Teams | Mixed 2v2 then 4v4 with mirrored rosters | Repeated classes, objective play, team advantage, reconnect and round transitions |
| Endurance | Five full rematches and a forced interruption | Longer runs only to investigate drift, leaks, rare events or coverage gaps |

Use fixed physics ticks, seeded decisions independent of peer ID, explicit starting pose, side, spawn slot and join order. A seed that never changes a trajectory adds no evidence. Start with a few paired pilots on one map. Scale by completed throughput. Use short bounded shards that leave time for evaluation. Reserve a disjoint set of seeds and maps for candidate validation. A fixed practice bot is a diagnostic opponent, not a proxy for a human win rate.

Save run ID, revision and dirty diff identity, engine, scenario, seed, side, controllers, team composition, tuning, duration, replay input, result reason, errors and counters. Include time to contact, opening death, damage by source, accuracy denominator, ability opportunities and use, movement states, escapes, control loss, deaths after Boost, team objective progress, respawn exposure and frame cost where observable. Distinguish no-contact, invalid, timeout, draw and completed games. Never pool repeated deterministic outcomes as independent trials.

Report paired changes in both directions by map, role, difficulty and side. Include sample sizes, outliers and counterexamples. Compare objectives and movement alongside kills. For contested changes require a repeatable improvement on the original case and held-out scenarios, credible counterplay and no critical regressions. Keep unclear changes as findings with a proposed experiment. Prior decisions on [instant Stall](../../docs/history/closed-features/instant-stall/spec.md) and [Hacker mechanics](../../docs/history/closed-features/hacker-close-combat/spec.md) inform these tradeoffs.

## What counts as finished

Close a ticket only for its verified scope. Record local verification separately from field acceptance. Keep #45 open for every outstanding playtest check and link the original criteria there. Keep a durable handoff even after a partial run. State which of deadline, usage, convergence or a concrete blocker stopped further work.
