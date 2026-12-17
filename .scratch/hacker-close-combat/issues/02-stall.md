# Improve Stall acquisition
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Try 0.50 m for STALL_RADIUS in `game/team_combat.gd`. Keep the existing head-to-chest segment, tracking angle and freeze rules. Verify the aim box in `game/hud.gd` reflects the new radius.

## Acceptance checks

- Test aim offsets of 0.45 m and 0.55 m against a scanned pilot. Only the first should connect. Repeat while crouching and moving across the crosshair.
- Verify smoke, cover and missing scans still prevent acquisition. Compare close-range and distant attempts to check for unintended long-range freezes.

## Comments

Team rules verify 0.45 m acquisition and 0.55 m rejection. Rendered checks verify the HUD scales with distance.
