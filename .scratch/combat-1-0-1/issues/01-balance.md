# Adjust Operator and Hacker combat

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Check missile movement and damage, beacon defense, exposure tiers, warning feedback and Autocannon timing.

## Comments

Placed and thrown beacons last 30 seconds or until destroyed. The 45 HP core can be shot down without scoring a pilot kill. Exposure bonuses apply to the owner's body hits only.

Godot 4.8 passed 386 combat checks, 33 practice checks, time trials, rendered effects and eight-player ENet and WebRTC tests with player and dedicated hosts. See the [version notes](../../../changelog/1.0.1/README.md).

Follow-up tuning restored the 24-tick charge and added 25-damage direct tap shots. Missiles deal 45 damage and recharge in four seconds. All 396 combat and 34 practice checks passed, including same-tick mouse taps, four-shot eliminations and splash isolation.

Increased the Autocannon magazine from four to six rounds and reduced the firing interval from 18 to 12 ticks. All 399 combat checks, 34 practice checks, time trials and headless flight effects checks passed.

Final tuning set the firing interval to 15 ticks and charged damage to 55. An unprotected 100 HP pilot takes four tap hits or two charged body hits. The six-round magazine, 24-tick charge and missile tuning remain unchanged. The same checks passed again.
