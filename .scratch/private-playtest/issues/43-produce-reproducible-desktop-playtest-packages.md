# 43: Produce reproducible desktop playtest packages

**What to build:** As a maintainer, I want to export and verify a matching build pair, so that friends receive the same tested version.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 43

## Acceptance criteria

- [ ] Pin Godot 4.5.1 and matching templates. From a clean checkout run scene checks, headless movement and two-process tests with timeouts and error scanning.
- [ ] Build separate Windows and Linux archives with matching packs, licence information, version, checksums and play instructions. Smoke-run the packed data and Linux server.
- [ ] Perform a native Windows launch and record the actual machine and outcome. Preserve an explicit pending result when that environment is unavailable.
- [ ] Include a deliberately failing test run in runner verification and require a nonzero result.

## Comments
