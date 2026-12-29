# Bot scrimmage output

[Study and commands](README.md) · [Source](../../../game/tests/bot_modes.gd)

Each UTF-8 output line starting with `MODE,` describes one simulated match or the first round of Elimination. The first tactical run on 24 December 2026 added the optional `TACTICS` line with `--tactics`. The class ability run adds a `SKILLS` line with `--skills`. The existing `MODE` line keeps its field order. There is no header. Other engine and test output is diagnostic text. Keep different invocations separate and record arguments with each log. The optional `--full-hammer` run selects only Capture the Hammer and allows the match to reach the normal duration or capture limit. Keep it separate from the short run even if the map and roster size agree.

| Record | Fields in order |
| --- | --- |
| MODE | Literal MODE, map, mode, elapsed, phase, kills, deaths, attempts, wins0, wins1, holds, contest, pickups, first |
| TACTICS | Literal TACTICS, map, mode, flying, active_ticks, states, stages |
| SKILLS | Literal SKILLS, map, mode, smoke, beacon, sentry, rounds, missile, dash, coins, refunds |
| WEAPONS | Literal WEAPONS, map, mode, marks, mirages, switches, mines, detonations, domes, vaults, catches, strikes, flashes, dodges, focus |

- Within a run join records by integer map index and mode string. Maps follow [the arena catalog](../../../game/arena_catalog.gd). Modes are sandbox, lts, elimination, ctf, deathmatch and hill. Phase is the final match phase, normally sandbox, live, sudden, break or result.
- All numeric fields are nonnegative integers. Elapsed, holds and contest count 60 Hz simulation ticks. Holds count exactly one team in the hill. Contest counts both. First is the first tick where either score is positive, or zero when neither scored.
- Kills, deaths and attempts sum the players' counters at the end. Attempts uses shot sequence numbers. Wins0 and wins1 use the two public scores, whose meaning depends on the mode. Pickups counts transitions from an unoccupied hammer to a carrier.
- Flying and active_ticks count pilot ticks after movement. Include living pilots who have a decision. Flying is the subset with wings deployed, including recovery. Divide the sum of flying by the sum of active_ticks when aggregating. There is no fraction if the denominator is zero.
- States and stages are space-separated sets in first-observed order. Use the [playbook IDs](playbooks.md) and the [coordinator stages](../../../game/bot_coordinator.gd). An assignment or safety interruption can override the local choice. A state appearing once carries no information about how long it lasted or whether it succeeded.
- Skill counts combine both teams. Smoke, beacon and missile count the first tick of the full cooldown after a cast, a placed core or a launch. The short penalty for a broken lock does not count. Sentry and dash count deployment and Redirect events. Rounds count new sentry projectiles with full remaining range. Coins count throws still in the simulation at age one tick. A kick resets lifetime but does not reset age.
- Refunds count increases in the revolver refund sequence. They confirm a coin contact even if there is no eligible enemy. One coin can produce several refunds. Neither a refund nor a sentry round proves damage.
- With `--loadouts` the fixture applies the [match equipment choices](../../bot-skills.md#weapon-choices-and-finite-state-machines) to both sides and emits WEAPONS. Without it, the fixture keeps its original class-only setup.
- WEAPONS combines both teams. Marks, mines and dodges count starts of the Mark for Death, Proximity Mine and Afterimage cooldowns. Mirages count clones present on their first tick. Switches sum changes in body switch counters. Detonations count mine blasts, including manual and overflow blasts. Disarmed mines and the number of victims do not count. Domes, vaults, catches and flashes count deployment, vault start, successful catch and Flash Pulse events. Strikes count ordinary Twin Fang swings and the second strike of a charged vault. Focus counts pilot ticks carrying a shared target priority, including ticks without a personal sighting.
- A missing TACTICS, SKILLS or WEAPONS line is normal without its flag. A failed run, a missing completion marker or a script error invalidates the measurement. Keep a zero count distinct from a missing row.
