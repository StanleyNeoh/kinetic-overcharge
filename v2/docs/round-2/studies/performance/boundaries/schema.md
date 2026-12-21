# Boundary benchmark records

[Study](README.md) · [Godot log fields](../schema.md)

The numbered `baseline-N.txt` and `candidate-N.txt` files in each paired scenario use the parent study's UTF-8 log format, including every measured interval. Match on directory and positive integer N. Odd pairs run the baseline first and even pairs run the candidate first. The separate `trials` directory contains single exploratory runs of 120 intervals per map. Those runs do not enter the paired estimates.

| Directory | Workload | Candidate |
| --- | --- | --- |
| `planes` | Six pairs, 180 intervals per map | Tapered canyon with infinite barrier planes |
| `planes-cpu` | Three headless Free World pairs, 360 intervals | Same as `planes` |
| `final` | Eight pairs, 180 intervals per map | Finite barriers and local practice-floor collision, before the Reactor revision |
| `repeat` | Eight pairs, 360 intervals each in Orbit, Reactor, Neon District and Velocity | Same as `final` |
| `crowd`, `rested` | Twelve pairs each, 360 intervals in Free World, zero and eight seconds of rest per launch respectively | Same as `final` |
| `reactor` | Ten pairs, 360 intervals in Reactor, five seconds of rest per launch | Single Reactor floor |
| `verification` | Twelve pairs, 180 intervals per map, eight seconds of rest per launch | Final source including the single Reactor floor |

Full rotations run all ten districts in catalog order followed by Free World. All scenarios include forward motion and slot changes. Rest is zero unless specified. The four files in `trials` are `baseline-1` (original), `initial` (full canyon grid), `candidate-1` (tapered canyon) and `release` (finite walls before the Reactor revision).

The [comparison script](../../../../../tooling/compare-boundaries.ps1) checks map order, interval counts, viewport, preset, population and completion. Fixed-step samples must have one physics tick per interval and finish within 5 cm of the other build. Geometry and collision counts may change with the fixes. Headless samples have no rendering work. Real-time runs permit different tick counts and paths.

| Output | Meaning |
| --- | --- |
| Map, Pairs, Frames | Map slug, process pairs and total intervals per build. `districts` combines the selected maps except Free World. |
| Old / New P50, P95, P99 | Baseline / candidate nearest-rank percentiles of pooled intervals in milliseconds |
| Over | Number of intervals longer than 1/60 second |
| Calls, Primitives | Mean per frame over equally long samples |
| VideoMB | Mean end-of-sample video memory in decimal MB |
| EntryMs | Mean synchronous entry time in ms |
| TransitionMs | Mean per process of the sum of Home and time through the first callback for each selected destination, in ms. Entry is already included. |
| Change | Percentage change in the displayed statistic computed before rounding. Positive time changes are slower. |
| Upper95 | One-sided 95% upper bound in percent on the geometric mean of the paired ratios. Blank for unsupported sample sizes. |
| Below5 | Count of process pairs where the candidate statistic is below 1.05 times the baseline statistic |

For each process pair compute the statistic in each build, then take the natural log of candidate divided by baseline. With n pairs, sample standard deviation s and Student's t critical value at 0.95 with n−1 degrees of freedom, the bound is `100 × (exp(mean + t × s / sqrt(n)) − 1)`. It estimates run-to-run uncertainty assuming independent, approximately normal log ratios. The pooled change and the geometric mean can differ. Intervals within one process are correlated. Individual map bounds are diagnostic and have no multiple-comparison correction.

The [motion test](motion.gd) prints `MOTION`, starting height in metres, measured batch index, step count, total elapsed integer microseconds and final position in metres. Each height starts with an unrecorded warm-up batch. Elapsed time includes the loop and one reset per 90 steps. The test runs the controller and collision queries synchronously without rendering.

The `controller`, `walls` and `clipped` directories contain these motion logs. Baseline and planes are as above. In `walls`, the two wall samples use finite barriers with full-width physics. In `clipped`, the wall sample limits physical floor size to the playing area.

The `checks` directory retains headless gameplay output in UTF-8. Each file is named after the corresponding [test script](../../../../../game/tests/). The completion lines give pass and failure counts or the number of failures. These logs are excluded from timing calculations.
