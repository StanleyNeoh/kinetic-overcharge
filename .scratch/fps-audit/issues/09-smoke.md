# 09 · Make team smoke costs explicit

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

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

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). smoke_cost and follow_vision passed on Windows. Team visibility under chained smoke on a flag still needs players.

- 2026-12-18. The [flag smoke test](../../overnight/flag_smoke.gd) passed at 960×540 and 1680×720. Two Rogues spent their last charges 61 ticks apart at the home flag. The first owner stayed clear until the opposing cloud overlapped. Dash failed immediately after smoke and succeeded on the first recharged charge. In both HUD modes the carrier saw “Recover yours first” through the haze. Returning the flag restored “Return to base” and the radar ring before scoring. The first fixture stood on the inclusive four-metre scoring boundary and scored immediately. Five metres separates return and capture. Together with smoke_cost and follow_vision this completes the visibility and resource checks. Human hazard recognition at speed remains in [private 24](../../private-playtest/issues/24-trade-rogue-mobility-for-blinding-smoke.md).
