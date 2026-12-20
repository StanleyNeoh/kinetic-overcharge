# Kinetic Overcharge setup

[Documentation](../../../docs/README.md) · [Play guide](PLAY.md) · [Glossary](../../../docs/GLOSSARY.md)

**Playing a downloaded build?** Extract the whole ZIP into a fresh folder. Follow the [player guide](PLAY.md). Share the ZIP and checksum privately. No editor or game account required.

| Starting point | Instructions |
| --- | --- |
| Windows x64 development PC | [Run PowerShell tests and exports](#windows-automation) |
| Linux VPS or development container | [Install Godot, test and package desktop builds](#linux-automation) |
| Mac development machine | [Build a Windows release on macOS](#versioned-releases) |
| The game was built on a VPS and you play on Windows | [Download a build](#download-a-build-from-a-vps), then [launch it locally](#launch-a-desktop-build) |
| Play with friends | [Host or join with a room code](#room-codes) |
| Fresh Git checkout | [Run from source](#run-from-source) or [export desktop builds](#export-desktop-builds) |

> [!IMPORTANT]
> **Upgrading an existing checkout:** Close the editor and stop any test servers. Run setup again and rebuild with Godot 4.8 Standard. Builds from `050fb82` and earlier predate the room-code menu. Compare the full revision in `BUILD.txt` on every machine. The scripts keep each engine version in a separate directory.

## Local editor setup

Use `v1/scripts/powershell/` on Windows and `v1/scripts/bash/` on Linux or macOS. Each command has the same base name in both folders. The two shells share test fixtures, Godot helpers and web assets under `v1/tooling/`. The files named `common` and `package` are libraries loaded by the commands.

On macOS, install Godot 4.8 Standard as `/Applications/Godot.app` or set `GODOT_BIN` to the absolute path of its executable. Run `brew install coreutils` for `gtimeout`, `gsha256sum` and `gsha512sum`. Run `bash v1/scripts/bash/setup-godot.sh` to verify the editor, install desktop templates in your Godot profile and import the game. Use `--editor-only` to skip templates or `--install-only` to verify just the editor.

Git ignores `.tools/`. From the repository root, close Godot and run the setup command for your machine. Linux users should [install prerequisites](#prepare-the-machine) first. Windows users need PowerShell 5.1 or later and `curl.exe` for online downloads.

| Platform | Install the editor and import the game | Install without importing |
| --- | --- | --- |
| Windows x64 | `.\v1\scripts\powershell\setup-godot.ps1 -EditorOnly` | `.\v1\scripts\powershell\setup-godot.ps1 -InstallOnly` |
| Linux x86-64 | `./v1/scripts/bash/setup-godot.sh --editor-only` | `./v1/scripts/bash/setup-godot.sh --install-only` |

Run one command from your row. Both options verify the local executables and replace missing or mismatched files from the [Godot 4.8 Standard release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable). Setup checks the ZIP against a pinned SHA-512 digest before extraction. Windows installs the editor and console executable in `.tools/windows/godot/4.8/`. Linux installs the editor in `.tools/linux/godot/4.8/`. Both platforms can share a checkout. For all three desktop templates and the editor, run setup without flags. The template archive is about 1.3 GB.

For full offline setup, add `Godot_v4.8-stable_export_templates.tpz` alongside the editor ZIP. For editor-only setup, put the original ZIP in a local directory and set `KO_ARCHIVES` before running setup. Use `$env:KO_ARCHIVES = "$HOME\Downloads"` in PowerShell with `Godot_v4.8-stable_win64.exe.zip`, or `export KO_ARCHIVES="$HOME/Downloads"` in Bash with `Godot_v4.8-stable_linux.x86_64.zip`. While set, missing archives cause an error. Clear the setting with `Remove-Item Env:KO_ARCHIVES` or `unset KO_ARCHIVES` to resume downloads.

<a id="browser-build-on-windows"></a>

## Browser builds

From the repository root, run `.\v1\scripts\powershell\build-web.ps1` in PowerShell or `bash v1/scripts/bash/build-web.sh` in Bash. Bash web builds require Python 3.6 or later. On macOS, install the editor first as described in [local editor setup](#local-editor-setup). The first build downloads the official Godot 4.8 editor and template archive if needed and verifies their checksums. For offline setup, point `KO_ARCHIVES` at the folder containing the archives described above.

The default build puts the engine, game and audio scripts in **index.html**. Open `build/local-web/index.html` in desktop Chrome to play from disk. Local play needs no web server. To share the game, send `build/releases/KineticOvercharge-v<version>-local-web.zip` and its SHA-256 checksum. Players extract the ZIP and open `index.html`.

For [itch.io](https://itch.io/docs/creators/html5), choose **HTML Game** and upload that same ZIP with `index.html` and `Godot-Licenses.txt` at the root. Mark the upload for browser play. Use **Click to launch in fullscreen** for a larger viewport.

For a web server that serves the engine and assets separately, run `.\v1\scripts\powershell\build-web.ps1 -Hosted`. Deploy the contents of `build/releases/KineticOvercharge-v<version>-web.zip` to an HTTPS static host. Keep `index.html` at the root and serve `.wasm` as `application/wasm`. To preview, run `py -m http.server 8000 --bind 127.0.0.1 --directory build/web` and open <http://127.0.0.1:8000/>. Stop the server with Ctrl+C. In Bash, use `--hosted` for the hosted ZIP. Pass `-LocalFile -Hosted` or `--local-file --hosted` to build both packages together.

Use a desktop browser with WebGL 2, a mouse and a keyboard. For online multiplayer, use **Invite friends** and **Join lobby** with matching versions and an internet connection. Browser clients use WebRTC and cannot join direct UDP sessions.

For an embedded game, enable pointer lock on the host page (`allow-pointer-lock` for sandboxed iframes). Click the game to recapture the mouse after switching tabs or leaving pointer lock. That click is reserved for capture. Esc opens the menu once the browser has released the pointer.

Web builds start at 85% 3D resolution with MSAA off. **Settings > Graphics** lets players change these defaults. Try 70% on slower GPUs. WebGL skips directional shadows, the central reflection probe and triplanar surface detail. The first arena load can still pause for shader compilation.

## Versioned releases

Set `config/version="1.1.0"` in the `[application]` section of [v1/game/project.godot](../../game/project.godot). Change the three numbers there for each release. The scripts add the `v` prefix. Save all changes before building.

On Windows, run `.\v1\scripts\powershell\setup-godot.ps1` to install the editor and all three desktop templates. On Linux, install the [prerequisites](#prepare-the-machine) and run `./v1/scripts/bash/setup-godot.sh` with no flags. Then choose one command from the repository root.

Follow [local editor setup](#local-editor-setup) and close the editor before exporting. With no arguments, both `build.sh` and `release.sh` target the host platform.

| Target | Windows PowerShell | Linux and macOS Bash |
| --- | --- | --- |
| Current platform | `.\v1\scripts\powershell\release.ps1` | `bash v1/scripts/bash/release.sh` |
| Windows | `.\v1\scripts\powershell\release.ps1 windows` | `bash v1/scripts/bash/release.sh windows` |
| Linux | `.\v1\scripts\powershell\release.ps1 linux` | `bash v1/scripts/bash/release.sh linux` |
| macOS universal | `.\v1\scripts\powershell\release.ps1 macos` | `bash v1/scripts/bash/release.sh macos` |
| All three | `.\v1\scripts\powershell\release.ps1 all` | `bash v1/scripts/bash/release.sh all` |
| Windows and Linux | `.\v1\scripts\powershell\release.ps1 both` | `bash v1/scripts/bash/release.sh both` |

To keep the original Godot Windows executable without the custom icon or version metadata, use the command for your build machine.

| Host | Stock Windows release |
| --- | --- |
| Windows | `.\v1\scripts\powershell\release.ps1 -StockWindows` |
| Linux | `bash v1/scripts/bash/release.sh windows --stock-windows` |
| macOS | `bash v1/scripts/bash/release.sh windows --stock-windows` |

The scripts check the executable against the release template and write a separate `-stock.zip` and checksum under `build/releases/`. The unpacked build goes to `build/windows-stock/`. With `both` or `all`, the switch affects only Windows. The executable remains unsigned.

If event 3077 names `explorer.exe` loading `KineticOvercharge.exe`, Windows blocked the game before startup. If it names `KineticOvercharge.exe` loading `wintab32.dll`, Windows blocked an optional tablet driver during startup.

Standard scripted Windows builds disable Godot's optional WinTab probe to prevent a startup dialog on PCs with blocked tablet drivers. Windows Ink remains available. Stock builds, the editor and manual exports still probe WinTab. The shared `v1/tooling/shared/disable_wintab.gd` step clears the DLL name in the unsigned staged executable. Recheck the template hash, filename offset and surrounding bytes when upgrading Godot. Test a graphical launch on Windows because headless tests skip display initialization.

Keep Smart App Control enabled. Check [Code Integrity event 3077](https://learn.microsoft.com/en-us/windows/apps/develop/smart-app-control/test-your-app-with-smart-app-control#checking-event-logs) for the blocked filename. Both Windows builds ship unsigned. For signed releases, [sign the executable and WebRTC DLL with a trusted publisher certificate](https://learn.microsoft.com/en-us/windows/apps/develop/smart-app-control/code-signing-for-smart-app-control) after the WinTab step and before packaging.

Each command exports and smoke-tests the game, then verifies the ZIP. For example, version 1.1.0 produces `build/releases/KineticOvercharge-v1.1.0-windows-x86_64.zip` and a matching `.zip.sha256` file for Windows. Linux uses `linux` in the filename. Rebuilding the same version replaces that platform’s ZIP and checksum. Older versions stay in place.

Share the ZIP and its checksum. Extract the whole archive, including the PCK, WebRTC runtime, licenses, player guide, trial sheet and `BUILD.txt`. Check the game version and revision before playing together. Use the pair from one `both` run, since separate exports can produce different PCK hashes. Git must be on PATH to include a revision. The scripts do not tag or publish releases.

### macOS playtest builds

The universal release is `build/releases/KineticOvercharge-v1.1.0-macos-universal.zip` for version 1.1.0. The build checks the Apple silicon and Intel binaries, WebRTC framework and microphone description, then runs the bundled PCK in the host editor. The existing `check-packages` and `verify-playtest` commands cover the Windows and Linux pair.

On a Mac, extract the ZIP with Finder. Run `codesign --verify --deep --strict --verbose "Kinetic Overcharge.app"` in the extracted folder. Launch the app, try a time trial, join a WebRTC room and test voice chat with microphone access enabled. These native checks are separate from the cross-build. The preset uses [Godot ad hoc signing](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html). Public distribution requires separate Developer ID signing and notarization for Gatekeeper.

## Desktop commands

Run one command at a time from the repository root. For the complete automated check use the last row. Close the editor before testing. Keep UDP 39125 and TCP 39080 free for local networking. The tests use temporary profiles and loopback fixtures. Testing across two networks is still a [separate trial](#verify-a-session-across-networks).

| Windows PowerShell | Linux and macOS Bash | Purpose |
| --- | --- | --- |
| `.\v1\scripts\powershell\setup-godot.ps1` | `bash v1/scripts/bash/setup-godot.sh` | Install the editor and desktop templates, then import the project. |
| `.\v1\scripts\powershell\godot.ps1` | `bash v1/scripts/bash/godot.sh` | Launch the game. Append `--editor` to edit. |
| `.\v1\scripts\powershell\test.ps1` | `bash v1/scripts/bash/test.sh` | Run movement, direct and dedicated ENet, and reconnect tests. |
| `.\v1\scripts\powershell\test-offline.ps1` | `bash v1/scripts/bash/test-offline.sh` | Check practice, bots, time trials and records in fresh profiles. |
| `.\v1\scripts\powershell\test-controls.ps1` | `bash v1/scripts/bash/test-controls.sh` | Save keyboard and mouse bindings, then fly with them. |
| `.\v1\scripts\powershell\test-gamepad.ps1` | `bash v1/scripts/bash/test-gamepad.sh` | Fly eight gates with synthetic input and check menus and remapping. |
| `.\v1\scripts\powershell\test-signal.ps1` | `bash v1/scripts/bash/test-signal.sh` | Exercise the local WebSocket signaling server, including invalid requests and eight guests. |
| `.\v1\scripts\powershell\test-webrtc.ps1` | `bash v1/scripts/bash/test-webrtc.sh` | Run two local peers, signaling interruption, rejoin, room changes and communications. |
| `.\v1\scripts\powershell\test-team-network.ps1` | `bash v1/scripts/bash/test-team-network.sh` | Check eight pilots on ENet and WebRTC with player hosts and dedicated servers. |
| `.\v1\scripts\powershell\build.ps1` | `bash v1/scripts/bash/build.sh` | Export the host platform. Append `macos` for Mac, `both` for Windows and Linux or `all` for all three. |
| `.\v1\scripts\powershell\build-windows.ps1` | `bash v1/scripts/bash/build-windows.sh` | Export and smoke-test Windows. |
| `.\v1\scripts\powershell\build-linux.ps1` | `bash v1/scripts/bash/build-linux.sh` | Export and smoke-test Linux. |
| `.\v1\scripts\powershell\build-macos.ps1` | `bash v1/scripts/bash/build-macos.sh` | Export and smoke-test macOS. |
| `.\v1\scripts\powershell\build-web.ps1` | `bash v1/scripts/bash/build-web.sh` | Build the [browser ZIP](#browser-builds). |
| `.\v1\scripts\powershell\package-local-web.ps1 build/web build/local.zip` | `bash v1/scripts/bash/package-local-web.sh build/web build/local.zip` | Package an existing hosted export for local play. |
| `.\v1\scripts\powershell\refresh-field-kit.ps1` | `bash v1/scripts/bash/refresh-field-kit.sh` | Regenerate the captures and audio in `v1/docs/v1.0/field-kit/`. |
| `.\v1\scripts\powershell\run-tests.ps1 -Suites movement,network` | `bash v1/scripts/bash/run-tests.sh movement network` | Run selected suites in order. |
| `.\v1\scripts\powershell\release.ps1 both` | `bash v1/scripts/bash/release.sh both` | Produce both versioned ZIPs and SHA-256 files. |
| `.\v1\scripts\powershell\check-packages.ps1` | `bash v1/scripts/bash/check-packages.sh` | Compare both release ZIPs against their checksums, current exports, revision and WebRTC files. Require identical PCKs. |
| `.\v1\scripts\powershell\test-server.ps1` | `bash v1/scripts/bash/test-server.sh` | Launch the native build and connect two clients over loopback. |
| `.\v1\scripts\powershell\test-packets.ps1` | `bash v1/scripts/bash/test-packets.sh` | Compare clean and impaired sessions, with and without impact damage. Requires both builds. |
| `.\v1\scripts\powershell\start-server.ps1 practice42` | `bash v1/scripts/bash/start-server.sh practice42` | Run the native ENet developer server until Ctrl+C. Supply your own room code or set `KO_ROOM`. |
| `.\v1\scripts\powershell\preview.ps1` | `bash v1/scripts/bash/preview.sh` | Write `build/Preview.png`. Requires a graphical session or [Linux software rendering](#optional-rendered-preview). |
| `.\v1\scripts\powershell\verify-playtest.ps1` | `bash v1/scripts/bash/verify-playtest.sh` | Run setup, automated tests, both releases, package verification, server and packet checks. Preview is separate. |

Use `test.ps1 -MovementOnly` or `test.sh --movement-only` for movement without networking. The existing `-WebRTCOnly` and `--webrtc-only` options run the same checks as `test-webrtc`. Run a native build before starting a packaged server. For package checks, build both releases from the same checkout first. Linux plain builds also retain the older unversioned ZIPs in `build/`. Check those with `bash v1/scripts/bash/check-packages.sh --legacy`.

On macOS, build the native app before the server and packet suites. The packet suite also needs matching Windows and Linux exports. To change the signaling test port, use `test-signal.ps1 -Port 39085` or `test-signal.sh 39085`.

All platforms use [the shared test runner](../../tooling/shared/tests.gd) and [release checker](../../tooling/shared/check_packages.gd). Logs are under `build/logs/windows/` on Windows and `build/logs/` on Linux and macOS. A successful full run ends with `Desktop pair verified`. The deliberate assertion in the negative test checks error detection. All other script and engine errors fail verification.

## Windows automation

From the checkout root in PowerShell, run the local editor and tests without installing Godot system-wide.

```powershell
.\v1\scripts\powershell\setup-godot.ps1 -EditorOnly
.\v1\scripts\powershell\test.ps1 -MovementOnly
.\v1\scripts\powershell\godot.ps1 --editor
```

Run `.\v1\scripts\powershell\test-offline.ps1` for the practice, bot and time trial checks in isolated profiles. Run `.\v1\scripts\powershell\test.ps1` with UDP 39125 free to include network and recovery checks. See the [Windows command guide](../../../docs/agents/godot-windows.md) for setup, logs and export options.

## Linux automation

Use these Bash scripts on **Linux x86-64** with glibc, including an Ubuntu VPS or development container. Run them from the checkout root, one at a time. On Windows you can use [Godot directly](#run-from-source). If you only want to play, get the [Windows ZIP](#download-a-build-from-a-vps).

### Prepare the machine

Allow about 3 GB of free space during setup. On Ubuntu 24.04 with administrator access, install the command-line prerequisites once.

```bash
sudo apt-get update
sudo apt-get install -y git bash coreutils grep sed diffutils ca-certificates curl unzip zip libfontconfig1
```

Run the scripts as your normal user. For development and headless tests, follow the [Linux editor guide](../../../docs/agents/godot-linux.md).

For full verification and packaging, run the command below. Setup reuses the editor installed in `.tools/linux/godot/4.8/`. It downloads missing components from the [Godot 4.8 Standard release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) and verifies each downloaded archive against its pinned SHA-512 hash. The separate export template archive is approximately 1.3 GB.

```bash
./v1/scripts/bash/verify-playtest.sh
```

Use a clean checkout for a shareable build. The verifier checks the runner with an intentional assertion. Only the negative test logs should contain this error. It then launches the main scene headlessly and runs the movement, loopback, keyboard, mouse and gamepad checks. A successful run reports zero movement failures, one catch on each peer and two clients joining the packaged server. Network tests need UDP 39125 available locally. Stop any existing server first. No display is required.

**Minimal Ubuntu container without sudo:** If the editor reports missing fontconfig, use the following setup command in place of the first command above. This option needs current Ubuntu 24.04 APT indexes, curl and dpkg-deb. It downloads fontconfig, FreeType and PNG packages over HTTPS, checks APT’s SHA-512 digests and extracts them under the checkout. Then run the verifier above.

```bash
KO_LOCAL_FONTS=1 ./v1/scripts/bash/setup-godot.sh
```

See [desktop commands](#desktop-commands) for individual checks and the equivalent Windows commands.

### Installation and build outputs

The scripts select the editor under `.tools/linux/godot/4.8/` and keep Godot’s data, configuration and caches there. No PATH changes, temporary environment script or system Godot install are required. Rerun setup from a fresh checkout or after losing the tool directory. On a container, persist the checkout on a volume to reuse the installation.

For a full [offline setup](#local-editor-setup), include `Godot_v4.8-stable_export_templates.tpz` alongside the editor ZIP and run `KO_ARCHIVES="$HOME/Downloads" ./v1/scripts/bash/setup-godot.sh`.

Exports use separate `build/windows/` and `build/linux/` folders. Each ZIP contains the matching executable and PCK, play instructions, Godot licence notices and a build identifier. Rebuild after source changes. Share the whole ZIP. To check both ZIPs on Linux, run

```bash
(cd build/releases && sha256sum -c KineticOvercharge-v1.1.0-*.zip.sha256)
```

Replace `v1.1.0` with your version. On Windows, compare `Get-FileHash .\KineticOvercharge-v1.1.0-windows-x86_64.zip -Algorithm SHA256` against the matching checksum from the build machine. The ZIPs, checksums, test logs and local tools are ignored by Git.

For native Windows verification, launch the extracted executable on Windows, select **Create lobby > Time trial > Overcharge > Hub Circuit > Launch game**, move on the runway, open the menu and quit. Record the revision, PCK SHA-256, Windows version, CPU, GPU and outcome in the included trial sheet. Keep this check pending until someone completes it.

### Optional rendered preview

A screenshot needs a graphical display or a software renderer. On Ubuntu 24.04, install the following packages if the machine has no desktop.

```bash
sudo apt-get install -y xvfb xauth libgl1 libgl1-mesa-dri libglx-mesa0 libx11-6 libxcursor1 libxinerama1 libxi6 libxrandr2 libxkbcommon0 libdbus-1-3
LIBGL_ALWAYS_SOFTWARE=1 ./v1/scripts/bash/preview.sh
```

The script uses an existing X11 display when available. Otherwise it starts a temporary display with Xvfb. The captured image stays under `build/` and does not replace the README image.

## Download a build from a VPS

Git excludes the generated `build/` directory. If you cloned the repository and have no ZIPs, skip to [Run from source](#run-from-source).

On the **VPS**, open the repository and check the absolute path and available builds.

```bash
pwd
ls -lh build/releases/KineticOvercharge-*.zip
```

On your **Windows PC**, open PowerShell. Use the ZIP name from the listing. Replace the SSH login and set the repository path to the output of `pwd`. The example uses the original workspace location. The SSH account must be able to read the archive at that path.

```powershell
$Server = "username@your-vps-host"
$Repo = "/config/workspace/projects/kinetic-overcharge"
Set-Location "$HOME\Downloads"
$Zip = "KineticOvercharge-v1.1.0-windows-x86_64.zip"
scp "${Server}:${Repo}/build/releases/$Zip" .
Expand-Archive $Zip -DestinationPath .\KineticOvercharge
Set-Location .\KineticOvercharge
.\KineticOvercharge.exe
```

Use a new destination folder for each build to avoid mixing versions. If the repository lives inside a container that your SSH account cannot see, download the ZIP from the workspace file explorer instead.

## Launch a desktop build

The desktop archive includes the runtime. You only need Godot to edit or export the project.

- **macOS universal** — Extract with Finder and open `Kinetic Overcharge.app`. See [Mac verification](#macos-playtest-builds).
- **Windows x86-64** — Extract the entire Windows ZIP and run `KineticOvercharge.exe`. The PowerShell example above already does this.
- **Linux x86-64 desktop** — Extract the Linux ZIP, open a terminal in the extracted directory and run the following.

```bash
chmod +x KineticOvercharge.x86_64
./KineticOvercharge.x86_64
```

With no game arguments the desktop build opens at home. Choose [Practice → School](PLAY.md#school) for class practice or [Bot match](PLAY.md#bot-match) for offline 2v2. For a runway start, select **Create lobby > Time trial > Overcharge > Hub Circuit > Launch game**. You should see the starting runway, a lime gate and a timer. The timer starts when you move. Check **Esc > Settings > Controls** before takeoff. Older layouts migrate to the new defaults while preserving custom bindings where possible. **Defaults > Save** replaces your layout. Try **Q** to boost and hold **Space** in the air to deploy wings using the [first flight guide](PLAY.md#first-flight).

## Arena and room rules

Match the revision in `BUILD.txt` on all peers. Set the mode, arena and modifier in the lobby. Hosts can use **Esc > Return to lobby** to change them without disconnecting players. See the [course list](PLAY.md#time-trial) and [private modifiers](PLAY.md#private-room-modifiers).

## Room codes

Use the [same room-code flow](PLAY.md#play-with-friends) on any network. Everyone needs Internet access. Steam and Epic accounts are unnecessary.

1. The host chooses **Create lobby > Invite friends**.
2. Use **Copy code** in the lobby and share the code privately.
3. Guests select **Join lobby**, enter the code and press **Enter**. Select a team, play or spectate.
4. The host selects **Launch game**. Returning home as host ends the room. A new room has a new code.

Treat the code as private. Keep it out of logs, screenshots and public chat. The host runs the simulation. PeerJS Cloud handles signaling, Cloudflare STUN helps find a direct WebRTC path and the game can try Metered Open Relay TURN if needed. These providers and peers may see network addresses. Public service availability and network policies can prevent a connection.

Two local WebRTC peers exchanged test data through a connection negotiated with PeerJS Cloud. The TURN checks on UDP ports 80 and 443 timed out. Relay traffic and play across separate networks remain unverified.

### Optional private TURN relay

The public relay returned no candidate in the Windows playtest. To use a private UDP relay, put a file named `turn.json` in the Godot user data folder on each client. On Windows the folder is `%APPDATA%\Godot\app_userdata\Kinetic Overcharge`. On Linux it defaults to `~/.local/share/godot/app_userdata/Kinetic Overcharge`.

```json
[{"urls":["turn:relay.example.org:3478"],"username":"temporary-user","credential":"temporary-password"}]
```

Replace the example values with short-lived TURN credentials. Keep this file out of the ZIP and source control. The game reads it when each public connection starts. It keeps Cloudflare STUN and replaces the public TURN list. An explicit `KO_ICE_SERVERS` value takes precedence. Invalid files produce a warning and use the public defaults.

Run the opt-in check with `.\v1\scripts\powershell\godot.ps1 --headless --script res://tests/relay.gd`. It uses only the private file, exchanges only relay candidates and requires a ping and reply. A passing local check still leaves the two-network trial open.

To check gameplay through a relay, run `.\v1\scripts\powershell\godot.ps1 --headless --script res://tests/room_session.gd '--' --relay-only` using an isolated profile with the same private file. The local signaling fixture only forwards relay candidates. The test checks movement, a role swap, rejoining and a map change. It saves a test loadout in the selected profile.

If the room service is unavailable during an invite, the lobby stays local and you can try **Invite friends** again. After a room is published, a signaling outage hides the code while the host reconnects. Existing WebRTC sessions can continue. If a guest loses their game connection, the join screen keeps the previous code for a retry.

### Verify a session across networks

Use the same Windows build on two separate networks. Have pilot A host Pursuit and pilot B join by code. Take turns moving and have each pilot describe what they see. A presses **X** to swap roles. Confirm the change on both screens. B returns home, rejoins the same room and repeats the movement check with A. Record elapsed join and reconnect times and any failures in the [trial sheet](research/private-playtest/trial.md). Remove names, addresses, codes and identifiers before sharing evidence.

### Developer network checks

The command-line ENet server and local WebRTC signaling fixtures support regression tests only. Keep their test addresses and tokens separate from in-game room codes. Run `.\v1\scripts\powershell\test.ps1 -WebRTCOnly` for the two local game processes and `.\v1\scripts\powershell\test-signal.ps1` for standalone signaling. On Linux use `bash v1/scripts/bash/test-webrtc.sh` and `bash v1/scripts/bash/test-signal.sh`. See [loopback commands](../../game/README.md#manual-commands) for direct ENet tests. For a headless arena test, append `--arena=neon-district` to the executable’s game arguments after `--`.

The [room signaling client](../../game/peer_signaling.gd) defaults to PeerJS Cloud. [Public ICE configuration](../../game/public_ice.gd) uses Cloudflare STUN and Metered Open Relay public static authentication. The public TURN credentials are shared. For isolated tests, `KO_PEER_SERVER` overrides the signaling endpoint and `KO_ICE_SERVERS` overrides the ICE server list with a JSON array.

## Run from source

Use Git and **Godot 4.8 Standard**. The project uses GDScript and the Compatibility renderer. If you already have the repository, open its root and skip cloning.

```bash
git clone https://github.com/StanleyNeoh/kinetic-overcharge.git
cd kinetic-overcharge
```

[Install the local editor](#local-editor-setup), then follow the [Linux x86-64](../../../docs/agents/godot-linux.md) or [Windows x64](../../../docs/agents/godot-windows.md) guide to open the project and run the movement checks.

Import `v1/game/project.godot` in the Godot Project Manager, open the project and press **F5**. For command-line use, put the Godot executable on your PATH as `godot`, or substitute its full path. Run these commands from the repository root.

```bash
godot --version
godot --headless --path v1/game --import
godot --path v1/game
```

The last command opens a graphical window. On a VPS without a display, use the headless tests or server instead.

### Verify the checkout

Run the import command above once before testing. From the repository root, run the movement checks.

```bash
godot --headless --path v1/game --script res://tests/run.gd
```

Expect a completion line with zero failures. The [two-process test](../../game/README.md) also verifies movement and a replicated catch on loopback. Stop any existing game server on UDP 39125 first. A loopback pass leaves internet connectivity unverified.

## Export desktop builds

On Windows, run `.\v1\scripts\powershell\setup-godot.ps1` for the matching [export templates](../../../docs/agents/godot-windows.md#export-requirements) and run `.\v1\scripts\powershell\build.ps1 -Platform Both` from the repository root. Omit `-Platform Both` for Windows alone.

For packaged ZIPs on Linux, use the [automation scripts](#linux-automation). For a manual export with a separately installed Godot editor, install the **4.8** export templates through Godot’s **Editor → Manage Export Templates**. Run the import step first. From the repository root, use Bash on Linux or macOS.

```bash
mkdir -p build/windows build/linux build/macos
godot --headless --path v1/game --export-release "Windows Desktop" ../build/windows/KineticOvercharge.exe
godot --headless --path v1/game --export-release Linux ../build/linux/KineticOvercharge.x86_64
godot --headless --path v1/game --export-release macOS ../build/macos/KineticOvercharge.zip
```

In PowerShell, create the folders with `New-Item -ItemType Directory -Force build/windows, build/linux, build/macos`, then run the same Godot commands. Godot resolves these output paths relative to the project inside `v1/game/`. Windows and Linux produce executable and PCK pairs. macOS produces a ZIP containing the app. Keep platform outputs separate because the PCK filenames match.

## Contents and rollback

Arena geometry, flight suits and effects are generated by the game. Keep Godot's `Godot-Licenses.txt`, the matching [WebRTC native 1.2.2 library](../../game/addons/webrtc_native/README.md) and all `LICENSE.*` files beside each executable. Raw editor exports need the player guide and notices added before sharing.

Keep the previous ZIPs with their checksums. To roll back, stop the host and clients, extract that verified pair into clean folders and restart the entire group on the same revision. Check saved control layouts before playing.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| A script fails | Inspect `build/logs/` for the import, movement, network or platform export log. Run each step separately. |
| Missing fontconfig | Install `libfontconfig1` or use the Ubuntu container setup above. |
| Archive checksum fails | Discard the damaged download and retry with the exact version. Keep checksum verification enabled. |
| No ZIP after cloning | Run the source project or export it. Build archives are local artifacts. |
| Missing game data | Extract all files from the same archive into one directory. Keep their original names. |
| Code rejected | Check the eight letters and digits, the host’s current room and the build revision. |
| Connection stalls | Confirm Internet access and the bundled WebRTC library. Retry with the current code. Public signaling or a usable network path may be unavailable. |
| Room full | Open Team sandbox before adding a third pilot. Check the size and join before starting a match. |
| Developer loopback fails | Stop other test servers using UDP 39125 before retrying the ENet checks. |
| No display on the VPS | Use the headless server command, including the standalone `--` before game arguments. |
