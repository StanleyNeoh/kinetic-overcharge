# 03 · Resolve simultaneous flag touches symmetrically

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P0 · Measured

## Evidence and player impact

A carrier returned home as the opponent touched the carrier's home flag in the same tick. With team 0 carrying, score became [1,0]. Swapping roles with the same geometry gave [0,0]. The player loop mutates flag ownership before later players check eligibility.

[Evidence](../measurements.txt) · [team_match.gd:285](../../../game/team_match.gd#L285) · [team_match.gd:302](../../../game/team_match.gd#L302)

## Proposed change

Snapshot possession and eligible contacts. Choose and communicate a tie rule, such as contested pickup before capture. Resolve both teams from that snapshot and publish one outcome. Treat a same-tick death explicitly.

## Acceptance test

Run the mirrored probe with reverse join order, reconnect, both carriers on base, death and final tick. Mirroring the inputs must mirror scores, possession and result. Verify the same event sequence on both clients.

## Comments
