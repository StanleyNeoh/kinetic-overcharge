# 17 · Keep the observer grounded in the right pilot

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P2 · Source review

## Evidence and player impact

Team death cycles living teammates, an appropriate restriction. The return timer replaces the following label, slot numbers replace names, and the bottom still reports the dead pilot. The no-teammate case can leave a stationary camera with little explanation.

[Evidence](../frames/respawn.png) · [team_view.gd:644](../../../game/team_view.gd#L644) · [hud.gd:55](../../../game/hud.gd#L55) · [hud.gd:589](../../../game/hud.gd#L589)

## Proposed change

Show Following plus callsign, class, team and return time together. Hide irrelevant local resources. Show a waiting or round-over state for no available target. Distinguish a voluntary spectator from an eliminated player.

## Acceptance test

Cycle across two allies, lose one to a disconnect, lose both, then respawn. Check legal visibility through smoke, held zoom, restored yaw, focus and no leaked enemy-only cues.

## Comments

2026-12-17 — The return timer now coexists with the ally name, class and cycle control. roles.BBMfxXTm checks two allies leaving, no enemy fallback and clearing the text on return. Remote smoke, camera movement and zoom still need review.

2026-12-18 · follow_vision catches stale dead-pilot fog. The server supplies eligible ally visibility, switching to a blinded ally hides the enemy and clears scope. Respawn resets yaw and fog. roles covers both disconnects and empty follow state. See [follow-up evidence](../../overnight/followup.md).
