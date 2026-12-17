# 12 · Preview the actual stakes before launch

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Rendered and rules

## Evidence and player impact

A 1v3 LTS lobby launches with six lives against eighteen. Launch silently disables auto balance to preserve assignments. The rules panel says 4 vs 4 for capacity, while Level says You for the human. Intentional asymmetric customs are useful, but the health of the contest is unclear.

[Evidence](../frames/uneven.png) · [main.gd:1551](../../../game/main.gd#L1551) · [team_match.gd:260](../../../game/team_match.gd#L260) · [flight_panel.gd:210](../../../game/flight_panel.gd#L210) · [session_menu.gd:295](../../../game/session_menu.gd#L295)

## Proposed change

Show occupied seats, humans vs bots and projected life totals beside Launch. Offer Balance teams and Keep uneven. Label capacity as a limit. Expose match settings before a competitive start and summarize changes to guests.

## Acceptance test

Verify 1v1, 1v3, 2v2 and 4v4 with zero and five respawns. Preview must equal first live HUD. Keep deliberate asymmetry possible. Explain any rule reset before a return to the lobby.

## Comments
