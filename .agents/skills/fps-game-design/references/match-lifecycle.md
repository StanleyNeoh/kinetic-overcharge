# Match lifecycle

Trace one session from room to rematch. For each transition identify the authoritative event, local presentation, allowed input, exit and state carried forward. Include only phases that serve the mode.

| Phase | Player promise | Boundary to test |
|---|---|---|
| Loading and briefing | Show map, goal and team while waiting | Late load or canceled join |
| Warm-up and countdown | Explain whether damage and score count | Held fire, movement and stale warm-up projectiles at start |
| Active round | Keep objective and remaining time authoritative | Open menu locally and online |
| Overtime or break | Show trigger, applicable rule and next start | Last-tick score, player departure |
| Results | Freeze the decisive score and explain the outcome | Delayed event, repeated end notification |
| Rematch | Keep the group and valid choices together | Change map, switch class, one player exits |

A solo pause can freeze simulation. A live online menu must communicate continuing play and suppress unintended local commands. Cancel held actions safely when focus changes. Confirm that match input resumes without a stray shot, jump or camera snap.

At results, put outcome and cause above personal stats. Offer the most likely next action first. Run consecutive matches and compare team assignment, timers, scores, projectiles, audio loops, camera target, chat focus and stale winner banners.
