# 03 · Resolve simultaneous flag touches symmetrically

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P0 · Measured

## Evidence and player impact

A carrier returned home as the opponent touched the carrier's home flag in the same tick. With team 0 carrying, score became [1,0]. Swapping roles with the same geometry gave [0,0]. The player loop mutates flag ownership before later players check eligibility.

[Evidence](../measurements.txt) · [team_match.gd:285](../../../game/team_match.gd#L285) · [team_match.gd:302](../../../game/team_match.gd#L302)

## Proposed change

Snapshot possession and eligible contacts. Choose and communicate a tie rule, such as contested pickup before capture. Resolve both teams from that snapshot and publish one outcome. Treat a same-tick death explicitly.

## Acceptance test

Run the mirrored probe with reverse join order, reconnect, both carriers on base, death and final tick. Mirroring the inputs must mirror scores, possession and result. Verify the same event sequence on both clients.

## Comments

2026-12-17 — Linux baseline 20261217T180605Z-379520 reproduced [1, 0] for Volt and [0, 0] for Ember in the mirrored contest. Resolve deaths first, then pickups, then captures. A simultaneous steal denies the capture. Teammates who touch a free flag together use stable slot order.

2026-12-17 — Implemented phased returns, pickups and captures in game/team_match.gd. New contested_flags regression mirrored roles before and after reconnect with reversed iteration order, compared both state_for snapshots, exercised both held at timeout, death on final tick and simultaneous teammate pickups. Team rules went from 438 checks with 7 failures (build/overnight/team_rules.Z4AzazQY) to 438 passing (build/overnight/team_rules.I4EWSHuB). Leave open for actual client event sequence and network verification.

2026-12-18 — [peer_rematch.gd](../../../game/tests/peer_rematch.gd) connected two gameplay scenes using SceneMultiplayer over a lossless in-memory packet pair. In both directions both scenes reported [2,1] possession and [0,0] at the contest, then either a draw with both flags held at timeout or a last-tick death returning both flags with one capture credited to the surviving runner. All 79 checks passed in build/overnight/peer_rematch.0J6CqW82. This verifies both endpoints of the gameplay RPCs in addition to the join-order and rejoin rule fixtures. Transport loss and latency are separate field work.
