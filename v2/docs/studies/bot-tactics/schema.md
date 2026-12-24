# Bot scrimmage output

[Study and commands](README.md) · [Source](../../../game/tests/bot_modes.gd)

Each UTF-8 output line starting with `MODE,` describes one simulated match or the first round of Elimination. The first tactical run on 24 December 2026 added the optional `TACTICS` line with `--tactics`. The existing `MODE` line keeps its field order. There is no header. Other engine and test output is diagnostic text. Keep different invocations separate and record arguments with each log.

| Record | Fields in order |
| --- | --- |
| MODE | Literal MODE, map, mode, elapsed, phase, kills, deaths, attempts, wins0, wins1, holds, contest, pickups, first |
| TACTICS | Literal TACTICS, map, mode, flying, active_ticks, states, stages |

- Within a run join records by integer map index and mode string. Maps follow [the arena catalog](../../../game/arena_catalog.gd). Modes are sandbox, lts, elimination, ctf, deathmatch and hill. Phase is the final match phase, normally sandbox, live, sudden, break or result.
- All numeric fields are nonnegative integers. Elapsed, holds and contest count 60 Hz simulation ticks. Holds count exactly one team in the hill. Contest counts both. First is the first tick where either score is positive, or zero when neither scored.
- Kills, deaths and attempts sum the players' counters at the end. Attempts uses shot sequence numbers. Wins0 and wins1 use the two public scores, whose meaning depends on the mode. Pickups counts transitions from an unoccupied hammer to a carrier.
- Flying and active_ticks count pilot ticks after movement. Include living pilots who have a decision. Flying is the subset with wings deployed, including recovery. Divide the sum of flying by the sum of active_ticks when aggregating. There is no fraction if the denominator is zero.
- States and stages are space-separated sets in first-observed order. Use the [playbook IDs](playbooks.md) and the [coordinator stages](../../../game/bot_coordinator.gd). An assignment or safety interruption can override the local choice. A state appearing once carries no information about how long it lasted or whether it succeeded.
- A missing TACTICS line is normal without the flag. A failed run, a missing completion marker or a script error invalidates the measurement. Keep a zero count distinct from a missing row.
