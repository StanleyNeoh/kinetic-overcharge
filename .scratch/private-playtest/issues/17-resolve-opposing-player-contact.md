# 17: Resolve opposing player contact

**What to build:** As a pilot, I want to feel momentum transfer during high-speed contact, so that I can judge the risk of crossing another route.

**Blocked by:** 15 Run a private team sandbox

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 17

## Acceptance criteria

- [x] Teammates pass through a narrow opening together. Opponents can redirect one another in the experimental contact mode.
- [x] Compare glancing and head-on encounters at several relative speeds. Resolve each contact once on the host.
- [x] Show both players consistent damage and displacement. Leave the experiment independently switchable.

## Comments

- 2026-12-16. Swept opposing pairs resolve once per host tick. Allies bypass the contact calculation. The contact toggle changed both velocity reversal and damage in the head-on case. Narrow openings, multiple angles and replicated displacement need separate coverage.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). match_acceptance crossed two allies through a one-metre opening. At relative speeds of 12, 40 and 100 m/s, opposing contacts applied one normal impulse and preserved tangential speed. peer_limits checked enabled and disabled contact, replicated movement direction and matching health.
