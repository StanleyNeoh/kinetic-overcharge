# 16 · Isolate sector strokes from the flight reticle

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Comments

18 December · At 1280×720 the under-bridge sign read two and four strokes instead of one and two. The rendered frame shows the flight reticle crossing the center of the sign. Confirm by moving only the test camera's aim, keeping the HUD and luminance test enabled.

18 December · Aiming below the bridge sign fixed the 720p reading. The 540p pass revealed an additional mismatch between logical viewport and physical pixels. Applied the framebuffer scale before sampling. Explicitly freeing the scene and waiting for deferred cleanup removed the intermittent exit warning. Final Xvfb checks read the expected one or two strokes in 36/36 frames at 960×540, 1280×720 and 1920×1080 with unchanged brightness thresholds and active HUD. No changes to arena paint.
