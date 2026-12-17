# 05 · Give death and match results exclusive screen space

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Measured

## Evidence and player impact

A real sniper critical produced −155 HP, an active LETHAL Boost panel, ground speed, reticle and a full key legend. On the second match ELIMINATION FRONT / LEVEL −255 covered Ember wins. A separate forced death covered RETURN and generated a −0 direction. A player cannot read what happened.

[Evidence](../frames/sniped_late.png) · [hud.gd:85](../../../game/hud.gd#L85) · [hud.gd:585](../../../game/hud.gd#L585) · [hud.gd:760](../../../game/hud.gd#L760) · [team_combat.gd:397](../../../game/team_combat.gd#L397)

## Proposed change

Replace live HUD with a brief recap using authoritative source, ability, cause and next action. Clamp displayed HP at zero, distinguish overkill, self-Boost and boundary, suppress invented directions. Reserve the center for outcome and the return timer. Keep match state readable under reduced effects.

## Acceptance test

Capture front, rear, self, burn, impact-related and boundary deaths at 540p and 720p. Overlay a scoreboard and incoming alert. No negative HP, invalid action hint, −0 label, overlap or hidden winner. Test small and large text.

## Comments
