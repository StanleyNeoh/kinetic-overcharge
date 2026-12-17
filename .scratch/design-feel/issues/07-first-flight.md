# 07 · Give new pilots a short first flight

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

Home defaults to Create lobby. Activating the focused row selects the already selected mode. A separate Create lobby button advances. Practice opens with Free World focused, fifteen configuration buttons and School above it. School presents 48 drills starting with Precision crouch. A new player can miss the flight mechanic entirely.

[Reference frame](../frames/practice.png) · [hangar.gd:117](../../../game/hangar.gd#L117) · [hangar.gd:212](../../../game/hangar.gd#L212) · [practice_menu.gd:36](../../../game/practice_menu.gd#L36) · [range_lessons.gd:7](../../../game/range_lessons.gd#L7)

## Proposed change

Offer an optional First flight shortcut on a fresh profile. Reuse a sprint, boost, glide and landing sequence with one prompt at a time. Show HP cost before the pulse. Offer Retry, Continue school and Play with bots. Preserve direct friend access. Let repeat activation of the selected row advance when safe.

## Acceptance check

Hand a fresh profile to five new players. Aim for four to get airborne and land unaided within a minute. Check that returning players can still create or join directly. This target needs a human playtest.

## Comments
