# 17 · Keep the observer grounded in the right pilot

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P2 · Source review

## Evidence and player impact

Team death cycles living teammates, an appropriate restriction. The return timer replaces the following label, slot numbers replace names, and the bottom still reports the dead pilot. The no-teammate case can leave a stationary camera with little explanation.

[Evidence](../frames/respawn.png) · [team_view.gd:644](../../../game/team_view.gd#L644) · [hud.gd:55](../../../game/hud.gd#L55) · [hud.gd:589](../../../game/hud.gd#L589)

## Proposed change

Show Following plus callsign, class, team and return time together. Hide irrelevant local resources. Show a waiting or round-over state for no available target. Distinguish a voluntary spectator from an eliminated player.

## Acceptance test

Cycle across two allies, lose one to a disconnect, lose both, then respawn. Check legal visibility through smoke, held zoom, restored yaw, focus and no leaked enemy-only cues.

## Comments
