# Private friends build · 18 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

The latest private pair in `build/releases/` uses **1.2.3, ko-27** with Godot 4.8.stable.official.6b1d9928d. Both manifests report `v1.2.3-5-gd64c505-dirty`. This build adds [sheltered returns](README.md#local-evidence) when opponents cover both sides of the deck. The common PCK has SHA-256 `633ca49f696972b4c72113470e18aec6444d300df800c8dfd54a21344c0dd889`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-v1.2.3-windows-x86_64.zip` | 42,446,166 | `0e2dd400d7e79ea4b95b57d9707c9405960f7cde28b0441568c93762469035ab` |
| `KineticOvercharge-v1.2.3-linux-x86_64.zip` | 35,437,815 | `0abbfcaebd4310e7f16d12f9d75dd2eeab357465d57e8d63f2918c8b1ee022d0` |

## Previous pair with snapshot recovery

The verified pair in `build/covered-return/previous/` includes reliable ENet roster updates, recovery from incomplete team snapshots, remote wall-run poses and corrected direct rocket feedback. The revision `v1.2.3-4-g1c11a2f-dirty` also identifies intermediate builds. Compare hashes before testing. The common PCK has SHA-256 `cbbda66e6130e49e2219341c4a18c232ad3bee0e45e841c486e65be898ea7c35`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-v1.2.3-windows-x86_64.zip` | 42,444,924 | `f09af9686b21ee5c8e040225c77c6657193d8bac7b7bc858a435b51fa853ecdf` |
| `KineticOvercharge-v1.2.3-linux-x86_64.zip` | 35,436,572 | `42c1209939a46566ad4bac0ac62dd2acc191e97ecfa6c3fd408c14b08dab0394` |

For rollback, verify the previous pair against its own sidecars, extract into fresh directories and switch all peers together. No packages were published.

## Local results

See the [verification summary](README.md#local-evidence) for the current pair. Native Windows joined Linux under WSL. The editor loaded the extracted game data for scripted checks. Separate-network testing remains open.

The game generates arena geometry, suits, audio and effects in code. The [preview renderer](../../game/tests/render_gallery.gd) captures the arena images. Both archives include Godot notices, the platform library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching licence files.

## What to try

1. The host chooses a multiplayer mode, arena and modifier, then selects **Host room**. Share the eight-character code privately with **Copy code** on the brief or **Esc → Copy code** in the arena.
2. Guests choose **Join room**, type or paste the code and press **Enter**. Everyone selects **Enter arena**.
3. Compare the map and modifier under **Esc**. For the [two-network trial](../../SETUP.md#verify-a-session-across-networks), test movement, role swaps and guest rejoining while the host stays in the room. Save redacted observations in the [trial sheet](trial.md).

## Remaining checks

Record all field results in [final playtest #45](issues/45-final-playtest.md). Attach redacted diagnostics and the release decision here after the last retest. Until then the pair is for private evaluation only.

Keep codes, network addresses and session identifiers private. Anyone with the code can try to join. Public services and peers may see network addresses. A network restriction or service outage can prevent a connection. See [room setup](../../SETUP.md#room-codes).

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#evidence-and-remaining-work) for redaction and rollback. Keep crash dumps private. Commit `050fb82` records the earlier `c7a053a` checksums.
