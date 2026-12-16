# 41: Adjust comfort and feedback

**What to build:** As a player, I want to reduce visual load and tune feedback, so that I can follow rapid motion comfortably.

**Blocked by:** 07 Fly the course with a controller, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 41

## Acceptance criteria

- [x] Persist adjustable FOV, reduced shake and flashes, level horizon, cue volumes, HUD visibility and optional damage numbers across restarts.
- [ ] Demonstrate colour-independent direction and team cues and a readable velocity marker at two aspect ratios. Verify critical feedback remains when optional effects are off.

## Comments

- 2026-12-16. The comfort configuration saves each option and restores typed values. Two launches verified 95-degree FOV, minimal HUD, reduced flashes and damage numbers. A practice hit still raised injury and hit markers. Simulated 1280x720 and 1680x720 views leave in-motion readability and accessibility judgements open.
