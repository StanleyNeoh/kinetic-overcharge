# 24: Trade Rogue mobility for blinding smoke

**What to build:** As a Rogue player, I want to spend remaining charges on a stationary cloud, so that I can break sightlines instead of redirecting.

**Blocked by:** 23 Redirect the Rogue through a chase

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 24

## Acceptance criteria

- [ ] Reject zero charges. Consume all charges and restart recharge. Test one, two and three charges at radii 6, 9 and 12 m for 3, 5 and 7 seconds respectively.
- [ ] Test airborne placement, wall separation, sightlines through smoke, friendly immunity and about one second of recovery after exit.
- [ ] Keep nearby visibility, controls, health and collision risk readable. Confirm the cloud boundary is visible at speed.
- [ ] Ensure every observer agrees when an obscured outline becomes visible again.

## Comments

- 2026-12-16. The two-charge case produced one 9 m cloud and emptied the pool. The host checks the sightline against opposing clouds and applies a one-second recovery. Other charge counts, cover, exit timing and visibility at speed need observation.
