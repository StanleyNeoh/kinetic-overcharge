# 01 · Keep mouse turn distance consistent

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

## Player impact and evidence

Free World, 100% sensitivity. I injected a horizontal 100 px mouse motion into the root viewport with local conversion enabled. At 960×540 it rotated the camera 0.26667 rad. At 1280×720 it rotated 0.20000 rad. The smaller window turns 33% farther for identical input. This makes aiming feel different after a resize.

[Reference frame](../frames/small.png) · [main.gd:337](../../../game/main.gd#L337) · [project.godot:16](../../../game/project.godot#L16) · [controls.gd:230](../../../game/controls.gd#L230)

## Proposed change

Use unscaled screen_relative for captured look. Preserve inversion, scope scaling and the current 1280 baseline. Pair sensitivity with a slider, fine step buttons and a numeric value. Today reducing 100% to 75% takes eleven forward clicks.

## Acceptance check

Replay the same motion at 960, 1280 and 1920 widths, windowed and fullscreen. Require yaw within 1% at each zoom level. Check the same physical sweep before and after changing display mode.

## Comments

2026-12-17 — Captured look now uses unscaled screen motion. Added slider and one-percent steps with saved integer speeds. Pilot feedback checks injected 100 px sweeps at 960, 1280 and 1920 with 1×, 2×, 4× and 10× zoom and inversion. Controls suite passed. Physical sweeps and fullscreen visuals remain open.

18 December · [Window-mode fixture](../../overnight/window_motion.gd) pushed 36 captured synthetic sweeps through the root viewport in Xvfb. At 960, 1280 and 1920 widths, 1×, 2×, 4× and 10× met 1% yaw and pitch tolerance before fullscreen, in fullscreen and after return. First script failed to infer a numeric type. Explicit float fixed the probe. A physical mouse and real display switching remain unverified.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows camera cadence passed at 60, 120 and 144 simulated FPS. This does not measure a physical mouse sweep or zoom sensitivity.

- 2026-12-18. The [window motion fixture](../../overnight/window_motion.gd) passed 36 injected sweeps using the Windows PCK beginning `cbbda66e` and live Rogue scope at 1×, 2×, 4× and 10×. Yaw and pitch stayed within 1% before, during and after fullscreen at all three starting widths. Actual windows were 960×540, 1280×720 and 1920×1061. Fullscreen was 1920×1080. The first offline fixture raised HUD errors even though its sweep count passed. Selecting Rogue after sandbox launch and checking scope state before every sweep removed those errors. Keep open for the same physical mouse travel.
