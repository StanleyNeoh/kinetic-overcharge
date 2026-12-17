# Audit rubric and playtests

Rate a specific outcome in a named context. A working keyboard path can coexist with a blocked controller path. Record evidence and coverage separately from maturity.

| Rating | Meaning |
|---|---|
| Missing | An in-scope outcome has no supported path after checking alternatives |
| Partially implemented | A path exists but a required role, state or recovery fails |
| Functional | A player can complete the normal path |
| Polished | Normal, repeat and recovery paths give clear feedback with consistent focus and timing |
| Verified | The agreed quality and acceptance checks passed across the stated target matrix with evidence |
| Not applicable | Outside the chosen experience, with rationale |

Leave unknown behavior unrated and name the check needed. A passing simulation can verify a timing invariant without proving subjective polish. Keep these ratings separate from issue tracker Status labels.

## Run targeted scenarios

1. Fresh profile. Ask a newcomer to reduce flashes, learn a Glide and start a bot match. Record time to first control, wrong turns and requests for help. Avoid coaching.
2. Returning group. Join by code, change rules, lose an opponent, recover, finish and rematch. Compare host and guest screens at each transition.
3. Stress. Combine a low-health Boost decision with a threat at speed. Repeat with minimal HUD and sound off. Check which action the player thinks is safe.
4. Navigation. Hold Confirm through a transition, press Back during capture, unplug a pad and resize. Check focus, cursor, double activation, text wrapping, stuck input and recovery.
5. Repeat. Compare first and fifth session for stale notices, duplicate cues, accumulated delays, lost settings and unnecessary setup.

## Report

For each finding give the player goal, context, rating, evidence type, reproduction, expected and actual behavior, impact, proposed fix and observable acceptance test. Link the relevant frame, log or source. Mark proposed targets as proposals. Give high priority to blocked play, misleading lethal information or loss of control. Order remaining issues by frequency, consequence and recovery cost.

Example — In a local lobby, Escape with no binding capture active leaves Controls open. Rate the Back path partially implemented if a clickable Cancel still works. Check that Escape first stops active capture, then returns to Settings with focus on Controls, then restores the lobby without leaving the room.

When tracking work, follow [the local issue tracker](../../../../docs/agents/issue-tracker.md) and [triage labels](../../../../docs/agents/triage-labels.md). Keep optional feature proposals separate from regressions.
