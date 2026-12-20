# Bot decisions and balance

[Data schema](schema.md) · [Benchmark schema](../../../../../docs/agents/schemas/benchmark.md)

| Field | Record |
| --- | --- |
| Question | Does each class win 45–55% of its decided Normal duel appearances? |
| Build | V1.0 research, control `2f74c31`. Candidate revision and date unknown. |
| Environment | Windows, Godot 4.8, fixed 60 Hz. |
| Method | Compare 720 matched starts per build, then include verification and lobby batches for 1,380 revised starts. |
| Results | Hacker, Operator and Rogue went from 61.4%, 47.0%, 41.6% to 47.8%, 50.1%, 52.1% in matched batches. All revised Normal starts yielded 50.4%, 47.5%, 52.2% with 2 draws and 26 timeouts. |
| Interpretation | Overall rates met the target. Operator fell to 43.5% in verification and Hacker reached 57.3% in the lobby sample. Human balance remains open. |
| Reproduction | [Method](method.md) · [Commands](#reproduction) · [Duel data](duels.csv) |

Godot 4.8 on Windows, fixed 60 Hz simulation. The control is commit `2f74c31`. The target set in [the spec](method.md) is 45–55% of decided head-to-head appearances per class on Normal. Difficulty levels are tested against their own level. Human weapon stats, physics and gear costs are unchanged.

## Tactical flight

The [bot controller](../../../../game/practice_bot.gd) uses the pilot's ordinary sprint, jump and wing inputs. A long approach gives the bot time to build speed, clear low cover and see over it. Against a visible opponent, a deliberate sprint jump requires at least 42 m of horizontal room and a height disadvantage of at least 5 m. That height is roughly one jump. The bot checks overhead and ahead before jumping. If it already has momentum in the air, it can continue tracking a distant opponent even on level terrain.

Opening the wings too early steers the pilot forward before the jump clears cover. The bot waits for upward speed to fall below 11 m/s. It folds for close combat or a sharp turn, leaving at least 18 m or 0.8 seconds of forward travel, whichever is greater. A planted precision shot, a contested hill approach, a tunnel exit and carrying the hammer take priority over flight.

In the [opening route](../../../../game/tests/bot_route.gd) on Normal, first contact moved from 10.4 s on `657373d` to 4.1 s. The first pilot spent 129 ticks gliding before the first damage event, including 29 with a target, up from 62 and zero. In the [runway check](../../../../game/tests/bot_motion.gd), the Operator gained 6.2 m against a target 10 m higher and kept its wings folded against a level target at the same range. These are specific movement checks. The balance results below predate this change.

## Decisions by mode

These are 2v2 simulations with lobby seeds 0–3. I ran the same six modes across all ten combat arenas on both builds. Each sample runs for up to 30 seconds, except Capture the Flag at 60 seconds. Elimination stops at the first round break. Both sides share one class and have one different class. Classes rotate by arena. These tests probe strategy under pressure. The changing lineups make them unsuitable for judging equal team win rates. Unarmed Pursuit and the race modes do not accept practice bots.

| Mode | Control | Revised | Interpretation |
| --- | --- | --- | --- |
| Sandbox | 77 kills | 74 kills | All ten sessions stayed open and unscored. |
| Last Team Standing | 8 finishes | 9 finishes | One return per player. Overcharge still ran beyond the 30 s sample. |
| Elimination | 10 round breaks | 10 round breaks | No reserve lives. The revised side split was 8–2, which warrants a larger trial. |
| Capture the Flag | 7 captures on 6 maps | 10 captures on 8 maps | Hammer pickups rose from 21 to 23. Freefall and Reactor still finished 0–0. |
| Deathmatch | 77 points | 74 points | All ten arenas scored. Scores matched credited kills. |
| King of the Hill | 10,991 held ticks on 9 maps | 11,735 held ticks on 10 maps | Uncontested time increased from 183.2 to 195.6 seconds. Contested ticks award neither team points. |

The clearest failure was Overcharge's central ring. The original teams stood on opposite sides with no clear shot for 1,448 contested ticks. The revised teams split lanes, looked across the circle and moved around the obstruction when contested. That sample changed from zero shots and zero points to 63 shots, four kills and six seconds of control per team. In capture play the two sides previously scored zero on both Overcharge and Velocity. They now finished 2–0 and 0–1 respectively.

Short goal checks are different from full games. A kill demonstrates combat but cannot certify a good tactical decision. The [mode fixture](../../../../game/tests/bot_modes.gd) also checks the selected target or destination in isolated situations. A low-health pilot with nobody in sight must regroup and stop following a fallen teammate. A deathmatch bot must ignore unseen health, prefer a wounded opponent once the HUD would reveal that information and drop the target in smoke. Hill teammates must take separate lanes and keep advancing while aiming. A carrier must ignore a threat behind it, wait through its reaction delay, then defend the route against a visible attacker. The escort must navigate toward a point ahead of a friendly carrier. The [objective tests](../../../../game/tests/bot_objective.gd) additionally check retrieval from below the deck, both directions of an unopposed capture, and standoffs with both flags stolen.

## Mechanical precision

The controller previously waited for the reticle to cross the exact sampled point on a pilot. This let a stationary Rogue hit all 48 opening shots at every difficulty. The new controller has a reproducible recognition delay above the existing minimum and an estimated aim point that drifts in two axes. Its alignment test uses the same estimate. It keeps sampled position and velocity separate for navigation. The error persists between observations. Bots can hold still for a precise shot without randomly jumping during the attempt. Hard still turns and observes faster.

The [aim test](../../../../game/tests/bot_aim.gd) holds the shooter still and tests a stationary or laterally moving target 55 m away, 48 starting seeds per cell. Entries are **first shots that dealt damage out of 48**, before → after. Hacker opens with a beacon round and Rogue starts with the revolver drawn. These are the two precision weapons most sensitive to perfect alignment.

| Class | Difficulty | Stationary | Crossing at 8 m/s |
| --- | --- | ---: | ---: |
| Hacker | Easy | 34 → 19 | 12 → 13 |
| Hacker | Normal | 37 → 22 | 22 → 25 |
| Hacker | Hard | 48 → 36 | 34 → 32 |
| Rogue | Easy | 48 → 20 | 21 → 16 |
| Rogue | Normal | 48 → 29 | 31 → 28 |
| Rogue | Hard | 48 → 34 | 48 → 36 |

These are synthetic aim tasks. No player accuracy distribution was assumed. They establish imperfect aim and an aggregate skill gradient. In 576 trials per build, I measured the first shot only. No claims about reload placement or precision during whole matches follow from this test. Human decisions about cover, coordination, equipment, prediction and deception still need a [mixed-team trial](../web-audit/human-comparison.md).

## Matchups

The [duel probe](../../../../game/tests/arena_audit.gd) starts from real spawns with no returns, both sides of every class pairing and a 15-second cap. It resets combat time and shot sequence. Each pair of controller seeds stays on its own sides as the classes swap. These are Normal Last Team Standing rules unless stated otherwise. A class's win share is wins divided by wins plus losses in its own appearances. Mutual deaths and timeouts are separate. A 50% win share across opponents can still hide a counter.

| Sample | Starts | Hacker | Operator | Rogue | Draws | Timed out |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Control, field + fresh | 720 | 61.4% | 47.0% | 41.6% | 1 | 17 |
| Revised, field + fresh | 720 | 47.8% | 50.1% | 52.1% | 2 | 12 |
| Revised, verify | 480 | 51.8% | 43.5% | 54.8% | 0 | 11 |
| Revised, lobby | 180 | 57.3% | 47.5% | 45.4% | 0 | 3 |
| **Revised, all Normal** | **1,380** | **50.4%** | **47.5%** | **52.2%** | **2** | **26** |
| Revised, Easy verify | 480 | 52.7% | 51.7% | 45.6% | 0 | 31 |
| Revised, Hard verify | 480 | 48.7% | 47.0% | 54.3% | 1 | 5 |

The three Normal pairings were Hacker 231–220 Operator, Hacker 220–224 Rogue and Operator 211–246 Rogue. The combined result meets the target. The verify batch alone leaves Operator low, while the lobby batch leaves Hacker high. In the lobby seeds Hacker beat Rogue 39–20. Starting conditions still matter. Volt won 661 decided Normal fights and Ember 691.

Several adjustments failed. Drawing the revolver early left Rogue at 42.1% in the 480-start fresh batch. A 12-tick delay before a long-range beacon dropped Hacker to 43.7% across 1,380 starts. Both changes were removed. With the first Hard profile, Rogue beat Operator 73–7 in 80 starts. Its first shot hit 47 of 48 moving targets. I retained an aiming error floor on Hard and adjusted sway when firing from a standstill. A wider diagonal approach for Operator raised its Normal rate only from 43.9% to 44.2% and reduced the Hard rate. I dropped that change. The final controller sets a minimum sighting time for a beacon beyond 60 m. Only a fast recognition roll needs extra time, up to five ticks on Normal and three on Hard. There is no check for the opposing class, current score or losing streak in the aim model.

The [range drill](ranges.csv) isolates starting distances. Rogue's 4.2 m katana reach lets it attack immediately at 4 m, while Operator needs space to avoid rocket splash or time to spin up the minigun. Rogue won 25–4 there, with three timeouts. At 18 m it won 20–12 against Operator. At 55 m it won 17–15. These openings are reported separately from ordinary spawns. To reproduce, run the duel command once without a batch flag and again with `--holdout`. A zero distance in the CSV denotes Overcharge's ordinary spawns.

## Team composition

Each 4v4 team includes all three classes and one duplicate. The comparison uses [the prior recorded build](../web-audit/squads.csv) and 114 revised starts. With the duplicate fixed in the last slot, the 60 games on ten maps went from 33 Hacker, 19 Operator and 4 Rogue team wins to 23, 18 and 18. Timeouts fell from four to one. Volt won 24 and Ember 35.

On Overcharge, Vertigo and Orbit, rotating the duplicate through all four slots gave 22 Hacker, 17 Operator and 25 Rogue team wins, compared with 12, 23 and 21 previously. Timeouts fell from 16 to eight. Volt won 39 and Ember 25. These 72 games include 18 of the fixed-slot games. The side advantage reversed. Team composition and opening positions remain important. In the CSV, 0 means Volt, 1 Ember, −1 draw and −2 timeout. An earlier attempt tried to change settings while a capped match was still live. The corrected fixture returns to sandbox before configuring each rotation and rejects failed actions.

## Reproduction

The rebuilt hosted export passed the local [Chrome probe](../../../../tooling/shared/web-benchmark.cjs) with `--motion` on the [audit machine](../web-audit/README.md). The default Overcharge view with one bot measured 682 median draw calls and a 10.3 ms p95 animation callback interval, with zero intervals above 33.33 ms in ten seconds. The movement and fire sample recorded 599 intervals, p95 10.3 ms. No browser errors were reported. This is a single smoke test. The ZIP digests in the earlier audit apply to the prior build, archived locally in `build/audit-packages-2f74c31`.

Use the [Windows](../../../../../docs/agents/godot-windows.md) or [Linux](../../../../../docs/agents/godot-linux.md) Godot setup. Use an isolated profile. Run these commands individually, replacing `godot` with the bundled executable. The [tuning results](tuning.csv) record intermediate runs. In the pairing columns H, O and R denote Hacker, Operator and Rogue respectively. The command lines show the default tests and how to select a batch. Use the new diagnostics with the control project's runtime scripts to reproduce earlier observations. The [regression output](checks.txt) includes the existing perception, movement, combat-kit, objective, identity, routing and underpass cases, plus the two new fixtures and 1,043 team-rule checks. The earlier controller lacks the new decision state, so use `--scrimmages-only` for the historical mode observations. The perfect-accuracy control fails the new aim regression by design.

```text
godot --headless --path v1/game --fixed-fps 60 --script res://tests/bot_aim.gd
godot --headless --path v1/game --fixed-fps 60 --script res://tests/bot_modes.gd -- --all
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --field
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --fresh
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --verify
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --lobby
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --squads --rotate
```

Use `--easy` or `--hard` after `--verify` to repeat by difficulty. Field, fresh and verify use pair indices 100–103, 200–207 and 300–307, each hashed with map and side. Lobby uses seed pairs 1/2, 3/4 and 5/6 on every arena. This intentionally repeats some openings. The controller and map samples are correlated. All batches influenced development, so these are descriptive measurements without a claim of population-level parity.

[Duels by arena](duels.csv) · [First shots](aim.csv) · [Mode scores](modes.csv) · [Team rotations](teams.csv)
