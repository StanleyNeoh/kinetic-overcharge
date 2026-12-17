# 08 · Explain what Pulse Shield actually blocks

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Measured risk

## Evidence and player impact

With shield active, 100 HP became 88 against laser, 15 against sniper body, 94 against flame and 45 against katana. Grapple melee left 100. Rockets and enemy pulses check the shield. The homing missile damage path does not. A single PULSE SHIELD timer gives little help predicting this.

[Evidence](../measurements.txt) · [team_combat.gd:375](../../../game/team_combat.gd#L375) · [team_combat.gd:824](../../../game/team_combat.gd#L824) · [team_combat.gd:1152](../../../game/team_combat.gd#L1152) · [team_combat.gd:1251](../../../game/team_combat.gd#L1251) · [hud.gd:723](../../../game/hud.gd#L723)

## Proposed change

Decide whether rockets and missiles share protection. Use a narrow label and a blocked-hit cue consistent with actual coverage. Teach the exceptions in School. Avoid adding universal immunity by accident.

## Acceptance test

Build a damage and knockback table for every attack on the first and last shield tick. Show identical outcomes to shooter, victim and spectator. Check fire extinguish separately from immunity to a new hit.

## Comments
