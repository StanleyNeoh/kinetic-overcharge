# Private friends build · 16 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `05a37a3b99f64f8b767a0e79316e0193f60980e5` in `BUILD.txt`. Use [protocol `ko-09`](../../game/main.gd#L7) on every peer. These hashes identify the exact archives, including their packaged guides.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 39,389,527 | `20d08f5da3e982781b80aea6705aa065d90dc17c30260721ffce322c3a1573b4` |
| `KineticOvercharge-linux.zip` | 32,382,101 | `b60b8b12902954364fab3cfbdabfb8a4b8919dcc621251d1d1db88ec365d6596` |

Recomputed SHA-256 values matched both sidecars. Both ZIPs passed CRC checks and contained 14 files each. The shared PCK hashes to `95eb0279a51b195e6ada9b47a0589e4c2581b3f725a4d2ced525a9183568add9` (SHA-256). The Linux binary has execute permission.

The project generates the arena, suits and effects in code. The game source tree contains no standalone third-party art or audio. Each archive includes Godot notices, the platform release library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching dependency and extension licence files.

## Local results

- **Extracted packages** — Native Windows and Linux under WSL each completed 300 headless frames without warnings.
- **Packaged networking** — A Windows WebRTC team host accepted two successive guests. A Linux dedicated ENet team server under WSL accepted two simultaneous guests. Each host recorded two joins and two departures. All processes exited 0 with clean game logs. WSL itself reported a systemd session startup warning.
- **Windows source tests** — 72 movement checks, course, boost, bunny hop, packet loss, both tuning routes and arena tests passed. Movement tools, moving pilot replication, signaling, invites, controls and feedback also passed. Direct and dedicated ENet sessions, both recovery tests and WebRTC host and guest tests passed on loopback. The recovery tests rejected an incompatible game version. Eight-pilot tests passed on ENet and WebRTC with both playing and dedicated hosts.
- **Shared tether** — In a local test with a 12 m line, stretch measured 7.1 mm and the reel accelerated over 0.1 s. With one pilot broadside and the other folded, they took about 20% and 80% of the pull respectively. The [moving pilot test](../../game/tests/tool_network.gd) checks that the host pulls both endpoints. See the [tension tests](../../game/tests/utility.gd) for the wing angles and slack cases.
- **Melee** — [Team rules](../../game/tests/team_rules.gd) passed 103 checks. A guest strike also passed on ENet loopback.

## What to try

Use the [player guide](../../PLAY.md) and [host instructions](../../SETUP.md). Press **Q** to boost towards the crosshair in any slot. Each pulse costs 10 HP and can kill you. **Backspace** resets the solo course. Select **3** for the launcher and hold **Ctrl** at impact for a stronger jump. In teams, select **1** or **2** and press **E** for that slot's ability.

- **[Shared tether](../../docs/prototype.md#movement)** — Switch to the grapple in **Esc → Controls** and save. Hold left-click to hook a moving pilot. Hold right-click to reel both pilots together. Open wings perpendicular to the line resist the pull most.
- **[Slot 3 melee](../../PLAY.md#movement-tools)** — Tap **E** with either tool equipped, even while reeling and boosting. A clear strike within 2.5 m eliminates an unprotected opponent in teams. Recovery takes 0.6 seconds even on a miss. Solo allows practice swings. Pursuit stays unarmed.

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

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. Keep raw logs and dumps private. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), stop every client and host, verify the previous pair's checksums and extract to fresh folders. Restart everyone on the same revision. The earlier `ddc986b` pair is in `build/archive-ddc986b/` with its original checksums. Its local results are preserved in commit `0aa2719`.
