# 44: Prepare a private release candidate

**What to build:** As a host, I want to share a tested build with friends, so that I can reproduce failures without exposing room secrets.

**Blocked by:** 42 Validate an experienced 4v4 session, 43 Produce reproducible desktop playtest packages

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 44

## Acceptance criteria

- [x] Run final packages on Windows and the Linux server, verify version rejection and reconnect, and collect redacted diagnostic and crash information.
- [x] Check original or licensed asset provenance and update controls, host instructions, known limitations and rollback steps.
- [x] Attach build identifiers, checksums, test results and unresolved risks to the private release record. Keep distribution under owner control.

## Comments

- 2026-12-16. Private packaging can proceed under [ADR 0002](../../../docs/adr/0002-private-team-trial.md). The earlier 4a007db pair predates team play. Final archive identifiers, platform checks and residual risks belong in the release record. The 4v4 trial remains open.

- 2026-12-16. Updated the [player guide](../../../PLAY.md), [setup](../../../SETUP.md) and [Windows handoff](../../../WINDOWS_HANDOFF.md) for the current controls and HUD. This documentation review leaves package and live trial checks open.

- 2026-12-16. The [private build record](../release.md) identifies both `ddc986b` archives, verified hashes, packaged notices, local results and unresolved risks. The owner retains distribution control. The experienced 4v4 trial and final package acceptance remain open.

- 2026-12-16. [Build `05a37a3`](../release.md) uses `ko-09` for [shared tether movement](../../../docs/prototype.md#movement) and [slot 3 melee](../../../PLAY.md#movement-tools). Both ZIP hashes match their sidecars. Keep peers on the same revision. The `ddc986b` pair is archived separately. Packaged Windows WebRTC and WSL Linux dedicated ENet team sessions each accepted two local guests. Incompatible-version rejection and reconnect with the final package pair, field diagnostics and the human trials remain open.

- 2026-12-17. [Build `b9b55f0`](../release.md) uses `ko-10`. Both archives passed CRC and SHA-256 checks. The previous `05a37a3` pair is in `build/archive-05a37a3/`. The graphical [home test](../../../game/tests/hangar.gd) covered all host modes, wrong-code rejection and starting slots on both sides of a local match. Package acceptance remains open pending cross-platform recovery, redacted field diagnostics and human trials.

- 2026-12-17. [Build `ed0c87e`](../release.md) uses `ko-11`. Both ZIPs passed CRC and SHA-256 checks. The previous pair in `build/archive-b9b55f0/` still matches the recorded hashes. The menu tests passed at both resolutions. The synthetic controller test failed a velocity assertion also seen on `2e8305f`, then passed on a separate rerun. Keep controller work on hold and package acceptance open for cross-platform recovery, redacted diagnostics and human trials.

- 2026-12-17. [Build `c488ce2`](../release.md) retains `ko-11`. Compare revisions in `BUILD.txt` before joining. Both ZIPs passed CRC and SHA-256 checks. The previous pair in `build/archive-ed0c87e/` matches its recorded hashes. Offline checks covered all six abilities, bot match completion and rematch, all 24 gates and assisted record rejection. Acceptance remains open for cross-platform recovery, redacted diagnostics and human trials.

- 2026-12-17. [Build `c7a053a`](../release.md) uses `ko-12`. Both ZIPs passed CRC and SHA-256 checks. Both PCKs loaded all ten previews and arenas. Headless checks on `e1b4c5b` covered 101 gates, room rules and recovery of the guest’s local map. The rendered gallery and audio checks passed on `0a97b07`. The previous pair in `build/archive-c488ce2/` matches both recorded hashes. Acceptance remains open for cross-platform recovery, redacted diagnostics and human trials.

- 2026-12-17. The [room-code build record](../release.md) distinguishes the same-machine PeerJS Cloud match from the separate-network trial and unverified relay path. The four eight-pilot loopback configurations passed on `ddb9045`. The earlier `c7a053a` packages are unavailable here. Keep acceptance open for final package recovery checks, field diagnostics and human trials.

- 2026-12-17. Both [`e40aba8` archives](../release.md) passed SHA-256 and CRC checks. The room tests verified the host warning when signaling went offline and fresh TURN credentials for late joins. Relay use and play across separate networks remain unverified.

- 2026-12-18. ko-27 exported Linux dedicated server passed guarded loopback ENet rejection and three movement/disconnect/rejoin cycles per client pack. The [client fixture](../../overnight/package_recovery.gd) used Linux Godot 4.8 with each exported PCK. It advertised ko-26 during one registration per run. No historical executable or native Windows process was used. See the [extended report](../../overnight/linux-extended.md). Keep open for Windows, field diagnostics and the experienced trial.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows and Linux archives passed verification. The Windows EXE joined the Linux server and detected host loss. The older EXE received Incompatible game version with RPC checksum errors. The Windows editor loaded the packaged PCK and reported PACKAGED RECOVERY PASSED ko-27 after three moving rejoins. No crash observed. Keep open for field diagnostics and human acceptance.

- 2026-12-18. [Latest pair](../release.md#build-identity) passed Windows native startup and Ubuntu 24.04 WSL compatibility, rejection, three moving returns, eight seats and 14 roster changes. The new PCK beginning `cbbda66e` also recovered 39 rounds after losing a snapshot fragment. See [redacted diagnostics](../../overnight/windows-acceptance.md#final-package-checks). No crash or dump observed. The earlier 1.2.1 executable logged an RPC table mismatch and exited normally after rejection. Current and prior ko-27 clients reported host loss cleanly. Keep open for the experienced trial.

- 2026-12-18. The [sheltered return pair](../release.md#build-identity) passed desktop verification and the [Windows and WSL checks](../../overnight/windows-acceptance.md#sheltered-returns). All ten maps passed the packaged guest return test. The prior pair remains available for rollback. Trial 42 and field diagnostics still block acceptance.
