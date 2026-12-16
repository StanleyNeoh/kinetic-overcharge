# 08: Make network movement resilient to loss

**What to build:** As a guest, I want to keep moving when inputs or snapshots arrive late, so that packet loss does not freeze me in midair.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 8

## Acceptance criteria

- [x] Compare a clean run to a repeatable 100 ms round trip with jitter and 2% loss during boosts, wing toggles, falls and landings.
- [x] Continue gravity and cooldowns during missing commands. Reject duplicate actions and implausible commands. Stop stale movement after a bounded interval.
- [x] Count corrections and compare final health, velocity and position after recovery. No duplicate boosts, catches or deaths.
- [x] Confirm the existing direct and dedicated sessions still register one catch per approach.

## Comments

- Linux headless Godot 4.8 build `d8e4af0`, `scripts/test.sh`. The deterministic session test ran 400 ticks clean and with simulated 100 ms round trip, ±1 tick jitter per direction and every fiftieth input and snapshot dropped. It dropped the initial boost packet at tick index 10 and toggled wings at 30 and 60. Each run recorded one boost, two wing transitions, a fall and a landing. Both finished with 100 HP, zero velocity, position (0, 12.9001, 94.44964), zero deaths and zero corrections over 1 cm.
- The rejection test initially accepted amplified input and a far-future sequence. Both now fail validation. Silence continued gravity and cooldowns, released held controls after six missing ticks and produced exactly one death when falling below the arena. A duplicate command toggled blast direction only once.
- Direct and dedicated ENet loopback approaches both produced one catch on the authority and each guest. All 23 movement checks and both tuning routes passed. The loss schedule exercises the shared movement and reconciliation code in-process. The loopback tests use clean sockets. Internet testing remains separate.
