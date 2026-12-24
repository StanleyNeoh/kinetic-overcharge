# Kinetic Overcharge V2

V2 is the active game. See the [code map](../docs/README.md#code-map) and [standalone requirements](../docs/studies/standalone/README.md). Everyone in a room should run the same V2 build.

## Play

Extract the entire [desktop ZIP](../scripts/PLAY.md). Launch **KineticOverchargeV2.exe** on Windows, `./KineticOverchargeV2.x86_64` on Linux or **Kinetic Overcharge V2.app** on macOS. Keep the game files together. With the repository [Godot installation](#local-editor-setup), open [Play V2.cmd](../Play%20V2.cmd). In the editor, open [project.godot](project.godot) with Godot 4.8 Standard and press **F5**.

- **Explore → Choose arena** opens any of the ten worlds for a solo visit. Drop into the wind tunnel under Overcharge or follow the channel that drives Freefall’s waterwheel. Press **Esc → Show a clue** for an optional hint. Use the same menu to return to spawn, change settings or go home. Look for 30 physical discoveries per map. The cyan chevrons on the minimap mark nearby Launch channels. The altitude readout beside the map name helps you find the next landing. There is no collection counter or unlock requirement.
- **Create lobby** offers Pursuit, time trials and team modes on these same ten layouts. Choose **Time trial** to race the gates. Each arena has five named courses, with individual best times. [Browse all 50 routes](../docs/studies/arena-plans/index.html#flights) by name, arena or difficulty. The menu shows each difficulty. Choose a team mode and add an opposing bot to play locally.
- **Loadout** stays available during Explore, Pursuit and Time Trial. Use **1** and **2** for your class equipment and **3** for the grapple. Open the pause menu to change class. In Pursuit only catches count. The lime race hoops are guidance markers. Physical bars, props, waterfalls and the sea surface stop movement, shots and the grapple.
- **Death feed** shows the four most recent deaths in the upper right for five seconds each. The arrow points from the attacker and weapon to the fallen pilot. Players and spectators see the same feed.
- **Practice** opens First flight, School, Free World and the original drills. In Free World, enable **Dummy** and choose a nonzero population to see Hacker, Operator and Rogue facing you at spawn. The three pilots count toward the population. The rest of the field rotates pilots through each enabled movement pattern. The [five combat courses](combat_courses.gd) keep their original layouts and scoring.
- **Pilot showcase** lets you rotate Hacker, Operator and Rogue, change uniforms, inspect a portrait or open their wings. **Fly as** sets your default pilot.
- **Concept art** has 25 pilot, equipment and arena studies. Choose **Full view**, use the arrows to browse and press **Esc** to return.

Press **Esc** in play to review the controls. For routes, see the [arena atlas](../docs/studies/arena-plans/index.html) and [design notes](../docs/studies/arena-plans/README.md). The atlas contains optional spoilers.

## Multiplayer

Use the same V2 build on all machines. Direct hosting uses UDP 39126. The built-in local WebRTC service uses TCP 9081. A complete `--signal=ws://host:port` URL overrides the default. Public codes and manual invites use V2-specific identifiers. Hosts and guests must update together when these change. Start a new room and generate fresh invites.

If a join fails, look for `NET` lines in `user://logs/godot.log`. On Windows, open `%APPDATA%\Godot\app_userdata\Kinetic Overcharge Ink\logs\godot.log`. Find the last `event=failed` and follow the same `attempt` number back to `event=start`. The [connection log guide](../docs/studies/multiplayer/schema.md#connection-attempts) explains which step stalled.

## Sound and radio

**Settings → Audio** controls effects, wind and ambience, music, recorded lines and incoming voice chat separately. Use the dropdown beside **Preview effects** to audition a cue. The music stays quieter during flight and drops further when someone speaks. Each [arena mix](sound_library.gd) has a background and a local sound that fades with distance. Climbing reduces ground ambience while airspeed and deployed wings bring up wind.

Press **C** to open radio and emotes. Pick a number within five seconds or press **Esc** to cancel. The radio key can be rebound in Controls. Solo play previews the calls locally. Online calls show captions, respect player mutes and have a three-second cooldown per sender.

| Keys | Channel | Calls | Chat commands |
| --- | --- | --- | --- |
| 1–3 | Team | Standing by, need backup, attention ping | `/ready`, `/backup`, `/ping` |
| 4–7 | Match | Laugh, chuckle, whistle, sigh | `/laugh`, `/chuckle`, `/whistle`, `/sigh` |

Type a command in team chat (**Y**) to keep an emote within the team. **Enter** opens match chat. Hold **V** for team voice or **B** for match voice.

The Mac app leaves the microphone off by default. To speak in game, choose **Settings → Audio → Microphone → Push to talk** and restart the app. Switching it off stops transmission immediately. Restart to release the input driver. Incoming voice, text chat, radio and emotes work with the microphone off.

## Source and export

Run all commands from the repository root. Keep the [V2 sources](../concepts/round-2/) beside the project. [The asset loader](assets.gd) reads the pilot rigs, props, paintings and material scans. The [export plugin](addons/v2_assets/plugin.gd) converts the selected GLBs to shared binary scenes with pilot detail levels. It packs the music, synthesized fallback cues and ten fallback loops. If present, the [local recording bank](../concepts/README.md#game-audio) travels inside the game pack. Without it, calls still show captions and the game uses synthesized effects and ambience.

Editor play builds models and synthesized sounds on first use and reuses them in `.godot/` on later launches. Changes to a source GLB, its conversion scripts, the synthesizer or the engine version invalidate the corresponding cached data. The first launch after a change can take longer. Use the release build for player-facing measurements. The game constructs the ten environments from [individual scripts](district/worlds/) using [shared geometry and furniture](district/site.gd). The [Blender preview](../tooling/preview/) runs separately.

## Local editor setup

Run setup from the repository root. Keep `v2/game`, `v2/concepts/round-2`, `v2/scripts` and `v2/tooling` together. The scripts use Godot 4.8 Standard and store downloaded tools under `.tools/`.

- **Windows x64** needs PowerShell 5.1 or later and `curl.exe` for downloads.
- **Linux x86-64** needs glibc, Bash, coreutils, grep, sed, curl, CA certificates, tar, zip, unzip and Fontconfig. On Ubuntu 24.04, install `libfontconfig1` for Fontconfig.
- **macOS** needs Godot at `/Applications/Godot.app` or `GODOT_BIN` set to its executable. Install GNU coreutils with `brew install coreutils`. The scripts use the templates in your Godot profile.

Use `-EditorOnly` in PowerShell or `--editor-only` in Bash to install or verify the editor and import V2. Use `-InstallOnly` or `--install-only` to skip both templates and import. For offline setup, set `KO_ARCHIVES` to a folder containing the original editor ZIP for your platform and, for exports, `Godot_v4.8-stable_export_templates.tpz`. Setup checks downloaded and local archives against pinned hashes.

Run `.\v2\scripts\powershell\godot.ps1` or `bash v2/scripts/bash/godot.sh` to play. Add `--editor` to open the project.

## Desktop builds and releases

Run setup without flags to install the desktop templates and import V2. Builds stage a separate copy, so the editor can stay open after you save your changes.

| Task | Windows PowerShell | Linux or macOS Bash |
| --- | --- | --- |
| Install or verify the tools | `.\v2\scripts\powershell\setup-godot.ps1` | `bash v2/scripts/bash/setup-godot.sh` |
| Build for this computer | `.\v2\scripts\powershell\build.ps1` | `bash v2/scripts/bash/build.sh` |
| Build Windows x86-64 | `.\v2\scripts\powershell\build-windows.ps1` | `bash v2/scripts/bash/build-windows.sh` |
| Build Linux x86-64 | `.\v2\scripts\powershell\build-linux.ps1` | `bash v2/scripts/bash/build-linux.sh` |
| Build universal macOS | `.\v2\scripts\powershell\build-macos.ps1` | `bash v2/scripts/bash/build-macos.sh` |
| Build all three | `.\v2\scripts\powershell\build.ps1 -Platform All` | `bash v2/scripts/bash/build.sh all` |
| Release all three | `.\v2\scripts\powershell\release.ps1 all` | `bash v2/scripts/bash/release.sh all` |

Both `build` and `release` accept `windows`, `linux`, `macos`, `both` (Windows and Linux) or `all`. Omit the target for the host platform. For example, run `.\v2\scripts\powershell\release.ps1 macos` to package just the Mac app on Windows.

**Build** writes to `build/v2/windows/`, `build/v2/linux/` or `build/v2/macos/`. The Mac build is a ZIP containing the app. Bash also writes unversioned ZIPs and checksums under `build/`. On Windows, add `-Zip` for these archives.

**Release** builds and verifies a versioned ZIP and a matching `.zip.sha256` file per platform in `build/releases/`. Set `config/version` in [project.godot](project.godot) before releasing. Rebuilding replaces only the selected version and targets. The scripts keep releases local. Each ZIP includes WebRTC, licences, [play instructions](../scripts/PLAY.md) and `BUILD.txt`. Install Git on PATH to record the revision.

The [Windows preset](export_presets.cfg) keeps the Godot release executable unchanged and stores the game in a separate PCK. Explorer shows the Godot icon and engine version. Use `BUILD.txt` to identify the game build. Keep the EXE, PCK and WebRTC DLL together for the [Windows launch check](../docs/studies/standalone/README.md#windows-launch-with-smart-app-control).

Each build tests the exported game data with an isolated profile. Checks cover all ten worlds, pilot meshes and hit zones, audio samples and loop boundaries. Logs stay under `build/v2-game/export/`. The Mac check inspects both Intel and Apple silicon binaries, the WebRTC framework and microphone description. For this ad hoc signed playtest build, also verify the extracted app on a Mac with `codesign --verify --deep --strict --verbose "Kinetic Overcharge V2.app"` and test voice chat. The scripts skip notarization.

## Web export

The Web preset uses the single-threaded Godot template. Run from the repository root. On Windows, point Godot at the same template directory that setup populates.

```powershell
.\v2\scripts\powershell\setup-godot.ps1 -Web
$original = $env:APPDATA
try {
    $env:APPDATA = "$PWD\.tools\windows\godot\4.8\data"
    New-Item -ItemType Directory -Force -Path build\v2\web | Out-Null
    .\v2\scripts\powershell\godot.ps1 --headless --export-release Web "$PWD\build\v2\web\index.html"
} finally {
    $env:APPDATA = $original
}
```

On Linux or macOS, the launcher sets the template path.

```bash
bash v2/scripts/bash/setup-godot.sh --web
mkdir -p build/v2/web
bash v2/scripts/bash/godot.sh --headless --export-release Web "$PWD/build/v2/web/index.html"
```

Serve the complete `build/v2/web/` directory over HTTPS or localhost. The [export plugin](addons/v2_assets/plugin.gd) places [web_input.js](addons/v2_assets/web_input.js) beside `index.html` for room-code copy, paste and mouse capture. Check that pasting a code affects only the focused room field. In flight, click the canvas to recapture the mouse after the browser releases it.

## Measure performance

Run the [Windows benchmark](../tooling/benchmark-windows.ps1) on a quiet machine with the same editor and release template. Each invocation builds a separate instrumented copy in `build/v2-perf/`. The normal game keeps its original entry point. The suite measures wall time between process callbacks. See the [log fields](../docs/studies/performance/schema.md) for units and sampling rules.

```powershell
.\v2\tooling\benchmark-windows.ps1 -Suite -Runs 3 -Capture
.\v2\tooling\benchmark-windows.ps1 -Maps overcharge,free-world -Move -Frames 300
```

## Verify

The [pilot hitbox check](tests/pilot_hits.gd) reads the eyes from both team variants of each V2 rig and checks shots against the posed models. Movement uses a shared 1.8 m capsule. Combat uses a separate torso and head for each class. [Compare the three hit zones](../docs/studies/pilot-hitboxes/README.md). The [surface test](tests/surfaces.gd) fires through openings and against thin geometry and water. The [loadout test](tests/free_loadouts.gd) exercises all three classes and both weapons per class. The [world check](tests/world.gd) uses isolated collision geometry. The [walking check](tests/walk.gd) drives a hammer carrier over each route from both ends. The [access check](tests/access.gd) searches for a connected path from the hill to every marked location with a full pilot capsule. The [integration check](tests/integration.gd) covers pilot selection, art, equipment, settings, exploration, multiplayer room setup, bases, objectives and gate clearance. Use a test profile for commands that write player preferences. Run both control checks in the same test profile. The first saves custom bindings and the second flies with them before restoring defaults.

```powershell
.\v2\tooling\check-world.ps1 -Map freefall -Survey
$godot = ".\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe"
$original = $env:APPDATA
try {
    $env:APPDATA = "$PWD\build\v2-check"
    New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
    & $godot --path v2/game --headless --import
    & $godot --path v2/game --headless --script res://tests/audio_mix.gd
    & $godot --path v2/game --headless --script res://tests/audio_mix.gd '--' --fallback
    & $godot --path v2/game --headless --script res://tests/microphone.gd
    & $godot --path v2/game --headless --script res://tests/controls.gd '--' --configure
    & $godot --path v2/game --headless --script res://tests/controls.gd '--' --fly
    & $godot --path v2/game --headless --script res://tests/public_room.gd
    & $godot --path v2/game --headless --script res://tests/connection_log.gd
    & $godot --path v2/game --headless --script res://tests/asset_cache.gd
    & $godot --path v2/game --headless --script res://tests/pilot_hits.gd
    & $godot --path v2/game --headless --script res://tests/training.gd
    & $godot --path v2/game --headless --script res://tests/surfaces.gd
    & $godot --path v2/game --headless --script res://tests/boundaries.gd
    & $godot --path v2/game --headless --script res://tests/free_loadouts.gd
    & $godot --path v2/game --headless --script res://tests/movement_latency.gd
    & $godot --path v2/game --headless --script res://tests/integration.gd
    & $godot --path v2/game --headless --script res://tests/walk.gd
    & $godot --path v2/game --headless --script res://tests/access.gd
} finally {
    $env:APPDATA = $original
}
```

The scripts under [tests](tests/) also exercise team rules, [bot decisions](tests/bot_modes.gd), training, round results, input and local networking. They are excluded from release packs. Automated clearance and controller checks leave full-speed racing, combat balance and first-time discovery for playtesting.

See [multiplayer movement](../docs/studies/multiplayer/README.md#reproduce) to run a local WebRTC guest and host, compare echo and movement confirmation times, or reproduce a host stall at launch.
