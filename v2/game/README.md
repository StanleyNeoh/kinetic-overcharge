# Kinetic Overcharge V2

V2 is the active game. See the [code map](../docs/README.md#code-map) and [standalone requirements](../docs/studies/standalone/README.md). Everyone in a room should run the same V2 build.

## Play

Extract the entire [desktop ZIP](../scripts/PLAY.md). Launch **KineticOverchargeV2.exe** on Windows, `./KineticOverchargeV2.x86_64` on Linux or **Kinetic Overcharge V2.app** on macOS. Keep the game files together. With the repository [Godot installation](#local-editor-setup), open [Play V2.cmd](../Play%20V2.cmd). In the editor, open [project.godot](project.godot) with Godot 4.8 Standard and press **F5**.

- **Explore → Choose arena** opens any of the ten worlds for a solo visit. Drop into the wind tunnel under Overcharge or follow the channel that drives Freefall’s waterwheel. Press **Esc → Show a clue** for an optional hint. Use the same menu to return to spawn, change settings or go home. Look for 30 physical discoveries per map. The cyan chevrons on the minimap mark nearby Launch channels. The altitude readout beside the map name helps you find the next landing. There is no collection counter or unlock requirement.
- **Create lobby** offers Pursuit, time trials and team modes on these same ten layouts. Choose **Time trial** to race the gates. Each arena has five named courses, with individual best times. [Browse all 50 routes](../docs/studies/arena-plans/index.html#flights) by name, arena or difficulty. The menu shows each difficulty. Choose a team mode and add an opposing bot to play locally.
- **Character select** opens from the lobby, Practice, and the in-game menu. During play, press **Esc** or **Start** and choose **Character select**. You can also open it from the roster. Hover or move focus to preview a pilot, their class and their equipment. Each player keeps their own callsign. Choose a primary and secondary weapon. Every pilot carries both Wings and Grapple. **Confirm** saves the pilot and equipment. **Back** discards edits.
- **Switching during play** takes effect immediately in Free World, solo training, School, Explore, Pursuit, Time Trial and the sandbox. Restart a School drill to restore its required gear. In competitive matches, your selection applies on your next spawn, round or rematch. Online play continues while you browse.
- **Glide** by holding **Jump** in the air. Dive to gain speed and pull up to climb. If you turn to face behind you or hold a steep climb too long, the wings stall and you drop. Aim down to regain speed, then ease back toward the horizon.
- **Grapple** works during a Glide. Press **3** to draw it. Hold **Fire** to hook terrain or another pilot, hold **Aim** to reel and release **Fire** to detach. The forecast shows the swing you’d get if you stopped reeling now, using your current speed and line length. You can fold or reopen your wings while tethered. Press **1** or **2** to return to your class weapons.
- **Explore, Pursuit and Time Trial** keep your full loadout. In Pursuit only catches count. The lime race hoops are guidance markers. Physical bars, props, waterfalls and the sea surface stop movement, shots and the grapple.
- **Death feed** shows the four most recent deaths in the upper right for five seconds each. The arrow points from the attacker and weapon to the fallen pilot. Players and spectators see the same feed.
- **Practice** opens First flight, School, Free World and the original drills. In Free World, enable **Dummy** and choose a nonzero population to see Iris, Bram and Ren facing you at spawn. The three pilots count toward the population. The rest of the field rotates pilots through each enabled movement pattern. The [five combat courses](combat_courses.gd) keep their original layouts and scoring.
- **Practice → School** offers **Receive attack** on all 65 drills. Use your selected pilot to dodge timed shots in Ground and Flight school or face the instructor’s weapons and abilities. **Next drill** keeps you on the same side. Press **F** to swap sides if the key is free. Defense progress saves separately and unlocks **Replay defense** for that drill.
- **Pilot showcase** introduces [Iris Vale](../docs/field-kit/pilots.html#hacker) (Hacker), [Bram Ward](../docs/field-kit/pilots.html#operator) (Operator) and [Ren Calder](../docs/field-kit/pilots.html#rogue) (Rogue). Rotate a pilot, change uniforms, inspect a portrait or open their wings.
- **Concept art** has 33 pilot, equipment and arena studies. Choose **Full view**, use the arrows to browse and press **Esc** to return.

Press **Esc** in play to review the controls. For routes, see the [arena atlas](../docs/studies/arena-plans/index.html) and [design notes](../docs/studies/arena-plans/README.md). The atlas contains optional spoilers.

### Hacker practice

Open **Practice → School → Hacker** for Follow-up shot, Mark for Death and Body switch. School lends the weapon each drill requires and keeps your saved loadout.

- **Sniper** has unlimited range, including Beacon Rounds. Scoping charges a body shot from 85 to 100 damage. A Beacon Round places a sensor on impact and shares nearby contacts with the team.
- **[Marksman rifle](../concepts/round-2/equipment/marksman.png)** has an open 1.8× sight. Tap Fire once per round, up to once every 0.4 seconds. An eight-round magazine reloads in 1.6 seconds. Body shots deal 70 damage and headshots deal 210.
- **Mark for Death** works with an empty magazine. Look for brackets on a visible enemy within 200 m. Press Ability and keep them in sight for half a second. Your team sees their position for 20 seconds, even behind cover. Losing sight during acquisition costs nothing. A successful mark starts an 8-second cooldown, so you can mark more than one pilot at a time. Each marked death halves your remaining cooldown, whoever lands the last hit.
- **Pump shotgun** is Hacker’s default secondary. Hold Fire to tighten the spread. Ability deploys smoke and a decoy.
- **Mirage SMG** trades the shotgun and smoke for automatic fire and Body switch. Hold Fire for 720 rounds per minute, with 30 rounds per magazine and a 1.5 second reload. Short bursts stay accurate. Within 25 m a hit deals 10 damage or 15 on a headshot.
- **Body switch** creates a second Hacker for 15 seconds. Press Ability to deploy, then Aim to switch bodies. You can switch again after 0.5 seconds. Only the body you control can fire. The clone runs, turns and tracks enemies without shooting. Opponents see the same player tag over either body. Each body keeps its own health, magazine and movement. The HUD identifies your body and shows the AI body’s health.
- If the AI body dies or you switch weapons, you keep playing in your current body. If your controlled body dies, both die. Deployment recharges in 22 seconds.

### Operator practice

Open **Practice → School → Operator** for Demolisher, Proximity Mine, Explosive shells and Hold the line.

- **Rocket launcher** supports guided rockets, salvos and a homing missile. **[Demolisher](../concepts/round-2/equipment/demolisher.png)** holds five grenades. Tap Fire as fast as you like. An empty drum reloads in 1.9 seconds. A direct hit deals 55 damage and an airshot deals 110. Splash reaches 18 m. Aim 2 degrees below your intended launch angle. The rotating casing deflects on each bounce. After ground contact, an enemy hit or the 1.5-second fuse sets off a weaker explosion for up to 25 damage.
- **[Proximity Mine](../docs/studies/equipment/mines.png)** launches on a tap of Ability (**E**). Aim at the floor. Mines recharge in 2 seconds and use no grenades. The five cyan lights on the launcher count your mines. A sixth launch detonates the oldest. Hold **E** for 0.4 seconds to [detonate all](../docs/studies/equipment/mines-hold.png), even during recharge.
- A mine arms 0.5 seconds after landing. An exposed enemy within 3.5 m triggers a 70-damage blast that fades to zero at 7 m. Cover blocks detection and damage. Shoot a hostile mine for 20 damage to disarm it safely. Your mines stay when you switch weapons and disappear on death.
- **Minigun** spins up for sustained fire and can become a sentry. **[Autocannon](../concepts/round-2/equipment/autocannon.png)** fires four explosive shells per second with no spin-up. Each direct hit deals 24 damage. Nearby enemies take up to 14 splash damage within 4.5 m. Its 16-round magazine reloads in 2.3 seconds.
- **Barrier dome** covers a 5 m radius. Deploy one 250 HP dome on open ground with Ability. Allies can fire through it. After 10 seconds, press Ability again to recall the dome with its remaining health. Each placement starts a new 10-second wait. In storage it recovers 12.5 HP per second, up to 250 HP. A broken dome takes 30 seconds to rebuild.

### Rogue practice

Open **Practice → School → Rogue** for the blade and [sidearm](../concepts/round-2/equipment/sidearms.png) lessons. Open **Practice → School → Interception** for the four Twin Fang drills, coin shots and Afterimage.

- **Flashpoint** is a 15-round semi-automatic pistol. Tap Fire for 25 body or 50 head damage, up to five shots per second. Press Ability (E) for **Flash Pulse**, a 90-degree flash within 15 m that recharges in 2.5 seconds. Every hit blocks sight for 0.8 seconds. Vision returns over the next 0.35 seconds. Look away or take cover to avoid it.
- **Afterimage** moves you up to 9 m in 0.15 seconds along your movement input, or right with no input, without turning your aim. Tap Aim (right-click) once per second to sidestep. Obstacles stop the move. Use it within one second of Flash Pulse to leave an image at the flash position for affected opponents.
- **Frontier** fires a single precision shot on Fire (left-click), dealing 45 body or 135 head damage. Hold Aim (right-click) to queue one more round every eight ticks, then release to fan up to six loaded rounds along the crosshair (35 body, 105 head).
- **Ricochet Coin** launches on Ability (**E**). Steep throws drift right. The [blue ring](../docs/studies/equipment/fan-coin.png) appears after 0.2 seconds and stays on while the coin is in flight, even directly overhead. Shoot the coin to refund one round and redirect it to the nearest enemy visible from the coin within 28 m.
- A **single** redirect crits for **90** and kicks the coin into a new arc. A **fan** redirect deals **35** with no crit or kick. Keep the crosshair on the coin throughout the burst. Each round checks your aim before fan spread. Direct fan headshots deal **105**. Try **Interception → Fan the coin** to land two redirects in one burst, or swap sides to shoot down the instructor’s coin.
- **Guard** with either blade by holding Aim (right-click). The **Reflect** or **Catch** meter drains in one second and refills at the same rate when you lower your guard. Raise it again with any amount of charge. You can keep guarding at zero to halve frontal damage.
- **Katana** strikes for **55**. Hold Fire for half a second and release for a **110**-damage heavy cut. Its wave deals 45 body damage and skips pilots already struck by the blade. A powered guard reflects frontal shots. Press Ability to spend one of three Dash slash charges on a forward strike for 70 damage. One charge returns every three seconds.
- **[Twin Fang](../concepts/round-2/equipment/fangs.png)** puts one sword in each hand. Grapple stays in slot 3.

| Twin Fang action | Default controls | Result |
| --- | --- | --- |
| Strike | Tap or hold left click | Alternate blades up to six times per second. Each strike deals 45 damage to the nearest target in a 90° arc within 7 m. |
| Vaulting Cut | Hold left or right and tap **E** | Chain up to three vaults. One charge returns every two seconds. Each vault travels 20 m from rest in 0.5 seconds, rising 3.5 m and curving 3 m to the side. Faster approaches carry through. Each exposed enemy within 5 m as you pass takes 60 damage. No target required. |
| [Catch](../docs/studies/equipment/fangs-catch.png) | Hold right click | Absorb frontal shots while the meter lasts. The first catch powers the next vault. Additional catches protect you without stacking extra strikes. Melee and splash still hurt. |

Try **Catch → Vaulting Cut** in **Practice → School → Interception → Double cut**. When [both blades turn gold](../docs/studies/equipment/fangs-primed.png), aim past your opponent and vault. The second blade adds 45 damage for a total of 105. The vault spends the charge even if you miss.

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

On Mac, move the window to the display you want and press **F11** or choose **Settings → Graphics → Display → Borderless fullscreen**. With multiple displays, the game fills the available desktop so it stays visible when you click another app. The menu bar and Dock may remain visible. With one display, the game fills the whole screen. Press **F11** again to restore the window. The green macOS button uses native full screen, which can activate [Game Mode](https://support.apple.com/en-us/105118) and affect Discord calls.

## Source and export

Run all commands from the repository root. Keep the [V2 sources](../concepts/round-2/) beside the project. [The asset loader](assets.gd) reads the pilot rigs, props, paintings and material scans. The [export plugin](addons/v2_assets/plugin.gd) converts the selected GLBs to shared binary scenes with pilot detail levels. It packs the music, synthesized fallback cues and ten fallback loops. If present, the [local recording bank](../concepts/README.md#game-audio) travels inside the game pack. Without it, calls still show captions and the game uses synthesized effects and ambience.

Export builds [render batches](district/batches.gd) for all ten [worlds](district/worlds/). The game loads the selected world's meshes and transforms, then uses the [site script](district/site.gd) to place collision shapes, signs and moving parts. Headless tests without a pack still exercise the geometry compiler.

Editor play caches district batches, models and synthesized sounds in `.godot/` on first use. Changing an input file, its conversion scripts or the engine version invalidates the corresponding cache. Use the release build for player-facing measurements. The [Blender preview](../tooling/preview/) runs separately.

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

Use the [Linux weapon benchmark](../tooling/benchmark-weapons.sh) for combat, bot input, network snapshots and projectile presentation. It builds two isolated Linux release copies, checks the replay bytes, then alternates launch order. Run from the repository root with the Linux editor, release template and Node.js (tested with 24.24.0). The [weapon study](../docs/studies/performance/weapons.md) explains the workloads, CPU affinity and limits of the measurements.

```bash
bash v2/tooling/benchmark-weapons.sh 567f919 8
node v2/tooling/compare-weapons.mjs v2/docs/studies/performance/linux-20261229/runs.log
```

Run the [Windows benchmark](../tooling/benchmark-windows.ps1) on a quiet machine with the same editor and release template. Each invocation builds a separate instrumented copy in `build/v2-perf/`. The normal game keeps its original entry point. The suite measures wall time between process callbacks. See the [comparison and evidence](../docs/studies/performance/README.md) and [log fields](../docs/studies/performance/schema.md).

```powershell
.\v2\tooling\benchmark-windows.ps1 -Suite -Runs 3 -Capture
.\v2\tooling\benchmark-windows.ps1 -Maps overcharge,free-world -Move -Frames 300
```

## Verify

The [pilot hitbox check](tests/pilot_hits.gd) reads the eyes from both team variants of each V2 rig and checks shots against the posed models. Movement uses a shared 1.8 m capsule. Combat uses a separate torso and head for each class. [Compare the three hit zones](../docs/studies/pilot-hitboxes/README.md). The [surface test](tests/surfaces.gd) fires through openings and against thin geometry and water. The [loadout test](tests/free_loadouts.gd) exercises all three classes and the selected primary and secondary weapons for each class. The [world check](tests/world.gd) uses isolated collision geometry. The [walking check](tests/walk.gd) drives a hammer carrier over each route from both ends. The [access check](tests/access.gd) searches for a connected path from the hill to every marked location with a full pilot capsule. The [integration check](tests/integration.gd) covers pilot selection, art, equipment, settings, exploration, multiplayer room setup, bases, objectives and gate clearance. Use a test profile for commands that write player preferences. Run both control checks in the same test profile. The first saves custom bindings and the second flies with them before restoring defaults.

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
    & $godot --path v2/game --headless --script res://tests/glide.gd
    & $godot --path v2/game --headless --script res://tests/public_room.gd
    & $godot --path v2/game --headless --script res://tests/connection_log.gd
    & $godot --path v2/game --headless --script res://tests/asset_cache.gd
    & $godot --path v2/game --headless --script res://tests/pilot_hits.gd
    & $godot --path v2/game --headless --script res://tests/training.gd
    & $godot --path v2/game --headless --script res://tests/training_range.gd
    & $godot --path v2/game --headless --script res://tests/swing_forecast.gd
    & $godot --path v2/game --headless --script res://tests/team_rules.gd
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
