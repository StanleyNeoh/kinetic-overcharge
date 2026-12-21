# Windows performance records

[Study](README.md) · [Measurement conventions](../../../../../docs/agents/schemas/data.md)

The [benchmark scene](../../../../game/tests/performance.gd) writes UTF-8 Godot logs. The archived files under [2026-12-21](2026-12-21/) retain the log contents with a `.txt` extension. Each numbered file in `baseline` or `candidate` is a separate process. Numbers identify repetitions within a scenario. The prototype and failed runs in `trials` are excluded from the main distributions.

| Name | Measurement |
| --- | --- |
| `maps-N` | Ten arenas in catalog order, 180 callbacks each |
| `move-N` | Overcharge, Vertigo, Reactor, Avalanche and Free World, 300 callbacks each with forward input and slot changes |
| `live-N` | Overcharge, Vertigo and Reactor, 360 callbacks each in real time |
| `crowd-N` | Free World with 40 targets, 360 callbacks in real time |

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

Early trial logs can omit `bots` and `position`. The initial incomplete trial also omits `home_us`. A missing field is unknown. Zero is a measurement. For pooled percentiles, concatenate the raw intervals and take rank `ceil(n × percentile / 100)` starting at 1. Count intervals over the 60 Hz budget with `60 × interval_us > 1000000`.

The [audio check](../../../../game/tests/sound_bank.gd) writes one `AUDIO` JSON object per repetition. The four integer elapsed times in microseconds cover synthesizing the full cue set (`cues_synth_us`), reading it and constructing streams (`cues_load_us`), and synthesizing or loading all ten loops (`loops_synth_us`, `loops_load_us`). The completion marker gives cue and loop counts. An equality failure or missing bank invalidates the run. The bot objective logs and verification scripts record test output in their original line format. The follow-up `reactor-base-N` and `reactor-final-N` files contain one 360-interval fixed run in Reactor. They are not part of the suite totals.

[Startup CSV](2026-12-21/startup.csv) has the ordered header `pair,build,elapsed_ms`. A row is one hidden launch of the normal game through process exit after ten fixed frames. `pair` is an integer from 0 to 3, `build` is `baseline` or `candidate`, and `elapsed_ms` is the integer Stopwatch duration in milliseconds. Pair 0 warms the processes and is excluded from medians. Run order alternates each pair. This measurement includes process startup, rendering ten frames, shutdown and process-management overhead.

`source-cold.txt` and `source-warm.txt` use the same sample fields for the editor executable with the source project, Overcharge, Vertigo and Free World. Only the cache state changes. The cold process starts with the game-specific files absent from the import directory. OS and shader cache state is unknown.
