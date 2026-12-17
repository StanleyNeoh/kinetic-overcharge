# 01 · Make laser output independent of render FPS

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P0 · Measured

## Evidence and player impact

Held Hacker slot 2 in a local sandbox for 600 physics ticks. Shot counts at 30/60/90/120/144/240 FPS were 111/84/85/90/90/90 including reloads. A 30 FPS player got 32% more shots than a 60 FPS player. The view resends fire every 40 ms and discards timing remainder while the host checks a four-tick cooldown.

[Evidence](../measurements.txt) · [team_view.gd:405](../../../game/team_view.gd#L405) · [main.gd:680](../../../game/main.gd#L680) · [team_combat.gd:21](../../../game/team_combat.gd#L21)

## Proposed change

Schedule sustained fire on the authoritative physics clock from held state, preserving immediate press. Follow the existing flame path. Stop on release, death, focus loss, pause, chat or weapon change. Do not bank idle shots.

## Acceptance test

Repeat the six rates as host and guest. Require at most one shot difference over 10 seconds, matching ammo, reload, first shot and no firing after release. Include frame stalls and packet loss.

## Comments
