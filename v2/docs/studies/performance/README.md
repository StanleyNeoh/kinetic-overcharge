# V2 performance

The [Linux weapon study](weapons.md) compares combat, bot decisions, snapshot preparation and projectile display. It includes byte-for-byte replay checks and bounds on redundant work. The Windows study below measures arena loading and process callbacks.

## Arena loading and frame times

| Field | Record |
| --- | --- |
| Question | Can we reduce the wait when changing arenas and keep callback intervals within 16.67 ms at 60 Hz? |
| Build | 26 December 2026, V2 2.2.2. Baseline `09fb900` and a working copy of that revision with district batches, Free World instancing, pilot pose and snapshot changes. Both Windows release packs were staged before subsequent bot and respawn changes. |
| Environment | Windows x64 build 26300, Ryzen 7 4800H, GeForce RTX 2060, NVIDIA 560.94. Godot 4.8 stable `6b1d9928d`, OpenGL Compatibility, Balanced, 1280 × 720, 0.85 rendering scale, VSync off, dummy audio. |
| Method | Two [full suites](../../../tooling/benchmark-windows.ps1) per build, baseline first. Then a second comparison in baseline, candidate, candidate, baseline order within each scenario except live. Seed 42, 60 warm-up callbacks. The [schema](schema.md) defines the sample sizes and statistics. |
| Results | Across 18 full-suite map changes per build, mean entry fell from 1,431 to 395 ms (72%). Mean time through the first process callback fell from 1,497 to 455 ms. In the interleaved repeat, mean entry fell from 1,518 to 399 ms (74%). The instrumented PCK grew from 337,197,228 to 358,758,368 bytes (+20.6 MiB). |
| Interpretation | Loading improved across all nine transitions. Frame timings varied between runs and the busy crowd still misses the 60 Hz budget. Results cover one computer and measure engine callbacks. Display latency, other platforms and other quality presets remain unmeasured. |
| Reproduction | [Baseline logs](windows-20261226/before/) · [Candidate logs](windows-20261226/after/) · [Compare the samples](#reproduce) |

## What changed

The [export plugin](../../../game/addons/v2_assets/plugin.gd) saves each district’s instanced transforms, colours and clipped meshes. [Site assembly](../../../game/district/site.gd) still builds the colliders, moving parents and map-specific features. When the saved batches load, the site skips the face compiler entirely. Zero is the minimum possible number of runtime clipping passes for those batches. Temporary spawn cover and practice rooms have separate geometry.

The first arena, Overcharge, is already present when the harness calls Explore. The entry comparison excludes that call. The mean initial scene setup time in the two full map runs fell from 1,933 to 746 ms. Across both comparisons, **the slowest of 36 candidate switches took 691 ms, faster than the quickest baseline switch at 989 ms**.

Both builds recorded the same piece, collider, minimap and bot counts, map order and final player positions. Across the ten arenas the harness counted 393,237 pieces. In 16 fixed-step captures the largest difference was 290 of 921,600 pixels. The comparison counts a pixel if any RGB channel differs.

Pilot updates now fill combat and movement fields directly in the public roster, skip idle effects and reuse stationary poses. The [integration checks](../../../game/tests/integration.gd) exercise hook casts, strikes, guards and the return to rest. The timings measure these changes together with the rendering changes.

## Minimum number of Free World block groups

Keep the current 180 m cells, original unscaled meshes, material overrides and visibility rules. Only fixed blocks eligible for the Basic detail switch participate. Inlays, independently culled trim and moving objects stay separate.

A MultiMesh has one mesh, one material override here and one culling cell. Two blocks in different cells, with different shapes or with different materials therefore require separate groups under these rules. The [surface test](../../../game/tests/surfaces.gd) independently counts **267 distinct combinations for 411 eligible blocks** using cell, mesh class, dimensions and material. [Free World](../../../game/arena.gd) emits one group per combination, keeping singletons as ordinary meshes. This meets the lower bound. Changing the cells, baking multiple shapes into new meshes or using different materials changes the problem.

A group can participate in several rendering passes. In the full-suite moving crowd test, mean total draw calls per frame fell from 908 to 884 while submitted primitives rose from about 605,100 to 611,200 because grouped blocks are culled together. The bound applies only to the count of these block groups. It gives no lower bound on frame time.

## Callback intervals

The values below are pooled p50 and p95 in milliseconds. Each cell shows baseline → candidate. The fixed-step scenarios use one physics tick per interval. The real-time crowd can execute different numbers of ticks, so it is useful for observing stalls but less controlled for comparing CPU work.

| Scenario | Intervals per build per comparison | Full suite p50 | Full suite p95 | Interleaved p50 | Interleaved p95 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Ten arena views | 3,600 | 7.66 → 8.38 | 10.56 → 11.63 | 8.93 → 8.47 | 12.79 → 11.60 |
| Movement in four arenas | 2,400 | 8.88 → 9.48 | 11.76 → 13.09 | 9.48 → 9.44 | 12.43 → 12.04 |
| Movement with 40 targets | 600 | 14.65 → 14.60 | 19.93 → 22.04 | 16.39 → 14.97 | 23.27 → 21.29 |
| Real-time crowd | 720 | 13.48 → 13.24 | 18.79 → 20.52 | 16.38 → 15.57 | 31.00 → 28.55 |
| Three live arenas | 2,160 | 7.59 → 7.98 | 11.06 → 10.89 | — | — |

The moving crowd exceeded budget in 199 → 197 of 600 intervals in the full suites and 288 → 191 in the interleaved runs. The direction of the p95 change reversed. With only two repetitions per build in each comparison, a general frame-rate improvement is unproven.

## Reproduce

Run from the repository root. The [comparison script](../../../tooling/compare-performance.ps1) checks workload fields, engine headers, sample counts and completion markers. It reports ranges, means and nearest-rank percentiles, counts over the 60 Hz budget and mean draw calls.

```powershell
$logs = "v2/docs/studies/performance/windows-20261226"
.\v2\tooling\compare-performance.ps1 "$logs/before" "$logs/after" | Format-Table -AutoSize
.\v2\tooling\compare-performance.ps1 "$logs/before" "$logs/after" -Interleaved | Format-Table -AutoSize
```

To collect fresh suites, use the [Windows setup](../../../game/README.md#local-editor-setup), provide the baseline game directory with `-Source` and run the same command without that argument for the candidate. Use `-Suite -Runs 2 -Capture` both times. For interleaved runs, reuse the two generated `timing.exe` files and their isolated profiles. Repeat the harness’s move, crowd and maps invocations in the order above, omitting capture. Use [the verification commands](../../../game/README.md#verify) for surface and integration checks.
