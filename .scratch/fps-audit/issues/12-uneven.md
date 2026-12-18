# 12 · Preview the actual stakes before launch

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P1 · Rendered and rules

## Evidence and player impact

A 1v3 LTS lobby launches with six lives against eighteen. Launch silently disables auto balance to preserve assignments. The rules panel says 4 vs 4 for capacity, while Level says You for the human. Intentional asymmetric customs are useful, but the health of the contest is unclear.

[Evidence](../frames/uneven.png) · [main.gd:1551](../../../game/main.gd#L1551) · [team_match.gd:260](../../../game/team_match.gd#L260) · [flight_panel.gd:210](../../../game/flight_panel.gd#L210) · [session_menu.gd:295](../../../game/session_menu.gd#L295)

## Proposed change

Show occupied seats, humans vs bots and projected life totals beside Launch. Offer Balance teams and Keep uneven. Label capacity as a limit. Expose match settings before a competitive start and summarize changes to guests.

## Acceptance test

Verify 1v1, 1v3, 2v2 and 4v4 with zero and five respawns. Preview must equal first live HUD. Keep deliberate asymmetry possible. Explain any rule reset before a return to the lobby.

## Comments

2026-12-17 — Lobby receives authoritative reserves and shows occupied teams, humans, bots, uneven assignments and projected LTS lives. Capacity is now labeled as a limit. lobby_stakes.DlJei8G2 passed all eight combinations after eight initial failures. Explicit balancing controls and remote confirmation remain open.

2026-12-18 · Eight local preview cases passed. Launch requirements are visible. Rule reset comprehension on remote return remains unverified. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — The online manager’s competitive lobby confirmation now explains that match scores reset, the room keeps its rules and changing competitive modes resets the time limit. [host_exit.gd](../../../game/tests/host_exit.gd) reproduced the missing warning in build/overnight/host_exit.zItBziwg and passed 19 checks in host_exit.rdL4Lkuj. The test verifies that returning clears kills and preserves custom settings. Launching CTF from LTS then changes a 90-second limit to 180 seconds while keeping two reserves and disabled abilities. Direct local exits are unchanged. This tests the manager’s dialog and rule changes in-process. Separate-network comprehension remains unverified.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The Windows lobby matrix and 19 host exit checks passed. The reset warning is present. Remote player understanding remains unverified.

- 2026-12-18. [Paired lobby test](../../../game/tests/peer_stakes.gd) passed 116 checks with two in-process peers using production registration and replication. For 1v1, 1v3, 2v2 and 4v4 at zero and five reserves both previews matched the first live HUD labels, including singular life counts. Both sides saw the correct human and AI counts. The uneven case stayed 1v3 with 1 vs 3 or 6 vs 18 lives. [Host exit](../../../game/tests/host_exit.gd) verifies the score reset and duration warning before confirmation. These cover the stated acceptance test. Human understanding across networks remains part of the field trial.
