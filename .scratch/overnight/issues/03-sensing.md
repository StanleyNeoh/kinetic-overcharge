# 03 · Check fair bot perception and recoveries

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: 02

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Audit target memory, respawn reset, lost line of sight and objective knowledge. The CTF thief path reads body position directly. Define what a human receives from the flag UI before restricting bot knowledge. Clear stale state on a new life. Preserve valid objective pursuit through known waypoints.

## Acceptance

Record observed vs inferred target positions behind walls and smoke. Verify no use of hidden information beyond intended flag rules, no stale aim on respawn and no invalid target after disconnect. Show a successful route back to play after getting stuck.

## Comments

2026-12-17 — bot_sight.7ktX6KLQ reproduced four failures. bot_sight.IWMtoqjP passed after stopping blind acquisition, dropping invalid contacts and using sampled thief memory for up to 120 ticks. Bot motion also tests recovery at a blocked deck. Human flag markers use replicated carrier position. Bots deliberately rely on fewer facts when line of sight is lost.

Verification — bot_sight.2xbBat0P checks smoke loss, direct sight during outline suppression, blind and disconnected targets, equal-distance ties by slot and no activity between rounds. bot_motion.DJAqdvba checks stuck recovery. Repeated perception now distinguishes smoke from outline suppression.
