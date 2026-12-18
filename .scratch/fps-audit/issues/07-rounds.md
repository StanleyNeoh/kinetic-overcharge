# 07 · Define round-start resource parity

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P1 · Measured risk

## Evidence and player impact

After the five-second Elimination break a Rogue started with zero smoke charges, a vented Operator had 1798 cooldown and 238 recovery ticks left, and a used beacon slot still had 898 ticks left in another case. Old projectiles and deployables clear. These are different reset rules from a new match.

[Evidence](../measurements.txt) · [team_match.gd:264](../../../game/team_match.gd#L264) · [team_match.gd:333](../../../game/team_match.gd#L333) · [team_combat.gd:135](../../../game/team_combat.gd#L135) · [team_combat.gd:154](../../../game/team_combat.gd#L154)

## Proposed change

Choose a round economy. For equal openings, reset per-round resources, regeneration locks and charges together. If carry-over is intended, show resources and countdown behavior during the break and block class switching as a way to bypass costs.

## Acceptance test

Spend every ability before a round ends. Check the next spawn after win, loss, tie, class change and reconnect. Compare against a documented reset table. Repeat through a first-to-five series.

## Comments

2026-12-17 — Equal round openings chosen. Elimination now calls the same resource reset as match start. LTS and flag lives retain ordinary respawn costs. Win, loss and tie with class change took team_rules from 18 failures to 459 checks passing. A disconnected round boundary remains to check.

2026-12-18 — Verified first-to-five Elimination with four reconnects using the saved seat, alternating between tick 150 of the break and the first tick after the new round. The host retained the queued class and seat and kept a pilot reconnecting during the break frozen. The delayed spawn restored full resources when the pilot returned. The regression exercises the authoritative leave/join path with a fresh peer ID. Transport is covered separately by the network playtest.

| Resource | Elimination round start, including a replay | Ordinary LTS or CTF return |
|---|---|---|
| HP, ammo, movement, guard, active armor, reload, temporary effects | Fresh spawn with queued class | Fresh spawn with queued class |
| Smoke and dash, beacon stock | Three charges, all slots ready | Remaining charges and recharge timers persist |
| Missile cooldown, vent recovery and armor cooldown | Cleared | Remaining timers persist |
| Clouds, beacons, missiles, waves, team sightings | Cleared | Match continues |
| Kills, deaths and series score | Retained until rematch | Retained until rematch |

See [round_results.gd](../../../game/tests/round_results.gd) and [team_rules.gd](../../../game/tests/team_rules.gd) round_resources. The new isolated test passed 54 checks in build/overnight/round_results.lPARDVXr/run.log. This closes the authoritative reset scope.
