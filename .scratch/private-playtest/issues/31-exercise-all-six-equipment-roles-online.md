# 31: Exercise all six equipment roles online

**What to build:** As a playtester, I want to compare engagements under network delay, so that I can tell if pursuit remains decisive.

**Blocked by:** 20 Play the Hacker loadout, 21 Play the Operator loadout, 22 Play the Rogue loadout, 30 Resolve simultaneous class effects

**Status:** ready-for-agent

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Claimed by:** Codex

**Parent:** [Private playtest spec](../spec.md) · Story 31

## Acceptance criteria

- [x] Run each provisional pairing on foot and in flight with classes and regeneration enabled. Compare delayed healing to the continuous test variant.
- [x] Verify protected-hit feedback, suppression, equipment availability and single resolution across delayed peers. Bound compensation and record any disagreements.
- **Moved to #45.** Report route, engagement duration, escapes, reversals and class counterplay before changing balance.

## Comments

- 2026-12-16. Each of six slots hit a moving target in the local Glide drill. The host offers continuous healing for comparison. The eight-pilot test checks replication and reconnect, with no delayed encounter matrix or player observations. No conclusions about class balance follow from those runs.

2026-12-18 · delayed_kits passed 168 checks in 24 cases over in-memory RPCs with three ticks of delay each way. At 3 m each shot resolved once against the target. Close rockets also hit the shooter and burning prevented both healing variants. Airborne cases used falling pilots. Route, counterplay and escape observations remain outstanding. See [follow-up evidence](../../overnight/followup.md).

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). delayed_kits repeated all six slots with three ticks of delay each way under both healing settings on the ground and airborne. The airborne pilots were falling. Live pursuit observations and balance conclusions remain open.

- 2026-12-18. [Glide tests](../../../game/tests/glide_kits.gd) passed 138 checks. With wings deployed at 24 m/s and a three-metre lead, all six slots hit after six or seven ticks at fixed 60 FPS and five or six ticks under the Windows runner. Delayed healing stayed off in the observation interval. Continuous healing restored about five HP except during burn. At ten metres a shield stopped direct rocket damage while the attacker took splash. The shooter originally saw HIT because self-splash overwrote the blocked cue. Preserving the direct cue produced PROTECTED on both sides with one damage event per pilot. Counts and damage are unchanged. Live counterplay, compensation limits and independent player reports remain open.

- 2026-12-18. [Host combat](../../../game/main.gd) resolves against current positions with zero historical rewind. The fire press tick prevents replay of a shot already resolved by the movement stream. [Movement playout](../../../game/movement_stream.gd) starts with three ticks of delay, accepts batches of up to four inputs and requires a fresh command for sustained fire. Movement prediction does not authorize extra hits. With three simulated ticks each way, [paired cover](../../../game/tests/paired_cover.gd) verified both Rogue slots kept outline suppression through one mirrored hit. The loadout and glide checks confirmed all six weapons. Four of eight packaged repeats on the earlier build showed stale ammo on the guest. All eight passed on the updated pair, including the same time limit. See [diagnostics](../../overnight/windows-acceptance.md#movement-and-feedback-follow-up). Keep the human route, counterplay and reversal report open.
