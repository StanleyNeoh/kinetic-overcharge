# 05 · Build resumable paired battle shards

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: 02

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Retain the historical 108-case harness. Add a separate seeded campaign with a deterministic manifest, atomically finished chunks, and progress saved after complete mirror pairs. Start with one 1v1 pair, then roles, arenas, starting HP and team modes from the spec. Keep incomplete cases for diagnosis. Use bounded processes and isolated profiles.

## Acceptance

Interrupt halfway through a pair, resume and verify no duplicates or omitted partners. Store revision, configuration, seed and input digest per shard. Demonstrate a repeated control and at least two distinct trajectories. Count draws, invalid runs and no-contact timeouts separately.

## Comments

2026-12-17 — Prepared [runner and instructions](../campaign.md) alongside the ongoing 02 verification. [Control results](../paired-control.md) document a one-leg interruption, two resumed pairs, matching deterministic replay, distinct seed trajectories and all 48 identity-control legs. The original archived probes are unchanged. No class balance conclusion follows from the contact-only samples. Keep open pending 02 and broader coverage.

2026-12-17 — 02 resolved. kits covered all pairings at two seeds. pressure covered 2v2 and 4v4 at 84 HP including CTF, Elimination and LTS. All pairs committed, no engine errors. Further cross-map validation planned.
Verification — interrupted resume, identity checks, two seeds, 100 and 84 HP and 1v1 through 4v4 recorded in paired-control.md and battles.jsonl. The original controller baseline remains separate.
