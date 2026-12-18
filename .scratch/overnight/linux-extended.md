# Extended Linux verification · 18 December 2026

Use matching **ko-27** builds for all pilots and servers. The network version changed to carry a reconnecting pilot's old and new peer IDs in a reliable roster update. A player who reserves a slot and returns to it stays muted for each listener who muted them. Room credentials remain private. A completely new identity cannot be linked this way.

These private archives replace the earlier builds. No upload or external trial took place. Godot 4.8 on Linux exported both archives, loaded the Windows pack and executed the native Linux server. Native Windows execution is still outstanding.

| File in build/ | SHA-256 |
| --- | --- |
| KineticOvercharge-linux.zip | ccc436423037913577c47a97e9b30e5b5c64231731ee55c2c0d930c135a7a849 |
| KineticOvercharge-windows.zip | bd691f97c7fb7ac303652fd790c3e39321ea4390286a403db75127cf83fc5a73 |

Both game packs have SHA-256 `15c665f1a96f6d1c9abd136c756c0a07181ea422c737e0bf6858dbf7bdd54c7c`. The patch at build/deep/kinetic-overcharge.patch includes the entire working tree delta from 3afbf841a2e044c1b84fa08c98cbaa20484a7d78. It supersedes the earlier patches.

## What changed

- [Split attacks](../fps-audit/issues/02-spawn.md) exposed reserve pilots to both sides of the spawn wall. The scorer uses the ramp lip only if fewer enemies see it than the selected deck position. Fixed penalties made centered attacks worse. Extra walls blocked other routes. Across 1,008 returns immediate deaths fell from 474 to 336 and exits rose from 525 to 663. All improvement came from one attacker in front and three behind. A [separate counterfire comparison](return-fire.csv) gave returning pilots 12 ticks to react. Survivors at tick 150 rose from 148 to 399 under ideal aim. The first volley still killed 336.
- [Combat information](../design-feel/issues/08-hud.md) now accounts for long remaps and places missile warnings away from pilot names. Radar identifies a known flag carrier with existing visibility rules and reports a return after death or disconnect. A new theft or phase change clears the cue. See [a live missile snapshot](frames/missile-ctf.png).
- [Flight labels](../design-feel/issues/05-flight.md) distinguish rising, air braking and folded descent. High speed no longer runs into the units. The last active boundary tick shows 0.1. See [the readout](frames/air-brake.png). The 30 original failures cleared. Software rendering covered 42 flight frames, 24 objective frames and 36 [simulated mouse sweeps](window_motion.gd) through windowed and fullscreen transitions.
- [Voice recovery](issues/15-voice-rejoin.md) reproduced nine failures. The fix passed 17 memory-peer checks and real loopback ENet and WebRTC tests with two listeners retaining the mute, a spectator receiving match audio and one independent unmute. These checks used generated audio samples. They do not establish real microphone or listening quality.
- [Snapshot assembly](issues/14-snapshot-cost.md) now builds public rows once per broadcast. Private vision, sightings, ammo, tools and death data remain recipient-specific. All 1,562 checks passed before and after a death and return. A 60-reconnect soak passed 606 checks over 21,960 active ticks with 693 lost snapshots, 789 dropped commands, 788 delays and zero orphan nodes in the final sample.

## Performance

The median time to prepare eight views in 20 alternating batches fell from 913 to 395 µs. In [six instrumented dedicated WebRTC runs](host-cost.csv), the three original p95 host times ranged from 10.36 to 11.42 ms and the candidate range was 7.50 to 8.02 ms. The snapshot stage includes preparation and transmission. Non-snapshot simulation times also improved between runs, so machine load contributed. These samples cannot guarantee 60 Hz on a separate device.

## Combat findings

Live damage, movement denial and healing values are unchanged.

- The two legacy matches had active movement, damage and recovery through tick 1,800. The same cases completed on ticks 2,049 and 1,931. The original ceiling still counts two timeouts.
- Against Hacker, Rogue won 41/72 with [abilities enabled](rogue-order.csv) and 16/72 [without abilities](rogue-disabled.csv). Against Operator, Rogue won 48/72 and 39/72 respectively. All 288 matches completed within 3,000 ticks. The matrix used maps 0, 3 and 8, all three difficulties, seeds 29 and 89, swapped role order and swapped teams. Both sides lost abilities in the second pass. This cannot isolate Rogue's abilities alone. On Orbit Rogue beat Operator 24/24 with abilities and 10/24 without. On Overcharge the same comparison was 8/24 and 9/24.
- [516 Stall simulations](../fps-audit/issues/06-stall.md) include [144 new active responses](stall-active.csv). Two provisional runs were discarded because the cannon needed a release and one test continued after match end. Under the live rule, trying to sprint or Boost on tick 31 failed in all 24 pressured cases. Returning fire cleared the attackers in eight of 12. All four Operator victims died. A disposable 21-tick shared arrest limit with half-speed movement thereafter let every active response survive. In [72 paired bot comparisons](rogue-stall.csv) the cap changed 36 trajectories. One new timeout lasted to tick 5,066 when extended. Retain this as an experiment until players evaluate escape and tracking.
- [Delayed duels](../fps-audit/issues/10-melee.md) passed 541 checks. Boost required an eight-tick lead in the tested connection. Strike and blade cues arrived with lethal damage. The blade alone reached at 3.4 m. Real perception and the effect of a windup remain unresolved.

## Reproduction and limits

Start with the [Linux guide](../../docs/agents/godot-linux.md). Run `bash scripts/linux/run-tests.sh arena movement controls gamepad offline scene` locally. The guide includes the split stress tests, snapshot benchmark and long reconnect run. To repeat the balance matrix after setup, use the project Python and a fresh run name.

```bash
source scripts/linux/common.sh
.tools/linux/python/usr/bin/python3 .scratch/overnight/counterbalance.py --run class-on --pairs Rogue:Hacker Hacker:Rogue Rogue:Operator Operator:Rogue --maps 0 3 8 --seeds 29 89 --levels 0 1 2 --ticks 3000 --seconds 650
.tools/linux/python/usr/bin/python3 .scratch/overnight/counterbalance.py --run class-off --pairs Rogue:Hacker Hacker:Rogue Rogue:Operator Operator:Rogue --maps 0 3 8 --seeds 29 89 --levels 0 1 2 --ticks 3000 --seconds 650 --no-abilities
.tools/linux/python/usr/bin/python3 .scratch/overnight/run_stall_limits.py
```

The three reviewers independently tested spawn placement, delayed combat and HUD accessibility. The lead tested voice, shared snapshots, flight labels, return fire, Stall and class outcomes. The final lead edits received automated regression coverage only. Socket tests used a loopback binding guard and an empty external ICE list. The [open ledger](open.md) retains field work, experimental tuning, spawn risk, hardware and human acceptance. The earlier [Linux report](vps.md) preserves the preceding comparison.

## Final verification

The initial serial arena, movement, controls, gamepad, offline and scene runs exited successfully. After the voice protocol change both packages were rebuilt and checked. The updated game passed the dedicated server and four packet trials, ENet and WebRTC with playing and dedicated hosts, multi-listener voice recovery, 60 reconnects and focused scene regressions. The largest eight-player host measurement in the final network log was 6,927 µs per tick averaged over 60 ticks. This is a local result. Hangar, gallery, flight effects, marks, suits, modifiers, utility, worlds, ICE configuration, feedback restart, tool networking and world networking also passed. The final [sector contrast fixture](issues/16-sector-reticle.md) recorded the correct marks in all 36 frames. Logs are under build/deep/release and build/deep/*-sectors4.

## Dedicated release recovery · private playtest 44

The exported Linux server ran in its own process. Linux Godot 4.8 loaded the Linux and Windows game packs in turn with an [external client fixture](package_recovery.gd). Both packs contain identical game data. A wrong code returned the client to the menu. A synthetic ko-26 registration with the correct code and a valid identity received the version error. Two current pilots then joined and a third received the full-room error. Each run verified three departures after movement, the other pilot observing each departure, both seeing the reconnect and the returning pilot at rest. Client logs contained neither fixture room string nor a 64-digit hex value. The server log was empty, so this gives no evidence about redaction of crash reports.

The initial attempt to run an external script directly in the release player timed out without output. The first editor client passed the gameplay checks but failed to load the WebRTC debug library. Staging that library beside the isolated editor resolved the errors. Clean logs are in build/deep/recovery.WSYRd2G1 and build/deep/recovery.lnUEZQp0. On this configured VPS rerun with `bash build/deep/recover.sh linux` or `bash build/deep/recover.sh windows`. Both use the local loopback guard. Native Windows, a historical executable, independent networks and human play remain unverified.
