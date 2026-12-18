# 09 · Make the next practice destination legible

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Player impact and evidence

Free World asks players to follow signs. From spawn the left TARGET FIELD sign sits under the radar. The right sign crosses bright sky and orange architecture. Both say BEHIND YOU while the largest landmark is a ring straight ahead. The training counter showed 31 targets at spawn for population 32 and later 32. It counts living targets.

[Reference frame](../frames/play.png) · [training_targets.gd:66](../../../game/training_targets.gd#L66) · [training_run.gd:178](../../../game/training_run.gd#L178) · [training_run.gd:323](../../../game/training_run.gd#L323)

## Proposed change

Give the sign a dark backplate and directional arrow. After the warm-up, show a temporary edge marker pointing toward the field that becomes an in-world marker on turn. Label the count as active targets if it fluctuates.

## Acceptance check

From spawn at 60°, 78° and 110°, locate the next area with radar on and off. Verify a route is still apparent without relying on lime alone. Check the count through a target respawn.

## Comments

2026-12-18 — Free World signs have dark backplates and direction cues. After the first kill or five seconds, a turn prompt points to the field and becomes a marker over the ramp when it comes into view. Arrival clears the marker. The counter identifies active targets.

game/tests/practice_route.gd failed in build/overnight/practice_route.hbpp74cj before the fix and passed in gKaMi9bw. The first rendered check exposed interpolation replacing the test camera pose while physics was paused. After the camera guard and explicit yaw and FOV setup, build/followup/1280x720/route2.log passed. The fixture checked 60°, 78° and 110° with radar visible and hidden, marker arrival and the active count through death and respawn. The turn and field captures show text and directional geometry on contrasting backgrounds.
