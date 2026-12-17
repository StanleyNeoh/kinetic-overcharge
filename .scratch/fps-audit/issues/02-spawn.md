# 02 · Remove immediate lethal sightlines at team spawns

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P0 · Measured

## Evidence and player impact

Controlled Rogue aim at the opposing spawn killed a full-health target on tick one in both directions on all ten team maps. Sampled eye-height rays were open across all 16 pairs per map. Fixed spawn coordinates repeat on respawn. A predictable angle rewards pre-aim and punishes loading or choosing a class.

[Evidence](../probes/balance.gd) · [team_match.gd:128](../../../game/team_match.gd#L128) · [team_combat.gd:548](../../../game/team_combat.gd#L548)

## Proposed change

Give each team at least two covered exits and map-specific safe starts. Score respawns by exposure, recent deaths, hostile travel time and teammate proximity. If using protection, indicate its expiry and cancel it on offensive action. Keep flag bases reachable.

## Acceptance test

Re-run the two actual lethal shots and all lane rays per arena. Verify no first-tick kill and no immobile spawn trap in 1v1 or 4v4. Compare time to first cover, center and objective from both teams with Boost and grapple.

## Comments
