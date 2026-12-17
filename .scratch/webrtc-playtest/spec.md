# WebRTC playtest on Windows, 17 December 2026

## Room recovery update

[Windows recovery build](../../build/KineticOvercharge-ko23-recovery-Windows.zip) · Protocol ko-23 · ZIP SHA-256 `A42EAB81611F5F456CEB3EE0CBB154833C04F6E2FCABF4CA6FEE59CC455EDD66`

- [Invite failure](issues/02-local-invite.md) now keeps the local lobby intact.
- [Signaling interruption](issues/03-room-recovery.md) now triggers host reconnection. In a live PeerJS test with two peers on one Windows PC, the exported PCK restored the same room after 1,421 ms and kept its guest. The guest then left and rejoined after 1,082 ms. Both pilots moved and swapped roles on each side of rejoining. The lobby and map transition passed.
- [Guest disconnect](issues/04-join-retry.md) now returns to Join lobby with the code retained.
- A WSL coturn session with local signaling forwarded four relay candidates and excluded direct candidates. Both peers moved and swapped roles, rejoined, returned to the lobby and changed to a time trial. This verifies the private relay path under local conditions. The public TURN service and two independent networks remain unverified.

Run the [session test](../../game/tests/room_session.gd) with `--interrupt-signaling` after the Godot argument separator to force a socket closure. Default signaling is local. Use `--live` for the public service or `--relay-only` with an isolated private TURN profile. The [outage fixture](../../game/tests/room_recovery.gd) covers rejected publication, empty and occupied rooms, late joining and disconnecting inside Settings.

## ko-23 release check

Use the [updated Windows ZIP](../../build/KineticOvercharge-ko23-Windows.zip) on every machine. All 14 extracted files matched their originals. The ZIP SHA-256 is `3807E15B7E80CA131223C8A984E2B6D4734602434D2991C3C2428DB8FB20B512`.

The extracted release executable and library passed local host, join and leave checks. With the exported PCK and editor debug extension, live public signaling took 630 ms to publish the room, 1,069 ms to join and 1,117 ms to rejoin after a 35-second hold. Movement and role swaps replicated before and after rejoining. Both peers returned to the lobby and switched to a time trial in another arena.

The public defaults remain in place. The [private fallback](../../SETUP.md#optional-private-turn-relay) passed an authenticated, relay-only ping and reply with a temporary coturn server under WSL. No server or credentials are bundled. The default public relay did not respond from this network. Two independent networks remain unverified.

## Original test run before fixes

Godot 4.8.stable.official.6b1d9928d. Both pilots ran on one Windows machine. Public signaling worked. [TURN remains unresolved](issues/01-relay.md). The separate-network trial is still open.

| Check | Result |
| --- | --- |
| Windows WebRTCOnly | Two game processes observed movement and one catch each over 100 frames |
| Standalone signaling | Passed disconnects, room reuse, eight guests, capacity rejection and addressed messages |
| Local public protocol fixture | Three clean sessions with two-way movement and role swap before and after rejoining, then a switch to a different arena and Time trial |
| Team communications | Local WebRTC text and repeated synthetic voice packets passed the ally, enemy and spectator checks. This does not resolve the [intermittent single-packet issue](../windows-playtest/issues/01-voice.md) |
| Live public room | PeerJS packet exchange passed with two SCTP stream reset warnings on teardown |
| Live in-game flow | Host ready in 606 ms, guest lobby in 999 ms, rejoin in 1,033 ms |
| Exported PCK with matching editor debug extension | Two local processes saw motion and one catch each. Live PeerJS join took 1,040 ms. Room survived a 35-second hold and rejoin took 1,068 ms. Both pilots moved, swapped roles, returned to lobby and changed map and mode |
| Windows release ZIP | All 14 extracted files matched source hashes. Native release host saw pilot join and leave, guest reported connected. Native checks used local WebRTC |
| ICE | Cloudflare STUN returned a candidate. Combined and isolated TURN probes failed |

The timing samples measure script waits, not network latency. The live peers could use local candidates. Public signaling does not prove NAT traversal. No physical microphone or independent remote client was used.

## Artifacts

[Private Windows ZIP](../../build/KineticOvercharge-WebRTC-Windows.zip)

SHA-256 `F8C0E003EB4EBDBB3810C8036EB4707C3E559ED40C9DC9C75459EB5359B4B59B`

The initial older packaged executable joined but timed out waiting for external script markers. The editor also failed to load the release-only DLL directly. The new export was tested separately with its native library and with a matching debug extension for editor-driven assertions. No gameplay code changed.

## Reproduction

Use an isolated APPDATA and the Windows Godot launcher with --headless --script and the absolute path of [session.gd](session.gd). It uses the local fixture by default. Adding -- --live contacts the configured public services. [chat.gd](chat.gd) uses the local signaling server on port 9080. Set KO_ICE_SERVERS to [] for local chat checks. [relay.gd](relay.gd) is live only. Pass -- 0 or -- 1 for the configured TURN URLs. Require the final pass marker and reject script errors even on exit zero.

The next real-world check needs two PCs on independent networks using the same ZIP. Create lobby, choose Pursuit, invite, join by code, select Play and launch. Confirm movement and X role swaps from both ends, return the guest home, rejoin and repeat. Keep the code private.
