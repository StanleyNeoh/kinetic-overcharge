# Astra 6.3 · Kinetic Overcharge overnight handoff

## Paste this into the Linux agent

> Read AGENTS.md, ASTRA_HANDOFF.md and .scratch/overnight/spec.md. You are authorized to implement, test and refine Kinetic Overcharge in this local working copy, to add regression tests, and to use subagents for independent evaluation. Use the local fps-game-design skill and relevant specialists. Run the actual simulations on this VPS. Continue improving the game while there is a clear, testable gain. Stop at the earliest of eight hours total, 80% account usage consumed, or no clear improvement remaining. Observe the usage and shutdown rules below before starting. Preserve my work. Leave a durable report and patches or working-tree changes. Do not publish or deploy.

## Stop contract comes first

- Start a single eight-hour wall-clock window when Astra starts this assignment, including setup, reasoning, tests, retries and all subagents. Record start and deadline in UTC in [the run journal](.scratch/overnight/run.md) before work. On resume use the original deadline and actual usage. A reset of a quota window never restarts the clock.
- Interpret 80% as total allowance consumed, including existing use, concurrent work and reviewers, **20% remaining**. Use the provider's actual account meter and the strictest applicable allowance. Record meter name, window, used percentage and timestamp without secrets. Context fill, estimated tokens, elapsed time and CPU use are not substitutes.
- Before unattended operation verify a reliable shared meter and a provider limit or supervisor capable of stopping all agent work at the boundary. Include delegated consumption. If usage cannot be verified, is stale, or cannot be bounded, stop unattended agent work and record the blocker. Do not guess quota or poll by spending more model calls. This repository cannot enforce an external AI subscription limit. A standalone offline test batch uses no model calls.
- Recheck before delegation, each change or batch, on return from a long task and at least every five minutes through the supervising runtime. Use a safety margin covering in-flight work and reporting lag. At 75% or with 20 minutes left, stop launching new experiments and reviewers. Reconcile evidence and finish early if the remaining headroom is uncertain. At 80% or deadline cancel outstanding workers and run-owned jobs immediately. Do not start a final model turn at the cap. Persist progress continuously.
- Set an external wall-clock timeout on the whole agent process group or isolated job, including any remote worker sessions. Bound child processes to the smaller of their allowed time and time remaining. Use only processes owned by this run. Do not kill unrelated Godot servers, change account settings, open ports or bypass limits.
- Stop early when two independent review passes identify no reproducible, in-scope gain after checking open issues, failed simulations and regressions. Do not use repeated identical battles or cosmetic churn to fill time. For a blocked task, record why and advance other independent work if the budget permits.

## First reads and source of truth

1. [Overnight spec and eight execution tickets](.scratch/overnight/spec.md), [FPS audit and 23 tickets](.scratch/fps-audit/spec.md), [balance review](.scratch/fps-audit/balance.md), [11 earlier issues](.scratch/design-feel/spec.md), [screen details](.scratch/fps-audit/polish.md). Check current behavior before trusting any old observation.
2. [Skill index](docs/agents/skill-index.md), [FPS design skill](.agents/skills/fps-game-design/SKILL.md), [glossary](GLOSSARY.md) and [trial decision](docs/adr/0002-private-team-trial.md). If the runtime does not discover skills automatically, open the repo's .agents/skills/<name>/SKILL.md directly and follow relevant references.
3. Use fps-shooter for damage and cadence, game-ai for bot decisions, level-design and godot-physics for spawns, physics-tuning for tick behavior, godot-multiplayer for authority, godot-gdscript-headless-testing for regressions. Use game-feel, camera-systems, input-systems, game-ui-ux, godot-ui-control, game-visuals, audio-design and godot-audio when their concern is active. Avoid loading every skill on every pass.
4. [Private playtest](.scratch/private-playtest/README.md) and [WebRTC](.scratch/webrtc-playtest/) contain outstanding field work. Never close human-only acceptance from a VPS test. [Closed features](docs/history/closed-features/) preserve earlier choices.

## Prepare a private Linux workspace

Use a fresh private directory and a non-root user on Linux x86-64 with glibc. Prefer an up-to-date checkout that includes the hidden .agents and .scratch trees. If using the supplied source archive, extract it into an empty directory, never over an existing checkout. The archive omits .git and generated state. Keep the original archive as the clean comparison. Use an isolated local Git baseline for an extracted snapshot if available. Never initialize over an existing repository. In an existing checkout record HEAD and git status, avoid unrelated edits and preserve any dirty work. No push, public game services, external communications, packages for distribution or uploads.

Follow [Linux setup](docs/agents/godot-linux.md) and [system prerequisites](SETUP.md#prepare-the-machine). Check Python 3.9+, disk space, available cores and memory. In Bash from the root, after establishing the stop controls, run the following within the remaining budget.

```bash
set -euo pipefail
uname -sm
df -h .
python3 --version
test -r .agents/skills/fps-game-design/SKILL.md
test -r .scratch/fps-audit/matchups.csv
bash scripts/linux/setup-godot.sh --editor-only
bash scripts/linux/godot.sh --headless --version
python3 .scratch/overnight/run_probes.py all --seconds 600
```

Expect Godot 4.8.stable.official.6b1d9928d. Setup imports and verifies the editor. The probe command runs one bounded batch, exits and writes build/overnight/<UTC-pid>/summary.json, logs, isolated profiles and matchups.csv. It does not run Astra or implement fixes. Use balance, cadence or matchups in place of all for targeted iterations. Completion checks log errors and measurement coverage. It does not require the bugs to remain present. A timeout, missing marker, crash or invalid data invalidates that sample.

Historical controls on Windows were 20 lethal starts out of 20, 111/84/85/90/90/90 laser shots over ten seconds at 30/60/90/120/144/240 simulated FPS and 108 battle rows with ten harness timeouts. Do not force Linux to reproduce those values. Compare the actual Linux control with each candidate on the same machine. The baseline bot test is primary-slot only. Build the varied, resumable campaign described in the spec before drawing balance conclusions.

## Verification commands

Use one Godot suite or import at a time in a checkout. The shared runner writes build/logs and imports each time. Copy relevant evidence to a unique run folder before another invocation. Run the appropriate subset after each change. Check deadline and meter between commands.

```bash
bash scripts/linux/run-tests.sh movement
bash scripts/linux/run-tests.sh controls
bash scripts/linux/run-tests.sh gamepad
bash scripts/linux/run-tests.sh offline
```

Run these only with local networking isolated from public inbound connections and the fixture ports free. Some servers bind more than loopback. Never expose a public listener for these tests.

```bash
bash scripts/linux/run-tests.sh network
bash scripts/linux/run-tests.sh signal
bash scripts/linux/run-tests.sh webrtc
bash scripts/linux/run-tests.sh team-network
```

The runner expects SUITES PASSED. Export-dependent checks such as packets and packaging need additional artifacts and are outside the editor-only baseline. The team rules test is a separate script. Use fresh profiles after sourcing common.sh since that file sets XDG paths.

```bash
(
  source scripts/linux/common.sh
  check_editor
  mkdir -p "$BUILD/overnight"
  profile=$(mktemp -d "$BUILD/overnight/rules.XXXXXXXX")
  export XDG_DATA_HOME="$profile/data" XDG_CACHE_HOME="$profile/cache" XDG_CONFIG_HOME="$profile/config"
  run_checked "$profile/team_rules.log" "$GODOT" --headless --path "$ROOT/game" --script res://tests/team_rules.gd
  grep -E 'TEAM RULES [1-9][0-9]* checks, 0 failures' "$profile/team_rules.log"
)
```

For UI captures use Xvfb with xauth and Mesa software OpenGL if available. Use the same isolated-profile pattern, omit --headless, run session.gd followed by repeat.gd from .scratch/fps-audit/probes/ as absolute script paths. For example, inside the subshell use the following.

```bash
for name in session repeat; do
  run_checked "$profile/$name.log" xvfb-run -a -s '-screen 0 1280x720x24' "$GODOT" \
    --path "$ROOT/game" --display-driver x11 --rendering-driver opengl3 \
    --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 \
    --script "$ROOT/.scratch/fps-audit/probes/$name.gd"
done
```

Inspect the generated PNGs in the profile. The historical repeat probe manually closes a stale panel for measurement. After fixing it, verify a clean replay without intervention. If rendering is unavailable, keep visual acceptance open. Headless FPS is not device performance. Dummy audio cannot establish listening quality.

## Independent review and improvement loop

Use one lead integrator and up to three independent reviewers when resources and the shared budget permit. Give them local skills, the current build and a narrowly scoped player task. Ask for a first pass without the lead's verdict to reduce anchoring. Keep reviewers read-only unless assigned disjoint work explicitly. Only the lead schedules shared simulations and merges changes.

- **Fairness reviewer** — reproduce a contested rule or class interaction. Swap sides and search for counterexamples. Flag any apparent improvement explained by bot identity or missing inputs.
- **Player-experience reviewer** — inspect frames, bindings and the first-to-fifth match flow as a new pilot, returning host, guest and spectator. Return specific high-value details and acceptance checks.
- **Verification reviewer** — challenge simulation independence, timing, replay fidelity, resource resets and regression coverage. Inspect candidate diffs for shortcuts that only satisfy a test.

For each cycle claim the smallest high-priority ready ticket, reproduce the problem, write the failing check, change one cause, retest, compare the same cases plus held-out cases and request a second assessment. Use independent review at baseline, after important changes and at convergence. If subagents are unavailable record that limitation and perform separate evidence-first review passes without claiming independence.

Follow [local tracker rules](docs/agents/issue-tracker.md). The user authorizes triaging the audit findings for implementation. Move a reproducible in-scope item from needs-triage to ready-for-agent before claiming. Preserve existing owners. Add new issues for newly demonstrated problems. Record the change, evidence and remaining risk under Comments. Keep the triage label on closure. Do not close uncertain findings, silence failing tests or rewrite archived evidence.

## Durable output

Update .scratch/overnight/run.md after each batch and before costly work. Save small evidence summaries and selected frames beside it. Keep bulky logs and raw profiles in build/overnight. Return a concise final summary with elapsed time, usage and stop reason, changes by ticket, before and after evidence, rejected experiments, test failures, remaining risks and the next runnable command. Leave code and tests locally available for review. Remove no user work. If using a disposable VPS, retain the working copy and prepare a local patch or source snapshot with new files for retrieval. Exclude credentials, caches and personal data.
