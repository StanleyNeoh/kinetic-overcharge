# 10 · Protect the close-range role of each class

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Rules and tests

## Evidence and player impact

The shared slot-3 strike deals the victim's remaining HP before mitigation within 2.5 m and a 45° half-angle. It retains reel and has 0.6 s recovery. A light Katana hit deals 55 at 4.2 m. The universal attack can displace the dedicated blade in point-blank fights.

[Evidence](../balance.md) · [team_combat.gd:405](../../../game/team_combat.gd#L405) · [team_combat.gd:625](../../../game/team_combat.gd#L625) · [tests/team_rules.gd:1003](../../../game/tests/team_rules.gd#L1003) · [tests/team_rules.gd:1029](../../../game/tests/team_rules.gd#L1029)

## Proposed change

Keep the satisfying grapple finish but compare full lethality only during an earned reel or high-speed approach against a fixed-damage unassisted strike. Show the danger on approach and teach shield timing. Preserve the blade's reach and multi-target advantage.

## Acceptance test

Test stationary, high-speed and vertical approaches against shield, guard and armor at 2.4, 2.6 and 4 m. Measure finishes per attempt and whether the defender sees a cue before death in local and delayed play.

## Comments
