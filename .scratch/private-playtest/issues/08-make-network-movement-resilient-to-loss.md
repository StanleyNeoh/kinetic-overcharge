# 08: Make network movement resilient to loss

**What to build:** As a guest, I want to keep moving when inputs or snapshots arrive late, so that packet loss does not freeze me in midair.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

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

- Packaged loopback supplement on `aa3b1a4`, Godot 4.8 Linux. Run `scripts/linux/test-packets.sh` after exporting both desktop packages. Two Linux Godot clients load the Windows PCK and join the packaged Linux server. A loopback queue delays the moving pilot’s UDP packets in both directions by 50 ms with ±8 ms jitter and drops every fiftieth packet in each direction. The other pilot observes movement directly. The 100 ms added round trip excludes scheduling and processing. ENet reported 119–130 ms in the impaired runs.
- In free pursuit P2 boosted upward at tick 20, deployed at 40, folded at 70 and landed at (3, 12.9001, 98.46842) with zero velocity. The first check incorrectly expected full health on impact. Normal damage left 85.31 HP, and turning damage off on the host left 100 HP. Each result matched its clean counterpart. Both impaired runs dropped seven outbound and three inbound datagrams and logged zero corrections above 1 cm. P2 ran toward P1 for 32 ticks in tag. All three logs agreed on timestamps and event order for free pursuit, tag, one catch and one assigned swap. Detailed logs go to `build/logs/packets/`. This exercise does not measure genuine reversals or real network performance.
- Final package run on `4a007db` repeated all four conditions. ENet reported 125–129 ms on the impaired links, with zero position corrections over 1 cm. Clean and impaired landings matched at 85.31 HP with damage and 100 HP without it. Both clients matched the server’s event timestamps in every run.
