# Field evidence sheet

Use this worksheet with [final playtest #45](issues/45-final-playtest.md). Copy the tables per session. Keep failures and mark untested rows as pending. Use the [build hashes](release.md#build-identity) and record UTC time, platform, GPU, resolution, refresh rate, settings, devices and network type. Use pilot letters. Omit addresses, names, room codes, credentials and profile paths.

## Separate networks

Use the [two-player record](trial.md) for connection and Pursuit checks. During Pursuit, hold contact, separate, catch again and swap. Ask each pilot independently who is chasing and what the count means. Repeat on both input devices when available.

For recovery, record cancel during join, late success, copying before readiness, host loss, reconnect and leaving at results. Check focus, class, team and unique seat after recovery. The optional [relay diagnostic](relay.gd) reports candidate types for one configured endpoint per run (argument 0 or 1). Use it only with authorized services. For TURN, record a separate authorized relay-only test with movement received in both directions. Retain only candidate types and transport in the connection evidence.

## First flight and physical devices

| Pilot | Fresh profile | Seconds to airborne | Seconds to landing | Help needed | First confusing prompt |
| --- | --- | --- | --- | --- | --- |
| A | | | | | |
| B | | | | | |
| C | | | | | |
| D | | | | | |
| E | | | | | |

Count unaided landings within 60 seconds. The target is four of five. Before coaching, ask what spends dashes, who takes amplified damage and when armor is risky. Compare the preview and default class after restarting.

| Check | Observed result and evidence | Ticket |
| --- | --- | --- |
| Fixed mouse distance at 960, 1280 and 1920 widths, windowed and fullscreen, each zoom. Record yaw and percent difference against 1% tolerance. | | Design 01 |
| Identify target, HP, ammunition and objective while strafing with a missile warning. Try all HUD levels at 960×540, 1280×720 and ultrawide with long bindings. | | Design 08 |
| Compare headphones and speakers in wind with voice. Identify glancing and backwards movement, boost, glide, landing, missile, burn, pellets and protected hits. Repeat muted and with reduced flash. Check each mixer mute, master zero and mic monitoring. | | Design 10, FPS 23, private 40 |
| Check permission denial, focus loss, channel change and spectator isolation. Compare muted and unmuted listeners after the speaker reconnects. | | FPS 18 |
| When controller work resumes, complete join, name, settings, lap, class change and rematch. Swap devices at each step, check reconnect, focus versus selection in grayscale, hints and held actions. | | Private 07, FPS 19, design 11 |

## Experienced matches

Complete Last Team Standing and Elimination with eight experienced players and all three classes. Play both sides and compare halves. Record a row per encounter, including unsuccessful attempts.

| Mode, map, side, class, equipment | Route, air and ground time | Contact distance and duration | Warning before hit | Escape, reversal or death | Counterplay |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

- Test split attacks on both deck faces and then both ground flanks. Record time to orient, immediate damage, exit and travel back to play. Include Undertow and Overcharge.
- Try all six equipment roles. On ko-28, compare timed and held guard, close and charged shotgun spread, beacon recall and destruction, and shooting down a visible Blink Arrow before teleport. Check smoke boundaries and hazard visibility at speed. Compare melee warnings on stationary, fast and vertical approaches. Repeat bot comparisons against people.
- Record the result, deciding rule and available actions independently as host, guest and observer. Include a tie, sudden death, guest departure, rematch and return to lobby. In a separate muted flag match, ask the blocked carrier how to score before anyone helps.
- Attach client frame times, traffic, corrections, accessibility issues and prioritized failures per mode. Link evidence in the session notes on #45. Run `./.scratch/private-playtest/audit.ps1` after updating resolutions, then review the evidence against each criterion.
