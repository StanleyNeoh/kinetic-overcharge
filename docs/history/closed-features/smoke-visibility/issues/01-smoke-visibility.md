# Preserve movement cues inside smoke for 1.2.2
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

The player reports a complete blackout inside smoke and cannot tell whether they are moving.

At full strength, `game/haze.gdshader` becomes opaque at 0.5 m. Independently, `game/billow.gdshader` forces full opacity for rays inside the non-owner core. Adjust both layers so nearby surfaces remain faintly visible. Keep exterior sightlines blocked and preserve the owner path.

## Acceptance checks

- Extend the `inside` capture in `game/tests/flight_fx.gd` with a short strafe past a floor stripe and wall. At normal eye height, compare stopped and moving views without relying on the HUD.
- Check the center, overlapping clouds and boundary crossings for both teammate and enemy smoke. Nearby detail should show motion even at peak density. Distant landmarks and concealed pilots should stay hidden.
- Compare exterior and `own_smoke` captures, verify recovery after leaving and run the smoke checks in `game/tests/team_rules.gd`.

## Comments

Verified the floor stripe shifts in rendered smoke captures. Team rules retain concealment and owner visibility.
