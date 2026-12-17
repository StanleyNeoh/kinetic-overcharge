# The flight brief prints two instructions on one line

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: High

## Observation

Choose Operator and start Solo training. The last control row and impact note overlap around y=473. The keys label occupies 321 px, with only 297 px before the note in game/hangar.gd. The 24 px overlap obscures Ability and Classes.

[Screen reference](../evidence/brief.png)

## Suggested check

Let the note flow below the controls. Check all classes, the joining state and long binding names at 1280×720. Add a rectangle intersection check to the hangar test.

## Comments

17 December 2026, ko-23. Reflowed the controls and separated the note. The hangar test checks the two rectangles and rendered captures show clear rows.
