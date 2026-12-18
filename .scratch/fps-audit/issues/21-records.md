# 21 · State what a personal best compares

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P2 · Source review

## Evidence and player impact

Training records distinguish drill, duration, difficulty where relevant and tuning. Class is absent. A count set by one kit may be compared to another. The accuracy counter counts a successful spread as one fire event, so it is unsuitable for pellet precision. Trial records and practice use separate surfaces.

[Evidence](../../design-feel/frames/practice.png) · [training_run.gd:96](../../../game/training_run.gd#L96) · [training_run.gd:294](../../../game/training_run.gd#L294) · [team_combat.gd:588](../../../game/team_combat.gd#L588) · [main.gd:433](../../../game/main.gd#L433)

## Proposed change

Label all-class records explicitly or add a per-kit comparison alongside them. Explain assisted eligibility and metric denominators. Put the relevant prior best on the selection screen. Preserve existing records across changes.

## Acceptance test

Finish a drill with two classes, alter duration, repeat unscored and force a save failure. Confirm the exact comparison, previous value, retry path and honest persistence message.

## Comments

2026-12-18 — Preserved the all-class record format and shared the key and time limit between the selection screen and run. Selection now shows the matching best, tuning, scoring goal, assist policy, checkpoint interval where applicable and hit-count rules. Results include the previous all-class best, hit denominator and confirmation only after a successful temporary-file replacement. Practice runs leave records untouched. An unreadable record does not get overwritten.

The new standalone game/tests/practice_records.gd reproduced 14 failures in build/overnight/practice_records.QCq1AfUg. The first fix passed nk1sYw3R. Refinement GxstcCrC caught a case-sensitive check for “checkpoint”, corrected to compare lowercase. Final Mwa5sd2O passed with zero failures. The fixture completes the last tick with controlled scores for Hacker, Rogue and Operator, checks imported and unrelated records, duration and tuning isolation, unranked repeat, blocked temporary write and successful Run again. Headless layout measurement verifies the course details fit above launch. Existing game/tests/training.gd passed all eight maps including saved course splits in build/overnight/training.uDVofj78. No rendered capture or physical device check was performed.
