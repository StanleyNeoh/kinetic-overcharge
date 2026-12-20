# Web audit records

[Report](README.md) · [Method](method.md) · [Shared data conventions](../../../../../docs/agents/schemas/data.md)

## [browser.json](browser.json)

The top-level object maps run identifiers to measurements. Keys 1–4 are A1, B1, B2 and A2. The historical key `final` predates minimap batching. Use `baseline` for the fresh control, `release` for the final build and `release2` for its repeat.

| Property | Type | Meaning |
| --- | --- | --- |
| loaderMs | number | Loader duration in milliseconds |
| medianDraws | number | Median WebGL draw calls per sampled callback |
| errors | integer | Recorded error count |
| frames | number array | Consecutive animation callback intervals in milliseconds |
| draws | optional integer array | Individual draw counts per callback |
| motion | optional number array | Intervals in milliseconds during movement and fire |
| no-draw | optional number array | Intervals in milliseconds with drawing suppressed |

Keep samples in acquisition order. An absent array means the run has no recorded sample for that phase. Report the denominator for each phase separately. Intervals measure browser callbacks.

## [inventory.csv](inventory.csv)

`file,lines,callbacks,ray_references,draw_callsites,new_expressions,review_area`

One source file per row. File paths are repository-relative. Callbacks lists names when present. Lines, ray references, draw call sites and new expressions are static counts. Review area is a text label.

## [simulation.csv](simulation.csv)

`build,run,stage,p50_us,p95_us,p99_us,volt,ember`

One build, run and stage. Percentiles are in microseconds and should increase or stay equal from p50 through p99. Volt and Ember scores repeat across stages of the same run. Use the total row for overall timing.

## [duels.csv](duels.csv)

`build,batch,arena,meters_or_zero_for_spawn,class_a,class_b,a_wins,b_wins,draws,timeouts,volt_wins,ember_wins`

One pairing per build, batch, arena and distance in metres. Zero uses map spawns. Wins, draws and timeouts are separate counts. When both side totals exist, their sum should match decided fights. Early samples have blank side totals.

## [squads.csv](squads.csv)

`build,map,volt_extra,ember_extra,winner,ticks,rotation`

One 4v4 match per row. Use the [team codes and rotation](../bot-play/schema.md#team-matches) with `build` as the revision label. Ticks are simulation time.

[Check output](checks.txt) preserves the original diagnostics.
