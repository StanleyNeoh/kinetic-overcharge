# Private playtest backlog

[Parent spec](spec.md) · Baseline 908e989 · 44 tickets

[Two-player trial record](trial.md) for live Windows and pursuit evidence.

## Integration progress

**13 accepted, 3 retired, 22 implemented pending acceptance, 4 trials pending, 1 on hold and 1 packaged pending acceptance.** The [earlier desktop packages](issues/43-produce-reproducible-desktop-playtest-packages.md#comments) from `4a007db` predate team play.

[ADR 0002](../../docs/adr/0002-private-team-trial.md) changes implementation order for this build. The dependency columns still describe acceptance. **Implemented** means the feature is present and the ticket lists the remaining checks. Only **Closed** records full acceptance. Status retains the [triage label](../../docs/agents/triage-labels.md).

- **07** is on hold pending physical controller testing.
- **10** and **14** need Windows players on separate networks and the [Pursuit record](trial.md).
- **31** needs live counterplay observations. **42** needs an experienced group for complete 4v4 matches. **44** has a [private build record](release.md) for ko-27. Final acceptance depends on the open trials.
- **15–23, 27, 29–30, 32–36, 38, 41 and 44** have local evidence for their criteria. Their acceptance dependencies remain open. See the [Windows report](../overnight/windows-acceptance.md) for the six-pilot roster fix.
- **26, 28 and 37** were retired with owner approval. EMP, lightning charges and lethal collision credit have left the game. Mixed tickets now refer to the [current kit](../../PLAY.md#class-abilities).

## Local evidence

The [local results](release.md#local-results) cover public room setup on one computer, guest arena synchronization and eight-pilot loopback. Cloudflare STUN responded. The TURN checks timed out, so relay use remains unverified. The release record separates source tests from packaged runs and outstanding field checks.

The [network exercise](../../game/tests/team_network.gd) on intermediate revision `47723dd` used eight pilots in one SceneTree on loopback. ENet and WebRTC reached live play and restored a guest in both modes with a playing host and with a dedicated server. The playing host occupies one of the eight slots. One SCTP teardown warning was observed during local WebRTC testing.

| Sample | Host time per tick (microseconds) | Snapshot bytes per 60 ticks |
| --- | ---: | ---: |
| ENet host, Last Team Standing | 1,909 | 272,384 |
| ENet dedicated, Elimination | 1,745 | 309,060 |
| WebRTC host, Last Team Standing | 2,114 | 269,724 |
| WebRTC dedicated, Elimination | 2,147 | 305,220 |

These samples exclude transport overhead. They measure host work and serialized payloads on the development machine. WAN latency, wire bandwidth and player frame times remain unknown.

## Movement and controls

| Progress | Ticket | Blocked by | What it delivers |
| --- | --- | --- | --- |
| Closed | [01. Repeatable movement tuning runs](issues/01-repeatable-movement-tuning-runs.md) | None | Replay a fixed route under named tuning settings. |
| Closed | [02. Make wing steering and braking predictable](issues/02-make-wing-steering-and-braking-predictable.md) | 01 | Steer through perpendicular and backwards glides. |
| Closed | [03. Tune boost chaining and sustained flight](issues/03-tune-boost-chaining-and-sustained-flight.md) | 01 | Gain speed through precise boosts and wing timing. |
| Closed | [04. Connect slides, vaults and wall runs](issues/04-connect-slides-vaults-and-wall-runs.md) | 01 | Carry speed between ground, walls and flight. |
| Closed | [05. Recover from boundaries and course failures](issues/05-recover-from-boundaries-and-course-failures.md) | None | Resume at the last checkpoint in training. |
| Closed | [06. Rebind movement controls](issues/06-rebind-movement-controls.md) | None | Save my own keyboard and mouse layout. |
| On hold | [07. Fly the course with a controller](issues/07-fly-the-course-with-a-controller.md) | 06 | Navigate menus and fly with a gamepad. |

## Two-player pursuit

| Progress | Ticket | Blocked by | What it delivers |
| --- | --- | --- | --- |
| Closed | [08. Make network movement resilient to loss](issues/08-make-network-movement-resilient-to-loss.md) | None | Keep moving when inputs or snapshots arrive late. |
| Closed | [09. Recover a private room after disconnects](issues/09-recover-a-private-room-after-disconnects.md) | None | Admit compatible guests and free abandoned slots. |
| Trial pending | [10. Join a private session across networks](issues/10-join-a-private-session-across-networks.md) | None | Join a friend without editing router settings. |
| Closed | [11. Distinguish catches from reversals](issues/11-distinguish-catches-from-reversals.md) | None | Review chase events on both peers. |
| Closed | [12. Build a continuous three-layer chase](issues/12-build-a-continuous-three-layer-chase.md) | None | Pursue through the central rings and sky village. |
| Closed | [13. Calibrate traversal routes](issues/13-calibrate-traversal-routes.md) | 02, 03, 04, 12 | Compare matched traversal routes. |
| Trial pending | [14. Prove unarmed pursuit with friends](issues/14-prove-unarmed-pursuit-with-friends.md) | 05, 08, 09, 10, 11, 13 | Test an extended unarmed pursuit on separate networks. |

## Team sandbox

| Progress | Ticket | Blocked by | What it delivers |
| --- | --- | --- | --- |
| Implemented | [15. Run a private team sandbox](issues/15-run-a-private-team-sandbox.md) | 14 | Form two teams from 1v1 to 4v4. |
| Implemented | [16. Choose a class and recognise opponents](issues/16-choose-a-class-and-recognise-opponents.md) | 15 | Pick Hacker, Operator or Rogue and identify the other pilots. |
| Implemented | [17. Resolve opposing player contact](issues/17-resolve-opposing-player-contact.md) | 15 | Feel momentum transfer during high-speed contact. |
| Implemented | [18. Play a close boost encounter](issues/18-play-a-close-boost-encounter.md) | 15 | Counter a nearby boost with my own. |
| Implemented | [19. Recover during a moving engagement](issues/19-recover-during-a-moving-engagement.md) | 15 | Read incoming hits and recover while moving. |

## Loadouts and class interactions

| Progress | Ticket | Blocked by | What it delivers |
| --- | --- | --- | --- |
| Implemented | [20. Play the Hacker loadout](issues/20-play-the-hacker-loadout.md) | 16, 19 | Switch between the two provisional Hacker roles during pursuit. |
| Implemented | [21. Play the Operator loadout](issues/21-play-the-operator-loadout.md) | 16, 19 | Compare the two Operator equipment roles. |
| Implemented | [22. Play the Rogue loadout](issues/22-play-the-rogue-loadout.md) | 16, 19 | Transition between precision positioning and close encounters. |
| Implemented | [23. Redirect the Rogue through a chase](issues/23-redirect-the-rogue-through-a-chase.md) | 16 | Spend a charge to redirect momentum. |
| Implemented | [24. Trade Rogue mobility for blinding smoke](issues/24-trade-rogue-mobility-for-blinding-smoke.md) | 23 | Spend remaining charges on a stationary cloud. |
| Implemented | [25. Freeze and release a moving opponent](issues/25-freeze-and-release-a-moving-opponent.md) | 16 | Interrupt a pursuit with targeted stall. |
| Retired | [26. Disrupt a group with EMP](issues/26-disrupt-a-group-with-emp.md) | 16 | Temporarily disable equipment in a moving group. |
| Implemented | [27. Commit to a route with Armor Overcharge](issues/27-commit-to-a-route-with-armor-overcharge.md) | 16, 19 | Survive a dangerous approach temporarily. |
| Retired | [28. Exercise Operator temporary charges](issues/28-exercise-operator-temporary-charges.md) | 27 | See and use my limited Overcharge actions. |
| Implemented | [29. Trial the second Operator ability](issues/29-trial-the-second-operator-ability.md) | 16, 19 | Recognise and respond to the Operator’s second ability. |
| Implemented | [30. Resolve simultaneous class effects](issues/30-resolve-simultaneous-class-effects.md) | 17, 18, 24, 25, 27, 29 | Understand overlapping disruptions. |
| Trial pending | [31. Exercise all six equipment roles online](issues/31-exercise-all-six-equipment-roles-online.md) | 20, 21, 22, 30 | Compare engagements under network delay. |

## Private match loop

| Progress | Ticket | Blocked by | What it delivers |
| --- | --- | --- | --- |
| Implemented | [32. Spend shared respawns exactly once](issues/32-spend-shared-respawns-exactly-once.md) | 15, 19 | See our remaining effective lives. |
| Implemented | [33. Finish timed team matches fairly](issues/33-finish-timed-team-matches-fairly.md) | 32 | Resolve time limits and tied matches. |
| Implemented | [34. Play round-based Elimination](issues/34-play-round-based-elimination.md) | 15, 19 | Play short no-respawn rounds. |
| Implemented | [35. Switch class between lives or rounds](issues/35-switch-class-between-lives-or-rounds.md) | 23, 25, 27, 29, 32, 34 | Adapt my class during legal selection windows. |
| Implemented | [36. Maintain match state across departures](issues/36-maintain-match-state-across-departures.md) | 09, 32, 34 | Rejoin my match without changing team resources. |
| Retired | [37. Attribute environmental eliminations](issues/37-attribute-environmental-eliminations.md) | 17, 18, 25, 32 | Receive credit for causing an impact. |
| Implemented | [38. Configure a private rematch](issues/38-configure-a-private-rematch.md) | 33, 34, 35 | Configure and replay a private match. |

## Presentation and delivery

| Progress | Ticket | Blocked by | What it delivers |
| --- | --- | --- | --- |
| Closed | [39. Make the arena readable at speed](issues/39-make-the-arena-readable-at-speed.md) | 12 | Recognise safe routes and sectors while flying. |
| Implemented | [40. Read class motion and audio in pursuit](issues/40-read-class-motion-and-audio-in-pursuit.md) | 16 | Recognise classes and movement from their silhouettes and cues. |
| Implemented | [41. Adjust comfort and feedback](issues/41-adjust-comfort-and-feedback.md) | 07, 19 | Reduce visual load and tune feedback. |
| Trial pending | [42. Validate an experienced 4v4 session](issues/42-validate-an-experienced-4v4-session.md) | 31, 36, 38, 39, 40, 41 | Complete both modes with friends. |
| Closed | [43. Produce reproducible desktop playtest packages](issues/43-produce-reproducible-desktop-playtest-packages.md) | None | Export and verify a matching build pair. |
| Packaged, acceptance pending | [44. Prepare a private release candidate](issues/44-prepare-a-private-release-candidate.md) | 42, 43 | Share a tested build with friends. |
