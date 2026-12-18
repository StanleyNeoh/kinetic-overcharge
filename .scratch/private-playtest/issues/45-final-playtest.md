# 45 · Run the final private playtest

Status: ready-for-human
Claimed by: Owner
Resolution: Open

This is the only playtest ticket to update. Work through it at the end, across as many sessions as needed. Tick each item after it passes and add the result or a redacted evidence link under **Session notes**. Keep failed attempts and leave affected boxes open for a retest.

Use the [matched Windows and Linux builds](../release.md#build-identity) and [controls](../../../PLAY.md). Record the revision and archive hashes, UTC time, devices, settings and network types. Keep distribution and service access private. Remove names, addresses, room codes, credentials and profile paths.

## 1. At your desk

- [ ] **Aim and menus.** Repeat a fixed mouse sweep at 960, 1280 and 1920 widths in windowed and fullscreen modes at each zoom. Check yaw within 1%. Try long bindings, class text, units, errors and keyboard focus during transitions. Distinguish selection from focus in grayscale.
- [ ] **Controller, when off hold.** Without a keyboard, join, edit your name, change settings, remap, fly eight gates, flick back, change class at respawn and rematch. Swap devices at each screen and unplug with sticks held. Check pad hints, focus, drift, stuck actions, saved bindings and comfort.
- [ ] **Audio.** Compare headphones and speakers in wind with voice active. Identify boost, glide, landing, missile, individual hits, pellets, protected hits and burn. Check glancing passes and backwards flight. Count duplicate cues and held previews. Check each mute, master silence, mic monitoring and reduced flash.

## 2. Five first-time pilots

- [ ] **First flight.** Use fresh profiles and the [five-player table](../../overnight/field-checks.md#first-flight-and-physical-devices). Aim for at least four unaided takeoffs and landings within one minute. Check direct Create and Join access for returning players.
- [ ] **Class and HUD.** Before coaching, ask what spends dashes, who takes amplified damage and when armor is risky. Switch roles in lobby, play and respawn. Check preview and saved default after restart. While strafing, identify target, HP, ammo and objective with a missile warning. Try all HUD levels at 960×540, 1280×720 and ultrawide.

## 3. Two Windows players on separate networks

- [ ] **Connection and recovery.** Follow the [network procedure](../../../SETUP.md#verify-a-session-across-networks). Join by private code without port forwarding. Verify two-way movement, role swap and reconnect. Test cancel, late success, premature code copy, host loss and leaving at results. Check focus, one pilot per seat, team and class. Record hosting setup, endpoint type, cost and teardown. Keep LAN available.
- [ ] **Relay.** Separately verify an authorized TURN service with temporary credentials and relay-only gameplay in both directions. Record candidate types and transport. A direct connection or a relay allocation alone cannot pass this check.
- [ ] **Pursuit.** Fill out the [two-player record](../trial.md). Complete all eight Hub Circuit gates on Overcharge, air and ground routes, free pursuit and tag with identical kits. Compare damage on and off. Check solo warm-up, class restrictions, prolonged contact, separation, another catch and deliberate swap. Both pilots explain roles and count on each available device. Record a 15-minute chase with two genuine Reversals each and an independent yes from each pilot about another 15 minutes. Keep failures, fix reproducible traps or disagreements and retest one change at a time before team trials.

## 4. Experienced group

- [ ] **Voice.** With a speaker and two listeners, test microphone permissions, push-to-talk, focus loss, channels and spectator isolation. Mute on one listener, check the indicator, reconnect the speaker to the same seat, then unmute. Verify both listeners hear exactly what they chose.
- [ ] **Encounters.** Use the [encounter table](../../overnight/field-checks.md#experienced-matches) for all six equipment roles on foot and in flight under delay. Compare healing settings, protected hits, survival, escapes, Reversals and counterplay. Check smoke boundaries and hazards at speed, freeze and release, single and chained Stall against each kit with and without resources, cover, armor, smoke and beacon destruction. Compare melee warnings and finishes at 2.4, 2.6 and 4 m on stationary, fast and vertical approaches against shield, guard and armor locally and under delay. Compare bots against human opponents on both sides before tuning damage. Record kit selection, signature abilities, first contact, stuck time and engagement distance.
- [ ] **4v4.** Finish Last Team Standing and Elimination with eight experienced players and all three classes. Compare both halves, airborne and ground travel, encounters, outcomes, class use and spawn safety. Cover both deck faces, then both flanks. Check orientation and exits on Undertow and Overcharge. Record client frame times, network cost, corrections and accessibility issues.
- [ ] **Objectives and results.** With sound off, test theft, blocked scoring, teammate recovery, disconnect and last-tick return. Ask the carrier how to score. Verify each ending as host, guest, observer and pad player, including ties, sudden death, timeout, capture limit, elimination and team departure. Try bots and online play, guest exit, replay and lobby return.

## 5. Finish

- [ ] Review failed runs and retests, prioritize reproducible issues and review older-client version rejection and attach redacted diagnostics to the [release record](../release.md#remaining-checks). Review the original acceptance criteria below against the evidence. Record the release decision here. Once all checks pass, close this ticket, remove it from the [active list](../../overnight/open.md) and run `.\.scratch\overnight\audit.ps1` from the repository root.

## Session notes

| UTC and build | Check and setup | Observed result | Evidence or retest |
| --- | --- | --- | --- |
| | | | |

## Comments

The records below preserve earlier findings and dependency history. No field result was inferred from a local test. Controller work remains on hold under [ADR 0002](../../../docs/adr/0002-private-team-trial.md).


<details>
<summary>Original criteria and evidence from 45 records</summary>

- fps-audit · [06](../../fps-audit/issues/06-stall.md), [10](../../fps-audit/issues/10-melee.md), [13](../../fps-audit/issues/13-objective.md), [14](../../fps-audit/issues/14-pursuit.md), [15](../../fps-audit/issues/15-bots.md), [16](../../fps-audit/issues/16-results.md), [18](../../fps-audit/issues/18-voice.md), [19](../../fps-audit/issues/19-devices.md), [20](../../fps-audit/issues/20-class-copy.md), [22](../../fps-audit/issues/22-room.md), [23](../../fps-audit/issues/23-feedback.md)
- design-feel · [01](../../design-feel/issues/01-mouse.md), [07](../../design-feel/issues/07-first-flight.md), [08](../../design-feel/issues/08-hud.md), [10](../../design-feel/issues/10-audio.md), [11](../../design-feel/issues/11-finish.md)
- private-playtest · [07](07-fly-the-course-with-a-controller.md), [10](10-join-a-private-session-across-networks.md), [14](14-prove-unarmed-pursuit-with-friends.md), [24](24-trade-rogue-mobility-for-blinding-smoke.md), [25](25-freeze-and-release-a-moving-opponent.md), [31](31-exercise-all-six-equipment-roles-online.md), [40](40-read-class-motion-and-audio-in-pursuit.md), [42](42-validate-an-experienced-4v4-session.md)
- webrtc-playtest · [01](../../webrtc-playtest/issues/01-relay.md)
- Locally verified private tickets · [15](15-run-a-private-team-sandbox.md), [16](16-choose-a-class-and-recognise-opponents.md), [17](17-resolve-opposing-player-contact.md), [18](18-play-a-close-boost-encounter.md), [19](19-recover-during-a-moving-engagement.md), [20](20-play-the-hacker-loadout.md), [21](21-play-the-operator-loadout.md), [22](22-play-the-rogue-loadout.md), [23](23-redirect-the-rogue-through-a-chase.md), [27](27-commit-to-a-route-with-armor-overcharge.md), [29](29-trial-the-second-operator-ability.md), [30](30-resolve-simultaneous-class-effects.md), [32](32-spend-shared-respawns-exactly-once.md), [33](33-finish-timed-team-matches-fairly.md), [34](34-play-round-based-elimination.md), [35](35-switch-class-between-lives-or-rounds.md), [36](36-maintain-match-state-across-departures.md), [38](38-configure-a-private-rematch.md), [41](41-adjust-comfort-and-feedback.md), [44](44-prepare-a-private-release-candidate.md)

</details>
