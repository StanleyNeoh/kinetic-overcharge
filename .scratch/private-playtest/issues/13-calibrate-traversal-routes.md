# 13: Calibrate traversal routes

**What to build:** As a playtester, I want to compare matched traversal routes, so that I can judge whether the arena rewards skill.

**Blocked by:** 02 Make wing steering and braking predictable, 03 Tune boost chaining and sustained flight, 04 Connect slides, vaults and wall runs, 12 Build a continuous three-layer chase

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 13

## Acceptance criteria

- [x] Time repeated opposite-edge runs from rest in both directions against the 8–12 s target. Record routes and final speeds.
- [x] Compare an accessible lane with a technical shortcut and a launch channel entered at rest versus at speed.
- [x] Run a glide, slide and ground route through each layer. Resolve reproducible traps and retain before-and-after evidence.

## Comments

- Linux headless Godot 4.8, baseline build `9b9b70e`, `scripts/test.sh --movement-only` passed 70 checks, both presets and [arena routes](../../../game/tests/arena_routes.gd). All figures use 60 ticks/s.
- From rest at (74, 0.903, 133), slide straight to Z -133. Rotate the entire route 180° for the return. Three runs per direction per technique gave identical results. Rear blasts on ticks 0 and 91 took 691 ticks (11.52 s), finishing at 8.70 m/s. Continuing every 91 ticks took 372 ticks (6.20 s), finishing at 71.55 m/s. The efficient line beats the lower target by 1.80 s. Retain that result for pursuit testing before deciding whether to enlarge the arena.
- Along the open street from X -40 to 40 at Z 14, a 24 m/s slide plus one rear blast took 113 ticks. At Z 0 the same inputs through the underpass took 119 ticks. Between those same portals the flight around the rings described in ticket 12 took 134 ticks in either direction. The tunnel saves 0.25 s when the ring blocks the straight line.
- Ground from rest, slide and glide respectively took 539/113/108 ticks on the street, 205/41/40 across the tunnel roof (X 36, Z 51 to 81) and 339/69/67 through sky village interiors (Z 0, X 35 to 85). Glide uses the same slide entry speed and blast with a jump, then wing deployment on tick 15 and level lock.
- Before (`8a77450`), launch from (-38, 1.103, 39) heading north at 24 m/s with slide held hit the bridge underside, falling to Y 13.15 by tick 90. The rotated route failed identically. Shortening the overhang by 7.5 m cleared both paths. From rest and at speed both crossed Y 26 in 48 ticks with vertical speed 23.33 m/s and horizontal speeds 0 and 23.95 m/s.
