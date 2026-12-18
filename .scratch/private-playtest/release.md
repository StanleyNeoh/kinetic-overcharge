# Private friends build · 18 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

The latest private pair in `build/releases/` uses **1.2.3, ko-27** with Godot 4.8.stable.official.6b1d9928d. The working tree includes reliable ENet roster updates, recovery from incomplete team snapshots, remote wall-run poses and corrected direct rocket feedback. The revision `v1.2.3-4-g1c11a2f-dirty` also identifies intermediate builds. Compare hashes before testing. The common PCK has SHA-256 `cbbda66e6130e49e2219341c4a18c232ad3bee0e45e841c486e65be898ea7c35`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-v1.2.3-windows-x86_64.zip` | 42,444,924 | `f09af9686b21ee5c8e040225c77c6657193d8bac7b7bc858a435b51fa853ecdf` |
| `KineticOvercharge-v1.2.3-linux-x86_64.zip` | 35,436,572 | `42c1209939a46566ad4bac0ac62dd2acc191e97ecfa6c3fd408c14b08dab0394` |

## Earlier pair with the intermittent ammo mismatch

The previous working-tree archives in `build/snapshot-recovery/previous/` reproduce the stale ammo issue. The common PCK has SHA-256 `a1a2d351881eaf1bdbc48c1657e7b89d8249ce078c9945ce81ea53619d554b2a`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-v1.2.3-windows-x86_64.zip` | 42,444,008 | `faee244050f541255b378cc493e788cd3e48871fc9558d68c02d2508d425d7af` |
| `KineticOvercharge-v1.2.3-linux-x86_64.zip` | 35,435,656 | `67e50a20015849b30533c07bbe7f710a0f7d66eec30c17fffa929b86c34de9d2` |

## Rollback pair from the clean checkout

The previous verified pair and its sidecars are in `build/roster-fix/previous/`. Both extracted manifests report `v1.2.3-4-g1c11a2f` from clean checkout `1c11a2fa8f1e261b691113bdc7a676e79eaa1164`. Both ZIPs matched their sidecars. The common PCK has SHA-256 `78341cc5089c0157e9dfa837531b274b0426bd7ef9db7b3b53db496f1be09ad1`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-v1.2.3-windows-x86_64.zip` | 42,442,577 | `ec71c90cb922b5dcc69fd5e914b169a5d568c462557c31cca483b616da2c9457` |
| `KineticOvercharge-v1.2.3-linux-x86_64.zip` | 35,434,225 | `c83d6fbf1468da35a7192a49473a750bc6ee1c64f303ceef1a2db8e96beac4fb` |

The [Windows report](../overnight/windows-acceptance.md) separates native startup and ENet connections from editor-driven gameplay. Previous local archives and their sidecars are in `build/before-1c11a2f/`. Check the pair's own hashes and manifests before rollback. Extract into new directories and change every peer together. Nothing was published.

## Earlier build on 17 December

Compare the full revision in `BUILD.txt` on every machine. Earlier builds including `c7a053a` predate the eight-character room-code menu.

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `e40aba8bf6fca298a5300c5ebd4b76dadf7c9e0d` in `BUILD.txt`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 42,559,478 | `fa846eeeedbd7bd5726765c39f6f48c8a8f53531a9c43ee1a2357e62f0f7976d` |
| `KineticOvercharge-linux.zip` | 35,413,994 | `37452323c625733d60e50a574643cfe0438bad833f97423c12759f54ce4f6337` |

Both SHA-256 hashes matched their sidecars. Each ZIP passed CRC checks with 14 files. The common PCK has SHA-256 `04ed543d332be9fc1b51781a134ab119f298badd1483476fc561a718fd28f43c`. The Linux binary retains execute permission. The packaged guide and trial sheet include the room-code steps and their links resolve inside each ZIP.

The game generates arena geometry, suits, audio and effects in code. The [preview renderer](../../game/tests/render_gallery.gd) captures the arena images. Both archives include Godot notices, the platform library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching licence files.

## Local results

For the current pair see the [18 December Windows checks](../overnight/windows-acceptance.md). The following observations apply to the earlier build.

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
| [44](issues/44-prepare-a-private-release-candidate.md) | Review the older client's RPC checksum diagnostics, gather field evidence and complete the open trials. |

Keep codes, network addresses and session identifiers private. Anyone with the code can try to join. Public services and peers may see network addresses. A network restriction or service outage can prevent a connection. See [room setup](../../SETUP.md#room-codes).

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#evidence-and-remaining-work) for redaction and rollback. Keep crash dumps private. Commit `050fb82` records the earlier `c7a053a` checksums.
