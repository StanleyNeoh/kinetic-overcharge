# 07 · Define round-start resource parity

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Measured risk

## Evidence and player impact

After the five-second Elimination break a Rogue started with zero smoke charges, a vented Operator had 1798 cooldown and 238 recovery ticks left, and a used beacon slot still had 898 ticks left in another case. Old projectiles and deployables clear. These are different reset rules from a new match.

[Evidence](../measurements.txt) · [team_match.gd:264](../../../game/team_match.gd#L264) · [team_match.gd:333](../../../game/team_match.gd#L333) · [team_combat.gd:135](../../../game/team_combat.gd#L135) · [team_combat.gd:154](../../../game/team_combat.gd#L154)

## Proposed change

Choose a round economy. For equal openings, reset per-round resources, regeneration locks and charges together. If carry-over is intended, show resources and countdown behavior during the break and block class switching as a way to bypass costs.

## Acceptance test

Spend every ability before a round ends. Check the next spawn after win, loss, tie, class change and reconnect. Compare against a documented reset table. Repeat through a first-to-five series.

## Comments
