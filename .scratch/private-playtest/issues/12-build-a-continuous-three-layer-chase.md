# 12: Build a continuous three-layer chase

**What to build:** As a pilot, I want to pursue through the central rings and sky village, so that I can switch between air and foot routes without dead ends.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 12

## Acceptance criteria

- [x] Connect the existing geometry into perimeter, figure-eight and vertical circuits in both directions with launch channel side entries and exits.
- [x] Add a compact underground shortcut, banked surfing surfaces and connected elevated interiors. Verify one ground shortcut beats its aerial counterpart.
- [x] Mark mirrored sectors with colour-independent landmarks. Check common pillar gaps, corners and decorative trim for invisible collisions.

## Comments

- Build `ef8a223`, Linux headless Godot 4.8, `scripts/test.sh --movement-only`. All 34 movement checks, both presets and [arena routes](../../../game/tests/arena_routes.gd) passed. Before the change, walking stopped at |X| 11.8, channel walls blocked side entry and pilots fell between roofs. Walking now completes both tunnel crossings and both roof spans. The banks redirect a 25 m/s approach inward.
- For ticket 13, start at (±40, 0.903, 0) moving toward the opposite portal at 24 m/s. Use one rear blast on tick zero. Slide straight through the underpass or jump and lock toward positive Z around the rings, deploying wings on tick 25 and aiming back at the far portal on tick 39. Both directions measured 131 ticks (2.18 s) underground versus 153 (2.55 s) airborne on baseline. This compares specific lines, not optimal times.
- Capsule sweeps checked both directions around the perimeter (|X| or |Z| 124 at Y 16), the figure eight (hub at Y 12, lobes out to Z ±47 via X ±10), pillar gaps, tunnel corners and channel chevrons. For the vertical loop enter (-38, 15, 34) from the west, climb to Y 27, head north through the sky village and turn west to X -65 before descending south to rejoin. Mirror X and Z for the second loop. Ground entrances face along Z. Follow the single mast toward 01 and the twin masts toward 02.
- Sweeps establish space for the pilot. Full-speed lap handling and landmark readability still need playtesting.
- After integrating the terrain bonus in `740ae24`, both routes launch faster from ground level. Turning on tick 39 now misses the 4 m finish window by 0.70 m. Returning toward the far portal on tick 32 restores that clearance in both directions. The faster slide also exposed a loss of contact on the ramp, tracked in ticket 04.
