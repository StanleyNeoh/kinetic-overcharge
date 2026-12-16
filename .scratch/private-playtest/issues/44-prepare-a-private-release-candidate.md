# 44: Prepare a private release candidate

**What to build:** As a host, I want to share a tested build with friends, so that I can reproduce failures without exposing room secrets.

**Blocked by:** 42 Validate an experienced 4v4 session, 43 Produce reproducible desktop playtest packages

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 44

## Acceptance criteria

- [ ] Run final packages on Windows and the Linux server, verify version rejection and reconnect, and collect redacted diagnostic and crash information.
- [x] Check original or licensed asset provenance and update controls, host instructions, known limitations and rollback steps.
- [x] Attach build identifiers, checksums, test results and unresolved risks to the private release record. Keep distribution under owner control.

## Comments

- 2026-12-16. Private packaging can proceed under [ADR 0002](../../../docs/adr/0002-private-team-trial.md). The earlier 4a007db pair predates team play. Final archive identifiers, platform checks and residual risks belong in the release record. The 4v4 trial remains open.

- 2026-12-16. Updated the [player guide](../../../PLAY.md), [setup](../../../SETUP.md) and [Windows handoff](../../../WINDOWS_HANDOFF.md) for the current controls and HUD. This documentation review leaves package and live trial checks open.

- 2026-12-16. The [private build record](../release.md) identifies both `ddc986b` archives, verified hashes, packaged notices, local results and unresolved risks. The owner retains distribution control. The experienced 4v4 trial and final package acceptance remain open.
