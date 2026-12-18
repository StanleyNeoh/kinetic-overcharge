# 15: Run a private team sandbox

**What to build:** As a host, I want to form two teams from 1v1 to 4v4, so that friends can play together with stable identities.

**Blocked by:** 14 Prove unarmed pursuit with friends

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 15

## Acceptance criteria

- [x] Extend the existing two-pilot session to eight players, with team selection, distinct spawns and a visible roster.
- [x] Verify every participant can see all others and their team after late joins and departures. Keep the two-player pursuit exercise available.
- [x] Run both host and dedicated sessions with eight clients and record tick time and bandwidth.

## Comments

- 2026-12-16. The host admits eight pilots and rejects a ninth. The Tab roster exposes teams and class choices. [Local network runs](../README.md#local-evidence) checked eight distinct positions and the last guest's class everywhere, then that guest's identity after reconnect. Full team visibility through every roster change and wire bandwidth remain unmeasured.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The roster-traffic suite compares every team, slot and online flag after each join, departure and return. The first dedicated run timed out at six pilots. Five subsequent host and dedicated pairs passed. Keep open for the intermittent result and trial 14. See the Windows report for measured ENet bytes and host timings.

- 2026-12-18. Reproduced the five-row view with a missing fragment on the sixth join. A reliable per-recipient ENet snapshot now confirms roster changes during team play. Both host modes passed through eight seats, departure and return. The dedicated run also passed a forced partial snapshot, stale and unauthorized messages and 30 return cycles at six pilots. Trial 14 remains open.

- 2026-12-18. A separate eight-pilot exercise found that missing fragments during ordinary play could leave ammunition stale even with a complete roster. Both host modes now pass the [forced-loss exercise](../../../game/tests/roster_traffic.gd) and all eight focused retries passed with the 60-frame firing deadline unchanged. See the [Windows report](../../overnight/windows-acceptance.md#movement-and-feedback-follow-up) for traffic and the previous failures.
