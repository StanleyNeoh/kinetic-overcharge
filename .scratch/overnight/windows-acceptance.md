# Windows acceptance · 18 December 2026

Use the [private build record](../private-playtest/release.md#build-identity) for revision and archive hashes. Initial measurements used ko-27 at `1c11a2f`. The first follow-up changed ENet roster delivery. The latest build adds sheltered returns on top of `d64c505`. No public sessions or uploads.

## Sheltered returns

Run `.\scripts\windows\run-tests.ps1 -Suites spawn-split,arena,acceptance`. Both split attack runs passed, with and without counterfire. Each scenario set covered 252 waves. The baseline lost 336 pilots on the opening tick. The new return rule lost none on that tick. In each run all 1,008 pilots exited and 948 survived 150 ticks. The original 20 lethal shots, 160 lane checks, 300 exits, 40 timed routes and 40 single-face waves passed. The acceptance suite passed 1,041 checks.

The new positions use existing floor beside the deck. Early Overcharge positions hit a tunnel pillar. The revised lanes clear it. A second test covers occupied lanes and guards on both flanks. If every lane is exposed the game keeps the best deck choice. Check that case with [experienced players](../private-playtest/issues/42-validate-an-experienced-4v4-session.md).

### Desktop and network checks on the sheltered return build

Both extracted archives matched the sidecars, manifest revision and common PCK in the [release record](../private-playtest/release.md#build-identity). The deliberate negative test was detected and all desktop suites passed. Clean and impaired packet trials reported zero corrections, including the streams with seven and four drops. Four eight-player simulations exercised six loadouts each. These are host samples from one computer.

| Transport | Host microseconds per tick | Snapshot bytes per 60 ticks |
| --- | ---: | ---: |
| ENet hosted | 2,765 | 268,899 |
| ENet dedicated | 2,651 | 307,112 |
| WebRTC hosted | 3,176 | 255,987 |
| WebRTC dedicated | 3,178 | 258,227 |

The native Windows Home screen at 1280×720 reported 98–101 FPS. Windows Godot loaded the extracted PCK for rendered First Flight, practice route, rematch (60 checks) and HUD accessibility. All passed. The headless mute and motion fixtures passed, including 36 motion checks.

The Windows executable joined the packaged Linux server under WSL. The historical 1.2.1 client encountered RPC checksum errors, received the incompatibility message and exited normally. Both the clean ko-27 client and the new one detected host loss. The WSL wrapper returned no numeric server status. Client markers and logs under `build/covered-return/` showed successful wrong-code, ko-26 and full-room rejection, three moving rejoins and eight seats with three returns. After a deliberately incomplete snapshot the Operator's ammunition recovered to 39. The roster stream includes membership changes and repairs.

    PACKAGED RECOVERY PASSED ko-27
    PASS lost fragment recovery
    PACKAGED ROSTER passed deliveries=19

The [results fixture](package_results.gd) used three local ENet peers. The initial attempt missed the online host confirmation and timed out. After exercising the confirmation, the host, guest and connected spectator agreed on elimination, sudden death, timed draw and capture limit. The guest left after the capture result, rejoined the lobby and then disconnected during live play. Expiring the seat produced Team left on the two remaining peers. The fixture forces match conditions to check presentation. It does not measure a complete human match.

Run the Windows editor with the extracted PCK and `--script .scratch/overnight/package_results.gd -- --viewer=observer`, repeating with `host` and `guest` in isolated test profiles. All three rendered runs passed at 1280×720. Directly assigning the team score in the first fixture skipped personal capture credit. The revised test places the carrier at alternating bases, exercises three flag pickups and returns, and checks all peers credit three captures. The observer screenshot showed Volt wins, 3–0 and three captures for Pilot 01. Host and guest captures showed the correct actions for each role.

The [spawn fixture](package_spawn.gd) uses the same setup with `--arena=0` through `--arena=9` at 960×540. All ten runs recorded guest death, recovery at 100 HP beside the deck, agreement with the host and forward movement past z = −82 on both peers. Each peer has a separate world and temporary identity. Earlier shared cameras drew another pilot in the guest's view. The isolated views show a clear forward path. Map 3 showed a 270 ms warning during the local run. This three-client rendering setup also logged prediction corrections during forced repositioning. Use the separate packet trials for network comparisons. Logs and captures are under `build/covered-return/`. No crash dumps were found there.

## Desktop verification on the earlier build

Windows x64, NVIDIA GeForce RTX 2060, OpenGL 3.3 driver 560.94, 1920×1080 at 144 Hz and 96 DPI. Visual Studio supplied Git for the process. Windows initially denied the editor data directory in the sandbox. The preserved import log is in `build/before-1c11a2f/`. Normal Windows access fixed the import. The editor reported 4.8.stable.official.6b1d9928d.

Run setup, the version check, `run-tests.ps1 -Suites arena` and `verify-playtest.ps1` in [handoff order](../../WINDOWS_HANDOFF.md#verify-a-fresh-windows-checkout). Arena and desktop suites passed. The runner caught its deliberate assertion. Clean and impaired trials with and without impacts matched on landings and chase events. Each impaired pilot dropped seven and four packets in its two streams. All four pilot logs reported zero corrections.

    TEAM RULES 460 checks, 0 failures
    VOICE REJOIN checks=17 failures=0
    HOST EXIT COMPLETE 19 checks, 0 failures
    PEER REMATCH COMPLETE 79 checks, 0 failures
    SUITES PASSED
    Desktop pair verified on Windows. Check native gameplay separately.

## Native executable and rendered testing

Extract both checked archives to fresh directories. Run the Windows EXE at 1280×720 with `--print-fps --quit-after 900`. Home rendered at 100–101 FPS, 9.90–10.00 ms per frame in the engine's periodic reports. This samples Home only. The EXE did not emit the requested external First Flight script marker.

Run the Windows editor beside its debug WebRTC DLL with `--main-pack` pointing at the extracted Windows PCK and `--script` pointing to each source fixture. At 1280×720, First Flight, practice route, five scripted rematches and HUD accessibility all exited zero. The rematch fixture forces round endings, changes class and checks stale inputs and return to Home. The practice fixture checks guidance. The headless trials suite separately completes courses. Captures and raw diagnostics stay local under `build/accept-1c11a2f/`.

    FIRST FLIGHT COMPLETE failures=0
    PRACTICE ROUTE COMPLETE failures=0
    REMATCH COMPLETE 60 checks, 0 failures
    HUD ACCESSIBILITY COMPLETE failures=0

The same HUD fixture passed at 960×540, 1680×720 and 1920×1080. The minimal 960×540 and reduced 1680×720 captures showed distinct triangle and square team symbols, the recovery instruction, missile warning, speed, HP and ammunition. The warning cleared the centred enemy label. The stationary speed readout was zero. The separate source flight_readout fixture passed 14 states at each of 960×540 and 1680×720. Both glide captures displayed the 200 m/s velocity, marker, stamina and return warning. These still frames cannot establish comprehension while strafing. The source suits and flight_fx fixtures passed at 1680×720.

## Windows to Ubuntu 24.04 under WSL

Run the extracted Linux binary headlessly as a dedicated ENet server on the private WSL NAT network. The extracted Windows 1.2.1 client (manifest revision unknown, sidecar checked) was refused. Godot also logged RPC node checksum errors on the old client and server because the RPC tables differ. Keep this mismatch diagnostic with the rejection. The current native EXE connected successfully. A fresh matched-only run reported host loss when the Linux process ended. The Windows client exited zero and the server error log was empty. No crash was observed.

    Incompatible game version
    Connected
    Host disconnected

For recovery, use the [external fixture](package_recovery.gd) with its loopback destination replaced by the local WSL address and the correct code replaced with a temporary test value. Windows Godot loaded the extracted Windows PCK. Both pilots joined, a third was rejected and each of three departures after movement cleared the other pilot's peer state. Both saw the rejoin and the returning pilot stopped. The ko-26 registration here was synthetic and separate from the historical EXE test.

    PASS incorrect code
    PASS ko-26 registration refused
    PASS full room
    PASS rejoin 2
    PACKAGED RECOVERY PASSED ko-27

## Eight pilots on Windows

The stock team network suite checked movement, all six loadouts and reconnect in four configurations. Across samples with eight pilots, the largest 60-tick average was 5,263 µs per host tick. Snapshot bytes exclude transport overhead.

| Transport and host | Host µs per tick | Snapshot bytes per 60 ticks |
| --- | ---: | ---: |
| ENet playing | 2,710–4,759 | 255,873–349,654 |
| ENet dedicated | 2,626–4,814 | 287,743–410,737 |
| WebRTC playing | 3,093–5,263 | 253,224–355,280 |
| WebRTC dedicated | 3,003–5,203 | 271,120–402,034 |

Run `.\scripts\windows\run-tests.ps1 -Suites roster-traffic` for per-client team and slot comparisons during sequential joins, departure and return. One initial dedicated run timed out at six pilots. Five consecutive pairs then passed. Over 120 moving simulation ticks ENet on the playing host counted 401,732 bytes sent and 147,826 received in 3.310 s. The dedicated host counted 471,876 sent and 166,920 received in 4.016 s. These are local ENet counters, excluding IP and link overhead. A playing host occupies one seat.

## Roster fix on ko-27

At host tick 361 one guest still had five rows from tick 177 and only fragment zero of two from tick 330. A forced incomplete snapshot reproduced the timeout. The host now sends one additional reliable copy of each recipient’s own team view on ENet joins and departures. Existing RPCs and the ordinary movement stream are unchanged. The receiver rejects other senders and stale updates, and keeps a newer incomplete snapshot.

Both roster tests passed after the change, including eight seats, moving traffic, departure and return. The dedicated case passed all 30 return cycles at six pilots. The overall process budget increased from 45 to 180 seconds for the longer test. The 180-frame limit per roster change stayed fixed. The first draft of the packet checks failed GDScript type inference. An explicit byte array type corrected it.

| 120 moving ticks | ENet bytes sent | Received | Wall seconds | Host µs per tick, sampled range |
| --- | ---: | ---: | ---: | ---: |
| Playing host | 283,403 | 154,318 | 3.295 | 2,369–5,089 |
| Dedicated | 559,333 | 197,516 | 4.364 | 2,722–4,230 |

The [flag smoke](flag_smoke.gd) and [flight marker](flight_markers.gd) fixtures ran at 960×540 and 1680×720 with Windows Godot using `--path game --script` and the absolute fixture path. Chained smoke preserved blocked and recovered flag instructions. The standard HUD drew the lateral or rear marker on every one of 72 moving frames per size with optional effects reduced. Minimal kept critical objective prompts but omits the velocity marker by design. These checks leave human recognition and comfort open.

## Movement and feedback follow-up

One desktop run failed during the playing-host loadout exercise. The Flamethrower still showed 40 rounds. The original log is in `build/roster-fix/loadout.log`. Two full retries passed, but four of eight focused repeats on the `a1a2d351` package reproduced the issue. Each repeat used the playing-host portion of [team_network.gd](../../game/tests/team_network.gd) through TEAM_PLAY with a fresh profile. The host had 39 rounds, the guest had 40, and the guest held one fragment of a later snapshot. The last complete update was 73 to 146 ticks old. See local `build/roster-fix/ammo/`.

The first recovery attempt waited 12 simulation ticks and sent a request with a 30-tick retry limit. Seven of eight runs passed. One rocket magazine still showed six instead of five. An early retry could be discarded. The revised ENet host schedules one reliable response per requesting peer at most every 12 ticks, coalescing requests without postponing a pending send. It uses the recipient’s ordinary private view and clears the schedule on departure. Movement and routine snapshots still run independently. Both ends need the update to recover a stalled view this way.

All eight focused repeats passed on the updated source. The forced-loss test keeps a newer generation incomplete through the same 60-frame firing deadline. Both host types restored 39 rounds. The first test draft assumed no second request could be queued when the first response arrived. The test now waits for an existing send before injecting a duplicate. The playing host scheduled the next response from tick 240 to 252, the dedicated host from 609 to 621. Unknown senders were ignored and disconnect removed the schedule. In the 120-tick moving segment the playing host sent 355,712 bytes and received 168,338 in 3.263 seconds. The dedicated host sent 602,473 and received 216,261 in 4.390 seconds. Traffic varies by run. These measurements do not isolate the cost of the retries.

    ROSTER recovered ammo=39
    ROSTER TRAFFIC passed dedicated=false
    ROSTER cycle=30 tick=485
    ROSTER TRAFFIC passed dedicated=true
    TEAM_PLAY moving=8 loadouts=6

The [motion fixture](package_motion.gd) injects matching authoritative poses on two pilots and checks each remote suit over ENet. All three classes passed wing deployment and folding, crouch, left and right wall runs and release. The initial wall animation needed an explicit Boolean type to compile. A rendered 960×540 check also showed the mirrored tilt on all six models. The [mute fixture](package_mute.gd) uses silent PCM, two independent listeners and a returning speaker. Only the muted listener suppressed the returning speaker and unmuting restored playback. Run the fixtures beside [package_recovery.gd](package_recovery.gd) with UDP 39125 free.

The first glide probe measured distance after rocket recoil. Sampling before firing confirmed both pilots had travelled over six metres with wings deployed. A shielded target then saw PROTECTED while the shooter saw HIT from splash. The fix preserves the direct result for the reticle without suppressing either event. No damage, health or movement constants changed.

    PACKAGED MOTION passed checks=36
    PACKAGED MUTE passed
    SHIELD 1 2 PROTECTED PROTECTED 100.0 Rocket launcher
    GLIDE KITS checks=138 failures=0

## Final package checks

All eight focused loadout repeats also passed against the final extracted Windows PCK, compared with four of eight on the previous PCK. The same six loadouts and eight moving pilots ran through the same firing deadline in both sets. The local logs are under `build/snapshot-recovery/ammo-queued/` and `build/roster-fix/ammo/`. This verifies the observed local failure and leaves field reliability open.

The [previous pair](../private-playtest/release.md#previous-pair-with-snapshot-recovery) passed checksum, manifest, PCK and desktop verification. Both report `v1.2.3-4-g1c11a2f-dirty`. The host and dedicated tests passed eight moving pilots and six loadouts on both ENet and WebRTC. The updated host recovered missing fragments in the packaged test. Packet trials completed with zero corrections both on clean runs and with seven and four packets dropped in the respective directions.

Windows Home at 1280×720 reported 100 FPS and 10.00 ms per frame. Windows Godot with the extracted PCK passed First Flight, practice route, five rematches, HUD accessibility, the mute fixture and 36 motion checks. The last two used local ENet rooms. No physical microphone was used.

The WSL Linux server accepted the native Windows executable. For the [eight-seat fixture](package_roster.gd), start the same server with `--teams` and use the same temporary address and code substitutions in an adjacent copy of package_recovery.gd. Every client agreed on peer identity, unique slot, online status and team after each change. After eight joins and three returns, the first observer switched to the Operator, fired once with a newer snapshot deliberately incomplete and recovered 39 rounds from a reliable reply. The 21 reliable deliveries include both membership changes and repairs. In a separate session both the original clean and updated ko-27 Windows executables joined and detected host loss. This was a single Windows computer with a private WSL network.

Redacted excerpts from the separate runs follow. Only the historical 1.2.1 executable and the server processing its rejection logged RPC checksum errors. No crash signatures or dumps were found in the final test logs and isolated profiles. The PowerShell WSL wrapper did not return a numeric server exit status. Both team server error streams were empty.

    ERROR: The rpc node checksum failed.
    Incompatible game version
    PASS incorrect code
    PASS ko-26 registration refused
    PASS full room
    PACKAGED RECOVERY PASSED ko-27
    PASS roster 8
    PASS return 2
    PASS full magazine
    PASS lost fragment recovery
    PACKAGED ROSTER passed deliveries=21
    Connected
    Host disconnected

The [window motion fixture](window_motion.gd) used the packaged Windows game data in a rendered editor. All 36 synthetic sweeps passed with captured mouse input and real window transitions. The initial test forced zoom offline without a team HUD and logged a missing weapon state. Selecting Rogue in the lobby also failed to activate zoom. The corrected test switches class after launching the sandbox and checks the actual scope state before each sweep. Window sizes were 960×540, 1280×720 and 1920×1061. Each transitioned to 1920×1080 fullscreen and back. No physical travel was measured.

## Additional regression tests

The expanded acceptance suite passed 1,041 checks. The final source rerun covered acceptance, arena, the expected negative test, scene startup, movement, network recovery and offline play after the rocket feedback change. The runner exited zero. No field tests or publication took place.

Run `.\scripts\windows\run-tests.ps1 -Suites acceptance` from the root. The first draft assigned reduced HP without starting the healing delay, so the next tick regenerated health. The test now starts the normal delay. The cover probe checks ammunition consumed on both peers because rockets and flames use different event paths.

The first contact matrix inherited a boost flag from the previous scenario because the fixture advanced positions manually. The two tests now start with separate pilots. An early lock probe read the private weapon state for a public windup value and stalled. The corrected test reads the shooter’s public row and includes a timeout. A one-charge smoke case initially omitted its active recharge timer, so the simulation awarded the next charge before casting. Starting mid-recharge reproduced the five-second cloud and confirmed that both observers recovered together.

    MATCH ACCEPTANCE 185 checks, 0 failures
    CLASS CLEARANCE 323 checks, 0 failures
    PEER LIMITS 69 checks, 0 failures
    PAIRED COVER 42 checks, 0 failures
    PEER STAKES 116 checks, 0 failures
    DELAYED KITS checks=168 failures=0
    GLIDE KITS checks=138 failures=0
    SUITES PASSED

The [preview fixture](../../game/tests/peer_stakes.gd) checks the first pair of team life labels drawn on both host and guest against the lobby and player counts. Early runs failed to register the guest because the fixture started before tree initialization and emitted the connection signal on the wrong object. Both are corrected. All eight configurations passed.

Physical mouse travel, controller reconnect, microphone, headphone and speaker quality, human comprehension and comfort, independent networks, bidirectional TURN gameplay and experienced team trials still require field evidence. Keep the owner in control of invitations and services.
