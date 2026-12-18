# 08 · Reduce reading during combat

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

## Player impact and evidence

At 960×540 the six-row key legend, loadout, radar, two life panels, match labels and bottom gauges compete for attention. Tab and boost appear twice. The default legend occupies 216×119 physical pixels. H hides it, but help starts true. Minimal HUD also removes speed and the weapon model.

[Reference frame](../frames/bot.png) · [hud.gd:11](../../../game/hud.gd#L11) · [hud.gd:90](../../../game/hud.gd#L90) · [hud.gd:312](../../../game/hud.gd#L312) · [team_view.gd:388](../../../game/team_view.gd#L388)

## Proposed change

Keep a standard HUD with speed, weapon, HP, ammo and objective. Fade learned prompts after successful use and persist the manual hint preference. Offer independent HUD scale and weapon visibility. Keep threats close to the reticle without covering the target.

## Acceptance check

Check normal, reduced and minimal displays at 960×540, 1280×720 and ultrawide. Use long remaps and a live missile warning. Have players identify target, health, ammo and objective during a strafe without opening the roster.

## Comments

2026-12-18 · Rendered standard, reduced and minimal views including ultrawide. Pilot target identification during strafe still requires a trial. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — game/tests/hud_accessibility.gd recorded 36 failures in build/overnight/hud_accessibility.7WP2F9rN and build/followup/hud.y2ASit7g including repeated collisions between long key names, ability readiness, boost cost, control labels and a clipped beacon prompt. Measured the binding widths and allowed more panel space where needed. JEj1Ezqr found an ally name in the widened legend. Names under that legend now stay hidden. The first three rendered passes then caught a lock and incoming missile warning covering the Operator’s name in all display modes. The HUD now tries the center, right and left above the crosshair to keep the warning clear of pilots and nameplates.

Final headless EVeiAMzZ passed. With master audio muted and a real Operator lock and missile in flight, Xvfb runs build/followup/hud-960x540.zM5g7JVa, hud-1280x720.oBt7rTJg and hud-1920x810.qkSyaCdt each passed all eight captures including standard, reduced and minimal. Regressions death_recap.JMg0R5Na, team_rules.GOfNUArT, lobby_stakes.RLMs4KLD, first_flight.g5ZJpXcG and practice_route.nsCP2qWE passed. The frames hold each match state still. Identification during a live strafe needs players.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The Windows HUD fixture passed at 960x540, 1280x720, 1680x720 and 1920x1080. Minimal and reduced captures retained objective, HP, ammo, speed and missile warning. Live strafe identification remains open.
