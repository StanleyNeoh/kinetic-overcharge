# 10: Join a private session across networks

**What to build:** As a guest, I want to join a friend without editing router settings, so that we can play from separate homes.

**Blocked by:** None (can start immediately)

**Status:** ready-for-human

**Parent:** [Private playtest spec](../spec.md) · Story 10

## Acceptance criteria

- [ ] Prove a reachable hosted session using the existing dedicated option or a relay. Document setup, endpoint, cost and teardown. Keep LAN play available.
- [ ] Two Windows clients on distinct networks join with a private code, see each other move and swap roles without client port forwarding.
- [ ] Save redacted session evidence, build IDs and reconnect results. A loopback run alone cannot pass this check.

## Comments

Linux loopback only, Godot 4.8 on 033f200 with the extended network exercise. The previous exercise ended on disconnect with only a catch. After driving the first guest’s swap action, the dedicated server and both guests reported `CHASE 1.13s P1 catch` and `CHASE 2.63s P2 swap`. Both guests observed movement over 100 frames and exchanged roles. Direct and dedicated recovery checks passed.

Still open pending a reachable host and two Windows players on different networks. Follow the [network check](../../../SETUP.md#verify-a-session-across-networks) and save a [trial record](../trial.md) including both build IDs and reconnect outcomes. No rental, external connection or native Windows verification took place.

- Build `4a007db` passed the [packaged packet tests](08-make-network-movement-resilient-to-loss.md#comments) on Linux. Both guests used the Windows data pack. The hosted endpoint, two native Windows clients on separate networks and live reconnect evidence are still outstanding.
