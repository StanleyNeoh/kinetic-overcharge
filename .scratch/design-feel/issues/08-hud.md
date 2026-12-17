# 08 · Reduce reading during combat

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

At 960×540 the six-row key legend, loadout, radar, two life panels, match labels and bottom gauges compete for attention. Tab and boost appear twice. The default legend occupies 216×119 physical pixels. H hides it, but help starts true. Minimal HUD also removes speed and the weapon model.

[Reference frame](../frames/bot.png) · [hud.gd:11](../../../game/hud.gd#L11) · [hud.gd:90](../../../game/hud.gd#L90) · [hud.gd:312](../../../game/hud.gd#L312) · [team_view.gd:388](../../../game/team_view.gd#L388)

## Proposed change

Keep a standard HUD with speed, weapon, HP, ammo and objective. Fade learned prompts after successful use and persist the manual hint preference. Offer independent HUD scale and weapon visibility. Keep threats close to the reticle without covering the target.

## Acceptance check

Check normal, reduced and minimal displays at 960×540, 1280×720 and ultrawide. Use long remaps and a live missile warning. Have players identify target, health, ammo and objective during a strafe without opening the roster.

## Comments
