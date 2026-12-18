# 01 · Establish a trustworthy baseline

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: None

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Record source revision or snapshot hash, existing changes, UTC start and stop times, actual usage readings and coverage. Run the three diagnostic families and core headless suites. Compare against the archived Windows samples, including both directions of the CTF contest. Distinguish platform differences from regressions.

## Acceptance

Save each probe summary and any errors. Before changing behavior ensure that the failing case has a reproducible input. A diagnostic that completes with the original defect is a valid baseline, never a fix.

## Comments
Linux control complete. See [run](../run.md) and [summary](../linux-control.json). Offline, gamepad, movement and controls passed. Team rules with new CTF regressions failed seven checks then passed all 438. Meter requirement waived by user.
