# Private friends build · 17 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `ed0c87ee3f96a66fa8cf680cf38973dda99ebaf8` in `BUILD.txt`. Use [protocol `ko-11`](../../game/main.gd#L7) on every peer. These hashes identify the exact archives, including their packaged guides.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 39,425,819 | `ff0793bd5b91156da5e931caf0d528e67b3d17ddc40faa0e8a57bb3dff4f7286` |
| `KineticOvercharge-linux.zip` | 32,418,393 | `9a58a276ec31af4c2930678d6929f9b05482290ae6c093fc1c69ab626bbf4bee` |

Recomputed SHA-256 values matched both sidecars. Both ZIPs passed CRC checks and contained 14 files each. The shared PCK hashes to `07b4fdca1a85596893515df79d21b4f3e30bfe6457fa5dec5673cd31030a6f5c` (SHA-256). The Linux binary has execute permission.

The project generates the arena, suits and effects in code. The game source tree contains no standalone third-party art or audio. Each archive includes Godot notices, the platform release library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching dependency and extension licence files.

## Local results

- **Extracted packages** — Windows and Linux under WSL each completed 300 headless frames. Windows also completed 300 desktop frames without warnings. Windows WebRTC and the dedicated Linux server passed loopback tests. Both Linux guests reported zero corrections through tick 240.
- **Windows source tests** — The [base suite](../../game/tests/run.gd) passed 72 checks and [team rules](../../game/tests/team_rules.gd) passed 115. Course, boost, hopping, loss, arena and both movement presets passed. Movement tools, pilot replication, private invites, controls and feedback also passed.
- **Source networking** — Direct and dedicated ENet recovery tests rejected an incompatible version and recovered on loopback. The WebRTC host and guest each recorded motion and one Catch. All four eight-pilot runs passed on ENet and WebRTC with playing and dedicated hosts. The dedicated WebRTC run logged one SCTP stream reset warning after reporting success.
- **Graphical menus** — The [hangar test](../../game/tests/hangar.gd) passed at 1280×800 and 1280×720. Solo paused with no invitation controls. Switching to Rogue restored the saved third slot. The team menu allowed the host to switch classes immediately in the sandbox. During a live match the guest stayed Rogue while the server queued Hacker for the next spawn.
- **Glide** — In the [pull-up test](../../game/tests/boost.gd) starting at 8 m/s, the pilot lost 0.36 m in half a second with forward held. Adding one boost gained 2.78 m over the same interval. After another second the boosted pilot was descending. Diving after the unboosted stall recovered more than 5 m/s in half a second.
- **Controller limitation** — The [synthetic gamepad test](../../game/tests/gamepad.gd) passed menu navigation, then failed a velocity assertion that also failed on `2e8305f`. A separate rerun passed menu navigation, flight, remapped jump and turning. Physical testing remains on hold. Use keyboard and mouse for this trial.

## What to try

Follow the [player guide](../../PLAY.md) and [host instructions](../../SETUP.md).

- **Glide** — Start with a dive and pull up slowly. Watch the speed change as you climb. Try a single **Q** boost, keep steering up until the glide stalls, then dive to recover. Each boost costs 10 HP and can kill you.
- **Session menu** — Press **Esc** in solo training. Switch class and check the restored starting slot and tool. Choose **Home → Internet invites / WebRTC** to set up a private session. Online matches continue while the menu is open.
- **Classes** — Change class in the team sandbox, then repeat during a live match. Compare the current and next classes before and after respawning.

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

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. Keep raw logs and dumps private. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), stop every client and host, verify the previous pair's checksums and extract to fresh folders. Restart everyone on the same revision. The earlier `b9b55f0` pair is in `build/archive-b9b55f0/` with both original checksums verified. Its local results are preserved in commit `2e8305f`.
