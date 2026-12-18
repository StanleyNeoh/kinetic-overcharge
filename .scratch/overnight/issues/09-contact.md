# 09 · Preserve the nonlethal contact floor

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: None

## Evidence

Independent review found that applying the Hacker beacon multiplier after limiting contact damage could kill a low-HP opponent and incorrectly attribute the elimination to a weapon. A 5 HP victim and an active beacon reproduced the failure in team_rules.qEbrsuS8.

## Comments

2026-12-17 — Cap actual contact loss after scaling. The new regression requires a live pilot at exactly 1 HP. Ordinary and amplified contact both pass in team_rules.MfP4N8Mt and uzxASn7V. This does not cap weapon or pulse damage.
