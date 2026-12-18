# 23 · Make the last hit understandable and audible

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P2 · Source risk

## Evidence and player impact

A single damage event can drive both the main HP comparison and incoming sequence playback. The same impact clip may restart or mask a hit. Damage popups show the final amount followed by a multiplication sign and multiplier, which can imply multiplication twice. Protection, armor and cover are hard to distinguish in a fast exchange.

[Evidence](../measurements.txt) · [main.gd:590](../../../game/main.gd#L590) · [team_view.gd:411](../../../game/team_view.gd#L411) · [hud.gd:735](../../../game/hud.gd#L735) · [team_combat.gd:860](../../../game/team_combat.gd#L860)

## Proposed change

Drive one cue from each confirmed event, deduplicate by sequence, and show a clear final amount with a named bonus badge. Preserve separate confirmations for distinct hits. Prioritize incoming threats, shield breaks and elimination above cosmetic layers.

## Acceptance test

Record a single impact, pellets, protected hit and burn under wind and voice. Count event-to-sound triggers and compare headphones and speakers. Verify the muted and reduced-flash versions carry the same decision.

## Comments

2026-12-18 · hit_cues checked repeated frames, burn, protection and five simultaneous receipts. A single audible event is requested for the group. Mixing on real devices remains open. See [follow-up evidence](../../overnight/followup.md).

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows arena hit cues and death recap passed. Listening comparisons with simultaneous wind and voice remain open.
