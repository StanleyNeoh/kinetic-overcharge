# 09 · Make team smoke costs explicit

Status: ready-for-agent
Claimed by: Codex
Resolution: Open

P1 · Measured risk

## Evidence and player impact

A friendly pilot five metres from a full-charge Rogue received 60 blind ticks with friendly fire off. Only the owner is exempt. The full cloud has a 20 m radius and lasts 11 seconds, refreshing blindness inside. Smoke consumes every remaining dash charge. The class preview describes only the decoy.

[Evidence](../frames/rogue.png) · [team_combat.gd:910](../../../game/team_combat.gd#L910) · [team_combat.gd:1130](../../../game/team_combat.gd#L1130) · [team_view.gd:402](../../../game/team_view.gd#L402) · [hangar.gd:23](../../../game/hangar.gd#L23)

## Proposed change

Show shared charges and the intended cloud footprint. Evaluate retaining occlusion with lighter friendly haze and a team-colored boundary. Make team cost clear before deployment and communicate owner immunity.

## Acceptance test

Compare visibility from inside, outside and across cover for owner, ally and enemy at one to three charges. Check objective readability, last-second dash availability and chained smoke on a flag.

## Comments

2026-12-17 — Rogue preview names shared charge consumption and immunity for the owner only. Cloud visibility and friendly haze remain unchanged and need team playtesting.

2026-12-18 · smoke_cost covers 1–3 charges, cover, visibility and spent movement. follow_vision checks inherited obscuration. Flag readability in chained smoke still needs players. See [follow-up evidence](../../overnight/followup.md).
