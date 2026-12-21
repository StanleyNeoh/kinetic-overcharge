# Cost of closing the Ink arenas

| Field | Record |
| --- | --- |
| Question | Does sealing the arenas and fixing overlapping surfaces add 5% or more to median or p95 callback time? Check the ten districts together and 40-target Free World separately. |
| Build | V2.2, 21 December 2026. Baseline `cee37e2ec01d7e7a65a1ab67ee618d694707fced`. The final release uses the game source accompanying this report. Earlier iterations are identified below. Both exports use the same [benchmark scene](../../../../../game/tests/performance.gd). |
| Environment | Windows x64, Ryzen 7 4800H, GeForce RTX 2060, NVIDIA 560.94. Godot 4.8.stable.official.6b1d9928d, Windows release template, Compatibility OpenGL, Balanced, 1280 × 720, 0.85 world scale. Hidden window, Dummy audio, VSync disabled. Power state, temperatures and background activity unknown. |
| Method | Twelve alternating process pairs, seed 42, with eight seconds of rest before each launch. Ten districts in catalog order followed by Free World. Turn through 360° for 60 warm-up callbacks, then hold forward, turn once more and change slots every 60 callbacks. Each map contributes 180 measured intervals per process, one physics tick per interval. |
| Results | Across 21,600 intervals per build in ten districts, median 6.269 → 6.114 ms and p95 8.931 → 8.319 ms. Free World, 2,160 intervals per build, median 12.552 → 11.970 ms and p95 18.291 → 17.837 ms. All 24 runs completed. |
| Interpretation | Both workloads meet the 5% tolerance in this comparison. The largest observed district increase was Rift p95 at +2.17%. Several individual map bounds exceed 5%. Free World can still miss the 60 Hz budget. |
| Reproduction | [Commands](#reproduce) · [Raw samples](verification/) · [Schema and statistics](schema.md) |

## Release comparison

Times below are milliseconds between consecutive process callbacks. They include engine and scheduling work. Loading, warm-up and screenshots are excluded. A 60 Hz fixed simulation keeps movement comparable while the benchmark measures elapsed wall time at uncapped speed. The 5% limit was chosen before the comparisons as an engineering tolerance. The two primary scenarios use one-sided 95% upper bounds across **process pairs** for both median and p95. Individual maps are also shown to locate possible regressions.

| Scenario | Intervals per build | Median ms | Change | P95 ms | Change | P99 ms | Over 16.67 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| districts | 21600 | 6.269 → 6.114 | -2.47% | 8.931 → 8.319 | -6.85% | 11.601 → 9.523 | 18 → 14 |
| overcharge | 2160 | 7.671 → 7.539 | -1.72% | 11.411 → 9.442 | -17.26% | 15.419 → 12.911 | 17 → 14 |
| vertigo | 2160 | 6.515 → 6.241 | -4.21% | 8.515 → 7.727 | -9.25% | 9.887 → 9.401 | 0 → 0 |
| freefall | 2160 | 6.303 → 6.069 | -3.71% | 9.263 → 8.042 | -13.18% | 11.533 → 9.639 | 0 → 0 |
| velocity | 2160 | 5.974 → 5.84 | -2.24% | 7.866 → 7.151 | -9.09% | 9.495 → 7.824 | 0 → 0 |
| rift | 2160 | 5.835 → 5.76 | -1.29% | 7.335 → 7.494 | 2.17% | 8.769 → 8.765 | 0 → 0 |
| reactor | 2160 | 7.326 → 7.203 | -1.68% | 9.409 → 8.782 | -6.66% | 11.457 → 9.705 | 1 → 0 |
| undertow | 2160 | 5.586 → 5.503 | -1.49% | 7.382 → 7.107 | -3.73% | 8.457 → 7.976 | 0 → 0 |
| avalanche | 2160 | 6.725 → 6.671 | -0.8% | 9.85 → 8.664 | -12.04% | 13.563 → 9.678 | 0 → 0 |
| orbit | 2160 | 5.441 → 5.282 | -2.92% | 7.652 → 6.785 | -11.33% | 9.137 → 7.394 | 0 → 0 |
| neon-district | 2160 | 6.326 → 6.233 | -1.47% | 8.805 → 7.821 | -11.18% | 10.389 → 8.882 | 0 → 0 |
| free-world | 2160 | 12.552 → 11.97 | -4.64% | 18.291 → 17.837 | -2.48% | 21.635 → 21.338 | 259 → 186 |

The upper bounds on slowdown in the ten districts were **1.49% for median time and 1.96% for p95**. Free World with 40 targets had bounds of **2.29% and 4.11%**. The district median was within tolerance in 11 of 12 pairs and p95 in all 12. In Free World the counts were 11 and 10 respectively. Both builds still missed the 16.67 ms budget at p95 in Free World after the full rotation.

The largest observed increase was +0.159 ms at Rift p95. No district's pooled median or p95 rose by 5%. Individual uncertainty is larger. The p95 upper bounds were 10.49% for Overcharge, 8.08% for Rift and 5.67% for Neon District. Avalanche's median upper bound was 5.12%. The data therefore support the threshold across the rotation and leave some individual cases unresolved. The large pooled improvements are sensitive to slow baseline runs.

| Other measures | Baseline | Revised | Change |
| --- | ---: | ---: | ---: |
| Mean sum of ten district transitions through the first callback | 5,430.547 ms | 5,260.949 ms | −3.12% |
| Mean Free World transition after the ten districts | 817.961 ms | 845.310 ms | +3.34% |
| Mean district draw calls per interval | 447.703 | 450.354 | +0.59% |
| Mean district primitives per interval | 604,162 | 606,475 | +0.38% |
| Mean district video memory at sample end | 114.004 MB | 114.040 MB | +0.036 MB |

Overcharge is already available at setup. The transition upper bounds were +2.54% for the ten districts and +10.70% for Free World. The latter includes returning from Neon District and opening practice. Free World's synchronous entry alone averaged 73.632 → 73.588 ms. Loading is reported separately from the movement threshold.

The first eight pairs had upper bounds of +4.50% for district median and +5.40% for district p95. The sixth baseline process had a 13.181 ms district p95. I extended the sample to twelve pairs using `-Resume`, kept all eight original pairs and maintained the order and rest interval. The interval estimates describe this sample. Because the decision to extend it followed inspection of the first eight pairs, their nominal confidence level does not account for sequential testing.

## Gameplay checks

The [headless checks](checks/) passed at the final revision. They covered 14,137 boundary and surface checks, 4,210 integration checks, 318 walking routes, 117 launch pads, 321 access tests, 549 gate approaches, 27 surface checks and both training suites. The [boundary test](../../../../../game/tests/boundaries.gd) checks the independent terrain collider, high-speed approaches to limits and corners, damage and grapple behaviour. These checks sample the world and cannot rule out every possible clipping angle.

## Earlier builds and follow-up runs

The [first rotation with finite walls](final/) used eight pairs without a rest interval. This build includes the Rift and practice optimizations below. It precedes the last change to Reactor. The ten-district median changed by −0.28%, p95 by −4.15% and total transition time by +0.02%. Both timing bounds were below 5%. Orbit p95 rose 7.29%.

For Free World at the end of the rotation the upper bounds were +6.50% and +10.80%. Its average transition rose from 798 to 860 ms (+7.78%). Median rose 1.13% and p95 fell 0.85% but this sequence alone cannot exclude a 5% regression. Its p95 also exceeded the 16.67 ms budget on both builds.

To check the noisy results, the [same releases](../../../../../tooling/benchmark-boundaries.ps1) ran [Free World alone](crowd/) in twelve pairs and [four districts](repeat/) in eight pairs. Each turn lasted 360 measured callbacks. Orbit had the only district p95 increase over 5%. Reactor's transition rose 6.10%. Neon District and Velocity also had p95 bounds above 5%. These follow-ups use different map orders and longer routes. Their measurements stay separate from the full rotation.

The four-district retest lowered Orbit's observed p95 change to +2.31% but raised Reactor's to +10.46%. The two routes differ, so the original figures remain separate. Orbit submitted exactly the same primitive and draw call counts in both builds on both routes. Reactor was drawing the new floor beneath the existing platform and freight yards. One continuous concrete floor now spans all three areas at −20 m. It replaces their overlapping surfaces and omits 72 fully buried supports. The [Reactor-only retest](reactor/) used the final build with ten pairs and a five-second rest before each launch.

The [uninterrupted crowd test](crowd/) had large swings between launches. Baseline p95 alone ranged from 14.864 to 20.594 ms. The candidate had two launches above 20 ms. I repeated the same twelve pairs with [eight seconds of rest](rested/) before **every** process. These results include all launches in both scenarios. They cannot establish why the uninterrupted results varied.

| Scenario | Intervals per build | Median ms | Change | P95 ms | Change | P99 ms | Over 16.67 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| orbit | 2880 | 5.299 → 5.211 | -1.66% | 6.974 → 7.135 | 2.31% | 8.33 → 8.793 | 7 → 6 |
| reactor | 2880 | 7.107 → 7.275 | 2.36% | 8.812 → 9.734 | 10.46% | 9.71 → 11.703 | 0 → 2 |
| neon-district | 2880 | 6.045 → 6.089 | 0.73% | 7.836 → 7.791 | -0.57% | 8.752 → 8.567 | 1 → 0 |
| velocity | 2880 | 5.758 → 5.781 | 0.4% | 7.129 → 7.163 | 0.48% | 8.117 → 7.786 | 0 → 0 |
| reactor, revised floor | 3600 | 7.198 → 7.36 | 2.25% | 9.28 → 9.451 | 1.84% | 10.852 → 11.304 | 10 → 11 |
| free-world, continuous | 4320 | 11.607 → 11.982 | 3.23% | 17.087 → 19.25 | 12.66% | 20.835 → 23.197 | 253 → 438 |
| free-world, rested | 4320 | 10.68 → 10.831 | 1.41% | 14.886 → 15.074 | 1.26% | 16.478 → 16.895 | 38 → 50 |

On its isolated route the revised Reactor averaged 517.9 draw calls and 790,376 primitives per interval compared with 520.4 calls and 794,561 primitives originally. Median and p95 upper bounds were +4.54% and +5.56%. The p95 bound still crosses 5%. The largest individual candidate p95 was 11.408 ms. Its average transition took 524.9 ms versus 515.6 ms (+1.79%).

In the rested Free World test, the median and p95 upper bounds were +3.18% and +3.41%. The mean transition increased from 231.3 to 251.3 ms (+8.64%). With continuous launches it changed from 261.3 to 261.7 ms (+0.14%). The 5% tolerance applies to movement, and the load measurements are reported separately. Free World and its dependencies were unchanged by the final Reactor edit.

## What the measurements changed

**Rift.** Extending the dense grid across the entire horizon added 36,288 triangles. Four tapered strips now join every existing edge vertex to 32 segments per side, then space later rows farther apart. That adds 5,272 triangles, an 85.5% reduction in the extra geometry. The same mesh provides visible rock and solid ground. [Exploratory runs](trials/) used 120 intervals per map. The tapered-strip trial preceded the practice-floor changes.

| Rift trial | Mean rendered primitives | Synchronous entry ms | Median ms |
| --- | ---: | ---: | ---: |
| Baseline | 795,390 | 691.952 | 5.438 |
| Full grid | 976,830 | 776.315 | 6.013 |
| Tapered strips | 821,750 | 691.800 | 5.433 |
| Finite-wall build warm-up | 821,750 | 1,315.816 | 7.862 |

The slow fourth warm-up illustrates why single launches are unreliable. Primitive counts include repeated rendering passes. Compare the paired runs above for timing.

**Collision.** With tapered strips and six infinite collision planes, the [first six pairs](planes/) showed ten-district median −1.77%, p95 +0.71% and Free World median +9.05%, p95 +12.29%. A [headless test](planes-cpu/) of Free World with three 360-interval pairs showed +2.79% and +2.00% respectively, with wide uncertainty. To isolate movement, the [controller test](motion.gd) repeated 90 forward steps 200 times per batch on the practice floor and in open air. Each number below is the median of three batches after warm-up, in microseconds per step.

| Test in run order | Ground | Air |
| --- | ---: | ---: |
| [Baseline](controller/baseline.txt) | 77.42 | 23.01 |
| [Infinite planes](controller/planes.txt) | 95.10 | 25.67 |
| [Overlapping boxes](walls/walls.txt) | 89.00 | 22.84 |
| [Infinite planes](walls/planes.txt) | 92.57 | 24.80 |
| [Baseline](walls/baseline.txt) | 74.18 | 21.99 |
| [Overlapping boxes](walls/walls2.txt) | 88.58 | 23.01 |
| [Boxes and original floor collision area](clipped/walls.txt) | 77.62 | 21.87 |
| [Baseline](clipped/baseline.txt) | 78.18 | 22.24 |

Finite walls let the physics engine reject distant barriers. Each is 32 m thick and overlaps its neighbours. A pilot at 400 m/s travels 6.67 m in a normal tick. Limiting the practice floor's collision and occlusion to its original area removed the remaining ground cost in this test. The rendered floor continues beyond the flight limit. The clipped trial used the same Free World dimensions as the final release, before making those limits explicit per floor. These editor timings are diagnostic. They exclude rendering and frame scheduling.

## Scope

One machine, one quality preset and scripted turns near spawn. No shooting or multiplayer traffic during timed intervals. Free World includes 40 moving targets. School is covered by functional tests only. Display latency, battery use, peak memory and performance on other devices are unknown. Timing variability is visible in the raw logs. Treat map-level trends as exploratory.

## Reproduce

Run in PowerShell at the repository root with the [Windows editor and template](../../../../../../docs/agents/godot-windows.md). Use a new output directory for each run. The [exporter](../../../../../tooling/benchmark-windows.ps1) stages each project separately and prints its directory on the first line. It leaves the game's normal entry point intact.

```powershell
$work = New-Item -ItemType Directory -Path build/ink-compare
git archive --format=tar --output="$work/baseline.tar" cee37e2 v2/game
tar.exe -xf "$work/baseline.tar" -C "$work"
$maps = 'overcharge','vertigo','freefall','velocity','rift','reactor','undertow','avalanche','orbit','neon-district','free-world'
$before = & .\v2\tooling\benchmark-windows.ps1 -Source "$work/v2/game" -Runs 1 -Move -Frames 120 -Maps $maps
$after = & .\v2\tooling\benchmark-windows.ps1 -Runs 1 -Move -Frames 120 -Maps $maps
$a = $before[0] -replace '^Benchmark files in ', ''
$b = $after[0] -replace '^Benchmark files in ', ''
.\v2\tooling\benchmark-boundaries.ps1 -Baseline $a -Candidate $b -OutputDirectory "$work/verification" -Pairs 12 -RestSeconds 8
.\v2\tooling\benchmark-boundaries.ps1 -Baseline $a -Candidate $b -OutputDirectory "$work/crowd" -Maps free-world -Frames 360 -Pairs 12
.\v2\tooling\benchmark-boundaries.ps1 -Baseline $a -Candidate $b -OutputDirectory "$work/repeat" -Maps orbit,reactor,neon-district,velocity -Frames 360 -Pairs 8
.\v2\tooling\benchmark-boundaries.ps1 -Baseline $a -Candidate $b -OutputDirectory "$work/rested" -Maps free-world -Frames 360 -Pairs 12 -RestSeconds 8
.\v2\tooling\benchmark-boundaries.ps1 -Baseline $a -Candidate $b -OutputDirectory "$work/reactor" -Maps reactor -Frames 360 -Pairs 10 -RestSeconds 5
foreach ($run in 'verification','crowd','repeat','rested','reactor') {
    .\v2\tooling\compare-boundaries.ps1 -Directory "$work/$run"
}
```

These commands rerun the scenarios against the current game. The archives preserve the measurements of intermediate builds. To reanalyse the archived results, run the [comparison](../../../../../tooling/compare-boundaries.ps1) directly. For the controller test use the existing staged directories from the commands above.

```powershell
$study = 'v2/docs/round-2/studies/performance/boundaries'
.\v2\tooling\compare-boundaries.ps1 -Directory "$study/verification"
.\v2\tooling\compare-boundaries.ps1 -Directory "$study/planes-cpu" -Mode cpu
$godot = '.\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe'
$script = (Resolve-Path "$study/motion.gd").Path
foreach ($build in $a,$b) {
    & $godot --headless --path "$build/game" --script $script
}
foreach ($suite in 'boundaries','ink','walk','access','training','training_range','surfaces') {
    & $godot --headless --path v2/game --script "res://tests/$suite.gd"
}
```
