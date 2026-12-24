# Godot on Linux

Use the local Godot 4.8 Standard editor on Linux x86-64 with glibc. Install the [system prerequisites](../../v2/game/README.md#local-editor-setup) first. Run commands in Bash from the repository root.

## V2.2 Ink

On a fresh checkout, install the editor and run the [Ink integration check](../../v2/game/tests/ink.gd) with an isolated profile.

```bash
(
    set -eu
    bash v2/scripts/bash/setup-godot.sh --editor-only
    profile=$(mktemp -d "$PWD/build/ink-check.XXXXXXXX")
    export XDG_DATA_HOME="$profile/data" XDG_CACHE_HOME="$profile/cache" XDG_CONFIG_HOME="$profile/config"
    .tools/linux/godot/4.8/godot --headless --path v2/game --script res://tests/ink.gd
)
```

Use `bash v2/scripts/bash/godot.sh --editor` to open the project or omit `--editor` to play. Setup logs are in `build/ink-game/setup/linux/`.

Check for exit code 0, no script errors and an `INK COMPLETE` summary with a positive pass count and zero failures. Choose [additional tests](../../v2/game/README.md#verify) for the change. For desktop templates and packaging, follow [Ink builds and releases](../../v2/game/README.md#desktop-builds-and-releases).

<details>
<summary>Archived V1 commands and expected results</summary>

Run the following with the editor closed.

```bash
./v1/scripts/bash/setup-godot.sh --editor-only
./v1/scripts/bash/godot.sh --headless --version
./v1/scripts/bash/test.sh --movement-only
```

Setup verifies or downloads the editor in `.tools/linux/godot/4.8/` and imports the project. The scripts keep Godot data and caches there. To install without importing, run `./v1/scripts/bash/setup-godot.sh --install-only`. See [local editor setup](../../v1/docs/v1.0/SETUP.md#local-editor-setup) for offline archives.

See [desktop commands](../../v1/docs/v1.0/SETUP.md#desktop-commands) for the shared input, offline, WebRTC, eight-player, signaling, packet and package checks. Run `bash v1/scripts/bash/test-webrtc.sh` for local rooms and `bash v1/scripts/bash/test-team-network.sh` for eight pilots. Close other test processes first.

Expect version `4.8.stable.official.6b1d9928d`. Each command must exit with code 0. The [test script](../../v1/scripts/bash/test.sh) checks for script errors and verifies the movement summary and the other suite results. Inspect `build/logs/` on failure. The movement log should contain `COMPLETE N checks, 0 failures` with a positive check count.

- Run `./v1/scripts/bash/test.sh` to include loopback tests with UDP 39125 free.
- Run `bash v1/scripts/bash/release.sh both` for [versioned release ZIPs](../../v1/docs/v1.0/SETUP.md#versioned-releases) after full setup. Omit `both` for Linux alone.
- Run `bash v1/scripts/bash/release.sh macos` for a [universal Mac playtest build](../../v1/docs/v1.0/SETUP.md#macos-playtest-builds). Use `all` for Windows, Linux and macOS.
- On a desktop, run `./v1/scripts/bash/godot.sh --editor` to edit or `./v1/scripts/bash/godot.sh` to play.
- For [desktop builds](../../v1/docs/v1.0/SETUP.md#linux-automation), run `./v1/scripts/bash/verify-playtest.sh`. Full setup reuses the installed editor and obtains missing export templates separately.

## Arena regressions

Run `bash v1/scripts/bash/run-tests.sh arena` to check team rules, launch cover, five rematches, spectator and pilot feedback, guest command timing, bots, local voice playback controls and sustained fire at six frame rates. This suite runs without network listeners or a physical microphone. Use `bash v1/scripts/bash/run-tests.sh arena movement controls gamepad offline` for the combined local checks. Each invocation writes to `build/logs`.

For paired bot simulations, see the [campaign guide](../../v1/tooling/tests/campaign.md). Results stay under `build/overnight/`. Distinguish a game-clock draw from a simulation that hit its tick ceiling.

### Targeted private checks

The arena suite includes shared snapshot equivalence, delayed combat, voice rejoin and HUD layout checks. The following optional probes work without a network listener. Use an imported project and a fresh profile.

```bash
source v1/scripts/bash/common.sh
profile=$(mktemp -d "$BUILD/probes.XXXXXXXX")
export XDG_DATA_HOME="$profile/data" XDG_CACHE_HOME="$profile/cache" XDG_CONFIG_HOME="$profile/config"
timeout 60 "$GODOT" --headless --path v1/game --script res://tests/snapshot_views.gd -- --bench
timeout 170 "$GODOT" --headless --path v1/game --script res://tests/spawn_split.gd
timeout 170 "$GODOT" --headless --path v1/game --script res://tests/spawn_split.gd -- --counterfire
timeout 240 "$GODOT" --headless --fixed-fps 60 --path v1/game --script res://tests/peer_soak.gd -- --long-soak
```

Check the exit status, the final zero-failure marker and any script errors. The snapshot benchmark alternates ten sets of eight fresh views with ten sets sharing public data. BATCH reports microseconds for ten sets. The split test returns four pilots under sniper fire. Adding counterfire gives the returning pilots 12 ticks to react. The long soak reconnects a guest 60 times with artificial loss and delay.

</details>
