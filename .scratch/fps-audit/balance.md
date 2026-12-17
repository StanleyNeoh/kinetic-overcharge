# Class balance review

[Audit](spec.md) · [Combat measurements](measurements.txt) · [108 matchups](matchups.csv) · [Method](method.md)

**Fix the conditions of the fight first.** The strongest evidence for unfairness involves the simulation clock, spawn geometry and order of scoring. Changing weapon damage around those defects risks compensating for the wrong thing.

## Lethality at 100 HP

The table separates damage math from observed behavior. Ideal times run from first impact to lethal impact with every attack connecting at its earliest legal interval. They exclude reaction, wind-up, travel, reload, healing and missed shots unless stated. The right column is elapsed simulation ticks from the existing [combat harness](../../game/tests/team_rules.gd#L378) at 60 Hz. It includes input scheduling. The harness resets positions each tick at 6 m, or 3 m for the blade, with no supporting floor. Its rocket result is airborne.

| Weapon | Damage and reach | Ideal body kill | Tested body / high aim ticks |
|---|---|---|---|
| Hacker Autocannon | 25 per direct pellet, 95 m tap, 180 m spread | 4 taps in 0.75 s or one close spread after 0.8 s charge | 49 / 49 charged |
| Hacker Laser | 12 every 4 ticks, 36 m | 9 hits in 0.533 s | 41 / 11 |
| Operator Rocket | 45 ground, 90 air, 135 critical, 120 m/s | 3 grounded hits in 1 s if still grounded, 2 airborne in 0.5 s | 34 / 3 |
| Operator Flame | 6 every 6 ticks at 12 m, 15 at 24 m in armor | 17 hits in 1.6 s or 7 blue in 0.6 s | 97 / 97 base |
| Rogue Sniper | 85 body, 255 critical, 245 m | 2 hits in 0.8 s or 1 fully scoped body after 3 s | 50 / 1 uncharged |
| Rogue Katana | 55 at 4.2 m, 105 charged at 6.5 m | 2 hits in 0.3 s or one after 0.5 s charge | 20 / 20 light |

The [weapon definitions](../../game/team_combat.gd#L18) use a 3× critical multiplier where eligible. Flame and blade do not benefit from high aim. Rocket critical damage replaces the airborne multiplier. A three-round salvo can fire seven ticks apart following charge. Real burst lethality depends on knockback, splash and travel. The charged blade also launches a 55-damage wave with a struck-target exclusion.

### Movement changes every breakpoint

A pilot at full health goes to 84 HP after one ordinary Boost. That immediately crosses the 85 body-sniper and 90 airborne-rocket thresholds. At full health both would normally require another hit. A 45-damage pulse inside 9 m plus a light blade hit reaches 100. A normal flame hit can refresh a 10-second burn. Extinguishing with a Boost trades 16 HP for avoiding future ticks, with lethal risk at or below cost.

These tradeoffs could be the best part of the combat system. Give players enough information to choose. Test how often the rational response is to stay grounded and avoid flying. That outcome would work against the game's central promise.

## Hacker · control and follow-through

**Strength to keep** — Precision acquisition, destructible beacon and an exposure clock can reward positioning. Team contacts and owner-only damage amplification are different benefits. A friendly Hacker can use a teammate's coverage for Stall.

**Risk** — A three-charge beacon kit supports a 90 m scan radius, 30 s duration, 15 s replenishment per spent slot and missile disruption. Owner body amplification rises from 1.5× to 2× at five seconds and 3× at fifteen. At ideal laser cadence the body laser needs 6, 5 or 3 hits respectively. That is 0.333, 0.267 or 0.133 s from first hit. The elevated damage overlaps movement denial. A 45 HP beacon placed above or behind cover can be hard to answer even when the pilot is visible.

**Test first** — Stabilize [held fire](issues/01-cadence.md). Test [shorter movement denial](issues/06-stall.md) with damage unchanged. At 20 m a 0.5 m acquisition margin subtends roughly 1.4°, while retention allows roughly 15.2°. A stationary lock lasted ten seconds in all three passive matchups. The theoretical recovery to full speed is five seconds after release. A frozen Rogue could still fire. Do not describe this as a complete input lock. Log time immobilized, who got the kill, time to break line of sight, beacon destruction rate, repeated reacquisitions and whether teammates could help.

**Counterplay to teach** — Destroy the core, break sight, smoke the target or use eligible armor. Indicate the source and show the actual beneficiary of amplification. A 1.5× badge next to a final damage number needs clear wording.

## Operator · interception and commitment

**Strength to keep** — Manual rocket travel, remote detonation and airshot reward read differently from a guided missile. A 12-tick lock, one round and four-second cooldown give the opponent a recognizable threat.

**Risk** — Overcharge needs 30 HP and sets HP to 10 with 80% resistance. That is nominally 50 raw damage capacity while armored. Activating at 100 sacrifices half the raw damage budget. At 30 it gains 20. Reaching 1 HP can trigger vent, so this is a threshold estimate. A 45 hit takes 9 armored HP. The kit also loses healing, gains immunity to some control, doubles flame reach and raises direct flame output from 60 to 150 HP/s. The display should explain why the player would accept the trade and how to exit. Vent adds four seconds of recovery and 30 seconds of cooldown.

**Test first** — Compare manual rockets, salvo and lock-on against evasive pilots at 15/35/75 m with and without enemy beacons. Test armor at 30/50/100 HP, including activation mid-Stall and holding empty fuel. Record survival after vent, accidental early cancellation and whether the stronger flame creates useful choices. Check [shield exceptions](issues/08-shield.md) before changing missile damage.

## Rogue · precision and escape

**Strength to keep** — Switching from long sightlines to timed blocks, dash and a committed slash fits the movement loop. Smoke competes with mobility through a shared charge pool.

**Risk** — An uncharged hit can instantly end a 100 HP duel on a headshot or a recently boosted duel on body. Team spawns are about 192 m apart. Rogue has the reach to hit immediately, while laser and charged cannon cannot reach those positions. At 120 m/s an ordinary rocket needs about 1.6 s to cover the same distance. The spawn test used perfect aim in the combat simulation. It does not measure human accuracy or client load time.

**Test first** — Fix exposure, then compare the baseline against a variant requiring a visible brief commitment to earn lethal long-range damage. Track shots from cover, first deaths before movement and escape after misses. Only revisit damage if protected exits still leave too little response time. Test full smoke in a crowded team, including a friendly carrier. Dash deals 70 on a swept hit and shares charges with smoke. Spending three charges creates an 11 s cloud and costs nine seconds of sequential recharge to refill from empty.

## Shared mechanics and compositions

- Compare the [universal melee](issues/10-melee.md) against blade and flame at 2–6 m. Treat grappling execution as a real cost. Preserve strong earned finishes.
- Test two Hackers alternating Stall, two Rogues covering a flag, and Operator pairs chaining salvo and flame. Measure objective progress and denied movement alongside eliminations. Adopt class limits only if stacking defeats viable counters.
- Test the [Elimination economy](issues/07-rounds.md) with players swapping classes. A fresh body, emptied smoke and nearly full armor cooldown produce materially different openings.
- Verify friendly smoke and selective shield coverage with real teammates before labeling either policy a defect.

## What the bots showed

Normal difficulty, ten maps per cell. Rows are Volt. Columns are Ember. Values count Volt wins out of ten in a 30-second, zero-respawn test.

| Volt vs Ember | Hacker | Operator | Rogue |
|---|---:|---:|---:|
| Hacker | 0 | 9 | 9 |
| Operator | 0 | 8 | 0 |
| Rogue | 8 | 9 | 8 |

All 90 Normal runs resolved. Volt won 51 and Ember 39. All nine Normal Overcharge runs favored Ember. Eight other arenas returned the same nine-cell outcome pattern as each other. Orbit differed. On Overcharge Easy hit the harness limit nine times, while Hard had six Volt wins, two Ember wins and one timeout. A timeout here means the probe stopped.

The [bot logic](../../game/practice_bot.gd#L42) uses fixed identifiers, reaction delays, drift and a preferred spacing near 13 m. It does not rotate slots. The pairing order fixes team, player ID and first spawn together. Repetition confirms deterministic reproduction only. These counts cannot support class tier lists or human win-rate estimates.

## Human balance gate

1. Recruit players across movement experience and input type. Start with all three cross-class pairings and mirrors. Rotate both people through both kits and sides. Swap host as a separate factor. Use open, covered and vertical routes with the same rules.
2. Run close starts, long sightings and evasive approaches separately. Repeat at full HP and after one Boost. Record opening distance, first effective action, time to lethal hit, incoming cue to first possible response, seconds unable to move, cause, remaining HP and whether the player could explain the loss.
3. Follow with 2v2 and 4v4 CTF, LTS and Elimination. Track objective contributions per active minute, resource use, carrier escapes, first deaths, class swaps and repeat eliminations near spawn. Split results by mode, map, skill and party. Keep participant-level paired results so repeated matches by one expert do not masquerade as independent evidence.
4. Treat repeated one-sided outcomes across swapped sides and players as investigation triggers. Report sample counts and uncertainty. Review the encounters before choosing a change. Test one parameter at a time against baseline and check that better survival has not erased the class identity. No proposed numeric tuning here has been human-validated.
