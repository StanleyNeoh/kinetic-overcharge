# V2 · Network test output

[Run the tests](README.md) · [Link timing](../../../game/tests/link_latency.gd)

## Weapon actions

[Weapon network](../../../game/tests/weapon_network.gd) checks the five-round drum and automatic reload on both peers. A catch after 40 ticks of guard must leave the guest at 100 HP. Lowering guard must increase the meter. A left double cut must leave two charges with another recharging.

The guest prints `GUEST FAN refunds=<count> ammo=<rounds>` after each fan, first the steep toss and then the level toss. The first field counts rounds returned during that burst. The second is the final cylinder count. The guest must receive at least two refunds on the steep toss and at least four on the level toss. Every tracked coin sample must stay ready, including when the level toss crosses back inside 10° of the throw. The server checks that the coin stays in flight without a kick and that a redirect registers 35 damage at 1×. Both peers must emit `WEAPON NETWORK <host|guest> failed=false`, exit successfully and report no script or engine errors.

## Connection attempts

Each `NET` line in [godot.log](../../../game/README.md#multiplayer) gives UTC time, a process-local `attempt` number, `role`, `transport` and milliseconds since the attempt started. The host keeps one attempt open for the room. Match a guest’s `guest_id` to the host’s `peer` within that room. Peer 1 is the host.

Find `event=failed` for the final reason and check the preceding events for the operation and Godot error code. `event=closed` marks local teardown. The guest’s `stage` narrows the search.

| Stage | What the guest was doing |
| --- | --- |
| `setup` | Checking the code, WebRTC extension and ICE configuration |
| `websocket` or `service_open` | Connecting to signaling or waiting for the public service to acknowledge the connection |
| `host_reply` | Waiting for a response after sending the join request |
| `offer` or `webrtc` | Waiting for an offer or opening WebRTC data channels |
| `connecting` | Connecting directly over ENet |
| `registration` | Waiting for the host to accept the pilot |
| `connected` | Already admitted by the host |

For public rooms, `peer_messages` counts incoming offers, answers and candidates on the signaling socket. `verified_messages` counts those that passed sender and signature checks. If both are zero at `host_reply`, no peer response reached that step. A timeout alone cannot distinguish a mistyped code from an unreachable host.

After pairing, check `rtc`, `gathering` and `channels_open`. The `local_ice` and `remote_ice` counts include the relay candidates counted in `local_relay` and `remote_relay`. A relay candidate shows an available option. It does not identify the route used. The game omits raw candidates, session descriptions, room codes and credentials from these entries.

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
