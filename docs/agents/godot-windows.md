# Godot on Windows

Run these PowerShell commands from the repository root on Windows x64. They use the local Godot 4.8 Standard editor in `.tools/windows/godot/4.8/` without changing PATH.

## V2.2 Ink

On a fresh checkout, run `.\v2\scripts\powershell\setup-godot.ps1 -EditorOnly` to install the editor and import Ink. Omit `-EditorOnly` for [desktop builds and releases](../../v2/game/README.md#desktop-builds-and-releases). Setup logs are in `build/ink-game/setup/windows/`.

Run `.\v2\scripts\powershell\godot.ps1 --editor` to open [v2/game/project.godot](../../v2/game/project.godot). Omit `--editor` to play. For headless checks, use the [Ink verification commands](../../v2/game/README.md#verify) with an isolated profile. Import `v2/game` first. Select the relevant [Ink tests](../../v2/game/tests/) and check each exit code, script errors and final summary. The integration test should report `INK COMPLETE` with a positive pass count and zero failures.

<details>
<summary>Archived V1 commands and expected results</summary>

| Command | Purpose |
| --- | --- |
| `.\v1\scripts\powershell\setup-godot.ps1` | Run first on a fresh checkout. Install the editor and all three desktop templates, then import the game. Use `-EditorOnly` to skip templates. |
| `.\v1\scripts\powershell\setup-godot.ps1 -InstallOnly` | Only install or verify the editor and console executable. See [offline setup](../../v1/docs/v1.0/SETUP.md#local-editor-setup). |
| `.\v1\scripts\powershell\godot.ps1 --editor` | Open the editor. Omit `--editor` to play. |
| `.\v1\scripts\powershell\godot.ps1 --headless --version` | Print the installed version. |
| `.\v1\scripts\powershell\test.ps1 -MovementOnly` | Check movement, course, boosts, simulated packet loss, both tuning presets and arena routes without opening a port. |
| `.\v1\scripts\powershell\test-offline.ps1` | Check class practice, 2v2 bots, timed routes and records using isolated profiles. |
| `.\v1\scripts\powershell\run-tests.ps1 -Suites acceptance` | Compare lobby previews with first live HUD labels on both peers. Check collision, class movement, match results, reloads, cover, gliding weapon use and protected rocket feedback under delay. |
| `.\v1\scripts\powershell\run-tests.ps1 -Suites roster-traffic` | Check each ENet roster during joins and departures, including 30 reconnects at six pilots on a dedicated host. Force a missing snapshot fragment and verify ammo recovery, retry limits and disconnect cleanup. Record aggregate ENet bytes over 120 ticks on both host types. Free UDP 39125 first. |
| `.\v1\scripts\powershell\run-tests.ps1 -Suites spawn-split` | Run 252 reserve waves across ten maps twice, with and without return fire. Check opening sightlines, first-tick deaths, ground clearance and exits under split sniper fire. |
| `.\v1\scripts\powershell\test.ps1` | Also check direct and dedicated loopback sessions and reconnects. Free UDP 39125 first. |
| `.\v1\scripts\powershell\test.ps1 -WebRTCOnly` | Test two processes, local room codes, signaling recovery, rejoin, map changes and voice routing without public services. |
| `.\v1\scripts\powershell\build.ps1` | Export Windows and smoke-test its PCK in the headless editor. |
| `.\v1\scripts\powershell\build-web.ps1` | Build the [browser ZIP](../../v1/docs/v1.0/SETUP.md#browser-build-on-windows) for local play and itch.io. Open `build/local-web/index.html`. Use `-Hosted` for separate web assets. |
| `.\v1\scripts\powershell\build.ps1 -Platform Both` | Export and check Windows and Linux. Use `-Platform Linux` for Linux alone. |
| `.\v1\scripts\powershell\build.ps1 -Platform macOS` | Export the universal app ZIP under `build/macos/` and test its PCK. Use `All` for all three targets. |
| `.\v1\scripts\powershell\release.ps1 macos` | Package the [Mac playtest build](../../v1/docs/v1.0/SETUP.md#macos-playtest-builds) with notices and a checksum. |
| `.\v1\scripts\powershell\release.ps1 both` | Build [versioned release ZIPs](../../v1/docs/v1.0/SETUP.md#versioned-releases). Omit `both` for Windows alone. |

Quote the argument separator in PowerShell to pass it through to Godot. For example, run `.\v1\scripts\powershell\godot.ps1 '--' --tuning=quick` to play with the Quick preset.

## Check results

Run one suite at a time. Check `build/logs/windows/` for individual results. The scripts reject nonzero exit codes, engine and script errors, and missing test summaries. Expect `COMPLETE N checks, 0 failures` with a positive count in `movement.log`. Each loopback pilot should report `motion=true catches=1`. Local checks leave the [two-network trial](../../v1/docs/v1.0/SETUP.md#verify-a-session-across-networks) pending.

## Export requirements

Builds use a complete set of requested templates under `.tools/windows/godot/4.8/data/Godot/export_templates/4.8.stable/` if available. Otherwise they use your Windows profile.

For a system profile, install Godot 4.8 Standard templates through **Editor → Manage Export Templates**. The script checks the default Windows template directory under `%APPDATA%\Godot\export_templates\4.8.stable`. It writes executable and PCK pairs under `build/windows/` and `build/linux/`. Launch the Windows executable separately to verify native play.

Run `.\v1\scripts\powershell\verify-playtest.ps1` for full verification. See [desktop commands](../../v1/docs/v1.0/SETUP.md#desktop-commands) for input, signaling, team, packet, package and server checks and the screenshot preview.

</details>
