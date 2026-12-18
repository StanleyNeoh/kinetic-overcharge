# Paired controls on Linux

On 2026-12-17 the [campaign](campaign.md) ran with Godot 4.8.stable.official.6b1d9928d, revision `3afbf841a2e044c1b84fa08c98cbaa20484a7d78` and working source SHA-256 `a34b33481d31c76c59456c5b4249cd972190a452c3f2cad44fffbccc11c0e674`. See `build/overnight/campaign/{verify05,symmetry}/` for manifests, full hashes and input traces. All committed input files matched their digests. Hash prefixes below identify the records.

## Interrupted control

Hacker against Rogue, Overcharge, normal, 100 HP, Last Team Standing, no reserve, 600 ticks. The leg limit stopped after side one of the first pair. Resuming retained that attempt, reran both sides and finished with exactly two pairs, four no-contact timeouts and zero invalid attempts. Verification repeated the first pair with matching input, trajectory, events and counters. All three first-side attempts matched. Changing the seed changed the inputs and trajectories.

| Seed | Hacker on | Trajectory | Input |
|---|---|---|---|
| 1 | Volt | c8d3c94d0b7d | 23a4fc2e8664 |
| 1 | Ember | c726cf9a9eb9 | 5e2019bc2c13 |
| 2 | Volt | 46e507ac1a39 | 5e2cb6f9b282 |
| 2 | Ember | e35831303b20 | 5b4198aba5e9 |

## Side, identity and slot controls

Seed 1, same settings, 1,800 ticks. Each row held across all three same-role and three mixed pairings. A and B identify controllers in manifest order. A is the first role in each pair. Contact is the first tick with a retained target for each controller.

| Lateral slots | A on | Contact A / B | Trajectory | Input |
|---|---|---|---|---|
| Default | Volt | 1781 / 1780 | c9da991e4a7c | 8500dd753822 |
| Default | Ember | 1787 / 1792 | c04888297fa3 | 7fbc5d4223fc |
| Reversed | Volt | 1793 / 1792 | 9ec11c8261d2 | 2c7d996cd7c0 |
| Reversed | Ember | 1787 / 1792 | 7843f9a9dc1e | 8d7cf8c84ecb |

All 12 peer-ID reversals and 12 join-order reversals matched their default inputs and trajectories exactly. The 48 legs produced four distinct trajectories. All reached the harness ceiling after contact. No draw or win was awarded. Operator lock indicators differed by side, with 10 and 14 eligible ticks in the default Operator mirror versus 3 and 2 after switching sides. No ability request or shot followed.

The first contact shifted seven ticks later on the default mirror and five ticks earlier with reversed slots. Physical side and approach lane still matter. This sample cannot isolate collision geometry from floating-point divergence on the route. The earliest contact leaves 21 ticks including that tick, below the normal reaction threshold of 52. First-shot symmetry and combat balance need longer or closer battles.

## Hub flank candidate

Run `hub` used source SHA-256 `d024d7f27b81fd5652f2f4cc797baa0d59c62245405ea585cc70597fc8df6721` with the default positions and otherwise identical inputs to the six default pairs above. Bots without a target approached the ring from a flank. The initial contact moved from tick 1780 or 1787 to 520, a gain of at least 21 simulated seconds. Both directions produced A contact at 521 and B contact at 520. The first shot times and results below apply in both directions. Traces identify each leg with A on Volt then Ember.

| Roles A / B | First shots A / B | Winner | End tick | Trajectories |
|---|---|---|---|---|
| Hacker / Hacker | 620 / 619 | A | 620 | dd8072ad / f5539d51 |
| Hacker / Operator | 620 / 589 | A | 620 | 68ed2a52 / 73bddabb |
| Hacker / Rogue | 620 / 589 | A | 620 | 68ed2a52 / 73bddabb |
| Operator / Operator | 589 / 589 | A | 748 | d76fff50 / 4693bf42 |
| Operator / Rogue | 589 / 589 | B | 988 | 7a135853 / 75e877ff |
| Rogue / Rogue | 589 / 589 | Timeout | 1800 | fe9dbfe2 / a3ac4555 |

Ten games completed. Two Rogue mirrors timed out with different later shooting histories. With A on Volt, A hit 0 of 5 and B hit 1 of 5. With A on Ember, A hit 0 of 6 and B hit 0 of 4. The first-shot symmetry therefore does not imply identical entire battles. Hacker against Operator and Rogue shared traces through the lethal shot. Class comparisons require varied seeds, held-out maps and controller assignments. See `build/overnight/hub-comparison.csv` for the paired controller data.

### Hub identity and slot controls

The companion run `hub_controls` used the same source hash. All 12 peer-ID reversals and 12 join-order reversals reproduced the base controller inputs, trajectories, contact ticks, results and end ticks exactly. These repeat the base trials and add no new outcomes for balance. The 12 slot reversals below all reached contact at tick 508 and finished. First shots matched across sides.

| Roles A / B | First shots A / B | Winner | End tick with A on Volt / Ember |
|---|---|---|---|
| Hacker / Hacker | 608 / 607 | B | 754 / 754 |
| Hacker / Operator | 608 / 570 | A | 804 / 804 |
| Hacker / Rogue | 608 / 570 | B | 684 / 684 |
| Operator / Operator | 570 / 570 | A | 713 / 747 |
| Operator / Rogue | 570 / 570 | B | 684 / 684 |
| Rogue / Rogue | 570 / 570 | B | 684 / 684 |

The lateral start reversed two winners and converted both Rogue timeouts into wins for B. The Operator mirror ended 34 ticks later on the second side. This is a counterexample to assuming exact spatial symmetry even when IDs and join order have no measured effect. Record the first point of divergence in aim, projectile contact and collision before attributing any of that delay to the arena. All 36 input traces matched their stored hashes. The paired CSV is `build/overnight/hub-controls-comparison.csv`.
