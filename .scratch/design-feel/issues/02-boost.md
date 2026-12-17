# 02 · Keep lethal boost risk visible

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

At 16 HP in Free World, Minimal HUD hides the entire boost card. The player sees 016 and IMPACT OFF. The burning alert has a special warning, but the ordinary low-health state has none. At 100 HP seven lit segments suggest seven safe presses. Six leave 4 HP and the seventh is fatal without healing. I pressed Q at 16 HP with healing delayed and confirmed 0 HP and alive=false five physics ticks later.

[Reference frame](../frames/risk.png) · [hud.gd:89](../../../game/hud.gd#L89) · [hud.gd:704](../../../game/hud.gd#L704) · [pilot.gd:90](../../../game/pilot.gd#L90) · [pilot.gd:361](../../../game/pilot.gd#L361)

## Proposed change

Keep a short BOOST LETHAL warning by health even with minimal UI. Define segments as safe uses, or show a numeric count. Distinguish fatal and free states with words and shapes. Use actual cost after armor and modifiers.

## Acceptance check

Exercise HP just above, at and below cost, including fractional costs, fire and free boost. At 100 HP and cost 16 show six safe uses. Keep the reticle clear and avoid duplicate fire alerts.

## Comments
