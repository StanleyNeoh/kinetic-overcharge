# 06 · Test objective decisions under team pressure

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: 03, 04, 05

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Exercise 2v2 and 4v4 LTS, CTF and Elimination. Mix kits, rotate repeated classes and test with and without abilities. Include reserve contention, draws, a late stolen flag, contested homecoming, a dropped carrier, round breaks and five rematches. Verify recorded objective progress against authoritative state.

## Acceptance

Provide paired score and role summaries for each exercised mode. Fail on impossible lives, asymmetrical tie handling, duplicated scoring or a frozen rematch. Separate fixture problems, real rules defects and balance hypotheses. Report any matrix cells not completed.

## Comments

2026-12-17 — pressure and heldout exercised both sizes across all three modes. See battles.jsonl. Map 3 held-out flag scores were 0–1 and 0–0 at 2v2, both 0–0 at 4v4. All four Elimination runs were still live or between rounds. The six-game series passed five full rematches. A full series at each size with identical maps, abilities toggled and late objective interruptions remains open.

2026-12-18 — game/tests/bot_objective.gd reproduces an unopposed Overcharge carrier stuck at the trench wall at z = −5.62. See build/overnight/objective.WbsZTLWP. Sprinting the full crossing missed both ramps in CkU5XKjn. The retained route sprints near the trench, jumps the gap and lines up with the ramp before the deck. Bots now support home when an ally has the flag and prioritize a visible thief, even with a closer enemy. Smoke and geometry still block acquisition.

Isolated 1W6tmR1j recorded unopposed Volt/Ember captures at 1809/1866 ticks on Overcharge and 1505/1505 on Velocity. The separate traversal check uZqsfK0L with seed 37 scored on all ten maps from both sides before 2400 ticks. Scripted 2v2 and 4v4 fixtures used an Operator defender on Volt and Ember with abilities both enabled and disabled. All eight failed prioritization in 1xfZALy7 and passed in 1W6tmR1j. Both flags held at the last second scored 0–0, then dropping the opposing carrier scored exactly 1–0 or 0–1 even with repeated resolution. These fixtures isolate late game decisions. Full team series remain a separate campaign check.

2026-12-18 · All 24 short team games completed across both sizes, three modes, both ability settings and swapped sides. Eight CTF draws prompted four longer games, with one capture and three draws. Paired scores, roles, kills and deaths are in followup-games.csv. The late-return and five-rematch checks ran separately. See [follow-up evidence](../../overnight/followup.md).
