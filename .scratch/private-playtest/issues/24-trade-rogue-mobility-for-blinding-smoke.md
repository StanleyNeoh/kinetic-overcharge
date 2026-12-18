# 24: Trade Rogue mobility for blinding smoke

**What to build:** As a Rogue player, I want to spend remaining charges on a stationary cloud, so that I can break sightlines instead of redirecting.

**Blocked by:** 23 Redirect the Rogue through a chase

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 24

## Acceptance criteria for ko-27

- [x] Check zero-charge rejection, full consumption, recharge and radius and lifetime at each charge count.
- [x] Test airborne placement, cover, owner visibility, ally and enemy blindness and recovery.
- **Moved to #45.** Confirm nearby hazards and the smoke boundary are readable at speed.
- [x] Compare outline and blindness expiry for both teams.

## Comments

- 2026-12-16. The two-charge case produced one 9 m cloud and emptied the pool. The host checks the sightline against opposing clouds and applies a one-second recovery. Other charge counts, cover, exit timing and visibility at speed need observation.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Current smoke also affects allies. At three charges PLAY.md specifies 20 m and 11 seconds. The old friendly immunity, radius and duration criteria conflict with ko-27. smoke_cost and follow_vision passed. Human visibility at speed remains open.

- 2026-12-18. Owner discarded obsolete criteria. The one-charge cloud lasted 300 ticks. Both observers regained outlines on expiry and recovered from blindness together. Visibility at speed remains open. See the [ko-27 verification](../../overnight/windows-acceptance.md).
