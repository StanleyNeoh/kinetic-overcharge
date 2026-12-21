# Guest movement after a host stall

| Field | Record |
| --- | --- |
| Question | Can one stall at launch leave a guest running in place on the host? How soon can Ink act on a received movement command? |
| Build | Ink V2.2, 21 December 2026. Baseline `9785fb4` and the working tree accompanying this report. |
| Environment | Windows x64, Ryzen 7 4800H, Godot 4.8.stable.official.6b1d9928d, headless editor. Two local processes, local WebRTC signaling, no public ICE services. System load unknown. |
| Method | Three ordinary Deathmatch launches per build on Overcharge, 300 echo probes and 300 movement samples per run. One additional launch per build stalled the host for 2.9 seconds. Separately, six scripted routes ran at 60 Hz. |
| Results | After the stall the host saw 0.002 m of displacement before the fix and 5.083 m after. In ordinary rooms the median of the three median movement confirmation times fell from 75.66 to 24.15 ms. |
| Interpretation | The old host could keep replying to packets while rejecting movement indefinitely. This reproduces the reported symptom. The original players' network conditions and stall duration are unknown. |
| Reproduction | [Commands](#reproduce) · [Room logs](2026-12-21/rooms.txt) · [Routes](2026-12-21/routes.txt) · [Output schema](schema.md) |

## Why the guest returned to spawn

The [host](../../../../game/movement_stream.gd) used its own simulation steps to limit how far ahead guest input could be. When the queue was empty the allowance eventually grew by one tick per host step, with at most 120 extra ticks of drift. If the guest got farther ahead than the allowance, both clocks could keep advancing at the same rate forever. Every new command still failed the check. Once older predictions expired, the guest returned to the host's position.

In the stalled baseline the host echoed all 300 probes but confirmed zero sampled commands before they expired. Both processes ended within 2 mm of spawn. With the fix the host confirmed 279 samples before expiry, saw the guest move away, and the guest stayed away after releasing forward. Corrections above 1 cm fell from 20 to 5. A host that stops executing still cannot respond during that interval.

One repeat with the exported Windows PCK in two headless editors confirmed 288 samples. Host and guest displacement agreed within 1 mm at 5.083 m. The standard Windows build also passed its pack checks and executable smoke test. The multiplayer measurements used the editor's WebRTC extension.

The host now checks large jumps against elapsed time since that stream began. It keeps up to 12 recent commands and advances the pilot once per physics step. Short gaps use held controls without acknowledging unsent presses. The guest reconciles the newest snapshot in a batch and eases small corrections in the camera only. Death, respawn, large position changes and obstructed camera offsets bypass that easing.

## Ordinary room timing

Each row shows one process pair. Echo measures a reply over the same connection, including engine polling. Confirmation measures when a movement command leaves prediction after a host acknowledgment. The guest predicts movement as soon as it samples input.

| Build and run | Echo median ms | Confirmation median ms | Confirmation p95 ms | Corrections over 1 cm |
| --- | ---: | ---: | ---: | ---: |
| Baseline 1 | 6.32 | 75.66 | 87.34 | 1 |
| Baseline 2 | 6.46 | 73.03 | 86.10 | 1 |
| Baseline 3 | 6.58 | 77.49 | 90.94 | 1 |
| Candidate 1 | 6.23 | 24.15 | 37.16 | 0 |
| Candidate 2 | 6.18 | 22.02 | 36.88 | 8 |
| Candidate 3 | 15.01 | 32.15 | 48.48 | 6 |

Removing the fixed three-step queue saves 50 ms at 60 Hz. With less buffering, two ordinary runs needed more simulation corrections. The fastest observed candidate echo was 0.874 ms and the slowest was 26.203 ms. These samples cannot establish a physical minimum RTT, prove optimality, or predict timing through a relay or across two networks.

## Earliest possible confirmation in the simulation

For a command sent at step zero, let U and D be whole steps of delivery delay to the host and back. The host can first act at U. At 30 snapshots per second the first available send slot is U or U + 1 depending on phase. Confirmation therefore cannot precede that slot plus D. The [test](../../../../game/tests/movement_latency.gd) reached this bound in 338 lossless cases covering U and D from 0 through 12 and both phases. This proves zero extra whole steps in the tested schedule. Frame scheduling, transport time, lost packets and rendering are separate.

On the six forward routes, including a five-step delivery burst and six-step pauses on either peer, the host applied both boosts exactly once. On the burst route the old host missed both. Peak physical correction there fell from 3.217 m to 1.620 m. On the host pause route it rose from zero to 3.400 m while the persistent nine-step backlog fell to zero. No corrected camera position jumped by 1 mm or more at reconciliation or moved backward on these routes. These are simulated camera positions. Display frame pacing and the experience of independent players remain unmeasured.

## Reproduce

Run from the repository root after [Godot setup](../../../../../docs/agents/godot-windows.md). For the two-process check use separate PowerShell windows with distinct test profiles. Run the following in each, changing `host` to `guest` in the second window. Start the guest as soon as the host prints `WebRTC room ready`. The fixture uses local TCP 9080. Remove `--stall` on both sides for ordinary timing.

```powershell
$role = "host"
$godot = ".\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe"
$env:APPDATA = "$PWD\build\ink-net-check\$role"
New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
$env:KO_ICE_SERVERS = "[]"
$peer = if ($role -eq "host") { @("--host","--no-impact","--tuning=quick") } else { @("--join=127.0.0.1","--expect-quick") }
& $godot --headless --path v2/game --script res://tests/link_latency.gd '--' --room=LPTEST01 --rtc --lobby --stall @peer
```

The [room fixture](../../../../game/tests/link_latency.gd) enters the team lobby, joins the opposing side and holds forward from tick 35 until tick 200, or 335 in the stalled run. For the baseline use the same fixture with the baseline game scripts. Both processes should exit successfully after the fix. Run [movement_latency.gd](../../../../game/tests/movement_latency.gd) separately using the [single-process commands](../../../../game/README.md#verify).
