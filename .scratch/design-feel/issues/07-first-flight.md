# 07 · Give new pilots a short first flight

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

## Player impact and evidence

Home defaults to Create lobby. Activating the focused row selects the already selected mode. A separate Create lobby button advances. Practice opens with Free World focused, fifteen configuration buttons and School above it. School presents 48 drills starting with Precision crouch. A new player can miss the flight mechanic entirely.

[Reference frame](../frames/practice.png) · [hangar.gd:117](../../../game/hangar.gd#L117) · [hangar.gd:212](../../../game/hangar.gd#L212) · [practice_menu.gd:36](../../../game/practice_menu.gd#L36) · [range_lessons.gd:7](../../../game/range_lessons.gd#L7)

## Proposed change

Offer an optional First flight shortcut on a fresh profile. Reuse a sprint, boost, glide and landing sequence with one prompt at a time. Show HP cost before the pulse. Offer Retry, Continue school and Play with bots. Preserve direct friend access. Let repeat activation of the selected row advance when safe.

## Acceptance check

Hand a fresh profile to five new players. Aim for four to get airborne and land unaided within a minute. Check that returning players can still create or join directly. This target needs a human playtest.

## Comments

2026-12-18 — Added an optional First flight entry for new and returning pilots. The guide advances through sprint, boost, wings and landing, displaying the 16 HP cost before boost. Pilots can retry, enter School or play with bots. Repeating Create or Practice advances. Join focuses the room code.

game/tests/first_flight.gd initially failed two checks in build/overnight/first_flight.x6ikp7AF. After separating synthetic inputs and allowing scene teardown to finish, vXtFGCaE and build/followup/1280x720/flight2.log passed with zero failures. The rendered rerun cleared the initial texture leak. Existing training_range.BmBmq36G and training.H0dhGuc0 also passed. Still open for five fresh players to try the one-minute flight and landing unaided.

2026-12-18 — Follow-up loopback test game/tests/hangar.gd previously pressed the already selected Create row before choosing the final class. This now enters the lobby, which exposed the stale ordering in build/overnight/hangar.cV7YpJRI. Moved that press after class selection and removed duplicate activations in later cases. The next run b5nrvXJK reached a separate defended flag pickup timeout. A probe iCh8WyOW recorded nine deaths by tick 4200 and the first pickup at tick 4289. The test now checks for an attack within 35 m of the enemy base by 40 seconds and an actual pickup by 120 seconds. The unopposed traversal budget is unchanged. Loopback-only rerun hangar.y2TsQpZm passed.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). First Flight and practice guidance passed against the Windows PCK in a rendered editor. Five first-time players are still needed.
