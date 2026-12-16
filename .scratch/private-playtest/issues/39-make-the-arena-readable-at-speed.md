# 39: Make the arena readable at speed

**What to build:** As a pilot, I want to recognise safe routes and sectors while flying, so that I can navigate without a minimap.

**Blocked by:** 12 Build a continuous three-layer chase

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 39

## Acceptance criteria

- [x] Apply original angular forms, restrained concrete surfaces, contrasting accents and large sector graphics to a complete representative circuit.
- [x] Compare both sides at cruising and expert speeds. Keep collision silhouettes faithful and newly added trim clear of routes.
- [x] Carry the tested treatment across the sky village, ground, underground and boundaries and verify legibility without colour alone.
- [x] Test the route in mirrored directions using distinct navigation cues on each side.

## Comments

- Build `e97338f`, Godot 4.8 Linux, Mesa llvmpipe at 1280×720. Run `scripts/linux/godot.sh --script res://tests/sector_views.gd` on a rendering display. Set `SECTOR_CAPTURES` to an existing directory for PNGs.
- Starting at (-24,16,26) heading along positive Z and rotating the route 180° for 02, coast for 24 ticks at initial speeds of 20 and 48 m/s. The previously blank inner tower faces failed the stroke count on both approaches. Single and twin white slashes now match the mast count. All 12 luminance checks passed including mirrored static views of the village, tunnel, underground and boundary.
- `scripts/godot.sh --headless --script res://tests/arena_routes.gd` passed mirrored circuit sweeps, slides and glides. Underground and aerial times remained 119 and 134 ticks on both sides. Paint uses flat quads without collision. Concrete mould joints are shaded directly on the existing blocks.
- Rendered samples verify contrast at these positions. Human recognition throughout a continuous chase and native Windows performance still need playtesting.
