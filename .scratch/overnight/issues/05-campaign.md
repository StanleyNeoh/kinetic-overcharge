# 05 · Build resumable paired battle shards

Status: ready-for-agent
Claimed by: Unclaimed
Resolution: Open
Blocked by: 02

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Retain the historical 108-case harness. Add a separate seeded campaign with a deterministic manifest, atomically finished chunks, and progress saved after complete mirror pairs. Start with one 1v1 pair, then roles, arenas, starting HP and team modes from the spec. Keep incomplete cases for diagnosis. Use bounded processes and isolated profiles.

## Acceptance

Interrupt halfway through a pair, resume and verify no duplicates or omitted partners. Store revision, configuration, seed and input digest per shard. Demonstrate a repeated control and at least two distinct trajectories. Count draws, invalid runs and no-contact timeouts separately.

## Comments
