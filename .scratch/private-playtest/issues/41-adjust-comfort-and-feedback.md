# 41: Adjust comfort and feedback

**What to build:** As a player, I want to reduce visual load and tune feedback, so that I can follow rapid motion comfortably.

**Blocked by:** 07 Fly the course with a controller, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 41

## Acceptance criteria

- [x] Persist adjustable FOV, reduced shake and flashes, level horizon, cue volumes, HUD visibility and optional damage numbers across restarts.
- [x] Demonstrate colour-independent direction and team cues and a readable velocity marker at two aspect ratios. Verify critical feedback remains when optional effects are off.

## Comments

- 2026-12-16. The comfort configuration saves each option and restores typed values. Two launches verified 95-degree FOV, minimal HUD, reduced flashes and damage numbers. A practice hit still raised injury and hit markers. Simulated 1280x720 and 1680x720 views leave in-motion readability and accessibility judgements open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). At 960x540 minimal and 1680x720 reduced, team triangle and square, objective, missile alert, HP, speed and ammo remained legible in still captures. The speed was zero. In-motion recognition remains open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Source flight_readout passed all fourteen cases at 960x540 and 1680x720. Both 200 m/s glide captures show the flight marker, speed, stamina and return cue. In-motion player evaluation remains open.

- 2026-12-18. [Flight markers](../../overnight/flight_markers.gd) drew 24 moving frames per direction at 100 m/s at both sizes. The outlined marker moved left and right of the reticle and labelled backward travel AFT. Health, glide and speed remained visible with muted audio, reduced effects, dim flashes, damage numbers off and the weapon hidden. This used the standard HUD. Minimal intentionally omits the flight path. Paired triangle and square team symbols, flag prompts and the smoke warning also passed on the separate minimal HUD run. Physical controller and player trials are still pending.
