# 13 · Tell the carrier when scoring is blocked

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Rules and UI

## Evidence and player impact

The HUD says Carrying flag / Return to base even while both flags are away. The rule requires the home flag. With both held at timeout the test returned Draw. Static team cards contain the facts but put the decision on the carrier during flight.

[Evidence](../frames/ctf.png) · [hud.gd:477](../../../game/hud.gd#L477) · [team_match.gd:285](../../../game/team_match.gd#L285) · [team_view.gd:305](../../../game/team_view.gd#L305)

## Proposed change

Give the carrier a conditional goal. Use Return home when eligible and Recover your flag when blocked. Mark carrier, home and return event with distinguishable shapes. Explain instant return on death and tie policy before overtime expectations form.

## Acceptance test

Test theft, blocked home arrival, teammate recovery, carrier disconnect and last-tick return. With audio off a player must be able to explain the next legal scoring action.

## Comments

2026-12-17 — The carrier card now asks for recovery when the home flag is stolen. The mode description explains same-tick denial. See issue 03 for scoring evidence. Human comprehension and recovery marker checks remain open.

2026-12-18 · Both stolen flags block scoring. Removing the opposing carrier scored once under mirrored conditions. No silent comprehension test with players yet. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — Added a visible pennant for a known flag carrier on the radar. It follows the same position and fade rules as the existing contact. The home square gains a ring and its team card reads “Flag returned” for two seconds after a carrier death or disconnect. A successful capture does not trigger the return cue. Another theft, leaving live CTF or clearing the session resets the cue. The lobby brief now explains the home flag, same-tick steal, carrier death, first to three and a draw at tied timeout.

game/tests/hud_accessibility.gd froze actual CTF snapshots with master volume muted. Checked theft, same-tick denial at home, a teammate killing the carrier, return cue expiry, final-tick scoring, a new round, carrier disconnect and a fresh view with no return history. The initial run build/overnight/hud_accessibility.7WP2F9rN lacked the return cue. Final EVeiAMzZ and team_rules.GOfNUArT passed. Xvfb runs build/followup/hud-960x540.zM5g7JVa, hud-1280x720.oBt7rTJg and hud-1920x810.qkSyaCdt each saved eight frames and passed. Standard and recovered frames at 960×540 show the pennant and return ring. The muted human comprehension check remains open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Eight HUD states passed at each of four Windows sizes, including return, denial and final capture with muted audio. A player still needs to explain the legal action.
