# 01 · Keep mouse turn distance consistent

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

Free World, 100% sensitivity. I injected a horizontal 100 px mouse motion into the root viewport with local conversion enabled. At 960×540 it rotated the camera 0.26667 rad. At 1280×720 it rotated 0.20000 rad. The smaller window turns 33% farther for identical input. This makes aiming feel different after a resize.

[Reference frame](../frames/small.png) · [main.gd:337](../../../game/main.gd#L337) · [project.godot:16](../../../game/project.godot#L16) · [controls.gd:230](../../../game/controls.gd#L230)

## Proposed change

Use unscaled screen_relative for captured look. Preserve inversion, scope scaling and the current 1280 baseline. Pair sensitivity with a slider, fine step buttons and a numeric value. Today reducing 100% to 75% takes eleven forward clicks.

## Acceptance check

Replay the same motion at 960, 1280 and 1920 widths, windowed and fullscreen. Require yaw within 1% at each zoom level. Check the same physical sweep before and after changing display mode.

## Comments
