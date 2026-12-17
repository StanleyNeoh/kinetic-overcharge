# 05 · Show one truthful movement state

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

I placed the pilot 32 m higher with wings folded and full stamina. The speed panel simultaneously read FREE FALL and GLIDING. The second line follows stamina and ground status. It can also mislabel wall runs. After a pulse, a status caption showed PULSE SHIELD 0.0s.

[Reference frame](../frames/fall.png) · [hud.gd:103](../../../game/hud.gd#L103) · [hud.gd:723](../../../game/hud.gd#L723) · [team_view.gd:347](../../../game/team_view.gd#L347)

## Proposed change

Drive the primary word from motion state. Reserve the second line for useful resources or a contextual hold-to-glide hint with the current binding. Hide an expiring timer or round remaining tenths up.

## Acceptance check

Capture jump, fall, deploy, brake, fold, wall run and landing with full and partial stamina. Check that each state agrees with the wing cue, the speed panel and the reticle. No active timer reads zero.

## Comments
