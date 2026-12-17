# 16 · Turn the scoreboard into a usable end-of-match flow

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Rendered and source

## Evidence and player impact

The outcome screen leaves the world and combat hints active. Tab / Rematch leads to the mixed rules and comfort panel. A guest sees the same hint even though only the manager can start. A tie or sudden death lacks a concise explanation of the deciding rule. The roster tracks K/D with little evidence of objective contribution.

[Evidence](../frames/rematch.png) · [hud.gd:585](../../../game/hud.gd#L585) · [flight_panel.gd:171](../../../game/flight_panel.gd#L171) · [team_match.gd:304](../../../game/team_match.gd#L304)

## Proposed change

Lead with Victory, Defeat or Draw from the viewer's side, result reason and final score. Give spectators neutral copy. Add captures, returns or lives spent where relevant. Keep a compact roster and role-appropriate next action. Preserve room membership.

## Acceptance test

Test every end condition as host, guest, pad player and observer. The host can replay, a guest sees what they can do, and a spectator can return. Verify ties, bot room, online session and a guest leaving after results.

## Comments
