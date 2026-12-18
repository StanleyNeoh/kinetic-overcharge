# 25: Freeze and release a moving opponent

**What to build:** As a Hacker player, I want to interrupt a pursuit with targeted stall, so that I can force an interception without permanent loss of control.

**Blocked by:** 16 Choose a class and recognise opponents

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 25

## Acceptance criteria for ko-27

- [x] Require beacon coverage and a precise initial hit. Check immediate freeze, tracking, cover and loss of coverage.
- [x] Verify five-second recovery, fresh acquisition and smoke and armor escape.
- **Moved to #45.** Check whether a moving player can recognize the freeze and recovery cues during chained attacks.

## Comments

- 2026-12-16. The test observed warning, immobilisation, an Operator activation while frozen and release during EMP. The host stores velocity and restores half on release. Ground and dive comparisons, tracking cancellation and repeated immunity timing were not all exercised.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Current Stall requires beacon coverage and tracking. The precision hit freezes immediately and movement recovers over five seconds. stall_time and synchronized network checks passed.

- 2026-12-18. Owner discarded obsolete criteria. Current Stall rules passed the tracking and escape checks. See the [remaining recovery trial](../../fps-audit/issues/06-stall.md). See the [ko-27 verification](../../overnight/windows-acceptance.md).
