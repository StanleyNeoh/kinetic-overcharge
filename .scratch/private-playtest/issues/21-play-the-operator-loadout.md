# 21: Play the Operator loadout

**What to build:** As a Operator player, I want to compare the two Operator equipment roles, so that I can sustain pressure without losing movement parity.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 21

## Acceptance criteria

- [x] Both provisional slots appear in the sandbox and communicate availability and recovery on the HUD.
- [x] Compare both roles across a ground and elevated route with identical traversal rules and synchronised outcomes.
- [x] Include a paired test with a player taking cover and record whether both peers report the same outcome.

## Comments

- 2026-12-16. Both Operator slots reduced the moving target's health in the Glide scenario. Slot, ammunition and reload state feed the HUD. The separate wall test covers a blocked hit and EMP, leaving paired route and cover comparisons open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). paired_cover used the same lateral speed and a wall on the ground and at altitude. Both Operator slots consumed one round, both peers agreed on receipts and the covered target retained 100 HP. delayed_kits confirmed exposed hits on both surfaces.
