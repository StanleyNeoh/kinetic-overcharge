# 05 · Give death and match results exclusive screen space

Status: ready-for-agent
Claimed by: Codex (death HUD)
Resolution: Closed

P1 · Measured

## Evidence and player impact

A real sniper critical produced −155 HP, an active LETHAL Boost panel, ground speed, reticle and a full key legend. On the second match ELIMINATION FRONT / LEVEL −255 covered Ember wins. A separate forced death covered RETURN and generated a −0 direction. A player cannot read what happened.

[Evidence](../frames/sniped_late.png) · [hud.gd:85](../../../game/hud.gd#L85) · [hud.gd:585](../../../game/hud.gd#L585) · [hud.gd:760](../../../game/hud.gd#L760) · [team_combat.gd:397](../../../game/team_combat.gd#L397)

## Proposed change

Replace live HUD with a brief recap using authoritative source, ability, cause and next action. Clamp displayed HP at zero, distinguish overkill, self-Boost and boundary, suppress invented directions. Reserve the center for outcome and the return timer. Keep match state readable under reduced effects.

## Acceptance test

Capture front, rear, self, burn, impact-related and boundary deaths at 540p and 720p. Overlay a scoreboard and incoming alert. No negative HP, invalid action hint, −0 label, overlap or hidden winner. Test small and large text.

## Comments

2026-12-17 · Codex. Headless front and rear sniper criticals reproduced −155 simulation HP and missing fatal source metadata in game/tests/death_recap.gd (build/overnight/death_recap.iJWl6bem/run.log, three failures). The host now retains private fatal source, attack, critical and overkill data until the victim's next spawn. Movement deaths use the boundary or Boost cost, with no attribution to an unrelated previous hit. Terrain impact and pilot contact are nonlethal by rule. Damage and scoring remain unchanged.

The HUD keeps match scores and replaces live controls, aim, labels and incoming feedback with the outcome, cause and available next action. The first candidate passed the sniper, self-Boost and burn cases. The boundary fixture was invalid because 500 m is still inside the 1600 m ceiling (build/overnight/death_recap.mUAC65uO/run.log). Keep open for rendered 540p and 720p checks, text scaling, live overlay interactions and remote replication.

After moving the fixture 10 m above Arena.CEILING, all 18 headless checks passed (build/overnight/death_recap.2JC39hyr/run.log). Coverage includes both shot directions, raw HP preservation, private source data, outcome priority, exact-cost Boost, boundary return, spawn reset and delayed burn.

2026-12-18 · Rendered front, rear, self, burning, boundary and roster cases at both sizes. Impact overlay and text scale combinations still need individual review. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 · Closed for local rendered acceptance. The first test counted only the three recap lines and missed two header lines. Measuring all five exposed intersecting caption backgrounds at 125%. Increased recap spacing and kept the ordinary gameplay header unchanged. Terrain landings cannot kill. A real wall collision at 200 m/s left one HP and the subsequent lethal Boost was attributed correctly. death_recap.gd passed 20 headless checks and 329 checks at each of 960×540 and 1280×720 with synthetic incoming warnings, a roster and caption sizes of 80%, 100% and 125%. The scaling is a test override. [Example](../../overnight/frames/recap-impact-boost-125.png).
