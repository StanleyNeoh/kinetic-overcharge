# 09 · Make the next practice destination legible

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

Free World asks players to follow signs. From spawn the left TARGET FIELD sign sits under the radar. The right sign crosses bright sky and orange architecture. Both say BEHIND YOU while the largest landmark is a ring straight ahead. The training counter showed 31 targets at spawn for population 32 and later 32. It counts living targets.

[Reference frame](../frames/play.png) · [training_targets.gd:66](../../../game/training_targets.gd#L66) · [training_run.gd:178](../../../game/training_run.gd#L178) · [training_run.gd:323](../../../game/training_run.gd#L323)

## Proposed change

Give the sign a dark backplate and directional arrow. After the warm-up, show a temporary edge marker pointing toward the field that becomes an in-world marker on turn. Label the count as active targets if it fluctuates.

## Acceptance check

From spawn at 60°, 78° and 110°, locate the next area with radar on and off. Verify a route is still apparent without relying on lime alone. Check the count through a target respawn.

## Comments
