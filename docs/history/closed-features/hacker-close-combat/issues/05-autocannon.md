# Rework Autocannon fire modes
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Tap or release early for a single explosive round. At full charge, fire a long-range laser shotgun spread. Each beam uses the same direct damage and explosion as a single tap shot. Start at 0.8 seconds (48 ticks) for the Autocannon alone. Keep one round per trigger release. Reflect charge progress and spread in the HUD, effects and training drills.

## Acceptance checks

- Verify tap, early release and full charge on host and guest. Check ammo, reload and charge timing for other weapons.
- Trace each pellet against cover, pilots and beacon cores. Avoid counting a direct hit and its own splash twice. Check parries and friendly fire.
- Tune pellet count, spread and splash together. Measure damage at close and medium range with and without beacon bonuses, especially where explosions overlap near walls.
- Verify unchanged laser width and update PLAY.md.

## Comments

Five beams reach 180 m. Every beam uses the same 25 damage and 3 m splash as a tap. Team rules verified a full spread at close range and a single hit at 150 m.
