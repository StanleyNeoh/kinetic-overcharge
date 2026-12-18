# 10 · Protect the close-range role of each class

Status: ready-for-agent
Claimed by: Codex (spawn)
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Rules and tests

## Evidence and player impact

The shared slot-3 strike deals the victim's remaining HP before mitigation within 2.5 m and a 45° half-angle. It retains reel and has 0.6 s recovery. A light Katana hit deals 55 at 4.2 m. The universal attack can displace the dedicated blade in point-blank fights.

[Evidence](../balance.md) · [team_combat.gd:405](../../../game/team_combat.gd#L405) · [team_combat.gd:625](../../../game/team_combat.gd#L625) · [tests/team_rules.gd:1003](../../../game/tests/team_rules.gd#L1003) · [tests/team_rules.gd:1029](../../../game/tests/team_rules.gd#L1029)

## Proposed change

Keep the satisfying grapple finish but compare full lethality only during an earned reel or high-speed approach against a fixed-damage unassisted strike. Show the danger on approach and teach shield timing. Preserve the blade's reach and multi-target advantage.

## Acceptance test

Test stationary, high-speed and vertical approaches against shield, guard and armor at 2.4, 2.6 and 4 m. Measure finishes per attempt and whether the defender sees a cue before death in local and delayed play.

## Comments

2026-12-18 — game/tests/combat_coverage.gd compared strike and light blade at 2.4, 2.6 and 4 m against open, protected, guarding and armored targets. Each approach had 12 cases. In build/overnight/objective.E4YpzI1q/run.log the strike finished 2/12 for stationary, fast horizontal, fast downward and active reel approaches. Only the open and guarding targets at 2.4 m died. Pulse Shield prevented the hit. Armor started at 10 HP and retained 8. The light blade hit through protection and guard at all three distances, finishing only the three armored targets per approach because the mitigated 55 damage still costs 11 HP. Pre-step position determines reach even during fast movement. Strike preserved the reel and set 36 ticks of recovery.

An isolated copy in build/overnight/strike.9l8ao0L0 capped unassisted strike at 55 before mitigation, retaining the full finish with projected closing speed at least 30 m/s or positive reel speed on a tether. objective.NCvoMYLX recorded 0/12 stationary finishes and 2/12 each for 60 m/s horizontal, 60 m/s downward and reel approaches. Blade outcomes were unchanged. The candidate remains experimental. Damage fixtures alone cannot establish player readability or prove that a tether unrelated to the target should earn a finish. Live combat was unchanged. Defender cue timing during real movement and delayed peer play remains open.

2026-12-18 · [Delayed strike probe](../../overnight/strike_delay.gd) passed 18 checks after waiting for the spawn loadout before selecting the tool. At 2.4 m the host resolved a lethal strike on tick one. With three ticks of delay in each direction the stationary victim received the burst and death together on tick four. At 60 m/s approach speed both arrived on tick six. Both speeds missed at 2.6 and 4 m based on pre-step range. The strike event supplies no advance warning in these cases. No damage or windup change pending player feedback.

2026-12-18 — [Delayed duels](../../../game/tests/delayed_duels.gd) passed 541 checks in build/overnight/delayed_duels.HN9h3BpQ using isolated Godot 4.8 headless scenes at 60 fixed FPS and in-memory packets delayed three physics ticks each way. The first run (delayed_duels.A7mQnQ1q) caught a fixture error. Respawn retains Operator cooldown, so independent trials now reset round resources and verify armor activated via the guest command. No live rules changed.

Three flight steps led into each host attack with zero, 60 m/s horizontal or 60 m/s downward relative speed. At 2.4, 2.6 and 4 m against open, guarding, Boosting and armored guests, each approach produced 2/12 strike finishes (open and facing guard at 2.4 m) and 3/12 light blade finishes (armor at each distance). Guard stopped neither. Every lethal burst reached the guest in the death snapshot, four to six ticks after input. This measures receipt of game state. Seeing an approach beforehand and reacting to it still needs a rendered player test.

At 2.4 m the guest needed eight ticks of lead for Boost to execute on the host attack tick, including movement playout. Strike left 84 HP and light blade left 29. One tick later, strike killed the guest in all three approaches. Boosting away one tick earlier opened the gap to 2.7 m, outside strike reach while the blade still landed. An active shield works against strike, but waiting for its burst is too late.

With the guest attacking at 60 m/s, both commands resolved on tick six after five metres of movement. Starting host-side gaps of 2.4 and 4 m led to overshoots. Both attacks connected from 5.4 and 6.4 m. At 8.4 m only the blade reached the remaining 3.4 m. These are authoritative positions with contact damage disabled to isolate weapon behavior. They do not measure the predicted view, real network jitter or display latency.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The Windows delayed_duels fixture passed 541 checks. Timing of a warning a human can act on still needs live opponents.
