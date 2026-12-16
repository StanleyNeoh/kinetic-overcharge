# 15: Run a private team sandbox

**What to build:** As a host, I want to form two teams from 1v1 to 4v4, so that friends can play together with stable identities.

**Blocked by:** 14 Prove unarmed pursuit with friends

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 15

## Acceptance criteria

- [x] Extend the existing two-pilot session to eight players, with team selection, distinct spawns and a visible roster.
- [ ] Verify every participant can see all others and their team after late joins and departures. Keep the two-player pursuit exercise available.
- [ ] Run both host and dedicated sessions with eight clients and record tick time and bandwidth.

## Comments

- 2026-12-16. The host admits eight pilots and rejects a ninth. The Tab roster exposes teams and class choices. [Local network runs](../README.md#local-evidence) checked eight distinct positions and the last guest's class everywhere, then that guest's identity after reconnect. Full team visibility through every roster change and wire bandwidth remain unmeasured.
