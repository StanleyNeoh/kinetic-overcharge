# Private playtest progress

[Build and session schema](schema.md)

## Goal and procedure

Test whether independent players can connect, complete a chase and report balance issues. Confirm matching builds against the release record, follow the trial sheet and record remaining device and network checks in the checklist. Keep local results separate from remote sessions.

[Build hashes](release.md#build-identity) · [Playtest spec](spec.md) · [Windows setup](../../SETUP.md#windows-automation)

## Integration progress

Use matching builds for human balance testing.

**Archived 1.3.0 builds use ko-27.** Record results in the [playtest checklist](checklist.md) using the [two-player record](trial.md) and [field worksheets](field-checks.md). Distribution, invitations and service access stay with the owner. Controller testing is on hold under [DR 0002](../../../../../docs/agents/decisions/0002-private-team-trial.md).

The final review and release decision still depend on physical devices, five first-time pilots, separate networks, bidirectional relay gameplay and experienced 4v4 sessions.

## Local evidence

On 18 December 2026, the pre-release 1.2.3 Windows and Linux ko-27 archives matched their checksums and shared one PCK. The [release record](release.md) lists this pair for rollback. Results below refer to that pre-release build.

- The arena and split attack suites passed alongside 1,041 acceptance checks. With and without counterfire, each run recorded 1,008 exits, zero first-tick deaths and 948 survivors at tick 150. The earlier control lost 336 on the first tick. The packaged guest cleared the exit on all ten maps. Opponents watching every ground lane and both deck faces can still expose a returning pilot.
- Eight moving pilots and six loadouts passed on ENet and WebRTC with both playing and dedicated hosts. Clean and impaired packet trials reported zero corrections. The packaged roster test recovered 39 rounds after a deliberately incomplete snapshot. A separate three-client rendering test showed a 270 ms warning and corrections during forced repositioning.
- Native Windows joined Linux under WSL on one computer. The older 1.2.1 executable logged RPC checksum errors during version rejection and exited normally. The current and earlier ko-27 clients detected host loss. The editor loaded the Windows pack for three moving rejoins and eight-seat roster recovery.
- Rendered tests covered First Flight, practice, five rematches, HUD accessibility, guest departure and results for hosts, guests and spectators. Room error layout and focus passed 61 cases at each of three sizes. Local mute and motion checks passed. Human listening and comprehension remain unverified.

Use the [test tools](../../../../tooling/tests/README.md) to reproduce focused checks. Local WebRTC and WSL relay exercises cannot establish Internet reachability. The earlier public TURN probes returned no relay candidate. Use the [network procedure](../../SETUP.md#verify-a-session-across-networks) for the field trial.
