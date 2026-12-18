# 02 · Separate side advantage from bot identity

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: 01

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Introduce repeatable scenario metadata and symmetric spawns, headings and goals in the test harness. Inspect practice_bot.gd for a shared PI yaw, the fixed +28 m goal, ID-dependent sampling, drift, sidesteps and jump cadence. Test fresh and respawned pilots. Remove accidental identity effects from play while keeping deliberate variety.

## Acceptance

Run all three mirrors and cross-pairings with people replaced by deterministic controllers. Reverse sides, controller IDs, join order and spawn slots independently. Prove a repeated key reproduces and a changed seed actually changes decisions. Compare mirrored time to contact and first legal shot. Explain remaining map asymmetry.

## Comments
See [paired controls](../paired-control.md). Restarts clear target and steering. Peer and join-order permutations preserve all 24 trajectories and input hashes. Slot effects remain measurable. The Overcharge ring approach now reaches contact by tick 520 for these pairs.
