# 10: Join a private session across networks

**What to build:** As a guest, I want to join a friend without editing router settings, so that we can play from separate homes.

**Blocked by:** None (can start immediately)

**Status:** ready-for-human

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 10

## Acceptance criteria

- **Moved to #45.** Prove a reachable hosted session using the existing dedicated option or a relay. Document setup, endpoint, cost and teardown. Keep LAN play available.
- **Moved to #45.** Two Windows clients on distinct networks join with a private code, see each other move and swap roles without client port forwarding.
- **Moved to #45.** Save redacted session evidence, build IDs and reconnect results. A loopback run alone cannot pass this check.

## Comments

Linux loopback only, Godot 4.8 on 033f200 with the extended network exercise. The previous exercise ended on disconnect with only a catch. After driving the first guest’s swap action, the dedicated server and both guests reported `CHASE 1.13s P1 catch` and `CHASE 2.63s P2 swap`. Both guests observed movement over 100 frames and exchanged roles. Direct and dedicated recovery checks passed.

Still open pending a reachable host and two Windows players on different networks. Follow the [network check](../../../SETUP.md#verify-a-session-across-networks) and save a [trial record](../trial.md) including both build IDs and reconnect outcomes. No rental, external connection or native Windows verification took place.

- Build `4a007db` passed the [packaged packet tests](08-make-network-movement-resilient-to-loss.md#comments) on Linux. Both guests used the Windows data pack. The hosted endpoint, two native Windows clients on separate networks and live reconnect evidence are still outstanding.

- 2026-12-16 preparation only. The original archives were unavailable. The [handoff](../../../WINDOWS_HANDOFF.md) distinguishes the local `4a007db` pair under `build/KO-4a007db/` from the original. Windows ZIP SHA-256 `c5da0ff047c7a1b9b001ce4ea070288088b3dcebcd1e9034b4395418a8222565`, Linux ZIP `f1a339c51b85dc69c2e2e0e099777b5e66b783370b1c8a5f02b7c54b5e271a50`, shared PCK `1d2f19d95db6d9c8da8c851f31b01de098fe5f739efb29772c443b48c8e93806`. The Linux package uses the official Godot 4.8 Linux x86-64 release template from the SHA-512-verified bundle with the Windows rebuild's data and documents. Both verification blocks accepted the local pair and rejected it against the original hashes. The Linux executable exited 0 after an offline 300-frame headless smoke run under Ubuntu 24.04 WSL despite a WSL systemd user session warning.
- No server started, no endpoint provisioned, no spend or access changes. An authorised reachable host, two Windows clients on separate networks, movement, swap and rejoin evidence, and the completed redacted trial record remain pending.

- 2026-12-16 Windows WebRTC loopback. Two headless game processes connected via embedded signaling and reported `NETWORK frames=100 motion=true catches=1`. Standalone signaling tests also passed. See [WebRTC setup](../../../SETUP.md#developer-network-checks). This covers local movement and a catch only. Two-network movement, role swap and reconnect evidence remain pending. The earlier `4a007db` archives do not include WebRTC rooms.

- 2026-12-16. [Internet invite test](../../../game/tests/internet.gd) exchanged one-use invitations with two local WebRTC guests, rejected a truncated offer and a reused answer, and kept the first channel open. ICE servers were disabled. This leaves NAT traversal, hosted reachability and Windows play across networks unverified.

- 2026-12-17. Two players on one computer used [room codes](../../../SETUP.md#room-codes) and PeerJS Cloud on `ddb9045`. Both entered a live match with Avalanche and Low gravity. Cloudflare STUN responded. Metered TURN timed out on UDP ports 80 and 443. The [separate-network check](../../../SETUP.md#verify-a-session-across-networks) remains open, including movement, role swaps, guest reconnect and redacted evidence.

- 2026-12-17. The same-machine room-code check passed again on `e40aba8` using PeerJS Cloud. The guest received the selected arena and 15 m/s² gravity, and the match started on both sides.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows to WSL ENet passed locally. This machine cannot supply two independent Windows networks or prove remote room-code access.
