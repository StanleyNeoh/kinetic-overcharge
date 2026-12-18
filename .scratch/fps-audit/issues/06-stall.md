# 06 · Bound movement denial and make recovery playable

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Measured risk

## Evidence and player impact

At 20 m all three passive targets remained at zero movement rate after ten seconds. After acquiring near the head, a 0.24 rad aim error retained the lock. One second after losing lock, movement was only 20%. A frozen Rogue could shoot and break lock with smoke, yet regained only 0.33% movement on that tick. This is a movement lock, not a full stun.

[Evidence](../measurements.txt) · [team_combat.gd:329](../../../game/team_combat.gd#L329) · [team_combat.gd:1068](../../../game/team_combat.gd#L1068) · [team_combat.gd:1094](../../../game/team_combat.gd#L1094) · [pilot.gd:297](../../../game/pilot.gd#L297)

## Proposed change

Prototype a brief catch followed by a capped drag and a visible reacquisition immunity window. Start with 0.35 s hard arrest, a 50% speed floor thereafter and recovery within 1 s. Compare against shorter tether duration alone. Signal the source and break condition on both HUDs.

## Acceptance test

Measure denial time and survival for single and chained Hackers against all kits, with smoke, armor, cover, beacon destruction and no resources. Confirm that the target gets an actionable escape and the Hacker still has a tracking payoff.

## Comments

2026-12-18 — [Disposable comparison](../../overnight/issues/07-tuning.md) with [372 matched rows](../../overnight/stall-summary.csv). All three kits faced one Hacker or two alternating every 15 ticks at 20 m and 34 m. With continuous ideal tracking, both control and the recastable 21-tick duration limit held all targets still for ten seconds and left 20% mobility after one second off target. Sharing 21 hard ticks per victim and then allowing half speed restored full movement within one second of release. A one-tick break every 15 ticks did not refresh the budget. Walkers with depleted abilities crossed 10 m on tick 178 under the shared cap versus no crossing by 600 in either other build. Smoke from an allied Rogue, beacon destruction and Operator armor all broke tracking on tick 31 as arranged. The capped walkers crossed at tick 112 with smoke or destruction and 104 with armor.

At cover, walking targets under a shot attempt every 30 ticks all survived with the shared cap and crossed 10 m on ticks 144–173 versus tick 79 without Stall. All 12 died in the control and duration-only builds. Attempts every six ticks killed every target even with the cap, on ticks 60–66. These are scripted escapes with perfect tracking, no sprint, boost or return fire. The live rules remain unchanged. The proposed immunity display, simultaneous fire and player feel still need evaluation.

18 December · Expanded the disposable comparisons to 516 cases including [144 active responses](../../overnight/stall-active.csv). A victim tries to sprint, Boost or strafe and return fire at tick 31 against aimed fire every 30 ticks. Both the original lock and shorter cast alone killed all 12 sprint and all 12 Boost cases. In both builds the Hacker and Rogue eliminated their attackers in all eight return-fire cases. The Operator died in all four. With the shared cap every response survived. The first iteration lacked the cannon release and the second kept sampling after match end. The retained probe issues charge and release, checks every weapon fires and stops when all active attackers fall. No live tuning.

18 December · [72 matched Rogue versus Hacker simulations](../../overnight/rogue-stall.csv) compared the live rule with the disposable shared limit. Of 36 changed trajectories, two Hacker wins became Rogue wins, one Rogue win went to Hacker and one Hacker win hit the 3,000-tick ceiling. That last case finished at tick 5,066 with Rogue winning on extension. The other 36 trajectories were identical. No live rule change.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The Windows arena run passed the current Stall and delayed encounter checks. No balance change. Human recovery against chained attackers remains open.
