# V2 · Performance log fields

[Measurements](README.md) · [Run the benchmark](../../../game/README.md#measure-performance) · [Benchmark scene](../../../game/tests/performance.gd)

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
