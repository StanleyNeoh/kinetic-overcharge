# Private friends build · 17 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Compare the full revision in `BUILD.txt` on every machine. Earlier builds including `c7a053a` predate the eight-character room-code menu.

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `e40aba8bf6fca298a5300c5ebd4b76dadf7c9e0d` in `BUILD.txt`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 42,559,478 | `fa846eeeedbd7bd5726765c39f6f48c8a8f53531a9c43ee1a2357e62f0f7976d` |
| `KineticOvercharge-linux.zip` | 35,413,994 | `37452323c625733d60e50a574643cfe0438bad833f97423c12759f54ce4f6337` |

Both SHA-256 hashes matched their sidecars. Each ZIP passed CRC checks with 14 files. The common PCK has SHA-256 `04ed543d332be9fc1b51781a134ab119f298badd1483476fc561a718fd28f43c`. The Linux binary retains execute permission. The packaged guide and trial sheet include the room-code steps and their links resolve inside each ZIP.

The game generates arena geometry, suits, audio and effects in code. The [preview renderer](../../game/tests/render_gallery.gd) captures the arena images. Both archives include Godot notices, the platform library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching licence files.

## Local results

**Extracted packages** — Windows and Linux under WSL passed headless startup and local multiplayer checks. Windows also passed rendered startup, Neon District and a same-machine room test using public signaling. WSL reported a systemd startup warning. All game processes exited cleanly.

On `e40aba8`, the room, ICE and hangar suites passed headlessly. The rendered hangar and live room-code checks also passed.

- **Signaling loss** — The local fixture simulated a signaling outage. Existing channels stayed open. The host saw an offline notice and the code-sharing controls disappeared from both the flight brief and the session menu. The pairing check verified fresh TURN credentials for late joins.

- **Public room setup** — Two players on one computer used the room-code menu with PeerJS Cloud on both `ddb9045` and `e40aba8`. The guest loaded the host’s Avalanche arena and Low gravity modifier (15 m/s²), and both entered the live match. Play across separate networks remains unverified.
- **Network services** — Cloudflare STUN responded. The [ICE configuration test](../../game/tests/public_ice.gd) verified the configured endpoints and credential generation. Live Metered Open Relay TURN requests timed out on UDP ports 80 and 443. No relayed connection was confirmed.

Additional regression checks ran on `ddb9045`.

- **Menus and rooms** — The [local signaling fixture](../../game/tests/public_room.gd), [hangar](../../game/tests/hangar.gd), [simulated gamepad](../../game/tests/gamepad.gd), [gallery](../../game/tests/gallery.gd) and [guest arena checks](../../game/tests/world_network.gd) passed. Physical controller testing remains on hold.
- **Developer loopback** — The two-process WebRTC test passed. All four eight-pilot configurations passed with ENet and WebRTC, each with a playing host and a dedicated host. The dedicated WebRTC log recorded two SCTP stream reset warnings after the pass.

## What to try

1. The host chooses a multiplayer mode, arena and modifier, then selects **Host room**. Share the eight-character code privately with **Copy code** on the brief or **Esc → Copy code** in the arena.
2. Guests choose **Join room**, type or paste the code and press **Enter**. Everyone selects **Enter arena**.
3. Compare the map and modifier under **Esc**. For the [two-network trial](../../SETUP.md#verify-a-session-across-networks), test movement, role swaps and guest rejoining while the host stays in the room. Save redacted observations in the [trial sheet](trial.md).

## Remaining checks

| Ticket | Evidence still needed |
| --- | --- |
| [07](issues/07-fly-the-course-with-a-controller.md) | Physical controller navigation and flight remain on hold. Plan for keyboard and mouse. |
| [10](issues/10-join-a-private-session-across-networks.md) | Two Windows players on separate networks must host and join by code, see each other move, swap roles and reconnect without port forwarding. |
| [14](issues/14-prove-unarmed-pursuit-with-friends.md) | Record a 15-minute human chase, two genuine Reversals each and both independent decisions about another run in the [trial sheet](trial.md). |
| [31](issues/31-exercise-all-six-equipment-roles-online.md) | Compare all six roles on foot and in flight under delay, including both healing settings and disagreements between players. |
| [42](issues/42-validate-an-experienced-4v4-session.md) | Experienced players must complete both 4v4 modes and report spawn safety, routes, comfort, performance and network behaviour. |
| [44](issues/44-prepare-a-private-release-candidate.md) | Verify incompatible-version rejection and reconnect with the final packages, review redacted field diagnostics and assess the open trials before acceptance. |

Keep codes, network addresses and session identifiers private. Anyone with the code can try to join. Public services and peers may see network addresses. A network restriction or service outage can prevent a connection. See [room setup](../../SETUP.md#room-codes).

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), verify a retained archive against its original checksum and have everyone extract that revision to a fresh folder. Commit `050fb82` records the earlier `c7a053a` checksums. The earlier ZIPs are unavailable in this workspace.
