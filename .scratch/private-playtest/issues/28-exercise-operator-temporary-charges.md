# 28: Exercise Operator temporary charges

**What to build:** As a Operator player, I want to see and use my limited Overcharge actions, so that the temporary opportunity has a clear ending.

**Blocked by:** 27 Commit to a route with Armor Overcharge

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 28

## Acceptance criteria

- [x] Grant three provisional lightning charges only while Overcharge is active. Show the remaining count on both activation and use.
- [ ] Expire unused charges with protection. Test the expiry boundary and repeated inputs against the authoritative count.

## Comments

- 2026-12-16. The rules test observed three lightning charges during protection, two after spending one and zero on expiry. The HUD reads the authoritative count. Repeated inputs exactly at expiry remain untested.
