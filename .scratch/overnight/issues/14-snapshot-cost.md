# 14 · Measure eight-pilot snapshot assembly

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Comments

18 December · One prior dedicated WebRTC 60-tick sample exceeded 16.67 ms per tick. The first instrumented run spent an average 697 microseconds per tick generating views. Every viewer repeats the same public pilot data. Test reuse within one host tick, keeping private state isolated and unchanged on the wire.

18 December · All three original and three candidate WebRTC dedicated runs passed. In an alternating benchmark of 20 batches per path, the median time to construct eight views dropped from 913 to 395 µs with public rows shared within one tick. No cache survives a frame. The individual state, sightings, fog, owner tools, death metadata and ammo remain per recipient. game/tests/snapshot_views.gd passed 1,562 checks across the full roster, spectator, death and return. Pass --bench after -- for timing samples. Shared VPS wall time cannot establish production capacity.
