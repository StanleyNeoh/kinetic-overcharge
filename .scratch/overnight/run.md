# Overnight run journal

## Session record

2026-12-17 18:03 UTC through 2026-12-18 02:03 UTC. Start rounded down to include initial reads. Keep this deadline on resume.
Clean baseline 3afbf841a2e044c1b84fa08c98cbaa20484a7d78. Ubuntu 24.04 x86-64, glibc 2.39, non-root, 8 CPUs, 31 GiB RAM, no cgroup CPU or memory cap reported, 324 GiB available disk.

## Checkpoints

2026-12-17 18:03:34 UTC — Unattended work blocked before ticket 01. Provider meter, applicable windows and aggregate percentage unavailable. No verified shared 80% cutoff or external agent group timeout. No reviewers started. Only the explicitly requested tool bootstrap and standalone setup checks proceed.

2026-12-17 18:05:27 UTC — Setup completed in about two minutes. Logs copied to build/setup.6pl6MpeE/logs.
- KO_LOCAL_FONTS=1 bash scripts/linux/setup-godot.sh --editor-only verified the archive and imported the project. bash scripts/linux/godot.sh --headless --version returned 4.8.stable.official.6b1d9928d.
- Installed Ubuntu Python 3.12.3 locally under .tools/linux/python using APT SHA-512 digests. Probe CLI --help passed.
- bash scripts/linux/test.sh --movement-only exited 0 with COMPLETE 81 checks, 0 failures and SUITES PASSED.

## Authorized continuation


18:06 UTC — User authorized continuation without metering. Usage unknown, no automatic account cutoff. Original deadline retained, individual jobs bounded. Starting ticket 01.


18:07 UTC — 01 baseline build/overnight/20261217T180605Z-379520 complete. linux-control.json preserves source hash and measurements. 20/20 lethal, contested returns [1,0] and [0,0], laser 111/84/85/90/90/90, 108 battles with 10 timeouts match Windows controls. Controls and gamepad passed. Independent reviews assigned flags, rematches and spawn safety. Account usage remains unavailable throughout this run.

18:09 UTC — Offline passed. Red cases team_rules.Z4AzazQY (7), rematch.Giol6m9z (3), team_spawn.XlIh4v2v (210), laser_cadence.D55bKUnh (2). First green team_rules.I4EWSHuB 438/438, laser_cadence.pl7NxEFg 112 at 60 FPS.

18:10 UTC — Spawn scorer compile error invalidated rematch.U8Zh0oCU, terminated. Explicit vector types restored compile. team_spawn.uHaU0Ln9 0 failures, team_rules.E73idArK 438 green. 20261217T181026Z-383204 balance 0 lethal. Six laser rates all 112, rematch.DZeevEaA 42 checks passed.

18:12 UTC — 02 peer ID regression vHqy92VB failed five checks, nxlDvfTL passed with life reset and controller seed. Rematch memory 0GNrDi2r failed five, Rwl5sNIy passed all 52. Team rules 438 passed. Testing interrupted campaign.

18:13 UTC — verify05 paused after one leg, resumed 2 pairs, verified pair 0. All four no contact at 600 ticks. Starting symmetry campaign.

18:14 UTC — symmetry 48 timeouts, no shots. Testing hub flank waypoint. pilot_feedback.42vdbU3T failed and synthetic scope caused invalid draw, clean MoPCFmCo and t5nUczRc passed after teardown fix. guest_fire.ztEpN5EY passed, controls-after.log passed. Death recap iJWl6bem three failures.

18:15 UTC — hub 10 completed 2 timeouts, 438 team rules passed. First death test invalid boundary fixture, retrying. Launching ID and order reversals.

18:16 UTC — hub_controls complete. All peer and join-order checks matched. See paired-control.md for side effects. Death recap 2JC39hyr 18 green with corrected altitude. team_rules.VktcNJiI showed cross-round penalties. Testing per-round reset.

18:18 UTC — round resources 459 green A2WI58wI. CTF smoke and disconnect 4 red 7ktX6KLQ to green IWMtoqjP. Bot secondary regression d5C4tqut 40 failures, 6elqCHqc green. Exempt armored pilots from low HP retreat. Start real kit and team campaigns.

18:20 UTC — kits 21 completed and 3 timeouts. pressure 2 completed, 4 draws, 6 timeouts. Lobby and motion red (8 and 4) then two invalid compile runs due to duplicate variable. Corrected, bot_motion.FfRIAjZK and lobby_stakes.DlJei8G2 passed. Launch arena integration suite.

18:21 UTC — arena-first rejected a partial marker. Gave each test its full expected line and started serial acceptance. Three reviewers checking integrated work.
18:24 UTC — Review run first stopped at old gamepad Resume assertion. Changed expected focus to Settings per design 04, then activate Resume. Regression pass WhN61u0c/Gpp9z3vO/YAVZFxMB/JZOIuR1S/rXbnr5V3/qEbrsuS8 confirmed guest tap replay, grounded hook loss, sight and break issues, secondary smoke, paused edits and lethal contact. Retests 7m0keWSA/DJAqdvba/2xbBat0P/hD1lMuQD/wzYzJrMh/MfP4N8Mt green. Running all five local suites.
18:25 UTC — acceptance2.log gamepad offline arena movement controls SUITES PASSED. Testing one-second recovery only in a disposable copy, then held-out teams.
18:29 UTC — Stall experiment stall-pyk0b2mc rejected for lack of battle coverage. 16 paired scenarios per build with identical trajectories. heldout campaign 5 completed, 3 draws and 4 timeouts. Roles c6aAEbV0 to BBMfxXTm, voice b7VImPD4 to qNhQlTx4 and 6-game series kzT0SZag to 4X3H3R1w green, 460 team rules passed. Running complete diagnostics and final reviews.
18:33 UTC — First full diagnostic 20261217T182937Z-395905 rejected. 45 timeouts including 27 zero-contact Overcharge starts. Trace reproduced retaining-wall jam. Wide (40 m) route and closer search goal failed Easy. Underpass route bot_route.fzCKpYEp passed Easy, Normal and Hard. Second review fixes 06ZKpu97 to RfOkRqTM 60 rematch checks, guest 9ZKgd5yc to KJLXKJ3S late press deduplication. Launch final batch.
18:34 UTC — 183315 diagnostic 0 unsafe starts, 112 across six rates and 23 same-class timeouts, no mixed timeouts. Full runner caught missing phase in pre-snapshot spectator view during voice test. Fixed fallback and final card totals. Guest reconnect regression 0zV8VufO failed first press. Moved stale packet cutoff onto each existing stream, leaving new connections at zero. Restarting final suites.

## Handoff at stop

2026-12-17 18:36 UTC, about 33 minutes from the recorded start. User authorized continuing without the account guard. Aggregate usage and windows remained unknown. No external account cutoff or whole-session supervisor was available. Local jobs ran with timeouts. All run-owned jobs and reviews ended.

Stopped after two final independent checks of the integrated fixes found no further reproducible blocker in the tested paths. This is local convergence only. The open tickets still require real peers, hardware, rendered validation, human feedback or additional experimental coverage. No rollout or publishing took place.

- Final serial check `bash scripts/linux/run-tests.sh arena movement controls gamepad offline` returned 0 and `SUITES PASSED`. Logs remain in `build/overnight/verified.log` and `build/overnight/verified/`. The runner checks engine errors and expected output. The earlier pre-snapshot HUD failure is fixed.
- The [report](report.md) covers changes, rejected experiments, retained risks and before/after evidence. The last 108-row diagnostic directory is `build/overnight/20261217T183315Z-397406`. Its unchanged role mirrors had 23 harness timeouts. All 72 mixed games finished. A held-out team run had four unfinished Elimination series.
- Changes remain in the working tree. A local patch covering tracked and new source, tests, reports and tickets is in `build/overnight/kinetic-overcharge.patch`. It excludes generated tools, logs and personal data. Check against the recorded baseline before applying to a separate checkout.
- Next local verification command is `bash scripts/linux/run-tests.sh arena`. For future controlled trials, follow [the campaign guide](campaign.md). Do not infer physical device or public network performance from this run.

## Follow-up requested after overnight completion, 2026-12-18 03:10 UTC

Separate local multiplayer, simulation, UI and desktop build pass. Prior meter exception still assumed. No public services or uploads. Checking pinned release templates and display dependencies.

Local templates verified by official pinned hashes. Mesa and Xvfb produced 11 frames at 1280×720. Initial IPv6-only bind prevented ENet connections. IPv4-mapped loopback guard and empty ICE server list allowed local ENet, recovery, signaling and WebRTC sessions. Starting frozen campaign with revised bot.
Running integrated arena and device tests after camera, settings, lobby, bot and networking changes. Previous headless pan sample at 60/120/144 Hz repeated 0/60/70 positions in 120 frames, post-change 0/0/0. First flight and route render checks need rerun after interpolation and cleanup.
Integration reported SUITES PASSED. Starting repeat local network batch after host exit, camera and score updates. Same bind shim, no external ICE servers.
All network suites passed a second time. Frozen matrix completed 120 pairs across ten maps. Extended 81 and 100 revealed an underpass reversal on Overcharge. Rechecking the changed map and seed 17 plus 73 with the same ceiling and an extended horizon. Check followed vision for a dead teammate in smoke.
Integrated offline suite passed. Building local Windows and Linux playtest ZIPs for the newly requested follow-up, checking content, then server and simulated packet impairment on loopback. No uploads.

2026-12-18 03:41 UTC · Follow-up reconciliation after roughly 30 minutes. Packaged server passed. The first clean trial missed wing deployment. Held Jump replaced the retired test action and all four packet trials passed. Rerunning the eight-pilot suite after spectator changes passed. Delayed kit assumptions failed for rocket self-damage and healing under fire. The revised isolated fixture passed 168 checks and the full arena rerun in build/followup/arena-final.log passed. Both archive checksums verified. The integrated results, rejected changes, review limits and remaining acceptance are in [followup.md](followup.md) and [open.md](open.md). No account meter or automatic quota stop was available under the user's continuation instruction. No deployment or external trial. Remaining field evidence requires people, physical devices, Windows or an independent authorized network. No competitive tuning based on bot outcomes.

## Further Linux pass · 2026-12-18 03:45 UTC

User requested subagent work. Spawn, rematch and flags are testing coordinated attacks, multiplayer soak and navigation in independent profiles. Investigating defended CTF with offline mirrored traces. No usage meter available.
03:52 UTC · All four deck routes failed before, passed after routing around the rear pillar. Serial integration, package and guarded network reruns starting. Preserved previous archives in build/followup/prior.

2026-12-18 04:03 UTC · Approximately 19 minutes after the new Linux request. The first combined shell ended with signal 143 after the final success marker. Independent serial reruns of arena and movement/controls/gamepad/offline/scene returned zero. Rebuilt archives, checksum verification, package smoke, four packet trials and all guarded network suites passed. See build/vps/{arena,local,package,network,clean-exits}.log and [the Linux report](vps.md). Three subagents completed their work. The integrated candidate still had two legacy horizon timeouts, and earlier longer runs finished those cases. No account usage meter or global supervisor available. Field validation remains outside this VPS. No publication.

## Extended Linux pass · 2026-12-18 04:14 UTC

User requests continuing all feasible Linux tests. Three independent assignments cover split spawn attacks, strike timing and HUD. Lead profiling local WebRTC and tracing bot stalls. Prior usage waiver applies, no quota meter. Loopback guard retained.
04:20 UTC · Three reviewers finished. 1,008 reserve returns, 541 duel checks and 24 HUD frames complete. Public snapshot sharing passed the three dedicated WebRTC runs. Starting combined validation including both private builds. Initial binaries retained in build/vps/prior.

04:28 UTC · First integrated pass. Arena, local suites, desktop package and packet checks passed. Retained the improved snapshot builder, split attack scoring and HUD changes. Six dedicated WebRTC profile runs, 144 matched pairs with abilities enabled vs disabled, 72 matches with the experimental Stall limit, 516 controlled Stall cases and an extended replay completed. A simulated reconnect let a muted speaker through. The disposable fix passed in memory. Checking both transports before rebuilding.
04:29 UTC · First network suite passed. Both guarded transports passed multi-listener reconnect tests. Integrated ko-27. Rebuilding and rerunning independent gameplay, host loss, reconnect and network suites.

2026-12-18 04:36 UTC · About 22 minutes elapsed for this pass. [Extended report](linux-extended.md) contains the latest build hashes, measurements and limitations. Final package, network, isolated checks, counterfire, 60 reconnects, sector captures and extra scripts all exited zero. Final sector captures have no leaked-instance warnings. Independent reviews complete. Local tests cannot establish human balance, real input and audio quality, independent-network relay availability or native Windows operation. Account usage unavailable under the user's continuation instruction. No publication or external trials.

2026-12-18 04:57 UTC · Follow-up on private-playtest 44. Check rejection and recovery against the exported Linux executable with a separate client process and synthetic credentials. Local loopback only. Account meter unavailable under continuation instruction.

2026-12-18 04:59 UTC · Private playtest 44 Linux release recovery complete. Both PCK runs passed after client setup correction. See linux-extended.md. No changes to shipped code or binaries. Stopped with remaining acceptance dependent on devices, field trials or unresolved gameplay judgment. About three minutes elapsed, meter unavailable. No publication.
