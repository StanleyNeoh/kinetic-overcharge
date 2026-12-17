# Godot on Linux

Use the local Godot 4.8 Standard editor on Linux x86-64 with glibc. Install the [system prerequisites](../../SETUP.md#prepare-the-machine) first. Run the following in Bash from the repository root with the editor closed.

```bash
./scripts/linux/setup-godot.sh --editor-only
./scripts/linux/godot.sh --headless --version
./scripts/linux/test.sh --movement-only
```

Setup verifies or downloads the editor in `.tools/linux/godot/4.8/` and imports the project. The scripts keep Godot data and caches there. To install without importing, run `./scripts/linux/setup-godot.sh --install-only`. See [local editor setup](../../SETUP.md#local-editor-setup) for offline archives.

See [desktop commands](../../SETUP.md#desktop-commands) for the shared input, offline, WebRTC, eight-player, signaling, packet and package checks. Run `bash scripts/linux/test-webrtc.sh` for local rooms and `bash scripts/linux/test-team-network.sh` for eight pilots. Close other test processes first.

Expect version `4.8.stable.official.6b1d9928d`. Each command must exit with code 0. The [test script](../../scripts/linux/test.sh) checks for script errors and verifies the movement summary and the other suite results. Inspect `build/logs/` on failure. The movement log should contain `COMPLETE N checks, 0 failures` with a positive check count.

- Run `./scripts/linux/test.sh` to include loopback tests with UDP 39125 free.
- Run `bash scripts/linux/release.sh both` for [versioned release ZIPs](../../SETUP.md#versioned-releases) after full setup. Omit `both` for Linux alone.
- Run `bash scripts/linux/release.sh macos` for a [universal Mac playtest build](../../SETUP.md#macos-playtest-builds). Use `all` for Windows, Linux and macOS.
- On a desktop, run `./scripts/linux/godot.sh --editor` to edit or `./scripts/linux/godot.sh` to play.
- For [desktop builds](../../SETUP.md#linux-automation), run `./scripts/linux/verify-playtest.sh`. Full setup reuses the installed editor and obtains missing export templates separately.
