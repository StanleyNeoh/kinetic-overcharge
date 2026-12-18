# 01 · Make laser output independent of render FPS

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P0 · Measured

## Evidence and player impact

Held Hacker slot 2 in a local sandbox for 600 physics ticks. Shot counts at 30/60/90/120/144/240 FPS were 111/84/85/90/90/90 including reloads. A 30 FPS player got 32% more shots than a 60 FPS player. The view resends fire every 40 ms and discards timing remainder while the host checks a four-tick cooldown.

[Evidence](../measurements.txt) · [team_view.gd:405](../../../game/team_view.gd#L405) · [main.gd:680](../../../game/main.gd#L680) · [team_combat.gd:21](../../../game/team_combat.gd#L21)

## Proposed change

Schedule sustained fire on the authoritative physics clock from held state, preserving immediate press. Follow the existing flame path. Stop on release, death, focus loss, pause, chat or weapon change. Do not bank idle shots.

## Acceptance test

Repeat the six rates as host and guest. Require at most one shot difference over 10 seconds, matching ammo, reload, first shot and no firing after release. Include frame stalls and packet loss.

## Comments

2026-12-17 — Host timing moved to fixed-step input. laser_cadence verifies 112 shots at each of six rates against the exact 4-tick gaps and 54-tick reloads, including release. Before, 60 FPS yielded 84. guest_fire verifies the host stream with a queued release and dropped frames. Actual two-peer loss and stalls remain open.

2026-12-17 — Further regressions exercised default three-tick playout delay, missing packets and a late reliable press after release. The host uses the command tick to reject a duplicate. guest_fire.KJLXKJ3S passed.

2026-12-17 — A freshly connected guest now starts its own input sequence. The new check failed in guest_fire.0zV8VufO and passed in the final combined run. The local simulation does not cover actual RTT, packet reordering across a live link or bandwidth limits.

2026-12-18 — [peer_cadence.gd](../../../game/tests/peer_cadence.gd) used guest mouse input, two gameplay scenes, real SceneMultiplayer RPC delivery and an in-memory peer pair. Host controls stayed paused while simulation continued. Every 600-tick hold produced 112 host-observed guest shots at 30, 60, 90, 120, 144 and 240 fixed FPS, both clean and impaired. The first shot arrived one host tick after input in all 12 runs. At 600 ticks relative to first delivery, each magazine had zero ammo with 49 reload ticks left. Releasing prevented subsequent shots and both endpoints reported 28 rounds after reload.

The impaired run dropped every 31st guest movement packet at offset 12 and held another at offset 19 until the next movement packet (22 drops and 21 delays including the release interval). Reliable traffic remained intact. See build/overnight/peer_cadence.4W33wRwH/{30,60,90,120,144,240}.log. This closes fixed-step gameplay acceptance. Live network latency, sustained congestion and hardware frame pacing remain field tests.
