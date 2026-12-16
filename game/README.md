# Running from source

For the bundled editor, follow the [Linux](../docs/agents/godot-linux.md) or [Windows](../docs/agents/godot-windows.md) guide from the repository root.

In Windows PowerShell, use `.\scripts\windows\test.ps1` for movement, loopback and recovery checks, or `.\scripts\windows\test.ps1 -MovementOnly` to skip network sessions. Run `.\scripts\windows\test-offline.ps1` for [practice and bots](tests/practice.gd) and [time trials](tests/trials.gd) in fresh profiles. Open the editor with `.\scripts\windows\godot.ps1 --editor`.

On Linux x86-64, the [repository scripts](../SETUP.md#linux-automation) handle editor setup, imports, tests and packaging. Run them from the repository root. After setup, use `./scripts/linux/godot.sh --editor` to open the project on a desktop. Use `./scripts/linux/godot.sh --headless --version` to verify the local engine.

## Manual commands

Open project.godot in Godot 4.8 Standard and press F6 on main.tscn or F5. See [play instructions](../PLAY.md) for controls and network setup. Run commands below inside game with Godot on PATH.

    godot --headless --import
    godot --headless --script tests/run.gd

For the room-code test, run `godot --headless --script tests/public_room.gd` from `game/`. It uses a local signaling fixture. Append `-- --live` to contact the public services with two local peers. This does not verify separate networks.

The following ENet commands are developer tests. Run the loopback test in two terminals. Start the guest within five seconds of seeing `Hosting on UDP 39125`. The host disables impacts and selects Quick so the guest can verify both settings.

    godot --headless --script tests/network.gd -- --host --no-impact --tuning=quick --room=local
    godot --headless --script tests/network.gd -- --expect-quick --join=127.0.0.1 --room=local

Both processes must exit with code 0, log no errors and print `NETWORK frames=100 motion=true catches=1`. The summary counts the initial approach. Later checks produce additional catch events.

## Compare practice movement

Run these commands from the repository root after [Linux setup](../SETUP.md#linux-automation).

Launch with `scripts/linux/godot.sh -- --tuning=baseline` (default) or `scripts/linux/godot.sh -- --tuning=quick`. Quick raises the boost impulse from 12 to 13.5 m/s before modifiers. See [movement tuning](../docs/prototype.md#movement) for the other limits. A room uses its host’s preset until you return to solo training.

Run `scripts/linux/test.sh --movement-only` to replay both presets twice. Hold forward from spawn, jump at tick 20, boost at 21 and deploy wings at 32 (ticks start at zero). The finish is the first gate’s Z plane. Each `build/logs/route-*.log` records the Git build, settings, time in seconds, final speed in m/s and endpoint in metres. Repeat runs must agree within one tick (1/60 s), 0.01 m/s and 0.01 m.

## Desktop exports

Install matching export templates. From inside `game/`, create `../build/windows` and `../build/linux`, then run

    godot --headless --export-release "Windows Desktop" ../build/windows/KineticOvercharge.exe
    godot --headless --export-release Linux ../build/linux/KineticOvercharge.x86_64

Use separate folders to keep the platform data packs apart. The project uses Compatibility rendering and GodotPhysics3D. The pilot simulation runs at 60 Hz. The host processes input commands and sends snapshots every second tick. The guest replays pending inputs and interpolates the other pilot. The home arena selection persists in `user://arena.cfg`. Hosts pass the arena and modifier to guests on protocol `ko-12`. See [room setup](../SETUP.md#arena-and-room-rules). Time trial records are local to each course and movement preset in `user://trials_v1.cfg`. Run a real two-network test before relying on multiplayer performance.
