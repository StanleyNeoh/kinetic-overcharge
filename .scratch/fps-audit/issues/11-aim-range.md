# 11 · Explain charged cannon damage at distance

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P1 · Measured risk

## Evidence and player impact

With a center-body aim and no beacon, a full charge left 25 HP at 40 m, killed at 60 m, then left 75 HP at 80 m. The fixed pellet cross can move an upper pellet into the critical band. Players cannot infer these breakpoints from HOLD FOR SPREAD.

[Evidence](../measurements.txt) · [team_combat.gd:554](../../../game/team_combat.gd#L554) · [team_combat.gd:593](../../../game/team_combat.gd#L593) · [hud.gd:650](../../../game/hud.gd#L650)

## Proposed change

Visualize the actual spread while charging. Sweep distance and elevation with pellet diagnostics before changing damage. Compare a center-only critical rule if incidental criticals dominate.

## Acceptance test

Log pellet locations and direct versus splash damage at 1 m increments with stance, wall backdrop and beacon exposure varied. Ensure predictions match the reticle and document intended one-volley bands.

## Comments

2026-12-18 · cannon_matrix logged 8,640 cells at 1 m intervals and verified the reticle at three FOVs. Documented measured bands in the follow-up. Keep the existing spread pending player comparisons. See [follow-up evidence](../../overnight/followup.md).
