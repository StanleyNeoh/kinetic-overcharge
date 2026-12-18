# 14 · Make the chase promise match the scoring rule

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Rules and copy

## Evidence and player impact

The description promises a tag reverses the chase. check_tag increments a counter and leaves hunter unchanged. A manual swap changes the hunter and clears the count. The glossary distinguishes Catch and Reversal. Minimal HUD exits before CHASE or EVADE, and the default chase view also advertises gates.

[Evidence](../frames/chase.png) · [hangar.gd:13](../../../game/hangar.gd#L13) · [main.gd:1243](../../../game/main.gd#L1243) · [main.gd:1269](../../../game/main.gd#L1269) · [hud.gd:199](../../../game/hud.gd#L199)

## Proposed change

Retain the positional Reversal concept. Describe catches as counted tags and role swapping as a separate host action. Keep identity and role visible with minimal UI, favor chase information over trial gates, and use the actual opponent name instead of P2.

## Acceptance test

Run one catch, prolonged contact, separation, another catch and a deliberate swap with both devices. Both pilots should describe role and count consistently. Label solo warm-up and explain class restrictions.

## Comments

2026-12-17 — Pursuit now explains counted catches and manual swaps. Role and count remain on Minimal HUD, warm-up is identified, and the opponent name replaces the hard-coded P2. roles.BBMfxXTm passed catch, repeated contact, separation and swap. Verify both devices and network presentation.

2026-12-18 · Both clients observed chase events across four packaged packet trials. Physical device swaps and pilot accounts are outstanding. See [follow-up evidence](../../overnight/followup.md).

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Both packet conditions reproduced free play, tag, catch and swap with and without impacts. A genuine Reversal and human role descriptions remain unverified.
