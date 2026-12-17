# Expand aerial beacon coverage and speed up throws
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Try 90 m for BEACON_RADIUS in `game/team_combat.gd` for both placed and thrown beacons. Keep core hitboxes, health, lifetime, recharge and damage multipliers unchanged.

Try BEACON_MAX_SPEED at 63 m/s (3.5× the current 18 m/s). Keep 8 m/s minimum speed and 1.25 seconds to full charge. Compare 54 and 72 m/s if needed.

## Acceptance checks

- Check stationary placement, short throws and full throws. Confirm the HUD predicts actual speed, moving beacons stop at thin cover and guests see the same path as the host.

- Test isolated beacons at 89 m and 91 m. Verify scans, Stall eligibility, damage bonus buildup and missile jamming respect the new boundary.
- Check the field display and update training prompts and PLAY.md. Confirm smoke still blocks scans.
- Playtest three overlapping fields to check how much room opponents have to leave coverage.

## Comments

Implemented 90 m fields and a 63 m/s top throw speed. Team rules and offline practice passed.
