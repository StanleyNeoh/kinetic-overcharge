# 33: Finish timed team matches fairly

**What to build:** As a host, I want to resolve time limits and tied matches, so that players can understand why a side won.

**Blocked by:** 32 Spend shared respawns exactly once

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 33

## Acceptance criteria

- [x] At ten minutes compare effective lives. On a tie honour already reserved returns, close further reservations and start sudden death.
- [x] Declare a draw on simultaneous final team losses. Display results consistently and reset all counters for a rematch.
- [x] Test victory during a pending return, expiry on a death tick and simultaneous elimination on both peers.

## Comments

- 2026-12-16. The default timer is 600 seconds. A tied expiry entered sudden death with existing reservations intact and no further pool. Simultaneous final deaths produced a draw locally. Paired result, timing and rematch checks remain open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). peer_limits checked identical winner, score and death counts for a pending-return victory, simultaneous final losses and expiry on the last death. round_results, rematch and peer_rematch verified the result panels and cleared counters.
