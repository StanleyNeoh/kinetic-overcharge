# Running from source

For the local editor, follow the [Linux](../../docs/agents/godot-linux.md) or [Windows](../../docs/agents/godot-windows.md) guide from the repository root.

Run the [matching desktop scripts](../docs/v1.0/SETUP.md#desktop-commands) from the repository root. For example, use `.\v1\scripts\powershell\test-offline.ps1` or `bash v1/scripts/bash/test-offline.sh` for [School and defense drills](tests/training_range.gd), [Free World, aim drills and combat courses](tests/training.gd), [practice and bots](tests/practice.gd) and [time trials](tests/trials.gd). Both run in fresh profiles. Use `test-webrtc` for two local peers and `test-team-network` for eight pilots with ENet and WebRTC.

The [shared runner](../tooling/shared/tests.gd) checks process exit codes, engine errors and expected test output. Add new cross-platform suites there. Keep in-game checks in `v1/game/tests/` and external drivers in `v1/tooling/shared/` so test drivers stay out of release archives.

## Manual commands

For grapple and coin changes, run [utility.gd](tests/utility.gd) for reel speed and braking, [team_rules.gd](tests/team_rules.gd) for bounces and round refunds, and [training_range.gd](tests/training_range.gd) for the full reel and wall bounce drills. [field_kit.gd](tests/field_kit.gd) checks single-shot reload timing and verifies that fan refunds skip the slide even when confirmation arrives late. See the [field kit](../docs/v1.0/field-kit/README.md) to refresh its previews.

Open project.godot in Godot 4.8 Standard and press F6 on main.tscn or F5. See [play instructions](../docs/v1.0/PLAY.md) for controls and network setup. Run commands below inside `v1/game` with Godot on PATH.

    godot --headless --import
    godot --headless --script tests/run.gd

For the room-code test, run `godot --headless --script tests/public_room.gd` from `v1/game/`. It uses a local signaling fixture. Append `-- --live` to contact the public services with two local peers. This does not verify separate networks.

The following ENet commands are developer tests. Run the loopback test in two terminals. Start the guest within five seconds of seeing `Hosting on UDP 39125`. The host disables impacts and selects Quick so the guest can verify both settings.

    godot --headless --script tests/network.gd -- --host --no-impact --tuning=quick --room=local
    godot --headless --script tests/network.gd -- --expect-quick --join=127.0.0.1 --room=local

Both processes must exit with code 0, log no errors and print `NETWORK frames=100 motion=true catches=1`. The summary counts the initial approach. Later checks produce additional catch events.

## Compare practice movement

Run these commands from the repository root after [Linux setup](../docs/v1.0/SETUP.md#linux-automation).

Launch with `v1/scripts/bash/godot.sh -- --tuning=baseline` (default) or `v1/scripts/bash/godot.sh -- --tuning=quick`. Quick raises the boost impulse from 12 to 13.5 m/s before modifiers. A room uses its host’s preset until you return to solo training.

Run `v1/scripts/bash/test.sh --movement-only` to replay both presets twice. Hold forward from spawn, jump at tick 20, boost at 21 and hold wings from tick 32 (ticks start at zero). The finish is the first gate’s Z plane. Each `build/logs/route-*.log` records the Git build, settings, time in seconds, final speed in m/s and endpoint in metres. Repeat runs must agree within one tick (1/60 s), 0.01 m/s and 0.01 m.

## Desktop exports

Install matching export templates. From inside `v1/game/`, create `../../build/windows` and `../../build/linux`, then run

    godot --headless --export-release "Windows Desktop" ../../build/windows/KineticOvercharge.exe
    godot --headless --export-release Linux ../../build/linux/KineticOvercharge.x86_64

Use separate folders to keep the platform data packs apart. The project uses Compatibility rendering and GodotPhysics3D. The pilot simulation runs at 60 Hz. The host processes input commands and sends snapshots every second tick. The guest replays pending inputs and interpolates the other pilot. Hosts share the arena and modifiers with guests. The protocol version is defined in [main.gd](main.gd). See [room setup](../docs/v1.0/SETUP.md#arena-and-room-rules). Time trial records are local to each course and movement preset in `user://trials_v1.cfg`. Run a real two-network test before relying on multiplayer performance.
