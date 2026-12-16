# 27: Commit to a route with Armor Overcharge

**What to build:** As a Operator player, I want to survive a dangerous approach temporarily, so that I can trade short protection for delayed recovery.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 27

## Acceptance criteria

- [x] Activate in motion with no change to velocity, wings or collision response. Protect health for three seconds and signal the final half-second.
- [ ] Disable healing throughout and for four further seconds. Check recovery at second seven or second nine after damage at second six. Use a 20 s cooldown.
- [ ] Show distinct active and recovery cues on both clients. Verify blocked hits leave the ordinary healing timer alone.

## Comments

- 2026-12-16. Armor Overcharge sets protection without replacing motion or the collision body. The HUD marks the final half-second. The overlap test retained protection under EMP. Delayed healing after late damage and paired recovery cues remain unverified.
