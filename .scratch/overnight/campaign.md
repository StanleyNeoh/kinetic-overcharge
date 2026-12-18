# Mirrored battle campaign

Use the Linux editor setup, then run one batch at a time from the repository root. The first three commands below exercise a partial pair, recovery, and a deterministic repeat. Use a fresh name for a different build or scenario matrix.

```bash
source scripts/linux/common.sh
campaign=(.tools/linux/python/usr/bin/python3 .scratch/overnight/campaign.py)
control=(--run verify05 --seeds 1 2 --ticks 600)
"${campaign[@]}" "${control[@]}" --limit-legs 1
"${campaign[@]}" "${control[@]}"
"${campaign[@]}" "${control[@]}" --verify 0
"${campaign[@]}" --run symmetry --pairs all --controls base ids order slots --ticks 1800
"${campaign[@]}" --run teams --sizes 2 4 --modes lts ctf --respawns 1 --ticks 3600 --seconds 180
```

Use `--help` for the remaining axes. Each extra value multiplies the case count. Hold back separate maps and seeds for validation. `--seconds` bounds simulation launches across one invocation and each child gets at most 180 seconds. A clean exit at the leg or time limit can leave work outstanding. Check `summary.json` for completeness.

## Reading the evidence

The directory `build/overnight/campaign/<run>/` contains an ordered manifest and one atomically committed `pair-*.json` per completed case. Read committed pairs only. Repeating the command skips committed pairs and restarts uncommitted pairs from their first side in fresh directories. A failure stops the batch and preserves logs and, where possible, an invalid marker. An external kill can leave an unmarked partial attempt. Replay compares inputs, trajectory and measurements, excluding elapsed compute time and paths. The source digest covers runtime GDScript, scene and resource files, the project settings and both harness scripts, including uncommitted source edits.

- Each pilot has a controller index that follows the same seed and role across sides. The first squad plays Volt in leg 0 and Ember in leg 1. Positive Z faces inward at yaw 0, negative Z at PI. The slot control reverses lateral starts. Peer-ID and join-order controls leave slot and controller assignments fixed. Team rosters cycle through the three roles starting with each selected class.
- Each game uses a fresh headless process, independent profile and fixed 60 Hz steps. Starting positions also override respawn locations for repeatability. Use the dedicated spawn tests for reserve placement. At 84 HP regeneration starts after the normal damage delay. Short starts are experimental geometry, so check sightlines on each arena.
- `inputs.bin` contains one Godot FileAccess.store_var array per tick, in controller order. Each entry holds movement and queued combat commands. The trajectory hash covers position, velocity, HP, slot and life state per tick. A matching digest across repeated or relabeled runs adds no independent evidence.
- Times are one-based ticks. Zero means unobserved. Contact means a bot retained an enemy target after deciding. An objective-focused bot may clear its target. First shot comes from the game's practice counters, which count launches and direct rocket hits. Damage received uses those counters. Damage by source is grouped by victim ID from rounded hit receipts, excluding self-damage. One source can have several damage types. Ability requests and Boost requests are inputs, not confirmation of activation. Ready-target ticks cover only the targeting indicators the game supplies.
- Objective events contain phase, wins, carriers and life pool after a tick. A timeout means the harness stopped a live game after contact. No-contact is a separate timeout. Only the engine awards a draw or win. Report these separately and compare the same controller on both sides before judging balance.

## Comparing candidates

Run the following on two completed manifests. The second campaign may be a subset of the first. All candidate scenarios need matching controls including seeds, roles, spawn positions, order and IDs.

```bash
.tools/linux/python/usr/bin/python3 .scratch/overnight/compare_campaign.py \
    build/overnight/campaign/symmetry build/overnight/campaign/hub \
    > build/overnight/hub-comparison.csv
```

The CSV has one row per controller per leg. Group on the scenario axes and compare the same controller under both mirror values. The outcome names the winning side. Check the side field before interpreting an individual win. A repeated trajectory marks a matching earlier leg within the same campaign. Never count multiple pilots in one shared battle as independent games. Keep unobserved zero times out of timing averages.

## Local diagnostic tools

Use a fresh run name whenever the runtime or harness changes. This checkout also has a local Python installed under `.tools/linux/python/usr/bin`. Run these commands after the editor import.

```bash
source scripts/linux/common.sh
export PATH="$ROOT/.tools/linux/python/usr/bin:$PATH"
export PYTHONDONTWRITEBYTECODE=1
python3 .scratch/overnight/campaign.py --run example01 --pairs Hacker:Rogue --seeds 41 --maps 3 --seconds 90
python3 .scratch/overnight/summarize.py example01
```

The summary validates input file hashes and prints one JSON line per campaign. Recorded requests reflect controller intentions. See the physical and kit tests for observed outcomes. With BREAK and RESULT excluded, movement counters report post-step live ticks. Early campaigns included waiting ticks and remain identified in the journal.

Run `python3 .scratch/overnight/stall_experiment.py` to compare the original five-second recovery against one second in an isolated copy. The tool uses the local engine and archived read-only probes. It writes a disposable game copy, measurements and comparison CSV under a unique `build/overnight/stall-*` folder. The variant leaves sustained freeze intact. The comparison tests release recovery only.
