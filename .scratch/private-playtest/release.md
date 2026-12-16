# Private friends build · 17 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `c488ce2b3ac3a42bffc97dbc285fc4080dbafe77` in `BUILD.txt`. Use [protocol `ko-11`](../../game/main.gd#L7) on every peer. These hashes identify the exact archives, including their packaged guides.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 39,441,609 | `0b2058cf7e1d3bba0ab2db5d7eb2e2d67291179b3ecee21f6abd6de1239f9615` |
| `KineticOvercharge-linux.zip` | 32,434,182 | `9d40cca42081f143ae2b15adce51ab71a662044ec6918080c65df604ed792dea` |

Recomputed SHA-256 values matched both sidecars. Both ZIPs passed CRC checks and contained 14 files each. The shared PCK hashes to `5c17a1d0cfe4275e0ce5caa70448b09fdaa74db011d108f136fd4dddae964b5a` (SHA-256). The Linux binary has execute permission.

The project generates the arena, suits and effects in code. The game source tree contains no standalone third-party art or audio. Each archive includes Godot notices, the platform release library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching dependency and extension licence files.

## Local results

Source checks ran on `dc8d60c`. The packaged revision `c488ce2` differs only in documentation.

- **Extracted packages** — Windows and Linux each completed 300 headless frames. Windows also completed 300 desktop frames. Windows WebRTC and the dedicated Linux server passed loopback checks. Both Linux guests reported zero corrections through tick 240.
- **Windows regression tests** — The [base suite](../../game/tests/run.gd) passed 72 checks and [team rules](../../game/tests/team_rules.gd) passed 115. Course, boost, hopping, loss, arena, both movement presets, movement tools, pilot replication, private invites, controls and feedback also passed.
- **Source networking** — Direct and dedicated ENet recovery and WebRTC host and guest tests passed on loopback. All four eight-pilot runs passed on ENet and WebRTC with playing and dedicated hosts. The dedicated WebRTC run logged one SCTP stream reset warning after reporting success.
- **Class practice and bot match** — The [offline practice suite](../../game/tests/practice.gd) passed 21 checks. Two passive targets took hits and returned after elimination. All six class abilities worked, including Operator lightning after Armor Overcharge. The 2v2 test covered bot movement and fire, pausing, match completion and a fresh rematch.
- **Time trials** — The [automated routes](../../game/tests/trials.gd) crossed all 24 gates. Underpass took 21.42 s, Hub Circuit 16.68 s and Sky Dive 30.87 s. Retrying reset the timer and gate count. Saved records reloaded for each course. A faster assisted Underpass run of 12.33 s left the clean best intact.
- **Menus and controls** — The [hangar checks](../../game/tests/hangar.gd) exercised the offline modes at 1280×720 and 1280×800, including keyboard restart with Backspace. [Simulated gamepad input](../../game/tests/gamepad.gd) also passed. Physical controller checks remain on hold.

## What to try

Start with the [offline modes](../../PLAY.md#offline-play). No host or invite is needed.

- **Solo training** — Select **1** or **2** and press **E** against a target. Switch class in **Esc → Pilot class**. As Operator, press **E** twice in slot 1 to activate armor and spend a lightning charge.
- **Bot match** — Fight with your teammate in the central lane. Track the two shared respawns per side, then try **Esc → Rematch**.
- **Time trial** — Run Underpass, glide around Hub Circuit and dive from the high deck in Sky Dive. Check your personal bests after relaunch. Turn impact damage off to practise without replacing a clean record.

For online play use the [host instructions](../../SETUP.md). Both this build and the previous one use `ko-11`. Compare the revision in `BUILD.txt` before joining.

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

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. Keep raw logs and dumps private. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), stop every client and host, verify the previous pair's checksums and extract to fresh folders. Restart everyone on the same revision. The earlier `ed0c87e` pair is in `build/archive-ed0c87e/` with both original checksums verified. Its local results are preserved in commit `01ecef2`.
