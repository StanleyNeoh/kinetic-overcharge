# Private friends build · 16 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `ddc986ba421610505aad67b92f6419f275c18663` in `BUILD.txt`. These hashes identify the exact archives, including their packaged guides.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 39,383,478 | `1b3f96267eda360d2f6b6344a1ebde5281bab7212c16554d1e821a52dd4058e7` |
| `KineticOvercharge-linux.zip` | 32,376,052 | `9a8213dd928e5462f379f09fb9da1c7c72a50c3966989503e3ac82646c3c4982` |

Recomputed SHA-256 values matched both sidecars. Both ZIPs passed CRC checks and contained 14 files each. The shared PCK hashes to `248dab1187ee13298bad775f2c034bf6178f2269e787141deee87ca10ef7dee7` (SHA-256). The Linux binary has execute permission.

The project generates the arena, suits and effects in code. The game source tree contains no standalone third-party art or audio. Each archive includes Godot notices, the platform release library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching dependency and extension licence files.

## Local results

- **Extracted packages** — Native Windows and Linux under WSL each completed 300 headless frames with exit code 0. The WSL rerun was clean. A packaged Windows WebRTC team host accepted two successive local guests. Each ran for 300 frames and left. The host logged `TEAM pilots=2` with no errors.
- **Windows source tests** — 72 movement checks and 83 team rules checks passed. Course, boost, bunny hop, simulated packet loss, both tuning routes, arena, movement tools, controls and feedback also passed.
- **Local networking from source** — Direct and dedicated play, recovery including incompatible-version rejection, WebRTC, signaling, invite exchange and the three-pilot movement tool test passed. The eight-pilot tests covered ENet and WebRTC with playing and dedicated hosts. These exercises used loopback.

## What to try

Use the [player guide](../../PLAY.md) and [host instructions](../../SETUP.md). Press **Q** to boost towards the crosshair in any slot. Each pulse costs 10 HP and can kill you. **Backspace** resets the solo course. Select **3** for the launcher and hold **Ctrl** at impact for a stronger jump. Switch to the grapple in **Esc → Controls** and save. Hold left-click to hook terrain or a moving pilot. Hold right-click to reel in. In teams, select **1** or **2** and press **E** for that slot's ability.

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

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. Keep raw logs and dumps private. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), stop every client and host, verify the previous pair's checksums and extract to fresh folders. Restart everyone on the same revision.
