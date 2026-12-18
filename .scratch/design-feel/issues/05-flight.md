# 05 · Show one truthful movement state

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Player impact and evidence

I placed the pilot 32 m higher with wings folded and full stamina. The speed panel simultaneously read FREE FALL and GLIDING. The second line follows stamina and ground status. It can also mislabel wall runs. After a pulse, a status caption showed PULSE SHIELD 0.0s.

[Reference frame](../frames/fall.png) · [hud.gd:103](../../../game/hud.gd#L103) · [hud.gd:723](../../../game/hud.gd#L723) · [team_view.gd:347](../../../game/team_view.gd#L347)

## Proposed change

Drive the primary word from motion state. Reserve the second line for useful resources or a contextual hold-to-glide hint with the current binding. Hide an expiring timer or round remaining tenths up.

## Acceptance check

Capture jump, fall, deploy, brake, fold, wall run and landing with full and partial stamina. Check that each state agrees with the wing cue, the speed panel and the reticle. No active timer reads zero.

## Comments

2026-12-17 — The lower line now always reports stamina. Effect timers round positive remaining tenths up. Rendered states and active cue agreement remain open.

2026-12-18 · Captured seven flight states at full and partial stamina at both sizes. Positive timers round up in 600 samples. Human review of wing and speed cues remains. See [follow-up evidence](../../overnight/followup.md).

18 December · The new flight_readout.gd probe reproduced 30 failures. At high speeds the units crossed the third digit, upward flight and braking both lacked a distinct state, and one boundary tick rounded to zero. Shifted the units, labeled rising and braking from the current motion and rounded positive boundary time up. The headless fixture and 42 frames passed across 540p, 720p and 1080p. [Brake and final boundary tick](../../overnight/frames/air-brake.png). The fixture stages speed and timer independently. Closed for local HUD acceptance.
