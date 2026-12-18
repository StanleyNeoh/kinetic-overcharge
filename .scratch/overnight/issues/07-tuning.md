# 07 · Evaluate one reversible balance change per comparison

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: 04, 05

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

After fairness fixes and coverage checks, compare one candidate against a frozen control. Start with movement denial and recovery. Preserve historical intent, class identity and existing protections. Inspect the closed-feature notes before altering a rule. Use held-out cases and objective metrics before retaining changes. No human balance claims.

## Acceptance

For any retained candidate report the affected decision, exact values, baseline and held-out results, guardrails and counterexample search. Reject gains that only move the side bias or suppress movement. Keep disputed or underpowered experiments separate from the default game.

## Comments

2026-12-17 — No tuning adopted. The isolated recovery experiment produced identical trajectories on both sides for all 16 comparisons. Only two Stall requests were observed per build. Direct passive probes showed full mobility after one second versus 20%, but both builds still held a tracked target motionless for ten seconds. Further chained-Hacker and resource-limited tests are necessary.

2026-12-18 — Completed the disposable [Stall comparison](../stall-summary.csv) in build/overnight/stall-limits-mlyi1j5f. Reproduce after sourcing scripts/linux/common.sh with `.tools/linux/python/usr/bin/python3 .scratch/overnight/run_stall_limits.py`. The [runner](../run_stall_limits.py) took one snapshot of combat (SHA-256 77d37432a7e92cd9c229eb658a6ba3cab4e66ebd5709846525202dffa356c3ac), applied each alternative in its own build directory and ran [124 fixtures](../stall_limits.gd) per version. In the CSV, zero for first_break, death or escape means the event was absent. A negative recovered value means death prevented measurement. Shots count attempts.

The 21-tick cast limit alone left all 12 continuous holds frozen for 600 ticks because immediate recasting was legal. The second alternative shared 21 hard ticks per victim, then tracked at half movement, restoring 5/300 per clear tick and refreshing the arrest budget after 60 consecutive clear ticks. This limited even alternating casts or intermittent gaps to 21 hard ticks per window. The 34 m check reproduced the 20 m result. See [FPS 06](../../fps-audit/issues/06-stall.md) for survival and counterexamples.

No rule adopted. These scripted walks establish an escape option while retaining a tracking advantage, but cannot estimate human aim, map balance, team bias, or the effect of simultaneous attackers. The duration-only alternative fails its purpose. The shared limit warrants playtesting with a visible immunity cue before any adoption.
