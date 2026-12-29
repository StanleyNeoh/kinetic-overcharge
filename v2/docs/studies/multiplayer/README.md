# V2 · Local multiplayer checks

Run [public_room.gd](../../../game/tests/public_room.gd) without flags to exercise room discovery against a local PeerJS fixture. [movement_latency.gd](../../../game/tests/movement_latency.gd) simulates delay, packet loss and stalls. Its Fan Shot check delivers four aim samples at once. The scheduled sample must decide the hit or miss, while the newest sample controls the pilot’s facing. Use the [output schema](schema.md) to interpret the measurements.

Run [connection_log.gd](../../../game/tests/connection_log.gd) with the [isolated test profile](../../../game/README.md#verify) to check a hangar timeout, a retry with invalid ICE settings and a signaling rejection. The fixture accepts a join on loopback and withholds the host reply. By default it advances the deadline. Append `'--' --full-timeout` to wait the full 20 seconds. Check for `CONNECTION LOG COMPLETE 0 failed` and inspect the [connection entries](schema.md#connection-attempts) in the test profile.

## Reproduce

Run from the repository root after [V2 setup](../../../game/README.md#local-editor-setup). For the two-process check use separate PowerShell windows with distinct test profiles. Run the following in each, changing `host` to `guest` in the second window. Start the guest as soon as the host prints `WebRTC room ready`. The fixture uses local TCP 9081. Remove `--stall` on both sides for ordinary timing.

```powershell
$role = "host"
$godot = ".\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe"
$env:APPDATA = "$PWD\build\v2-net-check\$role"
New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
$env:KO_ICE_SERVERS = "[]"
$peer = if ($role -eq "host") { @("--host","--no-impact","--tuning=quick") } else { @("--join=127.0.0.1","--expect-quick") }
& $godot --headless --path v2/game --script res://tests/link_latency.gd '--' --room=LPTEST01 --rtc --lobby --stall @peer
```

To check [weapon actions](../../../game/tests/weapon_network.gd), use the same two profiles and peer flags with this command in each window. The host and guest must use the same build. For direct ENet omit `--rtc` on both sides and start the guest after `Hosting on UDP`.

```powershell
& $godot --headless --path v2/game --script res://tests/weapon_network.gd '--' --room=LPTEST01 --teams --rtc @peer
```

The guest plants and detonates a mine, fires five grenades on consecutive ticks and changes to Twin Fang. The host shoots after the guest has held guard for 40 ticks. The guest catches the shot, lowers guard to refill and spends one of three vaults on a left double cut. The guest then fans a steep toss and a level toss that crosses the throw line mid-burst. The host checks that only the owner sees the motion samples and that redirects deal 35 damage. On Linux x86-64 with Godot 4.8 and protocol `ko-v2-10`, both local transports returned six rounds on each throw. See [weapon results](schema.md#weapon-actions) for the required checks.

The [room fixture](../../../game/tests/link_latency.gd) enters the team lobby, joins the opposing side and holds forward from tick 35 until tick 200, or 335 in the stalled run.

The host reports guest displacement. Check both exit codes and inspect both logs for script or engine errors. Local checks do not establish internet latency.
