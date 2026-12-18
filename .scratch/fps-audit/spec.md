# Kinetic Overcharge · FPS design audit

The findings below preserve the original audit. Record all remaining field checks in [final playtest #45](../private-playtest/issues/45-final-playtest.md).

18 December 2026 · v1.2.2 · Windows · Godot 4.8

**Fix competitive fairness and match transitions before tuning class damage.** The game already has an identifiable movement skill, three distinct kits and a useful private play loop. The weakest points are the first second of a fight, the last second of a round and the moments when a player loses control. A visual upgrade alone would leave those problems intact.

[Class balance, weapon timings and matchup matrix](balance.md) · [Screen-by-screen polish](polish.md) · [Test method and limits](method.md) · [Raw measurements](measurements.txt) · [Bot results](matchups.csv)

## Four fixes before the next competitive playtest

1. **Frame rate changes damage opportunity.** Hacker's held laser produced 111 shots at 30 FPS and 84 at 60 FPS in ten simulated seconds. The first 12 shots at 60 FPS were six physics ticks apart despite a four-tick weapon delay. Move sustained cadence to the simulation and retest before touching the kit.
2. **Both teams can die on the first combat tick.** Perfectly aimed Rogue headshots succeeded in 20 of 20 directed spawn tests across ten maps. Give players a protected decision between exits before opening a sightline. Preserve long-range skill once players commit.
3. **Identical CTF contests give different scores.** A simultaneous return and theft scored for one side and failed for the other after mirroring. Resolve flag touches from a common state with a documented tie rule.
4. **Rematch gets stuck behind the previous result.** Five of five local starts entered live state while the screen still said RESULT and the game clock stayed frozen. A player can manually close the screen. Successful start should hand control back automatically.

Also include the earlier [mouse scaling](../design-feel/issues/01-mouse.md) and [lethal Boost warning](../design-feel/issues/02-boost.md) in this first pass. Those affect the validity of aim and survival testing.

## What a player sees

![A real critical elimination shows negative HP and obscures the winner](frames/sniped_late.png)

**A sniper eliminated this pilot.** The immediate HUD shows −155 HP, still offers Boost, and overlays the winner with damage direction. The player needs the cause, the result and the next action. [First encounter](frames/sniped.png) · [Forced respawn](frames/respawn.png) · [Rematch state](frames/restart.png)

![Unequal teams before launch](frames/uneven.png)

**One player faces three bots.** This is a valid custom challenge. Nothing beside Launch explains that each body contributes five additional lives. The [opening score](frames/spawn.png) is six lives against eighteen. Show projected lives and offer a balanced setup while preserving explicit custom choices.

## Session scorecard

Ratings apply to the named path and evidence. Verified refers to the stated checks only. No overall numerical grade is justified without independent players.

| Area | Maturity | Finding |
|---|---|---|
| Home and first flight | Functional | Distinct silhouettes and fast private access. The default selection repeats itself and flight is buried behind practice configuration. |
| Settings and input | Partially implemented | Rich controls, fragile return focus, split sound and comfort settings, display-dependent aim. |
| Room setup | Functional | Useful bot editing and code validation. Weak preview of rule consequences and team balance. |
| Local transport and recovery | Verified for loopback | Eight-pilot ENet and WebRTC, both host types, signaling recovery and reconnect tests passed. Internet conditions remain unknown. |
| Lobby coordination and incoming voice mute | Missing in reviewed UI | Chat is unavailable in the lobby. No individual receiver mute surfaced. |
| Pursuit | Partially implemented | Swept contact works. Description promises a role change while the counter and manual swap are separate. |
| Movement training and trials | Functional | Time, splits, assistance and retry support exist. Improve first flight, comparative records and routing. |
| Combat and class fairness | Partially implemented | Diverse kits and 415 passing rules checks. Cadence, exposure, denial and resource timing interfere with fair comparison. |
| LTS and Elimination | Functional with risks | Shared-life arithmetic works. Explain uneven stakes, sudden death, repeated tied rounds and cooldown carry-over. |
| CTF | Partially implemented | Playable first-to-three loop with a reproducible mirrored scoring defect. |
| Death and spectator transition | Partially implemented | Team-only following is valuable. Dead-player resources and competing overlays remain. |
| Results and replay | Partially implemented | Core score resets. UI state and recovery need work, especially for guests. |
| Human balance, listening, latency and fatigue | Unrated | Controlled tests cannot establish live player outcomes. |
| Public matchmaking and monetization | Not applicable | Outside the current private-play scope. |

## New issue register

P0 affects competitive validity or reliable match progression. P1 affects control, counterplay, communication or repeated decisions. P2 addresses clarity and polish. Proposed experiments need validation. The tracker status is separate from severity.

| ID | Priority | Ticket with proposed change and acceptance test | Evidence |
|---|---|---|---|
| 01 | P0 | [Make laser output independent of render FPS](issues/01-cadence.md) | Measured |
| 02 | P0 | [Remove immediate lethal sightlines at team spawns](issues/02-spawn.md) | Measured |
| 03 | P0 | [Resolve simultaneous flag touches symmetrically](issues/03-flags.md) | Measured |
| 04 | P0 | [Finish the transition out of results](issues/04-rematch.md) | Measured |
| 05 | P1 | [Give death and match results exclusive screen space](issues/05-death.md) | Measured |
| 06 | P1 | [Bound movement denial and make recovery playable](issues/06-stall.md) | Measured risk |
| 07 | P1 | [Define round-start resource parity](issues/07-rounds.md) | Measured risk |
| 08 | P1 | [Explain what Pulse Shield actually blocks](issues/08-shield.md) | Measured risk |
| 09 | P1 | [Make team smoke costs explicit](issues/09-smoke.md) | Measured risk |
| 10 | P1 | [Protect the close-range role of each class](issues/10-melee.md) | Rules and tests |
| 11 | P1 | [Explain charged cannon damage at distance](issues/11-aim-range.md) | Measured risk |
| 12 | P1 | [Preview the actual stakes before launch](issues/12-uneven.md) | Rendered and rules |
| 13 | P1 | [Tell the carrier when scoring is blocked](issues/13-objective.md) | Rules and UI |
| 14 | P1 | [Make the chase promise match the scoring rule](issues/14-pursuit.md) | Rules and copy |
| 15 | P1 | [Teach bots to exercise both halves of a kit](issues/15-bots.md) | Measured and source |
| 16 | P1 | [Turn the scoreboard into a usable end-of-match flow](issues/16-results.md) | Rendered and source |
| 17 | P2 | [Keep the observer grounded in the right pilot](issues/17-spectate.md) | Source review |
| 18 | P1 | [Give players control of voice and room coordination](issues/18-voice.md) | Source review |
| 19 | P1 | [Remove keyboard-only instructions from critical states](issues/19-devices.md) | Source and frames |
| 20 | P2 | [Make a class selection an informed choice](issues/20-class-copy.md) | Rendered and source |
| 21 | P2 | [State what a personal best compares](issues/21-records.md) | Source review |
| 22 | P2 | [Make room state and exits predictable](issues/22-room.md) | Rendered and source |
| 23 | P2 | [Make the last hit understandable and audible](issues/23-feedback.md) | Source risk |

## Earlier issues retained

The [first audit](../design-feel/spec.md) documents 11 additional issues. Their supporting frames and tests remain useful. This pass inspected the corresponding code and reused those captures. It did not rerun every older probe.

- **Before balance sessions** — [Mouse](../design-feel/issues/01-mouse.md), [Boost safety](../design-feel/issues/02-boost.md), [flight state](../design-feel/issues/05-flight.md), [FOV](../design-feel/issues/06-camera.md).
- **Before inviting new players** — [Settings](../design-feel/issues/03-settings.md), [Back](../design-feel/issues/04-back.md), [onboarding](../design-feel/issues/07-first-flight.md), [practice routing](../design-feel/issues/09-route.md).
- **During readability and presentation work** — [HUD](../design-feel/issues/08-hud.md), [audio](../design-feel/issues/10-audio.md), [focus and typography](../design-feel/issues/11-finish.md).

## Recommended acceptance gates

1. Re-run the four P0 scenarios. Require consistent shot counts, no exposed first-tick kill, mirrored flag outcomes and five consecutive clean rematches. Fix resize sensitivity and preserve emergency warnings in minimal HUD.
2. Rehearse the full journey with a fresh keyboard player and a controller player. Include a canceled join, an interrupted round, a class change and a second match. A player should always know who can act and how to recover.
3. Run the [paired class protocol](balance.md#human-balance-gate). Tune one mechanism at a time. Treat the 108 bot rows as reproducible diagnostics. Bots use only the primary weapon path under this setup.
4. Validate the same scenarios with separate networks, physical devices, native audio, high refresh and long sessions. Keep the current identity, room codes and practice depth. Defer new queues and progression systems until the core session is trustworthy.
