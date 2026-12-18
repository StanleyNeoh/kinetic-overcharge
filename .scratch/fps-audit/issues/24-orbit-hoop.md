# 24 · Remove the Orbit launch timing bias

Status: ready-for-agent
Claimed by: Codex (spawn)
Resolution: Closed

## Evidence and player impact

[Full-route checks](../../../game/tests/spawn_routes.gd) for [FPS 02](02-spawn.md) found that the negative-Z team lost 21 ticks reaching the midline and 22 reaching the flag in a mirrored Boost launch. In build/followup/spawn_routes.DPqY6qYp the two pilots reached the midline on ticks 260 and 281 and stole the flag on 701 and 723. The trace in spawn_routes.cnxNXFPF showed the same speed at tick 180. At tick 195 one pilot was still advancing at 26 m/s while the other was at z = -29.29 after hitting the near face of the hoop centered at z = -18 with 22 m depth.

## Acceptance

Repeat the simultaneous flag run in both directions using Boost and grapple. Check the station's flight paths, original Slingshot gates, record saving and launch channels.

## Comments

2026-12-18 — Moved the low station hoop to z = 0 in [urban.gd](../../../game/maps/urban.gd). It still meets the two side towers and leaves the central ground lane open. No changes to the map identifier, gravity, channels, ring dimensions, gates or high-altitude course. In build/followup/spawn_routes.3TokvHOz both Boost pilots reached center on tick 260 and the flag on 701. Grapple launches crossed center on 369 and 370 and reached the flag on 874. In worlds.mT4qNNgY, Slingshot completed all eight gates in 37.43 s. The worlds test passed continuous flight, launch channels, records and retry checks. This is headless evidence. The shifted hoop also changes free flight in this part of the station.

The [integrated 108-match comparison](../../overnight/vps-matchups.csv) changed seven rows on Orbit. In the original order Operator vs Rogue went from a Volt win at tick 458 to Ember at 840, and the Rogue mirror went from a Volt win at 891 to a draw at 789. All other arenas had identical records. This geometry affects combat as well as the launch route.
