# 43: Produce reproducible desktop playtest packages

**What to build:** As a maintainer, I want to export and verify a matching build pair, so that friends receive the same tested version.

**Blocked by:** None (can start immediately)

**Status:** ready-for-human

**Resolution:** Closed for the verified local rebuild of 4a007db after the native Windows check on 2026-12-16.

**Parent:** [Private playtest spec](../spec.md) · Story 43

## Acceptance criteria

- [x] Pin Godot 4.8 and matching templates. From a clean checkout run scene checks, headless movement and two-process tests with timeouts and error scanning.
- [x] Build separate Windows and Linux archives with matching packs, licence information, version, checksums and play instructions. Smoke-run the packed data and Linux server.
- [x] Perform a native Windows launch and record the actual machine and outcome. Preserve an explicit pending result when that environment is unavailable.
- [x] Include a deliberately failing test run in runner verification and require a nonzero result.

## Comments

- Linux x86-64, fresh worktree at `f3fa587` plus this ticket’s scripts and documentation, using cached Godot 4.8 Standard and 4.8.stable release templates. [Verification command](../../../scripts/linux/verify-playtest.sh) ran the main scene for 120 frames. Movement passed all 70 checks, both tuning replays, arena, course, boost and packet loss. Direct and dedicated loopback peers each recorded motion and one catch over 100 frames. Both recovery scenarios, controls persistence and gamepad remapping passed.
- The deliberate assertion exited 0 in Godot. The runner rejected its script error with status 1. The package check initially rejected the missing trial sheet. After correcting the packaging script, resumed at the Linux and Windows builds.
- Both ZIP checksums verified. Linux runtime and Windows data passed 120-frame Linux headless smoke runs. Extracted PCK SHA-256 on both platforms was `7b8a1e8ba6ff5b34b2bb05e3b5a802b155ffb58d375e2ac5cdb5b0a516902e16`. UDP 39125 was busy during concurrent recovery tests. Once free, both packaged clients joined the Linux server on loopback.
- **Native Windows launch pending.** No Windows machine available. Use the [setup guide](../../../SETUP.md#installation-and-build-outputs) and record actual hardware, OS, build and outcome before closing this check.
- Verified `4a007db` with `scripts/verify-playtest.sh` and rechecked both ZIPs with `scripts/check-packages.sh`. All 70 movement checks passed, both packaged clients joined the Linux server, and the archives contained identical game data. Native Windows launch remains pending.

| Verified artifact | SHA-256 |
| --- | --- |
| Windows ZIP | `6372841ab7a3f1fddb60eeee2a7b9876a5897cbcf51d882f2715c9c18bd0bd0c` |
| Linux ZIP | `4472f7dba0737fcb69a60d8c2d1fef50995ef2c41211f5c771c3f4dfae6ca59c` |
| Shared PCK | `e136b7a4aa2357a88d3f6102bea849bc1f10f6b5d4a27405c8958b8fee7c6cd1` |

### 2026-12-16 13:46 UTC — local Windows rebuild of 4a007db

The original archive was unavailable. Exported an isolated copy of the revision with Godot 4.8 Standard on Windows 11 Home 26H2 build 26300.10253, Ryzen 7 4800H, RTX 2060, 1920 × 1080. Scaling unverified.

- Pass — official templates matched the pinned SHA-512, headless editor smoke test ran for 120 frames, and all six extracted files matched the local export.
- Fail — both rebuilt hashes differ from the reference above. ZIP SHA-256 `c5da0ff047c7a1b9b001ce4ea070288088b3dcebcd1e9034b4395418a8222565`, PCK SHA-256 `1d2f19d95db6d9c8da8c851f31b01de098fe5f739efb29772c443b48c8e93806`.
- Pending — stopped before native launch per the handoff. Obtain the reference archive before testing movement, menu, exit, relaunch and the course. No controller, network or pursuit trial took place.

### 2026-12-16 13:57:35 UTC — native solo check of the local Windows rebuild

- **Reference package pending.** This separate run used the 13:46 local rebuild above. The ZIP and all six extracted files matched its local `SHA256SUMS.txt`. `BUILD.txt` identified revision `4a007db` and Godot `4.8.stable.official.6b1d9928d`. The EXE matched the Windows x86-64 release template (SHA-256 `582330ed96d4981bc408e6db5cf2c46033c5e46c43254f229a6ab1ee1711f9eb`).
- **Launch passed on the rebuild.** Windows 11 Home build 26300, Ryzen 7 4800H, GeForce RTX 2060, 1920 × 1080. Windows reported 96 applied DPI (100% nominal scaling). The runway, lime gate, crosshair, speed, HP and boost indicators were visible with no apparent clipping.
- **Partial course and menu check.** Computer Use sent keyboard input including W + Space + V and W + Space + Q in Solo Baseline with impacts on. The pilot moved forward, boost entered cooldown, and the HUD showed 01/08 with gate 02 highlighted at 15.30 s. Esc opened the session menu. Clicking Resume restored the HUD at 29.00 s. No finish time was recorded.
- **Pending.** The user stopped Computer Use with Escape before the post-resume input check. Mouse look and recapture, individual movement and jump controls, movement after Resume, menu Quit, clean exit, relaunch and a full lap remain unverified. Repeat the native checklist on the original verified package before closing ticket 43.

### 2026-12-16 14:04–14:08 UTC — local pair, native Windows retest

- **Pass for 43 under the [handoff](../../../WINDOWS_HANDOFF.md).** Computer Use ran the local Windows x86-64 package on the same Windows 11 Home machine as the 13:57 check (26300.10253, Ryzen 7 4800H, RTX 2060, 1920 × 1080, nominal 100%). Rechecked the Windows ZIP and six extracted files against the local manifest. Both ZIPs and the Windows PCK matched the local handoff hashes. BUILD.txt identified 4a007db and Godot 4.8. Original pair native check remains pending.
- The runway, lime gate, crosshair, speed, HP and rear blast meter appeared without visible clipping. Esc opened the menu. Clicking Resume restored the HUD. W + Space + V moved the pilot forward, started the timer and triggered cooldown. Esc → Quit ended the process. Relaunch returned to Solo Baseline at 00/08. A second menu Quit also ended the process. No visible crash, hang or error dialog.
- **Partial course.** On relaunch with impacts on, repeated combinations of W and Space with V or Q advanced the HUD to 02/08 at 63.90 s with gate 03 highlighted. Stopped there without a finish time. No trap observed.
- **Pending physical input check.** Individual W, A, S, D and Space taps did not show conclusive movement or a jump in the captured frames. A pointer drag after Resume and again on fresh launch moved the pointer without visible camera rotation. Computer Use provides taps and absolute coordinates. Check held keys, jump, relative mouse look and recapture with a physical keyboard and mouse during the human lap.
