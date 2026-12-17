# 14 · Make the chase promise match the scoring rule

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Rules and copy

## Evidence and player impact

The description promises a tag reverses the chase. check_tag increments a counter and leaves hunter unchanged. A manual swap changes the hunter and clears the count. The glossary distinguishes Catch and Reversal. Minimal HUD exits before CHASE or EVADE, and the default chase view also advertises gates.

[Evidence](../frames/chase.png) · [hangar.gd:13](../../../game/hangar.gd#L13) · [main.gd:1243](../../../game/main.gd#L1243) · [main.gd:1269](../../../game/main.gd#L1269) · [hud.gd:199](../../../game/hud.gd#L199)

## Proposed change

Retain the positional Reversal concept. Describe catches as counted tags and role swapping as a separate host action. Keep identity and role visible with minimal UI, favor chase information over trial gates, and use the actual opponent name instead of P2.

## Acceptance test

Run one catch, prolonged contact, separation, another catch and a deliberate swap with both devices. Both pilots should describe role and count consistently. Label solo warm-up and explain class restrictions.

## Comments
