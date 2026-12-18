# Private playtest follow-up · 18 December 2026

See the [subsequent Linux verification](vps.md) for the current binaries, task status and additional fixes.

This pass follows the [overnight results](report.md). All 11 execution tickets have local results. [Pending acceptance](open.md) lists 15 FPS, 8 design, 31 private trial and 1 relay ticket. Some share a required playtest. Earlier Windows sign-off applies only to its recorded build.

## Builds and verification

Local working tree based on 3afbf841a2e044c1b84fa08c98cbaa20484a7d78, Godot 4.8, version v1.2.3-2-g3afbf84-dirty. Verified matching export templates, built both archives, checked contents, ran Linux and loaded the Windows pack on Linux. Windows executable launch on a Windows machine is pending. No publication or upload.

| Local archive under build/ | SHA-256 |
| --- | --- |
| KineticOvercharge-linux.zip | 18fd2fc452c3511df11d3f70a17bca8da18e331e8f06f025029e98024afddfd3 |
| KineticOvercharge-windows.zip | 14dd7e501e2a6d967f094d99fef3dba9f52d0eb2d0de8fa0ce23f7059feb66ea |

Both packs hash to 4416ac11b966c76c56ab91fc0875bf9257f4db33aeb89ef9a8682c0dfa1753c4. Keep build/followup/kinetic-overcharge.patch separate from the original overnight snapshot. It includes the full working tree delta from HEAD.

Run from the repository root after [Linux setup](../../docs/agents/godot-linux.md).

```bash
bash scripts/linux/run-tests.sh arena
bash scripts/linux/run-tests.sh movement controls gamepad offline scene
```

The serial suites passed, including 460 team rules, 81 movement and 36 offline checks. Additional isolated checks included hangar, flight effects, gallery, feedback restart, utility and world replication. The defended hangar fixture previously demanded a pickup within 40 seconds. It now checks approach by 2,400 ticks and pickup by 7,200, with the unopposed deadline unchanged. A defended run took 4,289 ticks. Logs below are relative to build/followup unless specified.

## Multiplayer and match flow

- network-final.log and team-verified.log cover ENet, local signaling, WebRTC, recovery and eight pilots with both playing and dedicated hosts. Multiple peers shared a SceneTree in the eight-pilot case. Smaller sessions also ran in separate processes. A loopback binding guard and empty ICE list kept sessions private. The first IPv6-only binding prevented connections. IPv4-mapped loopback resolved it. No relay or independent network was exercised.
- Packaged Linux server accepted two joins. The initial clean packet trial missed deployment because it tapped a retired action. Holding Jump on ticks 40–70 restored the real flight path. packets.log passed all four trials with impact on/off and clean/impaired traffic. The impairment adds 42–58 ms one way and drops every 50th datagram in each direction. Both clients observed wings, landing, free, tag, catch and swap. Landing retained 100 HP, zero velocity and no corrections.
- FPS 04, 16, 17 and 22 cover five immediate rematches, denial, host exit confirmation, final score preservation and spectator vision. An open Settings panel previously survived launch or host loss. Dead observers now inherit the followed ally's smoke and blindness. Respawn restores their camera. No countdown was introduced.
- Six simulated frame rates from 30 to 240 produced 112 laser shots each under clean and impaired input. Each impaired run dropped 22 inputs and delayed 21. The first shot occurred on tick one.
- Private 31 covers all six slots at 3 m on foot and falling with both regeneration rules. Two scenes exchanged RPCs with three ticks added each way. The initial check mistook rocket self-splash for duplicate damage and expected regeneration during burn. Isolating contact and checking both events explicitly passed 168 checks across 24 cases. These short encounters do not measure escapes or prolonged pursuit.

## Bots and balance

[Paired game data](followup-games.csv) includes 326 legs, with extensions and reversed assignments labeled separately. Replay inputs and hashes were checked and reported reserves stayed nonnegative. The original Linux control had 10 timeouts per 108 battles, the overnight candidate had 23 and this revision had two at 1,800 ticks. The final sample produced 39 Volt wins, 35 Ember wins and 32 draws. Extending the two cases gave Ember wins at 2,049 and 1,931 ticks. Changes include firing while frozen when allowed, Rogue charge decisions, thief priority, approach jumps and escaping the Overcharge trench. Both sides cleared the underpass regression in 249 ticks. No lethal starts remained in 20 checks.

The first ten-map run had three timeouts and a draw. One Rogue mirror still failed at 10,860 ticks. After correcting the map 0 route, all 24 map 0 legs were rerun. Combining those with the other nine maps gave 121 Volt wins, 117 Ember wins, one draw and one timeout at 2,400 ticks across 226 distinct trajectories. The last match finished at 2,442 when extended. These are reused deterministic cases from two revisions.

Rogue won 38/40 against each other class. On the four-map comparison Rogue won 14/16 as the second assignment and 12/16 as first against each class. Hacker won 10/16 against Operator as first and 15/16 as second. One reversed timeout finished at 2,883 ticks. Controller and seed effects make competitive damage changes premature.

Team results cover 2v2 and 4v4, LTS, Elimination and CTF, swapped sides and abilities enabled and disabled. Of 24 short games, 16 produced winners and eight CTF games drew. The four 120-second CTF games had 10, 2, 2 and 4 carrier changes and one total capture. Scripted late returns, dropped carriers and repeated resolution passed separately. Long defended CTF draws remain a playtest concern.

To repeat the main comparisons use fresh run names and the project Python environment.

```bash
python3 .scratch/overnight/campaign.py --run repeat-ten --maps 0 1 2 3 4 5 6 7 8 9 --pairs all --seeds 17 73 --ticks 2400 --seconds 900
python3 .scratch/overnight/counterbalance.py --run repeat-order --maps 0 3 6 9 --pairs Rogue:Hacker Rogue:Operator Operator:Hacker --seeds 17 73 --ticks 2400 --seconds 900
```

FPS 08–11 include 21 protection cases, smoke costs for one to three charges, 96 blade cases and 8,640 cannon samples. The cannon uses the same 0.65 degree spread as the reticle. At level center aim against 100 HP with no wall or beacon, one volley was lethal at 1–33 and 57–79 m standing and 1–35 m crouching. Standing HP at 40, 60 and 80 m was 25, −25 and 75 before display clamping. Initial beacon exposure extended the standing band to 1–79 m. Wall splash and higher multipliers extended reach further. These measurements depend on aim and geometry. No damage tuning was adopted. The 372 Stall cases showed that shortening a cast alone still allowed recasts. A shared 21-tick limit followed by half movement and a strike cap remain experiments pending pilot feedback.

## Presentation and review

- Design 02–11 and FPS 05, 19, 21, 23 cover shared comfort and audio settings, FOV preservation, controller callsign entry and prompts, first flight, practice records, route markers, damage cues and death recaps. Repeated positions and stale yaw fell from 0/60/70 to 0/0/0 in 120 synthetic frames at 60/120/144 Hz. Large corrections snap. Hardware latency remains unknown.
- Mesa software rendering captured 960×540, 1280×720 and 1920×810 views. See [standard warnings](frames/warning-normal.png), [minimal warnings](frames/warning-minimal.png), [recap](frames/recap-front.png) and [first flight](frames/flight-guide.png). The warning and flight states were staged. First flight cleanup and the route camera fixture were corrected after a GL resource leak and camera overwrite. Dummy audio verified triggers and gains only.
- Independent flags, spawn and rematch reviews informed the changes. The final delayed combat, packet fixture, sound and camera passes had lead regression review only. Outstanding work includes sustained coordinated spawn attacks, Stall and melee counterplay, text scale and device paths, real listening, newcomer comprehension, separate networks with authorized TURN, native Windows and a human 4v4 session.
