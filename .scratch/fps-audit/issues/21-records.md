# 21 · State what a personal best compares

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P2 · Source review

## Evidence and player impact

Training records distinguish drill, duration, difficulty where relevant and tuning. Class is absent. A count set by one kit may be compared to another. The accuracy counter counts a successful spread as one fire event, so it is unsuitable for pellet precision. Trial records and practice use separate surfaces.

[Evidence](../../design-feel/frames/practice.png) · [training_run.gd:96](../../../game/training_run.gd#L96) · [training_run.gd:294](../../../game/training_run.gd#L294) · [team_combat.gd:588](../../../game/team_combat.gd#L588) · [main.gd:433](../../../game/main.gd#L433)

## Proposed change

Label all-class records explicitly or add a per-kit comparison alongside them. Explain assisted eligibility and metric denominators. Put the relevant prior best on the selection screen. Preserve existing records across changes.

## Acceptance test

Finish a drill with two classes, alter duration, repeat unscored and force a save failure. Confirm the exact comparison, previous value, retry path and honest persistence message.

## Comments
