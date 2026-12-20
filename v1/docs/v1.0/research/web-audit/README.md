# Web performance and combat audit

[Data schema](schema.md) · [Benchmark schema](../../../../../docs/agents/schemas/benchmark.md)

| Field | Record |
| --- | --- |
| Question | Did rendering changes reduce draw calls and keep callback intervals within 16.67 ms? |
| Build | V1.0 research, 19 December 2026. Control `95430b5`, final revision unknown. |
| Environment | Windows, Godot 4.8, Chrome 159, Ryzen 7 4800H, RTX 2060, 1280 × 720. |
| Method | Move on Overcharge with one bot. Sample draws for two seconds and callback intervals for ten seconds. Repeat the final run. |
| Results | Median draws per callback fell from 1,826 to 682. Intervals above 33.33 ms fell from 14 of 462 to 0 of 996, then 1 of 979. |
| Interpretation | The final p95 was 10.1 ms and the repeat p99 reached 20 ms. Callback timing alone cannot establish GPU time or displayed frame rate. |
| Reproduction | [Method](method.md) · [Commands](#verification-and-reproduction) · [Browser data](browser.json) |

Measured on Windows on 19 December 2026. The control is `95430b56f39deecdb13581d2f9856e257ea85452`. All results below are local. No production service or private player data was used.

## Scope and decisions

The [runtime inventory](inventory.csv) covers 51 GDScript files and 10 shaders, 17,152 lines excluding tests and add-ons. The counts are text matches for callbacks, rays, drawing and construction, including definitions. They do not measure how often a site runs. I followed the paths for loading settings, building scenes, rendering a frame, moving a pilot, resolving combat, running bots and sending a player view. I exercised the packaged game as well as headless fixtures. This is a performance and gameplay audit. It does not certify every line, dependency, device, server deployment or possible match.

| Area | Finding and change | Cost or remaining risk |
| --- | --- | --- |
| Settings and environment | New Balanced profiles disable fog and weather. High, Ultra and individual controls retain them. Disabled atmospheric banks skip generation. Volumetric noise loads on demand. | Old profiles keep their saved settings. Select Balanced in Settings → Graphics to opt in. First use of dense smoke or blindness can pay initialization cost. |
| Web graphics | Balanced uses 70% 3D resolution, Basic surfaces, small details within 80 m, local lights off, simple smoke and 1 km render distance. HUD text stays at viewport resolution. | More visible edges and flatter surfaces. Gameplay smoke still obscures targets. Picking High costs more. |
| Arena | Grouped repeated plates, vents, tower trim and grid lines. Basic groups Overcharge blocks by color and 180 m cell. Cover, gates and physics retain their own lifetimes. | Batches cull as a unit. Original meshes stay resident for instant detail changes. Other arenas do not inherit Overcharge's static batching. |
| HUD and input | Replaced per-footprint rotation and polygon triangulation on the minimap with a shared transform and rectangle draws. Live contacts keep their own transforms. Tested pointer lock, movement, unlock and resumption. | The timed browser sample is a reproducible stationary view after movement. It misses sustained camera turns and busy multiplayer combat. |
| Physics and combat | Reuse each pilot's ray parameters. Skip empty smoke tests and inactive timer writes. Reject disjoint swept contacts along X or Z only when both endpoints are beyond the same side of the 0.76 m limit. | Pairs that could cross still use the full segment test. No change to simulation rate, projectile resolution or match clock. |
| Match and network | Reuse the sighting roster and sort only simultaneous deaths by stable slot. Kept update rates, message formats and authority intact. | Building one host view understates the cost of several connected peers. Delayed local fixtures cannot establish internet latency or packet loss behavior. |
| Training, records and docs | Beacon uses previously changed weapon accuracy. Excluded both hits and attempts. Corrected obsolete bow, coin and damage descriptions in [PLAY](../../PLAY.md) and the [glossary](../../../../../docs/GLOSSARY.md). | Existing records stay intact. Pursuit and race rules were left alone. |

## Browser evidence

Windows, Ryzen 7 4800H, GeForce RTX 2060 via ANGLE D3D11, Godot 4.8.stable.official.6b1d9928d, Chrome 159.0.8154.60 headless, Playwright 1.66, 1280 × 720. Fresh contexts on loopback. The target was 16.67 ms per frame. Intervals are consecutive browser animation callbacks, quantized at about 10 ms here. These measure scheduling plus application load. They cannot count displayed frames, give GPU duration or reliably classify a single frame against 16.67 ms.

The browser probe creates a lobby, adds one bot, starts Overcharge, holds forward and jump for 2.8 seconds, releases both and settles. It counts four WebGL2 draw entry points for two seconds, restores them and then measures ten seconds of callbacks. It saves screenshots and tests pause and resume through pointer lock. Draw counts are medians per callback. The last column counts intervals longer than 33.33 ms.

| Build in run order | Draws | Intervals | Median ms | p95 ms | p99 ms | Slow |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Control A1 | 1,825 | 407 | 20.1 | 40 | 50.1 | 25 |
| Graphics changes B1 | 879 | 419 | 20 | 40 | 50 | 30 |
| Graphics changes B2 | 880 | 523 | 20 | 30 | 39.9 | 8 |
| Control A2 | 1,825 | 389 | 29.9 | 39.9 | 40.1 | 22 |
| Before minimap batching | 879 | 533 | 20 | 30 | 40 | 12 |
| Fresh control | 1,826 | 462 | 20 | 30.1 | 40.1 | 14 |
| Final | 682 | 996 | 10 | 10.1 | 10.3 | 0 |
| Final repeat | 682 | 979 | 10 | 10.2 | 20 | 1 |
| Final repeat with draws suppressed | 0 emitted | 1,000 | 10 | 10.2 | 10.3 | 0 |

The first four runs used the same sequence in reverse order for the second pair. Some overlapped separate headless tests. The graphics changes alone cut measured draws about 52%. A slow run still had 30 late callbacks. Earlier exploratory builds measured about 1,485 draws with lighter defaults and decorative batching, and 1,017 after adding static block batches. Those early probes kept instrumentation enabled, so their timing is excluded.

The last comparisons ran separately from Godot tests. Median draws fell 62.7% from the fresh control. The final step cut another 197 calls from the pre-minimap run, consistent with fewer individual footprint draws. The final builds also include bot revisions. Both ran without reported script, failed-request or console errors. All screenshots and raw intervals are in the local build directory. In the saved JSON, keys 1–4 match the initial sequence, `final` means before minimap batching, and `baseline`, `release` and `release2` are the last three playable runs.

After resuming, the driver held forward, right and jump for six firing attempts. With motion and firing inputs the original recorded 257 callbacks at 39.8/s, p95 30.1 ms, p99 79.9 ms and 10 intervals above 33.33 ms. The revised build recorded 585 at 93.8/s, p95 10.1 ms, p99 20 ms and one interval above 33.33 ms. Browser input overhead changes the exact duration. This was a single pass on each build. An input attempt does not guarantee a shot while reloading.

### What the limit test establishes

The optional negative control suppresses the four draw methods for the next ten seconds. The game becomes unplayable, while simulation, preparation, buffer uploads and browser scheduling continue. Before the minimap change, suppression increased callbacks from 533 to 974. After that change the repeat went from 979 to 1,000. Median and p95 stayed at 10 and 10.2 ms. There was little measurable headroom for those two percentiles at this view and refresh cadence. p99 improved from 20 to 10.3 ms and one late interval disappeared. That remaining hitch matters.

The release ZIP fingerprints use SHA-256.

| Local build | Digest |
| --- | --- |
| KineticOvercharge-v1.8.2-web.zip | `f974ac864aae1d23bb25845a37ac33c675642c3d5f34517c2fa372a5e3313112` |
| KineticOvercharge-v1.8.2-local-web.zip | `b7bfe379208d01866568672a0eee0180a4f066606d14b013ebdbc9bbdc56df90` |

A finite benchmark cannot prove the program is globally optimal. The diagnostic is sequential, changes the workload and does not measure GPU time or eliminate all render work. Faster hardware, other maps, several online players and a different refresh rate can move the limit. Loading is also unresolved. The fresh control removed its loader in 9.5 s against 11.1 and 10.5 s for the final runs on loopback. The hosted ZIP is about 36.5 MB. Those results give no evidence of faster startup. A cold-cache load trace, low-end GPU runs and crowded matches are higher priority than shaving another draw from this stationary view.

### Simulation cost

Eight Normal controllers in Overcharge Deathmatch. Each run discards 120 ticks and measures the following 1,200 decision, simulation and single-view steps using the engine microsecond clock. Each entry is the median of three per-run percentiles. Rendering, browser scheduling, audio mixing and network transport are outside this loop.

| Build | Median µs | p95 µs | p99 µs | Final score |
| --- | ---: | ---: | ---: | --- |
| Original | 1,304 | 1,834 | 2,181 | 2–4 |
| CPU edits before combat changes | 1,227 | 1,792 | 2,181 | 2–4 |
| Revised gameplay | 1,265 | 2,028 | 2,545 | 3–5 |

With the final AI, the p95 rose 10.6% over the original. The like-for-like median fell 5.9%. p99 was unchanged and individual runs overlap. That evidence is weaker than the draw-count reduction. Changed decisions alter the final fight, so the last row measures the shipped workload separately.

## Class balance

I used mirrored starts, equal opportunities per class and matchup results by range. An even aggregate can hide a hard counter, side advantage or repetitive opening. Normal bots play Last Team Standing with no returns and a 900-tick limit. Each pair plays both sides. Combat tick and shot sequence reset for each start. The raised platform removes cover. Ordinary arena starts retain geometry and movement. These deterministic observations are correlated, especially on arenas with similar spawn lanes. Each count represents a simulated scenario.

The initial 384 starts per build combine two seed ranges used in tuning. Cells show first-class wins / second-class wins / timeouts. No mutual draws occurred in these rows.

| Start | Matchup | Original | Revised |
| --- | --- | ---: | ---: |
| 4 m | Hacker vs Operator | 21 / 11 / 0 | 20 / 12 / 0 |
| 4 m | Hacker vs Rogue | 8 / 23 / 1 | 14 / 14 / 4 |
| 4 m | Operator vs Rogue | 2 / 30 / 0 | 4 / 27 / 1 |
| 18 m | Hacker vs Operator | 20 / 12 / 0 | 10 / 22 / 0 |
| 18 m | Hacker vs Rogue | 4 / 27 / 1 | 13 / 17 / 2 |
| 18 m | Operator vs Rogue | 2 / 30 / 0 | 17 / 14 / 1 |
| 55 m | Hacker vs Operator | 22 / 10 / 0 | 19 / 13 / 0 |
| 55 m | Hacker vs Rogue | 2 / 30 / 0 | 22 / 9 / 1 |
| 55 m | Operator vs Rogue | 25 / 7 / 0 | 18 / 14 / 0 |
| Overcharge | Hacker vs Operator | 8 / 13 / 11 | 19 / 7 / 6 |
| Overcharge | Hacker vs Rogue | 3 / 11 / 18 | 17 / 10 / 5 |
| Overcharge | Operator vs Rogue | 28 / 2 / 2 | 18 / 12 / 2 |

- Rogue previously won 30 of 32 against Operator even at 18 m, outside sword reach. Two unprotected 50-damage hits could finish in 0.4 s after the first shot. Single-shot recovery is now 0.5 s. Fan cadence, melee and dash remain intact. At 4 m the katana can already connect while the minigun needs spin-up. Rogue still dominates that specific opening.
- Hacker lost 30 of 32 against Rogue at 55 m. A successful terrain placement used the same 48 ticks as a lethal direct beacon hit. Terrain recovery now takes 24 ticks. Direct hits and misses keep 48. Bots also stop charging for three seconds at ordinary combat distances. Hacker now has a pronounced advantage in this pairing at range.
- Operator's original 28–2 edge over Rogue on Overcharge and 2–30 loss at 18 m gave opposing reasons to change raw damage. I kept weapon damage and adjusted decisions about spacing, projectile lead and sentry placement. At 18 m Operator now leads Hacker 22–10. The data includes both behavior and weapon changes and cannot isolate the effect of a single constant.

### Ten-arena check

| Test | Hacker wins | Operator wins | Rogue wins | Timeouts | Volt / Ember wins |
| --- | ---: | ---: | ---: | ---: | ---: |
| Original, 240 starts | 37 | 122 | 64 | 17 | — |
| Revised, 240 starts | 82 | 79 | 77 | 2 | — |
| Original, 480 new starts | 79 | 230 | 101 | 70 | 204 / 206 |
| Revised, 480 new starts | 201 | 112 | 160 | 7 | 202 / 271 |

The first ten-arena batch used seed pairs 16–19. A tuning pass gave Rogue only 19 wins out of 160 appearances. Its long shots could fire while the sights were still off the target. Waiting for alignment beyond coin range and steadying the aim at rest brought it to 77 wins. That batch was used to tune behavior.

After freezing the combat changes I used pairs 20–27, alternating which side took the odd seed. Each class appeared in 320 starts. In this check Hacker beat Operator 104–53, Hacker beat Rogue 97–60 and Rogue beat Operator 100–59. The other seven starts timed out. The largest gap between class win totals shrank from 151 to 89, but the leader changed, and Ember won 57% of decided fights. This demonstrates residual imbalance and sensitivity to starting conditions. Many maps repeat similar openings. The seed values deliberately extend beyond the normal lobby's small set.

### Team composition check

I ran 60 four-on-four matches per build using the lobby bot seeds, one of every class on each side plus a duplicate, all six ordered combinations across ten maps, with a 20 s cap. Original teams duplicating Hacker, Operator and Rogue won 12, 31 and 13 times respectively. Updated teams won 33, 19 and 4. Both builds timed out four times. The side split changed from 18–38 to 27–29. These fixed assignments suggest that a second Hacker can be very effective. Several arenas produced the exact same early fight.

Rotating the duplicate through all four roster positions on Overcharge, Vertigo and Orbit produced 12 Hacker, 23 Operator and 21 Rogue team wins with 16 timeouts across 72 starts, including the 18 matching unrotated starts. This sensitivity makes an across-the-board damage adjustment from the first 60 matches risky. A team win also credits three other pilots. Real players, varied openings and longer objective rounds are needed before claiming competitive parity.

## Bot behavior

- A pilot must enter the forward cone (dot product at least 0.35), within 90 m, with a clear ray from the eye. Smoke and blindness interrupt contact. Direct vision still works against outline suppression. A current target gets a 15% distance preference to avoid rapid switching.
- Easy, Normal and Hard sample every 12, 6 and 3 ticks, with 80, 52 and 25 contact ticks before attack. Leading uses two observed positions, caps speed at 35 m/s and caps extrapolation at 0.28 s. Both aim axes have turn limits. A hit cue supplies direction without hidden range.
- In the rear-hit regression the bot initially acquired nobody. After 37 ticks it had turned 3.104 radians, seen the attacker for 14 ticks and issued zero combat commands. Other assertions check velocity from two samples, no position refresh between samples, bounded pitch, reloading after losing sight, stable focus, smoke, cover and disconnects.
- In the 40 m equipment test the first shot hit a beacon 3, 8 and 13 times out of 24 on Easy, Normal and Hard respectively. This shows a difficulty gradient in one task. It cannot establish typical player accuracy.
- The bot can still repeat an opening, misread a sudden turn and lose time on an objective. No human comparison was conducted. The [mixed-team trial](human-comparison.md) specifies class rotation, blind clip identification and metrics needed to test resemblance to people.

## Verification and reproduction

Movement, offline practice and training, graphics and acceptance checks passed during this audit. The arena suite passed through its 8,640 cannon cases. It stopped at a stale spectator test that invoked Rogue dash to create smoke. I changed the fixture to equip Hacker's shotgun and deploy smoke, then verified the owner's view, the blinded ally, lazy noise binding and return to the player's view. The corrected fixture and subsequent checks were run separately. This includes 1,562 snapshot checks, HUD accessibility, flight readout, hit cues, underpass navigation and 421 delayed-duel checks. The rules suite passed 1,043 checks. Spawn routes passed 40 routes and 40 waves. Objective fixtures captured the flag from both sides on Overcharge and Velocity, and passed pressure tests with abilities on and off.

Two timing fixtures needed attention. A variable-rate delayed minigun test intermittently lost its one volley. It now uses a fixed 60 Hz test clock to exercise a precise sequence of simulated network polls and passed 168 checks. This leaves real scheduling jitter as a separate risk. The continuous guest-fire test previously counted only until the local release. It now includes shots in flight, checks the release deadline, accounts for the movement queue before the first round, and checks host ammunition against the observed total. At 30, 60, 90, 120, 144 and 240 simulated FPS, local fire delivered 77 shots. Guest fire delivered 76 shots with and without simulated packet loss. Camera pan reported zero repeats and zero stale frames at 60, 120 and 144 FPS. See [selected test output](checks.txt) from 66 fixtures and parameter combinations.

I also corrected stale weapon inputs in paired cover and spawn routes. The test changes retain actual weapon spin-up, movement spread, cover, visibility and replicated outcomes. I did not run every project suite, perform a public network trial or test other browsers and low-end hardware.

Run the [Windows setup](../../../../../docs/agents/godot-windows.md) or [Linux setup](../../../../../docs/agents/godot-linux.md) first. Use a disposable save profile and the same engine for both builds. For the original game put a copy of the diagnostic script in its tests directory or pass the absolute script path with the original project as the project root. Substitute the bundled executable for `godot`. Run each command separately and repeat the timing command three times.

```text
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --holdout
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --maps
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --duels --validation
godot --headless --path v1/game --fixed-fps 60 --script res://tests/arena_audit.gd -- --squads --rotate
```

For the browser use installed Chrome, Node and Playwright. On Windows from the repository root run the following commands for each revision with a different output folder. The coordinate-based driver expects the English default layout. The optional draw control produces a blank or stale scene for ten seconds after normal timing and restores drawing before resuming.

```powershell
./v1/scripts/powershell/build-web.ps1 -Hosted -LocalFile
npm install --prefix build/audit-driver playwright@1.66.0
$env:NODE_PATH = "$PWD/build/audit-driver/node_modules"
node v1/tooling/shared/web-benchmark.cjs build/web build/web-measure --motion
node v1/tooling/shared/web-benchmark.cjs build/web build/web-control --draw-control
./v1/scripts/powershell/run-tests.ps1 -Suites movement,offline,graphics,acceptance,arena
```

The evidence files include [per-stage CPU timings](simulation.csv), [duels by map and pair](duels.csv), [team results](squads.csv) and [browser measurements](browser.json). In the CSV files `base` and `original` refer to the control, `perf` to CPU changes alone and `after` and `ranged` to the revised build. Team winner 0 means Volt, 1 Ember, −1 draw and −2 timeout. Rotation 0 is the matched comparison. The simulation harness is [arena_audit.gd](../../../../game/tests/arena_audit.gd) and the Chrome driver is [web-benchmark.cjs](../../../../tooling/shared/web-benchmark.cjs).
