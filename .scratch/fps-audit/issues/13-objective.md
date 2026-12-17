# 13 · Tell the carrier when scoring is blocked

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Rules and UI

## Evidence and player impact

The HUD says Carrying flag / Return to base even while both flags are away. The rule requires the home flag. With both held at timeout the test returned Draw. Static team cards contain the facts but put the decision on the carrier during flight.

[Evidence](../frames/ctf.png) · [hud.gd:477](../../../game/hud.gd#L477) · [team_match.gd:285](../../../game/team_match.gd#L285) · [team_view.gd:305](../../../game/team_view.gd#L305)

## Proposed change

Give the carrier a conditional goal. Use Return home when eligible and Recover your flag when blocked. Mark carrier, home and return event with distinguishable shapes. Explain instant return on death and tie policy before overtime expectations form.

## Acceptance test

Test theft, blocked home arrival, teammate recovery, carrier disconnect and last-tick return. With audio off a player must be able to explain the next legal scoring action.

## Comments
