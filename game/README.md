# Running from source

On Linux x86-64, the [repository scripts](../SETUP.md#linux-automation) handle editor setup, imports, tests and packaging. Run them from the repository root. After setup, use `./scripts/godot.sh --editor` to open the project on a desktop. Use `./scripts/godot.sh --headless --version` to verify the local engine.

## Manual commands

Open project.godot in Godot 4.5.1 Standard and press F6 on main.tscn or F5. See [play instructions](../PLAY.md) for controls and network setup. Run commands below inside game with Godot on PATH.

    godot --headless --import
    godot --headless --script tests/run.gd

The network test needs two terminals. Start the guest within five seconds of the host. Each should report one catch.

    godot --headless --script tests/network.gd -- --host --room=local
    godot --headless --script tests/network.gd -- --join=127.0.0.1 --room=local

Install matching export templates, create ../build/windows and ../build/linux, then run

    godot --headless --export-release "Windows Desktop" ../build/windows/KineticOvercharge.exe
    godot --headless --export-release Linux ../build/linux/KineticOvercharge.x86_64

Use separate folders to keep the platform data packs apart. The project uses Compatibility rendering and GodotPhysics3D. The pilot simulation runs at 60 Hz. The host processes input commands and sends snapshots every second tick. The guest replays pending inputs and interpolates the other pilot. Course timing is local for practice. Run a real two-network test before relying on multiplayer performance.
