# Delay beacon highlights
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Track continuous time inside each beacon separately for each pilot, including owners and allies. Use field membership independently of enemy damage exposure in `game/team_combat.gd`. Smoke still breaks scans and damage buildup. Spectators have no qualifying pilot.

Pass highlight eligibility to `game/beacon_view.gd`. Hide all location cues except the physical model until eligible. Keep beacon positions and field boundaries off the minimap at all times. Update PLAY.md and training guidance.

## Acceptance checks

- Check two pilots entering at different times. Each sees the highlight at five seconds, never earlier. Scans and damage bonuses follow existing timing.
- Exit just before five seconds and verify progress resets. After reveal, exit and verify the highlight follows the moving beacon even outside its radius. Scan and damage bonuses must still end on exit.
- Track each revealed beacon independently until destruction, expiry or replacement. Overlapping fields and reused slots never inherit reveals.
- Check through cover and in direct sight, including a damaged core and reduced effects. A clear shot can destroy the core before reveal.
- Verify no beacon markers appear on the minimap before or after reveal. Preserve scanned pilot contacts.

## Comments

Per-pilot discovery persists across field exits. Team rules and rendered marker checks passed.
