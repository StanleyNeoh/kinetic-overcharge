# 18: Play a close boost encounter

**What to build:** As a pursuer, I want to counter a nearby boost with my own, so that timing can reverse a close chase.

**Blocked by:** 15 Run a private team sandbox

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 18

## Acceptance criteria

- [x] Use pulse origin and solid cover. Apply additive displacement to exposed opponents and keep teammates unaffected by default.
- [x] Start with 0.35 s of visible boost protection before cooldown expiry. Simultaneous boosts apply both protections first. Ordinary damage bypasses this protection.
- [x] Separate knockback and protection toggles. Verify displaced players retain all available movement actions and both clients agree.

## Comments

- 2026-12-16. Pulse checks use the blast origin, cover and friendly-fire setting. The host grants all shields before resolving pulses. The paired test leaves each pilot at 90 HP after simultaneous Boosts and confirms an unprotected impulse. Shield time is 21 ticks at 60 Hz. Ordinary equipment hits ignore that shield. Independent push and protection switches still need a paired control check.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). peer_limits verified 55 HP on both views with knockback on and off, and displacement only when enabled. match_acceptance checked independent protection, full motion rate, glide and boosting after a push. Ten movement input combinations after displacement matched a free pilot at the same velocity, including steering, brake, sprint, crouch, jump, tool and directional boosts.
