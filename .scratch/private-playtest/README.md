# Private playtest progress

[Build hashes](release.md#build-identity) · [Playtest spec](spec.md) · [Windows setup](../../WINDOWS_HANDOFF.md) · [Changes](../../changelog/1.3.0/README.md)

## Integration progress

**Development build 1.4.0-dev, ko-28** adds Guided First Flight to Practice and revises both combat kits. See the [development changelog](../../CHANGELOG.md#140-development). Local checks covered 414 team rules assertions, 8,640 shotgun cases, 47 School exercises, 24 incoming demonstrations, guided flight from both menus, and an eight-player local session with reconnect. The new kits still need human balance testing on matching builds.

**Archived 1.3.0 builds use ko-27.** [#45](issues/45-final-playtest.md) is the only active ticket. Record results there using the [two-player record](trial.md) and [field worksheets](field-checks.md). Distribution, invitations and service access stay with the owner. Controller testing is on hold under [ADR 0002](../../docs/adr/0002-private-team-trial.md).

Of the original 96 tickets, 48 passed acceptance, 20 passed local checks, 25 transferred their remaining checks to #45 and three covered retired mechanics. [Git history](../README.md#historical-evidence) preserves the original criteria. The final review and release decision still depend on physical devices, five first-time pilots, separate networks, bidirectional relay gameplay and experienced 4v4 sessions.

## Local evidence

On 18 December 2026, the pre-release 1.2.3 Windows and Linux ko-27 archives matched their checksums and shared one PCK. The [release record](release.md) lists this pair for rollback. Results below refer to that pre-release build.

- The arena and split attack suites passed alongside 1,041 acceptance checks. With and without counterfire, each run recorded 1,008 exits, zero first-tick deaths and 948 survivors at tick 150. The earlier control lost 336 on the first tick. The packaged guest cleared the exit on all ten maps. Opponents watching every ground lane and both deck faces can still expose a returning pilot.
- Eight moving pilots and six loadouts passed on ENet and WebRTC with both playing and dedicated hosts. Clean and impaired packet trials reported zero corrections. The packaged roster test recovered 39 rounds after a deliberately incomplete snapshot. A separate three-client rendering test showed a 270 ms warning and corrections during forced repositioning.
- Native Windows joined Linux under WSL on one computer. The older 1.2.1 executable logged RPC checksum errors during version rejection and exited normally. The current and earlier ko-27 clients detected host loss. The editor loaded the Windows pack for three moving rejoins and eight-seat roster recovery.
- Rendered tests covered First Flight, practice, five rematches, HUD accessibility, guest departure and results for hosts, guests and spectators. Room error layout and focus passed 61 cases at each of three sizes. Local mute and motion checks passed. Human listening and comprehension remain unverified.

Use the [test tools](../../scripts/tests/README.md) to reproduce focused checks. Local WebRTC and WSL relay exercises cannot establish Internet reachability. The earlier public TURN probes returned no relay candidate. Use the [network procedure](../../SETUP.md#verify-a-session-across-networks) for the field trial.
