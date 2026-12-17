# 06 · Bound movement denial and make recovery playable

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Measured risk

## Evidence and player impact

At 20 m all three passive targets remained at zero movement rate after ten seconds. After acquiring near the head, a 0.24 rad aim error retained the lock. One second after losing lock, movement was only 20%. A frozen Rogue could shoot and break lock with smoke, yet regained only 0.33% movement on that tick. This is a movement lock, not a full stun.

[Evidence](../measurements.txt) · [team_combat.gd:329](../../../game/team_combat.gd#L329) · [team_combat.gd:1068](../../../game/team_combat.gd#L1068) · [team_combat.gd:1094](../../../game/team_combat.gd#L1094) · [pilot.gd:297](../../../game/pilot.gd#L297)

## Proposed change

Prototype a brief catch followed by a capped drag and a visible reacquisition immunity window. Start with 0.35 s hard arrest, a 50% speed floor thereafter and recovery within 1 s. Compare against shorter tether duration alone. Signal the source and break condition on both HUDs.

## Acceptance test

Measure denial time and survival for single and chained Hackers against all kits, with smoke, armor, cover, beacon destruction and no resources. Confirm that the target gets an actionable escape and the Hacker still has a tracking payoff.

## Comments
