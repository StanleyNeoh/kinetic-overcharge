# Kinetic Overcharge Windows playtest

17 December 2026 · Windows x64 · Godot 4.8.stable.official.6b1d9928d · GL Compatibility · RTX 2060

**All 21 original findings were addressed in [ko-23](../../build/KineticOvercharge-ko23-Windows.zip).** The table records the original observations. Each ticket contains its resolution. [WebRTC follow-up](../webrtc-playtest/spec.md) covers live signaling and the remaining external relay limitation.

## Verification after fixes

The Windows checks passed for core movement, offline play, reconnects and all four eight-pilot configurations. A new disconnect check reproduced simultaneous departures during a lobby update. The host now waits until the current network poll finishes before publishing the roster. Six consecutive communications runs passed across ENet and WebRTC. A native stream warning recurred once. After adding a 120 ms transport shutdown delay, five further WebRTC runs passed without the warning. The verbose rendered run exited cleanly.

Compare [Home](after/home.png), [invalid code](after/invalid.png), [flight brief](after/brief.png), [controller bindings](after/pad.png), [controller HUD](after/padhud.png), [training roster](after/tab.png), [settings](after/settings.png), [lobby](after/lobby.png), [full teams](after/full.png), [4v4](after/match.png) and [time trial](after/trialmenu.png).

## Findings

High marks lost work, blocked input or unreadable instructions and the intermittent voice failure. Medium covers misleading actions and rules. Polish is a design judgment. Investigate covers warnings without a demonstrated gameplay failure.

| ID | Priority | Finding |
| --- | --- | --- |
| 01 | High | [Team voice sometimes misses the first host packet](issues/01-voice.md) |
| 02 | High | [Training ignores the mapped boost triggers](issues/02-pad.md) |
| 03 | High | [Changing modes silently discards the bot roster](issues/03-bots.md) |
| 04 | High | [The flight brief prints two instructions on one line](issues/04-overlap.md) |
| 05 | Medium | [Operator card gives the wrong HP cost](issues/05-cost.md) |
| 06 | Medium | [A live match advertises a rejected practice action](issues/06-practice.md) |
| 07 | Medium | [The training roster shows unrelated competitive rules](issues/07-solo-rules.md) |
| 08 | Medium | [The Operator brief teaches the wrong secondary action](issues/08-aim.md) |
| 09 | Medium | [A fresh lobby highlights an invalid launch](issues/09-empty.md) |
| 10 | Medium | [Join Team 2 stays enabled at four pilots](issues/10-capacity.md) |
| 11 | Medium | [Pursuit accepts a single local pilot](issues/11-solo-pursuit.md) |
| 12 | Medium | [Controller help still directs the player to the keyboard](issues/12-pad-help.md) |
| 13 | Polish | [Four enemy names stack above the crosshair](issues/13-labels.md) |
| 14 | Polish | [The time trial lobby leaves a duplicate header and orphan dash](issues/14-trial.md) |
| 15 | Polish | [The rules panel says “1 returns per pilot”](issues/15-terms.md) |
| 16 | Polish | [Mode selection looks like a second launch button](issues/16-home.md) |
| 17 | Polish | [Invalid room code feedback looks like ordinary help](issues/17-error.md) |
| 18 | Polish | [The Hacker summary hides the actual scan reward](issues/18-hacker.md) |
| 19 | Polish | [Comfort controls are hard to discover from Settings](issues/19-settings.md) |
| 20 | Investigate | [Local RTC tests warn during stream teardown](issues/20-cleanup.md) |
| 21 | Investigate | [Rendered session reports six objects alive at exit](issues/21-exit.md) |

## Original checks before fixes

- Windows test.ps1 passed 78 core checks, course, boost, hop, simulated loss, both presets, arena routes, direct and dedicated loopback, and both reconnect cases. All four pilot logs reported motion and one catch.
- test-offline.ps1 passed 33 practice checks and the trials suite. test-team-network.ps1 passed all four eight-pilot combinations of ENet and WebRTC with player and dedicated hosts. Final reported host costs ranged from 2.85 to 3.29 ms per tick. These are local simulation samples, not rendering benchmarks.
- Additional isolated runs passed controls save and restore, simulated gamepad navigation and flight, feedback persistence, 376 team rules checks, gallery, flight effects, suits, marks, utility, hangar, manual invite, ICE configuration, local room codes, tool networking, modifiers, worlds and world networking. [Communications was intermittent](evidence/voice.md).
- A scripted game session used button signals and synthetic keys. Screens show the default 1280×720 layout. [Probe output](evidence/probe.txt) covers room changes, input and label geometry. The probe ran headless, so its absolute coordinates differ from the captures. The overlap is the same.
- The initial sandbox import failed on Windows profile and certificate access. The rerun succeeded with isolated APPDATA and Windows access. Godot exited successfully even on some script assertions. Check error lines and completion markers.

## Screens

[home](evidence/home.png) · [invalid](evidence/invalid.png) · [controls](evidence/controls.png) · [brief](evidence/brief.png) · [solo](evidence/solo.png) · [tab](evidence/tab.png) · [pause](evidence/pause.png) · [lobby](evidence/lobby.png) · [full](evidence/full.png) · [match](evidence/match.png) · [trialmenu](evidence/trialmenu.png) · [trial](evidence/trial.png)

## Limits

This pass used the editor runtime, synthetic input, local peers and generated audio samples. It did not verify a packaged executable, physical controller or microphone, perceived sound balance, other screen sizes, sustained frame pacing, a public relay or two independent networks. No revision was available from the test runner. The capture and probe scripts are retained under evidence for local reproduction.

Use fresh APPDATA directories for each script. From the checkout, run the bundled Windows Godot launcher with --headless --quit-after 1500 --script and the absolute path of the probe or voice script. For the capture script use --resolution 1280x720 --audio-driver Dummy and omit --headless. It writes to build/qa-dec, which must exist. The voice scripts use local UDP 39125 and must run one at a time.
