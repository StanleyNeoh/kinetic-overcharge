# 16 · Turn the scoreboard into a usable end-of-match flow

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Rendered and source

## Evidence and player impact

The outcome screen leaves the world and combat hints active. Tab / Rematch leads to the mixed rules and comfort panel. A guest sees the same hint even though only the manager can start. A tie or sudden death lacks a concise explanation of the deciding rule. The roster tracks K/D with little evidence of objective contribution.

[Evidence](../frames/rematch.png) · [hud.gd:585](../../../game/hud.gd#L585) · [flight_panel.gd:171](../../../game/flight_panel.gd#L171) · [team_match.gd:304](../../../game/team_match.gd#L304)

## Proposed change

Lead with Victory, Defeat or Draw from the viewer's side, result reason and final score. Give spectators neutral copy. Add captures, returns or lives spent where relevant. Keep a compact roster and role-appropriate next action. Preserve room membership.

## Acceptance test

Test every end condition as host, guest, pad player and observer. The host can replay, a guest sees what they can do, and a spectator can return. Verify ties, bot room, online session and a guest leaving after results.

## Comments

2026-12-17 — The HUD shows the viewer outcome, final score and reason. Results retain the completed mode and score while the host edits the next match. Spectators get neutral results. The six-match series and rematch tests passed locally. Guest, observer and native layout acceptance remain.

2026-12-18 — Opening the roster after a match now leads with the completed score, viewer outcome and ending reason. The compact roster shows each carrier's captures in CTF alongside kills and deaths. Rematch receives focus for an eligible host. Guests can change class, observers see a neutral outcome and the manager can return everyone to the lobby. Options expand separately. Capture credit follows the authoritative scoring event and resets on a fresh match.

[round_results.gd](../../../game/tests/round_results.gd) went from six failures in build/overnight/round_results.F5d4YfmL to 54 checks passing in round_results.lPARDVXr. The test covers capture limit, changing the next mode, role-specific controls, sudden death, simultaneous loss of last lives and returning to the same lobby. Standalone rematch (60 checks) and six-game series also passed in round_results.M0WPcWVg. Guest and observer cases exercise local presentation with simulated roles. Keep open for a connected guest leaving after results, physical pad navigation, native layout and live observer checks.

2026-12-18 — [peer_rematch.gd](../../../game/tests/peer_rematch.gd) added two connected gameplay scenes with a lossless in-memory transport. Guest victory hid the host action, the authority rejected a direct start request, and guest departure preserved the host result. See build/overnight/peer_rematch.0J6CqW82/run.log. Native layout, physical pad and live observer checks remain open.

2026-12-18 · round_results passed 54 checks. Five host replays, guest denial and disconnect passed via RPC. Physical pad and full observer combinations remain open. See [follow-up evidence](../../overnight/followup.md).

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Five scripted rematches with class changes passed in the rendered Windows pack. Host and guest also agreed on pending-return wins, a draw and expiry on a death tick. Physical pad and remote participants remain open.

- 2026-12-18. Three [rendered ENet runs](../../overnight/windows-acceptance.md#sheltered-returns) passed at 1280×720, with host, guest and spectator views. Verified elimination, sudden death, timed draw, three flag captures with individual credit, guest departure after results, confirmed lobby return, reconnect and Team left after reservation expiry. Physical controller navigation and human online play remain open.
