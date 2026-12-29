# V2 · Performance log fields

[Measurements](README.md) · [Run the benchmark](../../../game/README.md#measure-performance) · [Benchmark scene](../../../game/tests/performance.gd)

## Arena callbacks

| Name | Measurement |
| --- | --- |
| `maps-N` | Ten arenas in catalog order, 180 callbacks each |
| `move-N` | Overcharge, Vertigo, Reactor, Avalanche and Free World, 300 callbacks each with forward input and slot changes |
| `live-N` | Overcharge, Vertigo and Reactor, 360 callbacks each in real time |
| `crowd-N` | Free World with 40 targets, 360 callbacks in real time |

The [Windows measurements](windows-20261226/) keep the original log filenames in `before/` and `after/`. For full suites, N numbers repetitions within each build. For `pair-maps-N`, `pair-move-N` and `pair-crowd-N`, N gives launch order within each scenario across both builds. Runs 1 and 4 use the baseline. Runs 2 and 3 use the candidate. These repeat the same scenarios without captures.

The engine header gives the Godot version, renderer and driver. `READY` records the time in integer microseconds from instantiation of the game scene through its addition to the tree, then GPU name, viewport width and height in pixels, 3D scale and preset index (1 for Balanced). It excludes application launch, preloading the benchmark and the first render. The harness exercises eager setup. The standalone title screen can defer the initial arena.

Each `SAMPLE` line contains one JSON object. Each completed run ends with `PERFORMANCE COMPLETE` and the row count. Reject runs with errors, incomplete markers or missing intervals. Compare identical map orders, collision counts and frame counts. Fixed-step runs must have one physics tick per interval. Real-time physics ticks vary with wall time.

| JSON field | Type and meaning |
| --- | --- |
| `map` | String, arena folder or `free-world` |
| `home_us` | Integer microseconds spent in `go_home()` just before this map |
| `enter_us` | Integer microseconds inside the call that starts Explore or training |
| `first_us` | Integer microseconds from the start of that same call to the next process callback. Includes `enter_us`. |
| `intervals_us` | Ordered array of integer wall-clock microseconds between process callbacks after warm-up |
| `p50_us`, `p95_us`, `p99_us` | Integer nearest-rank percentiles of that array in microseconds |
| `ticks` | Integer physics frames elapsed over the measured intervals |
| `parts`, `solids` | Placed district pieces and collision shapes, integer counts or null in training. Extra collision is allowed. |
| `boxes` | Integer minimap footprint count |
| `bots`, `position` | Integer bot count and final player position as a Godot vector string in metres |
| `calls`, `primitives` | Mean draw calls and primitives per frame from Godot rendering monitors |
| `nodes`, `vram` | End-of-sample scene tree node count and video memory monitor in bytes. Neither measures a peak. |

For pooled percentiles, concatenate the intervals and use rank `ceil(n × percentile / 100)` starting at 1. Count intervals over the 60 Hz budget with `60 × interval_us > 1000000`.

## Weapon updates

The [weapon study](weapons.md) introduced a separate format on 29 December 2026. The [runner](../../../tooling/benchmark-weapons.sh) writes [runs.log](linux-20261229/runs.log) in launch order. Each section includes the engine header and the original output of the [fixture](../../../game/tests/weapon_performance.gd). Times are from the monotonic clock. These records measure selected work inside the game loop.

| Line | Contents |
| --- | --- |
| `BASELINE`, `BLOCKS` | Git commit ID and positive integer number of four-launch blocks |
| `GAME before`, `GAME after` | SHA-256 of the list of staged file checksums before import. The list uses relative paths in byte order and excludes `tests/`. It includes the copied fixture and changed benchmark entry point. |
| `RUN` | Label and build. Two `trace` launches precede the numbered runs. Numbering starts at 1. Each block runs before, after, after, before. |
| `WEAPON` | One JSON object per workload, in the order below |
| `SWEEPS` | Verification only, after the minefield row. JSON array of contact counts for 16,384 pilot sweeps and 4,096 each against beacons, mines, coins and barriers, in that order. |
| `WEAPON PERFORMANCE COMPLETE 6` | Six rows and no failed fixture checks for that launch |
| `MATCH` | Trace byte count and SHA-256, printed only if the complete binary traces compare equal |

| JSON field | Meaning |
| --- | --- |
| `lane`, `ticks` | One of `duel`, `squad`, `minefield`, `range`, `sensors`, `models`, then the integer number of measured iterations, 1,200 |
| `inputs`, `simulation`, `local` | Bot or scripted input, roster simulation including training observation, then preparing and applying the host view. Shared broadcast preparation is included in `local` in the optimized build. |
| `remote`, `encode` | Total guest view preparation, then Variant serialization and Zstandard compression for all guests on a send tick. There are 400 send ticks per measured network workload. Omitted for `range` and `models`. |
| `total` | All stages together, sampled directly per tick. In `models` only this timing is present. It covers effect setup for the frame, presentation and effect submission. |
| `peak` | Maximum number of projectile records in a host view, or simultaneous presented model roots in `models` |
| `smoke_peak`, `score` | Maximum simultaneous smoke clouds and final two-team integer score |
| `moves` | Integer counters for `vaults` from new burst events, `mines` and `marks` from cooldown starts and `coins` from discs at age one |
| `bytes`, `fingerprint` | Total compressed guest payload bytes and a rolling Godot integer hash of commands, host view and packets. The hash is a repeatability check. The separate file comparison checks all trace bytes. |
| `created`, `after_warmup` | Only in `models`. Number of distinct presented root instance IDs in the full run and of those first seen after warm-up. Excludes child meshes and temporary placeholders. |

Each timing is an array of four integer microsecond values in the order p50, p95, p99, sum. Percentiles use nearest rank starting at 1. All other fields count the whole launch including 120 warm-up iterations per workload. The model row omits simulation counters, scores, packet data and smoke. Zero is a measured value.

The [comparison](../../../tooling/compare-weapons.mjs) excludes both trace launches, requires complete blocks and identical workload counters and reports the median across launches for each statistic, including each launch's sum divided by its sample count. Percent reduction uses the unrounded median means. A block win requires a smaller sum across both optimized launches than across both baseline launches. Stage percentiles cannot be added to obtain a total percentile.

For network workloads the comparison also reports a derived `views` row. The per-launch mean is the sum of `local` and `remote` elapsed microseconds divided by 1,200 ticks. It includes guest work at the actual send cadence. Its percentile columns are empty because the log contains separate distributions for the two stages.

The [capture script](../../../tooling/capture-projectiles.gd) produces the `before-visual.log` and `after-visual.log` records. Each `FRAME` line gives the zero-based step, model roots, draw calls, submitted primitives and SHA-256 of the saved PNG. Ten frames end in `DISPLAY CHECK COMPLETE`. The [invariant log](linux-20261229/weapon_invariants.log) records the number of checks and failures from the [focused tests](../../../game/tests/weapon_invariants.gd).
