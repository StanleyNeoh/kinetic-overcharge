# 17: Resolve opposing player contact

**What to build:** As a pilot, I want to feel momentum transfer during high-speed contact, so that I can judge the risk of crossing another route.

**Blocked by:** 15 Run a private team sandbox

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 17

## Acceptance criteria

- [ ] Teammates pass through a narrow opening together. Opponents can redirect one another in the experimental contact mode.
- [ ] Compare glancing and head-on encounters at several relative speeds. Resolve each contact once on the host.
- [ ] Show both players consistent damage and displacement. Leave the experiment independently switchable.

## Comments

- 2026-12-16. Swept opposing pairs resolve once per host tick. Allies bypass the contact calculation. The contact toggle changed both velocity reversal and damage in the head-on case. Narrow openings, multiple angles and replicated displacement need separate coverage.
