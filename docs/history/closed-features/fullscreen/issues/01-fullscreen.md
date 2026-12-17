# Add fullscreen controls
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Add a display mode option in `game/settings.gd` and save it in the existing graphics configuration. Route F11 through the same change handler. Preserve windowed size and position when returning from fullscreen.

## Acceptance checks

- Toggle both ways from the menu and during play. The displayed setting follows F11, and holding the key toggles once.
- Verify the HUD and menus fit at different aspect ratios and mouse capture follows the current game state.
- Restart in each mode and check that the selection persists. Document the shortcut in PLAY.md.

## Comments

Verified persisted display selection and both window modes with the Windows renderer and controls tests.
