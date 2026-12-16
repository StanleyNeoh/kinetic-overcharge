# Private friends build · 17 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `b9b55f08844c6bab38d21b88a25ce1180f4a1245` in `BUILD.txt`. Use [protocol `ko-10`](../../game/main.gd#L7) on every peer. These hashes identify the exact archives, including their packaged guides.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 39,419,678 | `0734c821ddca12dc5ed3691fbed73f31a11bbd1ab65707d125ab13bce2902d98` |
| `KineticOvercharge-linux.zip` | 32,412,252 | `0be182d0ec2604fed1d704dad9be36ca26fac1498eb9321c0969e9cdb7b867fa` |

Recomputed SHA-256 values matched both sidecars. Both ZIPs passed CRC checks and contained 14 files each. The shared PCK hashes to `d73254c21eb67b76369702119aea606c1896523f5017648a1311fa1c2ed6a020` (SHA-256). The Linux binary has execute permission.

The project generates the arena, suits and effects in code. The game source tree contains no standalone third-party art or audio. Each archive includes Godot notices, the platform release library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching dependency and extension licence files.

## Local results

- **Extracted packages** — Windows and Linux under WSL each ran 300 headless frames. Windows also ran 300 desktop frames with OpenGL. Windows WebRTC and Linux dedicated server sessions passed on loopback. WSL reported a systemd user session warning. All game processes exited cleanly.
- **Windows source tests** — The [base suite](../../game/tests/run.gd) passed 72 checks and [team rules](../../game/tests/team_rules.gd) passed 104. Course, boost, hopping, loss, arena and both movement presets passed. Movement tools, pilot replication, private invites, controls and feedback also passed.
- **Source networking** — Direct and dedicated ENet recovery tests rejected an incompatible version and recovered on loopback. The WebRTC host and guest each recorded motion and one Catch. All four eight-pilot runs passed on ENet and WebRTC with playing and dedicated hosts. The dedicated WebRTC run logged two SCTP stream reset warnings after reporting success.
- **Graphical startup** — The [home screen test](../../game/tests/hangar.gd) opened solo training and all four hosting modes without a crash. It exercised keyboard navigation, controls, per-class inventory, the flight brief and access to the invitation panel. A local guest saw an incorrect room code rejected, then joined successfully. Both the Operator host with grapple and the Rogue guest with launcher kept slot 2 when Last team standing went live.
- **Movement** — The [vertical launch test](../../game/tests/boost.gd) measured rises of 4.24 m for a single upward boost, 8.03 m for the standing launcher and 12.01 m for the crouched launcher from rest on level ground. See [movement tuning](../../docs/prototype.md#movement) for the steering, speed and collision rules.
- **Presentation** — First-person views showed the pilot’s legs while standing, running, crouching, sliding, jumping and flying. An audio check with eight simultaneous boost explosions reached the −1 dB limiter ceiling.

## What to try

Follow the [player guide](../../PLAY.md) and [host instructions](../../SETUP.md). Set a different starting slot and movement tool for each class. Switch back, check the flight brief and enter the arena. Look down to check leg movement. Press **Q** and listen for the blast. Each boost costs 10 HP and can kill you.

- **Glide** — Use **W** to steer. Dive or boost to gain speed, then make a gradual climbing turn.
- **Landing** — Compare a fast landing with **Space** held and wings folded against one with **Ctrl** alone. The hop carries full horizontal speed. A slide retains 60% up to 14 m/s. Falls cause no damage and collisions with terrain cannot kill you.

## Remaining checks

| Ticket | Evidence still needed |
| --- | --- |
| [07](issues/07-fly-the-course-with-a-controller.md) | Physical controller navigation and flight remain on hold. Plan for keyboard and mouse. |
| [10](issues/10-join-a-private-session-across-networks.md) | Two Windows clients on separate networks must join a reachable host, move, swap and reconnect. No WAN test was run. |
| [14](issues/14-prove-unarmed-pursuit-with-friends.md) | Record a 15-minute human chase, two genuine Reversals each and both independent decisions about another run in the [trial sheet](trial.md). |
| [31](issues/31-exercise-all-six-equipment-roles-online.md) | Compare all six roles on foot and in flight under delay, including both healing settings and disagreements between players. |
| [42](issues/42-validate-an-experienced-4v4-session.md) | Experienced players must complete both 4v4 modes and report spawn safety, routes, comfort, performance and network behaviour. |
| [44](issues/44-prepare-a-private-release-candidate.md) | Verify incompatible-version rejection and reconnect with the packaged Linux server and Windows clients, review redacted field diagnostics and assess the open trials before acceptance. |

Direct WebRTC invites use Cloudflare STUN by default. Some networks may prevent a direct connection. There is no built-in relay. Use a trusted LAN or a reachable dedicated server if needed. Keep invites, replies and codes private.

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. Keep raw logs and dumps private. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), stop every client and host, verify the previous pair's checksums and extract to fresh folders. Restart everyone on the same revision. The earlier `05a37a3` pair is in `build/archive-05a37a3/` with both original checksums verified. Its local results are preserved in commit `a60807d`.
