# 14: Prove unarmed pursuit with friends

**What to build:** As a playtester, I want to test an extended unarmed pursuit on separate networks, so that we know shared movement is fun before abilities change it.

**Blocked by:** 05 Recover from boundaries and course failures, 08 Make network movement resilient to loss, 09 Recover a private room after disconnects, 10 Join a private session across networks, 11 Distinguish catches from reversals, 13 Calibrate traversal routes

**Status:** ready-for-human

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 14

## Acceptance criteria

- **Moved to #45.** Two friends complete the course, use air and ground routes and play free pursuit followed by tag with identical kits. Compare damage on and off.
- **Moved to #45.** Record a 15-minute chase with at least two genuine reversals by each pilot. Record separately whether each would choose another 15 minutes.
- **Moved to #45.** Resolve reproducible traps and persistent disagreement. If the session falls short, retain findings, change one variable and rerun before advancing.
- **Moved to #45.** If a run fails, preserve it as evidence and keep this ticket open until the test passes.

## Comments

- Pending [the Windows network check](10-join-a-private-session-across-networks.md). Use the [trial record](../trial.md) for each attempt. The scripted lap and loopback role swaps provide no evidence of a genuine reversal. No human pursuit decision has been recorded.
- Build `4a007db` exercised free pursuit followed by tag with impacts enabled and disabled on loopback. Each run recorded one catch and an assigned swap. No human session took place. The 15-minute trial, two genuine reversals per player and both independent responses remain pending.
- **2026-12-16 UTC — Pending.** The [local Windows rebuild check](43-produce-reproducible-desktop-playtest-packages.md) was solo. Ticket 10 remains open. No two-player trial took place, so reversal counts and independent answers remain unrecorded.

- 2026-12-16. [ADR 0002](../../../docs/adr/0002-private-team-trial.md) allows team implementation while this question stays open. Preserve the identical-kit comparison in [the trial record](../trial.md). No human attempt, reversal count or decision to keep playing was supplied.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The packet trials exercised scripted catch and swap events. No human Reversals, willingness to replay or 15-minute pursuit observations were collected.
