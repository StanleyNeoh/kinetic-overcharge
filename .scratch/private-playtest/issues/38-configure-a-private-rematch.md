# 38: Configure a private rematch

**What to build:** As a host, I want to configure and replay a private match, so that friends can compare rule sets consistently.

**Blocked by:** 33 Finish timed team matches fairly, 34 Play round-based Elimination, 35 Switch class between lives or rounds

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 38

## Acceptance criteria

- [x] Choose mode, team size, respawns, timer, friendly fire, impact damage, ability availability and balancing. Publish settings to guests before starting.
- [ ] Reject guest edits and invalid combinations. Verify defaults and isolation across rematches and preserve access to unarmed practice.

## Comments

- 2026-12-16. The host panel publishes rules through team snapshots. The feedback test changed mode before play. A remote attempt to switch the host back to Pursuit failed in the eight-pilot scenario. Invalid settings and rematch isolation need additional tests.
