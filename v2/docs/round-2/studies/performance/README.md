# Ink performance on Windows

The [arena boundary comparison](boundaries/README.md) tests the subsequent terrain, collision and surface changes against their immediate predecessor.

| Field | Record |
| --- | --- |
| Question | Which changes reduce time spent entering and flying through the ten districts and training with 40 targets? How close does the game get to a 100× speedup? |
| Build | V2.2, 21 December 2026. [Baseline](2026-12-21/baseline/) at `ac33dfe5b9a2e6c4e605e9d806a7e40cda6a1faa` and the [optimized release](2026-12-21/candidate/) from the working tree accompanying this report. |
| Environment | Windows x64, Ryzen 7 4800H, GeForce RTX 2060, NVIDIA 560.94. Godot 4.8.stable.official.6b1d9928d, Windows release template, OpenGL Compatibility, 1280 × 720, Balanced, 0.85 world scale. Hidden window, Dummy audio, VSync disabled. Power state, temperature and other system activity unknown. |
| Method | Three processes per scenario and build, seed 42. Warm up with 60 callbacks turning through 360°, then record another full turn. Fixed 60 Hz simulation for matched work, real time for a separate check. 14,220 measured intervals per build, excluding loads, warm-up and captures. |
| Results | Median time across all ten maps fell 12.3%. Moving Free World p95 fell 76.0%. The median combined synchronous cost of nine map changes fell from 10.44 to 4.27 seconds. One bot objective failed identically in both builds. |
| Interpretation | Large gains in preparation and crowd rendering, smaller gains during solo flight. A 100× game-wide gain was not measured. Repeated tests on one machine cannot establish an absolute optimum. |
| Reproduction | [Runner](../../../../tooling/benchmark-windows.ps1) · [Comparison](../../../../tooling/compare-benchmarks.ps1) · [Schema](schema.md) · [Commands](#reproduce) |

## Flight and training

Times are wall-clock milliseconds **between process callbacks**, baseline → candidate. They include engine and scheduling time. They do not measure display presentation, input latency or network performance. P95 is the interval that 95% of samples meet or beat. The last column counts intervals over 16.67 ms. The two indented rows divide the movement run into district and Free World samples.

| Scenario | Intervals per build | Median ms | P95 ms | P99 ms | Mean ms | Over 60 Hz budget |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Ten districts, fixed | 5400 | 7.09 → 6.22 | 9.63 → 8.27 | 10.43 → 9.18 | 7.27 → 6.37 | 0 → 1 |
| Movement and equipment swaps, fixed | 4500 | 8.16 → 6.88 | 24.37 → 12.71 | 59.37 → 14.33 | 11.15 → 7.52 | 685 → 7 |
| ↳ Four districts | 3600 | 7.67 → 6.62 | 10.19 → 8.11 | 22.08 → 8.85 | 8.06 → 6.60 | 71 → 3 |
| ↳ Free World, 40 targets | 900 | 19.46 → 10.84 | 59.37 → 14.26 | 64.26 → 15.70 | 23.51 → 11.21 | 614 → 4 |
| Three districts, real time | 3240 | 4.04 → 3.65 | 11.23 → 8.69 | 12.35 → 9.70 | 5.35 → 4.50 | 0 → 0 |
| Free World, real time | 1080 | 25.57 → 8.68 | 90.00 → 13.72 | 95.80 → 15.48 | 41.08 → 8.40 | 724 → 3 |

In the matched 40-target run the count of intervals over the 60 Hz budget fell from 614 to 4 out of 900, a factor of 153.5. In real time it fell from 724 to 3 out of 1,080. The ratios of these small event counts are sensitive to outliers. They measure how often the budget was exceeded and cannot be interpreted as frame-rate multipliers.

Moving runs hold forward during a turn and select a slot every 60 callbacks. They exercise weapon swaps and movement near spawn. All fixed runs matched the physics tick count, final positions in the moving runs, arena piece counts, collision totals, minimap footprints and bot counts. Targets cycle through their default movements, including temporary despawns. No shots are fired in the timing loop. The separate hit and combat tests cover those interactions.

- The pooled moving Free World p95 improved 4.16×. Individual p95s ranged from 58.01–60.50 ms before to 14.04–14.33 ms after. Draw calls averaged 2274 → 918 and primitives averaged 4505073 → 534660. End-of-run video memory was 387.87 → 315.74 MB.
- Real-time Free World p95 improved 6.56×. Individual p95s ranged from 86.73–93.68 ms before to 12.91–14.29 ms after. The 360 callbacks covered 873, 868, 920 physics ticks before and 179, 185, 182 after. Slow frames cause catch-up ticks. Use the fixed runs to compare equal simulation work.
- Ten-map median intervals ranged from 6.70–7.44 ms before to 6.17–6.33 ms after. Intervals exceeding 8.33 ms fell from 1069 to 249 out of 5,400. Across the same runs, draw calls averaged 537.1 → 459.6. Batching can draw extra triangles at cell boundaries. Average primitives changed from 608672 to 612553 and median end-of-map video memory changed from 98.57 to 110.62 MB. These memory snapshots do not capture peaks.

### District breakdown

Each row pools 540 fixed-step intervals per build. Geometry counts apply to both builds.

| District | Pieces / solids | Median ms | P95 ms | Mean draw calls |
| --- | ---: | ---: | ---: | ---: |
| overcharge | 36692 / 36692 | 9.37 → 7.62 | 10.57 → 8.95 | 1011 → 602 |
| vertigo | 48145 / 48145 | 7.10 → 6.50 | 8.46 → 7.83 | 638 → 591 |
| freefall | 35745 / 35745 | 7.01 → 6.18 | 9.02 → 8.03 | 513 → 486 |
| velocity | 39419 / 39419 | 6.80 → 5.92 | 7.99 → 7.10 | 368 → 341 |
| rift | 46736 / 46736 | 6.98 → 5.96 | 8.35 → 7.25 | 387 → 357 |
| reactor | 36919 / 36919 | 8.01 → 7.56 | 9.73 → 9.23 | 563 → 534 |
| undertow | 36868 / 36869 | 6.23 → 5.39 | 7.85 → 6.68 | 368 → 336 |
| avalanche | 37386 / 37386 | 7.76 → 6.55 | 9.80 → 7.95 | 703 → 591 |
| orbit | 37671 / 37671 | 6.19 → 5.23 | 7.98 → 6.35 | 338 → 303 |
| neon-district | 37718 / 37718 | 6.74 → 6.17 | 8.15 → 7.55 | 484 → 456 |

## Loading

The benchmark calls Home before every destination. Initial Overcharge is already available at setup. The following nine transitions measure the return to Home plus entry into the next map. They omit menu dwell time. Times to the next callback include entry.

| Median over three runs | Baseline | Candidate | Ratio |
| --- | ---: | ---: | ---: |
| Nine synchronous transitions | 10.44 s | 4.27 s | 2.45× |
| Nine transitions through the next callback | 11.69 s | 4.98 s | 2.35× |
| Home after a non-default district, 24 calls | 613.91 ms | 68.10 ms | 9.01× |
| Individual entries, 27 calls | 549.64 ms | 351.11 ms | 1.57× |

### Normal Windows release

I launched the regular Windows executable with a separate profile, a hidden 1280 × 720 window, Dummy audio, fixed 60 Hz simulation and `--quit-after 10`. The [paired launch log](2026-12-21/startup.csv) alternates order. The first pair took 4,344 → 3,115 ms. After that warm-up the median elapsed time through ten frames and shutdown was **3,617 → 2,201 ms** (39.1% less). This includes Windows process and shutdown overhead. Time until the title first becomes interactive is unknown. The optimized PCK was 318,986,252 bytes versus 316,921,752 bytes originally, a 0.65% increase.

The [packed audio check](2026-12-21/sound_bank.txt) ran the same synthesis and loading code three times in a headless editor. All PCM samples, stream format, loop settings and final generator state matched. Ratios compare medians. They measure preparation only.

| Preparation | Synthesized | Loaded | Ratio |
| --- | ---: | ---: | ---: |
| All 38 cue streams | 803.105 ms | 2.168 ms | 370.4× |
| All ten eight-second ambience loops | 591.451 ms | 3.364 ms | 175.8× |

The game loads ambience as arenas are visited. The loop total cannot be subtracted from a single launch. Audio playback latency and actual device performance were not tested.


## What changed

- Home can restore the selection without rebuilding Overcharge underneath the menu. World assembly reuses materials, collision shapes, convex hull vertices and immutable scans. Geometry remains individually collidable. Returning to play realizes a deferred selection even if the chosen map ID has not changed.
- Rigid hands and sleeves use combined meshes. The charge light remains separate. A weapon change for the same class reuses both hands. Districts batch isolated opaque tapered pieces within their existing cells. The minimap retains building footprints, uses their height bounds in a shader, and keeps moving markers separate. Bloom and screen-space reflections retain mipmaps.
- Exports prepare GLBs as binary scenes, build levels of detail and synthesize audio. Editor play caches generated models and sound data under `.godot/` with input signatures. Source changes invalidate the associated data.
- At roughly ten pixels of standing height, a distant pilot uses the simplified weighted mesh with vertex tints and up to two material passes. The approximation loses some fine material and lighting detail. Limb samples drop from a nominal 24 Hz to 12 Hz at this distance. Travel, deployment, simulation, targeting and damage keep their original timing. Zooming or approaching restores the full panels. Staggered updates spread skinning work across frames.
- Only Free World enables occlusion culling for large opaque static blocks on native graphical builds. Rim and scanner effects bypass it. The previous viewport setting is restored on exit. Combat skips empty smoke searches and groups hostile sighting candidates by team. Sweeps share a sorted roster and still exclude their owner.

## What can be proved

Three counts have a simple lower bound. Each counts a specific operation, so the minimum is zero.

- For an empty cloud list, [visibility](../../../../game/team_combat.gd) clears the previous results and returns before iterating over targets. This makes zero smoke pair checks even with 40 targets.
- With the verified bank and loops present, the [runtime audio path](../../../../game/effects.gd) returns the packed data before synthesis. That leaves zero runtime sample-generation passes for those clips. Export still pays for generation.
- When restoring a different district behind Home, [offline](../../../../game/main.gd) creates a pending selection and [arena setup](../../../../game/arena.gd) returns before construction. That transition builds zero hidden districts. The selected district is still built on entry.

These bounds apply only to the named operations. Other work remains in the same calls.

## Limits of the result

A 100× reduction in ten-map median interval would require about **71 µs**, compared with **6223 µs** measured. In a [diagnostic with both the HUD and 3D disabled](2026-12-21/trials/base-idle.txt), baseline Overcharge and Vertigo still took 1,676 and 1,277 µs at the median. A [40-target diagnostic](2026-12-21/trials/linear-none.txt) with both disabled still took 6,048 µs. These runs illustrate remaining engine and simulation costs. They are neither a lower bound on a different implementation nor evidence of a global optimum.

The measurements cover one computer and one preset with unregulated system load. The three repeats describe observed variation. Callback timings are correlated, and percentile changes smaller than the run-to-run spread warrant caution. Full races, active network combat, other graphics presets, low-end hardware, sound hardware and browser exports remain unmeasured.

## Verification

- The [Windows PCK](2026-12-21/check.txt) passed 4,210 integration checks across all ten districts and 50 courses. The [pilot test](2026-12-21/pilot_hits.txt) passed 330 checks, including eye landmarks across poses, distant skinned surfaces, restoration of the original panels and through-wall rim flags.
- The [walking test](2026-12-21/walk.txt) passed 318 routes over 258,213 ticks and checked 117 launch pads. The [access test](2026-12-21/access.txt) reached 321 sites and checked 549 gate approaches. The [team rules](2026-12-21/team_rules.txt) passed 1,062 checks.
- The ten matched 1280 × 720 images from the first stationary turn had normalized RMS differences of 0.00147–0.00997 with ImageMagick `compare -metric RMSE`. This covers one camera view per district. Animated surfaces, lighting and the new mesh and material passes can change pixels. I also inspected the near lineup and the target field above the ramp. These spot checks cannot verify every pose, zoom transition or camera.
- The [editor cache test](2026-12-21/ink_cache.txt) confirmed a hit for identical input and a miss for a same-length edit. One [cold](2026-12-21/trials/source-cold.txt) and one [warm](2026-12-21/trials/source-warm.txt) editor process ran Overcharge, Vertigo and Free World. Game scene setup was 1,844 → 1,025 ms. Free World entry through the next callback was 2,726 → 872 ms. These are separate source-play observations, excluded from release results.

Reactor deserves a separate check. In the ten-map suite its p99 rose from 10.316 to 10.854 ms. One interval reached 20.141 ms. I ran three more 360-interval fixed-step turns per build in Reactor alone, alternating which build ran first. The [focused runs](2026-12-21/trials/) gave a pooled median of 8.040 → 7.613 ms, p95 of 9.843 → 9.742 ms and p99 of 11.095 → 11.068 ms. The candidate maximum still rose from 16.608 to 17.218 ms. These follow-ups show no consistent p99 advantage in Reactor. They remain separate from the main sample.

The shipped Windows ZIP contains 11 files. Each uncompressed entry matched its loose release file by SHA-256. The archive is 358,381,861 bytes with SHA-256 `a7735d4adeae3a2df4c9cca838cca059f33949e5c58918cfe9f8e417fad19104`.

## Experiments and rejected results

The [trial logs](2026-12-21/trials/) document individual changes and controls. Exploratory timings below are single runs with different code and cache states. The main comparison uses the numbered baseline and candidate runs only.

| Trial | Observation and decision |
| --- | --- |
| [Early baseline](2026-12-21/trials/baseline1.txt) | An equality assertion rejected Undertow's 36,869 solids for 36,868 pieces. The integration test permits extra collision shapes. The runner now checks coverage and the comparison checks equal counts across builds. |
| [Render thread](2026-12-21/trials/base-thread.txt) | Separate threading gave 10.02 ms median on Overcharge and 9.93 ms on Vertigo with a VSync warning. Left the default scheduler in place. |
| [Before batching](2026-12-21/trials/base-a.txt) and [after](2026-12-21/trials/batch-a.txt) | Overcharge went from 1,011 to 602 calls per frame. Removing the HUD, shadows or 3D was diagnostic only. The measured game retains all three. |
| [First converted rig](2026-12-21/trials/packed-move.txt) | The editor emitted importer nodes. Missing irises invalidated the apparent speedup. The exporter now converts them to renderable meshes, rejects empty models and verifies eyes in the pack. |
| [Automatic levels](2026-12-21/trials/lod-move.txt) and [staggered poses](2026-12-21/trials/pose-move.txt) | Automatic levels reduced submitted primitives, but crowd p95 was still 55.95 ms. Staggering and retaining still poses brought it to 27.45 ms. |
| [Compact buffers alone](2026-12-21/trials/far-move.txt) | Reported crowd memory fell by about 110 MB, but p95 rose to 28.63 ms. Rejected this version. |
| [Linear filter and crowd work](2026-12-21/trials/linear-move.txt) and [combined distant skin](2026-12-21/trials/before-culling-move-1.txt) | P95 fell from 23.28 to 16.07 ms. The first [tint trial](2026-12-21/trials/tint-move.txt) overlapped other checks. Separate repeat runs verified the effect. |
| [Occlusion everywhere](2026-12-21/trials/occlusion-map.txt) and [moving](2026-12-21/trials/occlusion-move.txt) | Box occluders reduced moving crowd p95 to 13.87 ms, but district medians rose despite fewer calls. Applied culling only to the Free World blocks. |
| [Overlapping maps](2026-12-21/trials/overlap-maps-1.txt) and [movement](2026-12-21/trials/overlap-move-1.txt) | The access test was still running at the start. Both measurements were excluded and repeated. |

The first local import command split a single PowerShell argument into characters. After correcting the invocation, import passed. The initial controls invocation used an empty profile without the required configuration phase. Both phases then passed. The [baseline](2026-12-21/trials/base-objective.txt) and [candidate](2026-12-21/trials/new-objective.txt) objective logs agree line for line. Overcharge side 0 picked up the flag at tick 902 and failed to deliver it by tick 2,400. This existing gameplay failure remains open.

## Reproduce

Run from the repository root in PowerShell with the [Windows toolchain](../../../../../docs/agents/godot-windows.md), the 4.8 release template and the same Round 2 art. Use a fresh folder for the archived source. Each run prints its output folder. Keep the machine idle and run one suite at a time.

```powershell
$source = "build/ink-perf/baseline-source"
New-Item -ItemType Directory -Path $source | Out-Null
git archive --format=tar --output="$source/game.tar" ac33dfe5b9a2e6c4e605e9d806a7e40cda6a1faa:v2/game
tar.exe -xf "$source/game.tar" -C $source
.\v2\tooling\benchmark-windows.ps1 -Source $source -Suite -Runs 3 -Capture
.\v2\tooling\benchmark-windows.ps1 -Suite -Runs 3 -Capture
.\v2\tooling\build-windows.ps1 -Zip
```

The runner copies the [measurement scene](../../../../game/tests/performance.tscn) to a disposable project, changes only the staged entry point, imports and exports it, and launches hidden processes with a separate profile. Normal releases exclude tests. The first repetition takes images after sampling. Raw data here combine two freshly exported baseline suite repetitions with an earlier third repetition of each scenario at the same revision, engine, harness timing loop, seed, settings and motion. The earlier harness lacked the later post-measurement panel and viewport checks. All three candidate repetitions use the final runner. Ordering was not randomized. Shader and OS caches were not flushed.

To regenerate the pooled numbers from the archived evidence, use the following command. For a fresh comparison, substitute the two printed run directories.

```powershell
$data = "v2/docs/round-2/studies/performance/2026-12-21"
.\v2\tooling\compare-benchmarks.ps1 -Baseline "$data/baseline" -Candidate "$data/candidate" |
    Format-Table Scenario, Frames, OldMedianMs, NewMedianMs, OldP95Ms, NewP95Ms, OldOver60Hz, NewOver60Hz
```

For the focused Reactor follow-up, run `benchmark-windows.ps1 -Maps reactor -Frames 360 -Runs 3` for each source. For the source-play check, import the project, then launch the editor binary with `--path v2/game res://tests/performance.tscn --fixed-fps 60 --audio-driver Dummy --resolution 1280x720 -- overcharge vertigo free-world --frames=180` twice from a clean import cache with a separate profile. The [game verification guide](../../../../game/README.md#verify) lists the world and controller checks. For the input test run `res://tests/controls.gd` first with `-- --configure` and then without user arguments, using the same disposable profile. The [pack checker](../../../../tooling/build-windows.ps1) runs the packed integration, pilot and audio tests and writes their logs under `build/ink-game/export/`.
