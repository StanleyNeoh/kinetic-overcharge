# Bot benchmark records

[Report](README.md) · [Method](method.md) · [Shared data conventions](../../../../../docs/agents/schemas/data.md)

Each CSV starts with the ordered header shown below. Keep revision and batch labels as recorded. Time uses 60 simulation ticks per second. Wins, draws and timeouts are separate counts. For a class win rate divide wins by decided appearances for that class.

## [aim.csv](aim.csv)

`revision,role,difficulty,speed_mps,shots,hits,earliest_tick,latest_tick`

One firing sample per revision, role, difficulty (0 Easy, 1 Normal, 2 Hard) and target speed in metres per second. Hits cannot exceed shots. The tick fields bound first-shot timing.

## [duels.csv](duels.csv)

`revision,difficulty,batch,map,class_A,class_B,A_wins,B_wins,draws,timeouts,volt_wins,ember_wins`

One class pairing per revision, difficulty, batch and map. The two class wins must sum to the two side wins. Add draws and timeouts once to recover starts.

## [modes.csv](modes.csv)

`revision,map_index,mode,ticks,phase,kills,deaths,shots,volt_score,ember_score,owned_ticks,contested_ticks,hammer_pickups,first_score_tick`

One run per revision, zero-based map index and mode. Phase is text. All remaining fields are counters, scores or tick positions. Interpret objective fields in the context of the mode.

## [ranges.csv](ranges.csv)

`set,range_or_spawn,class_A,class_B,A_wins,B_wins,draws,timeouts`

One pairing per sample set and starting distance in metres. Zero means map spawns. Keep this breakdown separate from duel totals to avoid counting fights twice.

## Team matches

[teams.csv](teams.csv)

`revision,map,volt_extra,ember_extra,winner,ticks,rotation`

One 4v4 match. Each side has one extra class. Rotation identifies the lineup variant. Winner codes are 0 Volt, 1 Ember, −1 draw and −2 timeout. Ticks measure elapsed simulation time.

## [tuning.csv](tuning.csv)

`experiment,run,HO_H,HO_O,HR_H,HR_R,OR_O,OR_R,draws,timeouts,volt,ember`

One experiment and run. H, O and R mean Hacker, Operator and Rogue. The pair before the underscore identifies the matchup and the suffix identifies the winning class. Side counts and class counts describe the same games.

[Check output](checks.txt) retains the original test sections and diagnostic lines.
