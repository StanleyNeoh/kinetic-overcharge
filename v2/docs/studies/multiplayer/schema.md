# V2 · Network test output

[Run the tests](README.md) · [Link timing](../../../game/tests/link_latency.gd)

## Rooms

In a guest log, each `SAMPLE` line summarizes either 12-byte unreliable probes (`echo`) or observed movement acknowledgments (`confirm`) for guest ticks 61–360. Each elapsed interval begins just after the corresponding guest physics step. An echo ends at the reply callback. Confirmation ends at the first process callback that sees the command retired before the 120-step prediction limit. Acknowledgment can cover several commands. Removal due to age is excluded. A missing summary means no samples completed.

- `n` counts completed samples. `min_us`, `median_us`, `p95_us`, `p99_us` and `max_us` are integer microseconds, with nearest-rank percentiles.
- `LINK TEST` reports guest `corrections` above 1 cm over the full run and final `distance_m` from spawn. On the host, `travel_m` is the maximum observed displacement from spawn in metres.
- The game's `TEAM` messages report pilot count, mean host simulation microseconds per step and snapshot bytes over 60 steps. They omit transport headers and probe traffic.

## Routes

Each `ROUTE` line covers 360 steps of the [movement fixture](../../../game/tests/movement_latency.gd). `FAIL` lines preserve failed assertions. The final line per build counts failures.

- `local` has no simulated delay. All other routes start at two steps each way. `fixed` holds that delay. `jitter` adds 0–2 steps upstream and drops every 40th command packet starting at index 1. `burst` delays two upstream packets by five steps and two downstream packets by eight steps, preserving order. `guest_pause` and `host_pause` skip the named peer's steps 80–85.
- `first_move` and `first_ack` are zero-based step numbers. `ahead` is the maximum host acknowledgment lead over sent input. `backlog` is the maximum guest lead beyond nominal upstream delay from step 100 onward, including temporary gaps. Both are nonnegative step counts.
- `boosts` counts host boosts. `corrections` counts position corrections above 1 cm. `peak_m` is the largest body correction in metres. `view_jump_m` measures the largest instantaneous change to position plus camera offset on receipt. `backward_m` measures the largest reverse step along the route between active guest steps. Distances are rounded to 0.0001 m.
