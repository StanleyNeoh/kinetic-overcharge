# Linux playtest report

17 December 2026, Godot 4.8 Standard. The [run journal](run.md) records the baseline revision, setup, usage exception, failures and retests. All changes are local. No public service, networking test listener or release was started.

## What changed for pilots

| Area | Findings and changes | Evidence |
|---|---|---|
| Held fire | Replaced the 40 ms render loop with fixed host ticks. A reliable press still fires immediately. Delayed or missing guest commands have separate regressions. | 30, 60, 90, 120, 144 and 240 FPS gave 111, 84, 85, 90, 90 and 90 shots before. Each now gives 112, including three reloads. |
| Starts | Mirrored cover blocks opening sniper lanes. Reserves score alternative deck positions using proximity, visibility, motion and the last death site. | 20 lethal first shots became zero. 160 lane and 300 exit checks passed. The deck fixture also exercises grapple, Boost, contested reserve positions and flag approaches. |
| Scoring | Deaths return flags before pickup. A simultaneous steal denies capture. Stable slots decide allied pickup ties. | Swapping teams changed the old contested scores from 1–0 to 0–0. Both now yield 0–0. The carrier sees when recovery is necessary. |
| Round fairness | Each Elimination round resets class resources, charges and vent costs. Ordinary reserve returns keep existing costs. Amplified contact now preserves the one-HP floor. | 18 cross-round checks failed before the reset. The beacon contact case failed separately. All 460 team checks passed afterward. |
| Rematches | Publish fresh state, clear controls and bot memory, refresh paused edits and preserve the previous result when editing the next mode. | 60 focused checks plus six complete short CTF games with five rematches. Countdown deferred. |
| Input and feedback | Use physical mouse deltas, fine sensitivity controls, topmost Back handling, opener focus, safe Boost counts, a persistent lethal warning and one movement label. Death and result views suppress live combat cues. | Synthetic motion and focus tests, fractional armor costs, free Boost, death attribution, ally cycling, lobby stakes and Pursuit roles. The gamepad expectation changed to the Settings opener before Resume. |
| Communication | Local incoming voice can be muted globally or by peer. Losing focus releases push-to-talk. | Injected silent audio checked speaker isolation and stop behavior. Microphone quality, reconnection identity and remote delivery need field testing. |

## Bot evidence

The [original Linux sample](linux-baseline.csv) and [updated sample](linux-matchups.csv) use the same 108 scenarios. Individual source digests are in [control](linux-control.json) and [post-route diagnostics](linux-after.json). The final spectator and reconnect fixes followed that diagnostic and are covered by the local suite.

| Version | Volt wins | Ember wins | Game draws | Harness timeouts |
|---|---:|---:|---:|---:|
| Original Linux | 57 | 41 | 0 | 10 |
| Updated routes and kits | 38 | 36 | 11 | 23 |

All 72 mixed-class scenarios finished compared with 66 originally. The remaining timeouts were 12 Hacker and 11 Rogue mirrors with identical controller seeds. These are deterministic fixtures. The increase from 10 to 23 total timeouts remains a limitation. An intermediate route had [45 timeouts](linux-rejected-route.json), including every Overcharge case. The underpass regression now requires actual combat receipts at all three difficulties. Neither side totals nor timeouts establish human class balance.

[Paired controls](paired-control.md) separate slot, side, order and ID. Those tests describe the intermediate controller builds named there. Repeating a label permutation adds no independent sample. The [compact campaign output](battles.jsonl) retains each scenario, version digest, contact and shot timings, outcome and objective movement. The [runner guide](campaign.md) gives commands and metric definitions.

| Campaign | Scope | Completed wins | Draws | Timed out |
|---|---|---:|---:|---:|
| kits | 1v1, six class pairs, seeds 1 and 7 | 21 | 0 | 3 |
| pressure | Overcharge, 2v2 and 4v4, 84 HP, seed 23, abilities on | 2 | 4 | 6 |
| heldout | Velocity, 2v2 and 4v4, 84 HP, seed 41, abilities off | 5 | 3 | 4 |

Pressure included break ticks in some activity totals. Later runs exclude inactive phases. The map, seed, ability rules, controller version and clock differ between the two team samples. They exercise different conditions and cannot isolate an ability effect. The held-out 2v2 CTF pair ended 0–1 and 0–0. The four held-out Elimination games reached their harness ceilings during a series.

## Rejected experiment

The [isolated experiment](stall_experiment.py) changed recovery from five seconds to one. Each version ran 16 games covering Hacker versus Rogue and Operator, two sides, Overcharge and Velocity, seeds 1 and 41. A passive pilot recovered 100% movement one second after losing lock, up from 20%. Continuous tracking still froze the target for ten seconds. Only two Stall requests occurred per version. All 16 matched trajectories were identical, with 134 frozen pilot ticks per version. The default remains five seconds. The raw comparison is in `build/overnight/stall-pyk0b2mc/comparison.csv`.

## Remaining acceptance

Use the local [arena suite](../../docs/agents/godot-linux.md) for repeat checks. The guest stream fixture has no real transport. Private two-peer and eight-player trials, adverse network conditions, hardware input, rendered text fitting, screen captures, human comprehension and listening remain open. Xvfb and the Mesa display stack were unavailable. Remote game services were outside this run. The previous human playtest tickets remain open.

Further tuning needs a lock-breaking encounter with enough actual releases, chained attackers and counterplay, then a paired held-out comparison. Longer first-to-five bot series and additional arenas remain separate from the short team runs.
