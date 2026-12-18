# 38: Configure a private rematch

**What to build:** As a host, I want to configure and replay a private match, so that friends can compare rule sets consistently.

**Blocked by:** 33 Finish timed team matches fairly, 34 Play round-based Elimination, 35 Switch class between lives or rounds

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 38

## Acceptance criteria

- [x] Choose mode, team size, respawns, timer, friendly fire, impact damage, ability availability and balancing. Publish settings to guests before starting.
- [x] Reject guest edits and invalid combinations. Verify defaults and isolation across rematches and preserve access to unarmed practice.

## Comments

- 2026-12-16. The host panel publishes rules through team snapshots. The feedback test changed mode before play. A remote attempt to switch the host back to Pursuit failed in the eight-pilot scenario. Invalid settings and rematch isolation need additional tests.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). peer_limits rejected a guest settings edit. match_acceptance rejected invalid settings atomically, retained host rules across rematch, cleared personal scores, verified independent defaults in a fresh room and returned to unarmed Pursuit.
