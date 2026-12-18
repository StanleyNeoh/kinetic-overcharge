# Kinetic Overcharge — remaining work for a private Windows playtest

**Status:** ready-for-human

The friends build follows [ADR 0002](../../docs/adr/0002-private-team-trial.md). Team implementation and private packaging proceed while the [human checks](README.md#integration-progress) remain open. Controller work is on hold. Skipped checks retain their original criteria.

## Problem Statement

I can practise solo and connect directly to another machine. I still need to know whether two friends on separate networks can trade the lead without connection problems or unfair movement corrections. I also need a path from that chase to complete team matches without losing the movement that makes this game distinctive.

## Solution

Start with the existing Godot prototype. Make the course repeatable, let friends enter the same private session without manual router changes and observe a real pursuit. In parallel with arranging the trial, introduce class interactions in a sandbox, add shared-life and round-based matches, then package a tested arena for friends.

The prototype already has a greybox, eight course gates, a movement controller, an impact and healing loop, two-player direct sessions, a dedicated host option and desktop export presets. The loopback results establish a baseline. Internet performance, native Windows play and sustained enjoyment still require evidence.

## User Stories

Story numbers follow the original private playtest tickets in [Git history](../README.md#historical-evidence). The active checklist is [#45](issues/45-final-playtest.md).

1. As a pilot, I want to replay a fixed route under named tuning settings, so that I can compare movement changes fairly.
2. As a pilot, I want to steer through perpendicular and backwards glides, so that a camera flick never silently reverses my flight.
3. As a pilot, I want to gain speed through precise boosts and wing timing, so that expert routes reward practice while basic flight stays accessible.
4. As a runner, I want to carry speed between ground, walls and flight, so that a shallow landing opens another route.
5. As a trainee, I want to resume at the last checkpoint in training, so that I can practise a difficult section without repeating the whole course.
6. As a pilot, I want to save my own keyboard and mouse layout, so that I can fly without side buttons or conflicting actions.
7. As a controller player, I want to navigate menus and fly with a gamepad, so that I can join a chase without a keyboard.
8. As a guest, I want to keep moving when inputs or snapshots arrive late, so that packet loss does not freeze me in midair.
9. As a host, I want to admit compatible guests and reclaim abandoned slots, so that we can resume practice after a failed join.
10. As a guest, I want to join a friend without editing router settings, so that we can play from separate homes.
11. As a playtester, I want to review chase events on both peers, so that I can tell a genuine reversal from a reset.
12. As a pilot, I want to pursue through the central rings and sky village, so that I can switch between air and foot routes without dead ends.
13. As a playtester, I want to compare matched traversal routes, so that I can judge whether the arena rewards skill.
14. As a playtester, I want to test an extended unarmed pursuit on separate networks, so that we know shared movement is fun before abilities change it.
15. As a host, I want to form two teams from 1v1 to 4v4, so that friends can play together with stable identities.
16. As a player, I want to pick Hacker, Operator or Rogue and identify the other pilots, so that I can anticipate their movement options.
17. As a pilot, I want to feel momentum transfer during high-speed contact, so that I can judge the risk of crossing another route.
18. As a pursuer, I want to counter a nearby boost with my own, so that timing can reverse a close chase.
19. As a defender, I want to read incoming hits and recover while moving, so that escaping pressure gives me another chance.
20. As a Hacker player, I want to switch between the two provisional Hacker roles during pursuit, so that I can compare medium-range and close engagements.
21. As a Operator player, I want to compare the two Operator equipment roles, so that I can sustain pressure without losing movement parity.
22. As a Rogue player, I want to transition between precision positioning and close encounters, so that a reversal remains playable at either distance.
23. As a Rogue player, I want to spend a charge to redirect momentum, so that I can reverse a pursuit without a standard boost pulse.
24. As a Rogue player, I want to spend remaining charges on a stationary cloud, so that I can break sightlines instead of redirecting.
25. As a Hacker player, I want to interrupt a pursuit with targeted stall, so that I can force an interception without permanent loss of control.
26. As a Hacker player, I want to temporarily disable equipment in a moving group, so that I can interrupt multiple glides while they retain recovery options.
27. As a Operator player, I want to survive a dangerous approach temporarily, so that I can trade short protection for delayed recovery.
28. As a Operator player, I want to see and use my limited Overcharge actions, so that the temporary opportunity has a clear ending.
29. As an opposing pilot, I want to recognise and respond to the Operator’s second ability, so that ordinary movement offers counterplay for every class.
30. As a player, I want to understand overlapping disruptions, so that I can predict which actions return first.
31. As a playtester, I want to compare engagements under network delay, so that I can tell if pursuit remains decisive.
32. As a team member, I want to see our remaining effective lives, so that I know whether a death will leave me spectating.
33. As a host, I want to resolve time limits and tied matches, so that players can understand why a side won.
34. As a team member, I want to play short no-respawn rounds, so that a surviving teammate can win a round.
35. As a player, I want to adapt my class during legal selection windows, so that I can change strategy without refreshing cooldowns.
36. As a player, I want to rejoin my match without changing team resources, so that a dropped connection cannot mint lives.
37. As a pursuer, I want to receive credit for causing an impact, so that the result reflects a successful movement play.
38. As a host, I want to configure and replay a private match, so that friends can compare rule sets consistently.
39. As a pilot, I want to recognise safe routes and sectors while flying, so that I can navigate without a minimap.
40. As a player, I want to recognise classes and movement from their silhouettes and cues, so that I can follow a fast reversal.
41. As a player, I want to reduce visual load and tune feedback, so that I can follow rapid motion comfortably.
42. As a playtester, I want to complete both modes with friends, so that we can judge the entire arena and class set together.
43. As a maintainer, I want to export and verify a matching build pair, so that friends receive the same tested version.
44. As a host, I want to share a tested build with friends, so that I can reproduce failures without exposing room secrets.

## Implementation Decisions

- Retain the shared movement comparison from [ADR 0001](../../docs/adr/0001-unarmed-online-pursuit.md) as a separate evaluation. Run the same kit on both sides. Count a reversal only when a defender takes positional advantage and becomes the pursuer. A catch, role switch, reset or defensive engagement alone does not qualify.
- Keep the fixed-step pilot simulation shared between local prediction and the authoritative host. Separate configurable movement values from session state when introducing repeatable runs. Preserve the wing vector’s front-to-back symmetry, independent camera, additive boosts and momentum along surfaces. Calculate impact damage from squared excess speed into a surface.
- Retain the direct host and dedicated session options. Prove an internet path with a reachable hosted session or a relay. Keep provider choice reversible. Reject incompatible joins cleanly. Separate shared room rules from per-player state as the roster grows beyond two.
- Send player intent to the host. The host resolves movement, health, charge consumption, timers, collisions, catches, life reservations and round results. Bound pending inputs and rewind history. Make replay safe for transient cues, grants and deaths. Late arrivals receive current restrictions and remaining durations.
- Keep private team sessions, free pursuit, tag and solo practice distinct. Restrict practice resets and damage overrides to the appropriate modes. Expose effective lives separately from available respawns. Resolve same-tick end conditions after all deaths and reservations.
- Keep two class abilities, shared basic physics and uniform body clearance. Use the approved design decisions for effect priority, recharge, visibility, recovery and control availability. Test each provisional loadout in motion before balancing full teams.
- Treat timing and tuning numbers as trial defaults. Suggested tie and reconnect handling is provisional. Record observations with the relevant build and change one variable at a time.
- Develop the readable greybox before finishing the original art and audio. Preserve the approved visual direction, first-person comfort settings, legible effects and colour-independent communication.

## Testing Decisions

- Use the playable Godot session as the primary test boundary. Drive player inputs and observe motion, health, cooldowns, HUD state, scores and results. Keep the existing headless movement scenarios for deterministic cases. Extend the existing host and guest catch exercise for replicated scenarios. Avoid assertions tied to private fields or scene hierarchy.
- Exercise the smallest complete user journey in each ticket. Include success, interruption and recovery where applicable. Automate repeatable checks, fail on script errors and timeouts, and record the build, inputs and measured result for manual checks.
- Compare local, impaired and real internet sessions. Check movement authority, prediction recovery and the absence of duplicate events. Verify native Windows and packaged Linux behaviour separately.
- The pursuit decision requires a 15-minute run with two actual players, at least two genuine reversals each and independent willingness to continue. Only a recorded successful trial settles the Pursuit decision. Collect feedback directly from both players.
- Repeat high-speed clearances, visual readability, colour-independent cues and performance checks with finished assets. Review both team modes on a private eight-player session before calling the candidate ready.

## Out of Scope

Public distribution, Steam onboarding, ranked matchmaking, progression, additional classes, a promotional trailer, reproducing the old map, permanent hosting purchases and final competitive balance are outside this milestone.

## Further Notes

Baseline commit 908e989. The design interview takes precedence over historical recollections in the original handoff. Use the prototype recommendations where no later decision supersedes them. The final playtest carries the remaining human, hardware and network requirements.

[View current progress](README.md)
