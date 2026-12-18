# Linux verification with three reviewers · 18 December 2026

See [the extended Linux report](linux-extended.md) for the latest binaries and verification.

This extends the [earlier pass](followup.md). The current archives replace those at the original paths. Earlier binaries and checksums are retained in build/followup/prior. The new patch under build/vps includes the complete working tree delta against 3afbf841a2e044c1b84fa08c98cbaa20484a7d78. Apply only once to the baseline. The patch and binaries remain local.

## Results

| Check | Initial observation | Retest |
| --- | --- | --- |
| [Spawn attack](../fps-audit/issues/02-spawn.md) | Under rear crossfire 50/80 took first-volley damage or died. None escaped. | The opposite wall face is considered only when exposed. All 160 pilots left cover alive against the two tested formations. |
| [Orbit](../fps-audit/issues/24-orbit-hoop.md) | One team lost 22 ticks reaching the flag. | After centering the low hoop, both Boost launches reached the flag at 701 ticks. All 40 routes and 40 waves passed. Slingshot still completed all eight gates. |
| [Controller navigation](../design-feel/issues/04-back.md) | Cancel could become Fire after remapping Air Brake. | Cancel backs out, discarded changes are explained, 504 focus checks passed. Six rendered views distinguished focus from selection. |
| [Lobby rules](../fps-audit/issues/12-uneven.md) | The manager's confirmation omitted rule changes. | 19 checks cover persistent options, score resets and duration resets on a mode change. |
| [Recap](../fps-audit/issues/05-death.md) | Enlarged caption backgrounds intersected. | 329 checks per resolution at 540p and 720p, including 80%, 100% and 125% caption probes and warning injection. [Wall impact then Boost](frames/recap-impact-boost-125.png) left one HP before the fatal Boost. |
| [Melee](../fps-audit/issues/10-melee.md) | Strike warning timing unknown. | 18 delayed checks. The strike burst and death reached the defender together at 2.4 m. No hit at 2.6 or 4 m. Keep open for counterplay and readability. |

## Objective play

[32 game records](vps-ctf.csv) cover eight initial cases, the same cases after the first change, the integrated candidate, and eight additional cases on Overcharge and Orbit with seed 73. Each match lasted 120 seconds. Repeated trajectories are dependent observations. Replay verification repeated the seed 1 4v4 pair and matched inputs, measurements and trajectories on both sides.

| Version | Captures | Scoreless games | Carrier changes | Ticks with both flags held |
| --- | ---: | ---: | ---: | ---: |
| Initial | 5 | 4 | 57 | 9,869 |
| Standoff change only | 6 | 3 | 69 | 4,003 |
| Integrated | 5 | 4 | 65 | 4,022 |
| Additional seed and maps | 7 | 3 | 79 | 5,870 |

[Standoffs](issues/12-ctf-stalemate.md) previously caused both teams to idle at home. Now only the carrier waits while teammates search the enemy base. No hidden position is supplied. [Deck recovery](issues/13-deck-recovery.md) failed for both teams behind and beneath the deck. The final approach clears the pillar and reaches the flag in 815 and 567 ticks respectively. Two earlier paths still ran into the pillar. Scoring frequency remains uncertain. The integrated version includes spawn changes and the recovery path. No competitive damage, healing or Stall values changed.

## Soak and performance

[60 reconnects](../fps-audit/issues/22-room.md) in two scenes using in-memory Godot RPCs passed 606 checks over 21,960 active ticks, including 693 lost snapshots, 789 dropped movement packets and 788 delays. Prediction peaked at 12 pending inputs and the host queue at five. After warmup the scene stayed at 5,858 nodes, 14,159 objects and zero orphans. Static allocation increased 14,680 bytes from cycle 10 to cycle 60. Median cycle p95 was 5.113 ms. A single interval reached 128.652 ms on the shared VPS. A 60-cycle attempt in CTF exceeded the match duration. The longer LTS fixture kept the same connection stress in a live match.

Three reviewers owned the independent spawn, controller and reconnect checks. The lead handled objective routing, recap rendering, melee timing and integration. The final lead changes have regression evidence only. Xvfb software rendering, synthetic input and Dummy audio leave physical hardware, listening, human counterplay, accessibility and network field work in the [open tracker](open.md).

## Reproduction

Use [Linux setup](../../docs/agents/godot-linux.md). Run one shared suite at a time. For the standalone checks below, use unique profiles so local preferences are untouched.

```bash
bash scripts/linux/run-tests.sh arena movement controls gamepad offline scene
source scripts/linux/common.sh
profile=$(mktemp -d "$BUILD/soak.XXXXXXXX")
export XDG_DATA_HOME="$profile/data" XDG_CACHE_HOME="$profile/cache" XDG_CONFIG_HOME="$profile/config"
timeout 210 "$GODOT" --headless --fixed-fps 60 --path game --script res://tests/peer_soak.gd -- --long-soak
timeout 35 "$GODOT" --headless --fixed-fps 60 --path game --script "$ROOT/.scratch/overnight/strike_delay.gd"
.tools/linux/python/usr/bin/python3 .scratch/overnight/campaign.py --run ctf-repeat --sizes 2 4 --modes ctf --pairs Hacker:Operator --duration 120 --ticks 7210 --seconds 300 --seeds 1 17
```

## Private desktop packages

Both contain the same game pack with SHA-256 `321a571879810a0eae2050cf23effe3bf07e1379d4d39b6afdfe09beb053fdf0`. Windows pack loading was tested on Linux. Native Windows execution is outstanding.

| Archive under build/ | SHA-256 |
| --- | --- |
| KineticOvercharge-linux.zip | 8c6fe23df48b11d62d36aed77dceb9756f6c01f3cc8ddc9883798a0962d242d2 |
| KineticOvercharge-windows.zip | 3f5d6f18c8c764c2d904a17603a9f63055ce15c9a7392fb04a3ac43a32e2420e |

## Regression controls

The [108 primary-slot duels](vps-matchups.csv) still had two timeouts at tick 1,800. They are the same Overcharge scenarios previously completed beyond the ceiling. The new Orbit hoop affected seven rows. Operator vs Rogue changed from a Volt win to an Ember win and Rogue vs Rogue changed from a Volt win to a draw. All other arenas matched the preceding run exactly. The 20 starting attacks produced no lethal shots. The six laser cadence runs produced 112 shots each.

Archive verification, packaged server and all four packaged packet trials passed. The loopback guard and empty ICE list were retained. No public services, uploads or remote pilots were used.

### Eight-pilot host measurements

All four local network combinations passed, including eight moving pilots and six loadouts. These are aggregate game snapshot sizes before transport overhead. Host tick times are 60-tick averages. Real network traffic, client render cost and individual tick outliers differ.

| Transport and host | Samples | Median host µs/tick | Maximum host µs/tick | Median snapshot bytes per 60 ticks |
| --- | ---: | ---: | ---: | ---: |
| ENet playing | 12 | 3,770.5 | 5,589 | 289,257.5 |
| ENet dedicated | 13 | 3,499 | 5,044 | 314,619 |
| WebRTC playing | 14 | 3,579 | 5,749 | 261,737 |
| WebRTC dedicated | 13 | 4,957 | 17,331 | 306,562 |

One of 52 samples exceeded 16.67 ms, just before the dedicated WebRTC loadout marker. The neighboring averages were 8.512 and 8.090 ms. The previous eight-pilot run peaked at 9.604 ms across all four cases. The VPS was shared and all peers ran in one process. This warrants profiling on a dedicated host before drawing capacity conclusions. No steady-state leak or reproducible performance regression was established.

The first combined shell terminated with signal 143 after its success marker. The separate arena and movement/controls/gamepad/offline/scene reruns exited cleanly, as did the package and network commands. See build/vps/clean-exits.log and the corresponding suite logs. The automatic account meter remained unavailable.
