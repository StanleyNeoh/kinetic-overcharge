# 06: Rebind movement controls

**What to build:** As a pilot, I want to save my own keyboard and mouse layout, so that I can fly without side buttons or conflicting actions.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 6

## Acceptance criteria

- [x] Expose all current actions, distinct slide and air brake options, hold-to-invert and independent blast keys. Provide inverted wing lock.
- [x] Detect conflicts, cancel changes, restore defaults and verify persistence after relaunch.
- [x] Show current bindings in help and exercise a remapped jump, boost and steering sequence in a live scene.

## Comments

- Godot 4.8 Linux headless on task06 from 38009e9. `scripts/test-controls.sh` saved J/K/L for jump, boost and wing lock, rejected a duplicate J, cancelled defaults, then relaunched the scene in a new process. J, K, Shift and L produced velocity (-2.09, 0.29, -15.75) and wing axis (-0.49, -0.15, -0.86) after turning. Saving defaults restored Space. `scripts/test.sh --movement-only` passed 23 checks. Native Windows input remains untested.
- After merging ticket 01, the relaunch test also verified E and C+V accelerate away from the crosshair, Q accelerates towards it, and the selected direction persists.

- 2026-12-16. The [current layout](../../../PLAY.md#first-flight) shares Shift between sprint and airborne wing deployment. Space temporarily reverses the middle-click steering setting. Check migrated custom bindings on the target PC.
