# 22: Play the Rogue loadout

**What to build:** As a Rogue player, I want to transition between precision positioning and close encounters, so that a reversal remains playable at either distance.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 22

## Acceptance criteria

- [x] Select both provisional slots, preserve movement and verify consistent feedback on both clients.
- [x] Compare an aerial pursuit with a close ground encounter. Retain outline suppression when attacking once that effect is active.
- [x] Verify the class retains the shared hit area and inherited momentum during equipment changes.

## Comments

- 2026-12-16. Both Rogue slots registered airborne hits and reloads. Slot changes use the same Pilot body and leave velocity and outline suppression intact in the swap code. Two-client feedback and close ground comparisons remain unverified.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). delayed_kits verified both Rogue slots at 3 m on foot and airborne, with mirrored receipts. match_acceptance preserved momentum on slot changes and suppression through a slash. class_clearance checked the shared capsule. paired_cover started both pilots at 22 m/s in the air. Both weapons registered one mirrored hit with the target still unable to see the attacker outline.
