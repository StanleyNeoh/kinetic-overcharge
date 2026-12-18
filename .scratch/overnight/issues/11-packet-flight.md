# 11 · Exercise wing deployment in the packaged packet trial

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

The clean exported trial recorded peak 22.52 m and the catch and swap events but neither client saw wing deployment. The fixture taps a removed wings action. Use the current held jump input, keep the original timing and require both peers to see flight and landing in all four trials.

## Comments

2026-12-18 · packet-before.log reproduced missing wings even without loss. The trial now holds Jump on ticks 40–70. All four packaged cases in packets.log passed with both peers seeing deployment, landing and pursuit events. See [follow-up evidence](../../overnight/followup.md).
