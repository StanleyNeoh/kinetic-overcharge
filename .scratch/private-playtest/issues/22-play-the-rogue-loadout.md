# 22: Play the Rogue loadout

**What to build:** As a Rogue player, I want to transition between precision positioning and close encounters, so that a reversal remains playable at either distance.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 22

## Acceptance criteria

- [ ] Select both provisional slots, preserve movement and verify consistent feedback on both clients.
- [ ] Compare an aerial pursuit with a close ground encounter. Retain outline suppression when attacking once that effect is active.
- [ ] Verify the class retains the shared hit area and inherited momentum during equipment changes.

## Comments

- 2026-12-16. Both Rogue slots registered airborne hits and reloads. Slot changes use the same Pilot body and leave velocity and outline suppression intact in the swap code. Two-client feedback and close ground comparisons remain unverified.
