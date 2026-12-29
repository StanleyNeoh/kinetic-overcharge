# V2 weapon update costs

| Field | Record |
| --- | --- |
| Question | How much CPU work can the host and projectile display avoid while keeping combat, bot choices and network output identical? |
| Build | V2 2.2.2, 29 December 2026. Baseline `567f919` and an optimized working copy. The [run log](linux-20261229/runs.log) identifies both staged trees by SHA-256. The game README and an excluded test changed after staging. The runtime scripts and benchmark fixture match the measured copy. |
| Environment | Debian 12 x86-64, Linux 6.8, KVM, 8 vCPUs on AMD EPYC 9354P, 31 GiB memory. Godot 4.8 Standard `6b1d9928d` Linux release template, GodotPhysics3D, headless, fixed 60 Hz simulation. All measured processes had affinity to vCPUs 2 and 3. |
| Method | First verify two full binary traces. Then run eight blocks in baseline, optimized, optimized, baseline order. Each of the 32 fresh processes runs six workloads, with 120 warm-up and 1,200 measured iterations each. Scenario seed 424242. |
| Results | Mean time fell 45.4% in the minefield, 35.6% in Free World, 21.8% with overlapping beacons and 75.2% for projectile presentation. All four improved in every block. All 32 timed launches passed. |
| Interpretation | Four-on-four bots improved 6.5% overall. The duel improved 3.1% on this machine with two slower blocks. Treat the small duel change as inconclusive. The strongest evidence concerns repeated work under load. |
| Reproduction | [Runner](../../../tooling/benchmark-weapons.sh) · [Fixture](../../../game/tests/weapon_performance.gd) · [Comparison](../../../tooling/compare-weapons.mjs) · [Log fields](schema.md#weapon-updates) |

## Timing

Each cell gives baseline → optimized in **milliseconds**. The table takes the median of 16 launch results per build for each statistic. Each workload has 19,200 timed iterations per build. The last column counts blocks where the two optimized runs together took less time. No launches were discarded.

| Workload | Mean | p50 | p95 | p99 | Mean reduction | Faster blocks |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Rogue duel | 0.749 → 0.726 | 0.719 → 0.687 | 1.149 → 1.128 | 1.471 → 1.397 | 3.1% | 6 / 8 |
| Four vs four bots | 3.484 → 3.257 | 3.226 → 3.058 | 5.794 → 5.225 | 6.931 → 6.387 | 6.5% | 7 / 8 |
| Minefield | 3.319 → 1.811 | 3.170 → 1.503 | 6.655 → 3.546 | 7.430 → 3.882 | 45.4% | 8 / 8 |
| Free World | 3.170 → 2.042 | 3.182 → 1.990 | 4.111 → 2.744 | 4.632 → 3.145 | 35.6% | 8 / 8 |
| Overlapping beacons | 1.820 → 1.422 | 1.273 → 1.138 | 3.914 → 2.618 | 4.383 → 2.939 | 21.8% | 8 / 8 |
| Projectile models | 0.243 → 0.060 | 0.068 → 0.059 | 1.187 → 0.083 | 1.632 → 0.100 | 75.2% | 8 / 8 |

The five gameplay workloads cover input preparation, simulation, the applied local view, guest views and packet encoding. The harness prepares snapshots for all simulated guests every third tick, giving 400 broadcast ticks per network workload in each launch. The model test times only projectile presentation and effect submission. Trace writes and bookkeeping happen outside the timed intervals. Scene loading, queued node deletion, rendering, socket I/O and client interpolation are outside the comparison. These measurements cannot establish an FPS or an end-to-end latency improvement.

In the minefield, simulation time alone fell from 1.947 to 0.889 ms per tick. Host view preparation now includes some work previously charged to the guest stage. For squads, the local stage rose from 303.6 to 306.8 µs per tick. Counting the host and all seven guests at their actual send cadence, view preparation fell from 557.0 to 433.9 µs per tick (22.1%). The same combined measure fell 42.2% in the minefield and 43.4% with overlapping beacons.

### Variation between blocks

Each percentage below compares the two optimized launch totals with both baseline totals in that block. A negative number means the optimized pair took longer. The machine was shared and scheduling varied. Even the unchanged encoder ran at different speeds for identical packets. Differences across blocks are a reason to avoid extrapolating small gains to another machine.

| Reduction in combined time | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Rogue duel | 4.5% | 3.0% | 9.8% | −7.3% | 2.8% | −0.9% | 6.7% | 7.5% |
| Four vs four bots | −0.5% | 1.8% | 6.1% | 1.8% | 21.9% | 5.8% | 9.3% | 14.6% |
| Minefield | 34.4% | 56.1% | 37.9% | 40.6% | 45.5% | 45.0% | 45.4% | 48.0% |
| Free World | 33.0% | 45.4% | 30.2% | 29.9% | 40.4% | 38.7% | 56.3% | 33.8% |
| Overlapping beacons | 24.2% | 19.5% | 17.3% | 18.2% | 20.7% | 24.2% | 31.5% | 26.5% |
| Projectile models | 76.2% | 74.6% | 73.9% | 73.7% | 75.1% | 70.8% | 77.8% | 75.2% |

## What the workloads exercise

- **Duel** runs two Rogue bots with Twin Fang and Frontier. **Squad** runs four bots per side, including the Marksman rifle, Demolisher and Autocannon. The replay checks that both sides together actually throw coins, mark, plant mines and use Vaulting Cut.
- **Minefield** starts four Operators with five planted mines each. Four Hackers fire simultaneous ten-pellet volleys on an open platform. **Sensors** uses the same platform with eight overlapping beacons and four staggered smoke deployments. Both prepare seven guest views.
- **Free World** drives an Operator with Demolisher against 40 scripted targets. The optimized code reuses neutral movement inputs for scripted targets and skips idle weapon processing when there are no commands or pending actions.
- **Projectile models** rotates and removes mines, grenades, coins and sentry shots. The same meshes and effects are presented in snapshot order. Inactive roots stay hidden until reuse or room reset, trading retained memory for fewer allocations. In another workload the sum of the peak counts for each kind can exceed the peak number visible at once.

## Which costs are minimal?

1. **Model creation.** With one separate root per visible projectile and a fixed model kind, the minimum pool size is the sum of the peak simultaneous counts for each kind. This workload needs five mines, two grenades, two coins and two sentry rounds at once. The [view](../../../game/team_view.gd) creates exactly 11 presented roots, down from 1,812. It creates zero more after warm-up, down from 1,641. The [focused checks](../../../game/tests/weapon_invariants.gd) also verify that empty frames hide the pool, that node counts stay flat and that a room reset frees it.
2. **Snapshot records.** For the same immutable per-projectile dictionary format, 60 simultaneous rounds require 60 public records. Each of the 20 landed mines also requires one distinct record because only its owner sees `own=true`. The [snapshot builder](../../../game/team_match.gd) constructs exactly 80 records for eight views. The test counts calls, constructs the same eight views individually in 480 calls, then compares every serialized view. This bound concerns record creation within one broadcast. Serialization still writes all eight payloads.
3. **Projectile target discovery.** Given an unindexed list, every entry could be the only eligible target. Constructing a complete ordered list requires inspecting every entry in the worst case. The [combat loop](../../../game/team_combat.gd) performs one such scan for 40 pellets, even if no eligible targets exist. A group of stationary mines needs zero. The list lasts for one sweep. Later projectiles read updated positions and skip destroyed targets. Damage, blast and movement checks still cost time.

These are bounds on particular operations under the stated representation. They give no global minimum for elapsed time. Instancing, persistent spatial indexes, a different packet format or native code would change the assumptions. The remaining costs include physics queries, bot decisions and serialization. Exploratory tests that handed encoding or compression to workers sometimes increased slow-tick times. The measured build keeps encoding synchronous.

## Correctness checks

Both release builds produced the same **273,497,224 bytes**. The runner uses `cmp` on the actual files before timing. They include warm-up, input commands, host and guest states, compressed payloads, model transforms, visibility and active sensor colours. Every timed launch must also match its scenario counters and replay fingerprint.

The [collision code](../../../game/movement_utility.gd) rejects a segment only when its closest point to the pilot is farther than 3 m plus the projectile radius. Suit rotations preserve lengths. With the current stance and airborne margins, all head volumes fit within 1.87 m of the pilot centre and the torso fits within 1.56 m. For the furthest wing cap the bound in metres is `sqrt(2.26² + (0.44 + 2.1 sin(0.21))² + 0.32²) + 0.27 < 2.72`. The first distance test uses the triangle inequality with segment length, the largest obstacle radius of 5 m, projectile radius and 1 cm of slack.

A separate seed, 48117, exercises 32,768 zero-length, short and long sweeps up to 2,000 m. All 7,414 hit points and 25,354 misses matched. The [invariant checks](linux-20261229/weapon_invariants.log) cover contact bounds, same-tick expiry and destruction, ownership, spectator privacy, overlapping scans and smoke. The [two-peer checks](../multiplayer/README.md#reproduce) passed on local ENet and WebRTC, including six fan refunds, the 35-damage hit, a primed vault and a planted mine.

The [baseline](linux-20261229/before-visual.log) and [optimized](linux-20261229/after-visual.log) captures had identical PNG bytes, draw counts and primitive counts in ten 1280 × 720 frames. They include flat and sloped mine placements, coin landings, reordered rounds and empty frames. The OpenGL Compatibility check used Mesa 22.3.6 llvmpipe under Xvfb with dummy audio. It verifies those images only. Hardware GPU time and play on other machines remain unmeasured.

## Reproduce

Install the [Linux editor and templates](../../../game/README.md#local-editor-setup) and Node.js (tested with 24.24.0). Run from the repository root at revision `fb245b1` on a quiet machine. Later changes to Twin Fang and Frontier intentionally change the replay. Choose an available CPU pair or omit `KO_BENCH_CPUS`. The runner creates isolated copies and profiles under `build/v2-game/weapon-perf/` and leaves the ordinary application entry point intact.

```bash
KO_BENCH_CPUS=2,3 bash v2/tooling/benchmark-weapons.sh 567f919 8
node v2/tooling/compare-weapons.mjs v2/docs/studies/performance/linux-20261229/runs.log
```

Set `work` to the absolute working directory printed by the runner. The [capture check](../../../tooling/capture-projectiles.gd) requires an X11 display and OpenGL. Use the same renderer for both copies.

```bash
(
    source v2/scripts/bash/common.sh
    export KO_V2_ART="$PWD/v2/concepts/round-2"
    export XDG_DATA_HOME="$work/verify/data" XDG_CONFIG_HOME="$work/verify/config" XDG_CACHE_HOME="$work/verify/cache"
    "$GODOT" --headless --path "$GAME" --fixed-fps 60 --script res://tests/weapon_invariants.gd
    for side in before after; do
        "$GODOT" --path "$work/$side/game" --display-driver x11 --rendering-method gl_compatibility \
            --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 \
            --script "$PWD/v2/tooling/capture-projectiles.gd" -- "$work/$side/images"
    done
    for i in {0..9}; do
        cmp "$work/before/images/image$i.png" "$work/after/images/image$i.png"
    done
)
```
