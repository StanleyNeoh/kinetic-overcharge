# 10 · Recover when both pilots take opposite hub ramps

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: None

## Evidence

All 27 Overcharge games in the first post-change diagnostic timed out with both pilots at 100 HP. Position traces at the 1800-tick ceiling show both bots pressed against opposite sides of the trench near z ±5.62. The initial paired campaign used different seeds that favored the same lane.

## Comments

2026-12-17 — The first test mistook landing damage for engagement. Requiring both contact and a combat receipt reproduced three failures in bot_route.TQsaAwWi. A wider lane still failed Easy, and moving the search point failed Easy and Normal. Turning down the actual ramp toward the center restored all three. bot_route.fzCKpYEp recorded first receipts by tick 801. See game/tests/bot_route.gd.
