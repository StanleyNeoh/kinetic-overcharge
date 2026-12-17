# Kinetic Overcharge setup

**Playing a downloaded build?** Extract the whole ZIP into a fresh folder. Follow the [player guide](PLAY.md) or the [Windows handoff](WINDOWS_HANDOFF.md). Share the ZIP and checksum privately. No editor or game account required.

| Starting point | Instructions |
| --- | --- |
| Windows x64 development PC | [Run PowerShell tests and exports](#windows-automation) |
| Linux VPS or development container | [Install Godot, test and package both platforms](#linux-automation) |
| The game was built on a VPS and you play on Windows | [Download a build](#download-a-build-from-a-vps), then [launch it locally](#launch-a-desktop-build) |
| Play with friends | [Host or join with a room code](#room-codes) |
| Fresh Git checkout | [Run from source](#run-from-source) or [export desktop builds](#export-desktop-builds) |

> [!IMPORTANT]
> **Upgrading an existing checkout:** Close the editor and stop any test servers. Run setup again and rebuild with Godot 4.8 Standard. Builds from `050fb82` and earlier predate the room-code menu. Compare the full revision in `BUILD.txt` on every machine. The scripts keep each engine version in a separate directory.

## Local editor setup

Git ignores `.tools/`. From the repository root, close Godot and run the setup command for your machine. Linux users should [install prerequisites](#prepare-the-machine) first. Windows users need PowerShell 5.1 or later and `curl.exe` for online downloads.

| Platform | Install the editor and import the game | Install without importing |
| --- | --- | --- |
| Windows x64 | `.\scripts\windows\setup-godot.ps1` | `.\scripts\windows\setup-godot.ps1 -InstallOnly` |
| Linux x86-64 | `./scripts/linux/setup-godot.sh --editor-only` | `./scripts/linux/setup-godot.sh --install-only` |

Run one command from your row. Both options verify the local executables and replace missing or mismatched files from the [Godot 4.8 Standard release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable). Setup checks the ZIP against a pinned SHA-512 digest before extraction. Windows installs the editor and console executable in `.tools/windows/godot/4.8/`. Linux installs the editor in `.tools/linux/godot/4.8/`. Both platforms can share a checkout. Export templates are separate.

For offline setup, put the original ZIP in a local directory and set `KO_ARCHIVES` before running setup. Use `$env:KO_ARCHIVES = "$HOME\Downloads"` in PowerShell with `Godot_v4.8-stable_win64.exe.zip`, or `export KO_ARCHIVES="$HOME/Downloads"` in Bash with `Godot_v4.8-stable_linux.x86_64.zip`. While set, missing archives cause an error. Clear the setting with `Remove-Item Env:KO_ARCHIVES` or `unset KO_ARCHIVES` to resume downloads.

## Windows automation

From the checkout root in PowerShell, run the local editor and tests without installing Godot system-wide.

```powershell
.\scripts\windows\setup-godot.ps1
.\scripts\windows\test.ps1 -MovementOnly
.\scripts\windows\godot.ps1 --editor
```

Run `.\scripts\windows\test-offline.ps1` for the practice, bot and time trial checks in isolated profiles. Run `.\scripts\windows\test.ps1` with UDP 39125 free to include network and recovery checks. See the [Windows command guide](docs/agents/godot-windows.md) for setup, logs and export options.

## Linux automation

Use these Bash scripts on **Linux x86-64** with glibc, including an Ubuntu VPS or development container. Run them from the checkout root, one at a time. On Windows you can use [Godot directly](#run-from-source). If you only want to play, get the [Windows ZIP](#download-a-build-from-a-vps).

### Prepare the machine

Allow about 3 GB of free space during setup. On Ubuntu 24.04 with administrator access, install the command-line prerequisites once.

```bash
sudo apt-get update
sudo apt-get install -y git bash coreutils grep sed diffutils ca-certificates curl unzip zip libfontconfig1
```

Run the scripts as your normal user. For development and headless tests, follow the [Linux editor guide](docs/agents/godot-linux.md).

For full verification and packaging, run the command below. Setup reuses the editor installed in `.tools/linux/godot/4.8/`. It downloads missing components from the [Godot 4.8 Standard release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) and verifies each downloaded archive against its pinned SHA-512 hash. The separate export template archive is approximately 1.3 GB.

```bash
./scripts/linux/verify-playtest.sh
```

Use a clean checkout for a shareable build. The verifier checks the runner with an intentional assertion. Only the negative test logs should contain this error. It then launches the main scene headlessly and runs the movement, loopback, keyboard, mouse and gamepad checks. A successful run reports zero movement failures, one catch on each peer and two clients joining the packaged server. Network tests need UDP 39125 available locally. Stop any existing server first. No display is required.

**Minimal Ubuntu container without sudo:** If the editor reports missing fontconfig, use the following setup command in place of the first command above. This option needs current Ubuntu 24.04 APT indexes, curl and dpkg-deb. It downloads fontconfig, FreeType and PNG packages over HTTPS, checks APT’s SHA-512 digests and extracts them under the checkout. Then run the verifier above.

```bash
KO_LOCAL_FONTS=1 ./scripts/linux/setup-godot.sh
```

### What each command does

| Command | Result |
| --- | --- |
| `./scripts/linux/verify-playtest.sh` | Set up, test, build both platforms, verify the archive pair and run the Linux server test. |
| `./scripts/linux/check-packages.sh` | Recheck ZIP checksums and contents against this revision and local exports, compare extracted packs byte for byte and print the shared PCK SHA-256. |
| `./scripts/linux/test-packets.sh` | After exporting both platforms, compare clean and impaired ENet sessions with impact damage enabled and disabled. Uses UDP 39125 and an ephemeral loopback port. |
| `./scripts/linux/setup-godot.sh --editor-only` | Install the editor and import the game. Run full setup later for exports. |
| `./scripts/linux/godot.sh --version` | Check the project-local engine. Pass `--editor` on a desktop to edit, or omit arguments to play. |
| `./scripts/linux/test.sh --movement-only` | Import and run the movement suite without binding a network port. |
| `./scripts/linux/test.sh` | Also run a host and guest on loopback. Require both processes to report one catch. |
| `./scripts/linux/build-windows.sh` | Export the Windows executable and pack, then run the pack in the Linux editor. Verify the executable separately on Windows. |
| `./scripts/linux/build-linux.sh` | Export and smoke-test the Linux executable headlessly. |
| `./scripts/linux/test-server.sh` | Start the Linux package as a temporary server, verify two packaged clients connect locally and stop it. |
| `./scripts/linux/start-server.sh practice42` | Start the developer ENet test server. Stop with Ctrl+C. |
| `./scripts/linux/preview.sh` | Capture the startup view in `build/Preview.png`. Requires [graphics support](#optional-rendered-preview). |

### Installation and build outputs

The scripts select the editor under `.tools/linux/godot/4.8/` and keep Godot’s data, configuration and caches there. No PATH changes, temporary environment script or system Godot install are required. Rerun setup from a fresh checkout or after losing the tool directory. On a container, persist the checkout on a volume to reuse the installation.

For a full [offline setup](#local-editor-setup), include `Godot_v4.8-stable_export_templates.tpz` alongside the editor ZIP and run `KO_ARCHIVES="$HOME/Downloads" ./scripts/linux/setup-godot.sh`.

Exports use separate `build/windows/` and `build/linux/` folders. Each ZIP contains the matching executable and PCK, play instructions, Godot licence notices and a build identifier. Rebuild after source changes. Share the whole ZIP. To check both ZIPs on Linux, run

```bash
(cd build && sha256sum -c KineticOvercharge-windows.zip.sha256 KineticOvercharge-linux.zip.sha256)
```

On Windows, compare `Get-FileHash .\KineticOvercharge-windows.zip -Algorithm SHA256` against the matching checksum from the build machine. The ZIPs, checksums, test logs and local tools are ignored by Git.

For native Windows verification, launch the extracted executable on Windows, select **Create lobby > Time trial > Overcharge > Hub Circuit > Launch game**, move on the runway, open the menu and quit. Record the revision, PCK SHA-256, Windows version, CPU, GPU and outcome in the included trial sheet. Keep this check pending until someone completes it.

### Optional rendered preview

A screenshot needs a graphical display or a software renderer. On Ubuntu 24.04, install the following packages if the machine has no desktop.

```bash
sudo apt-get install -y xvfb xauth libgl1 libgl1-mesa-dri libglx-mesa0 libx11-6 libxcursor1 libxinerama1 libxi6 libxrandr2 libxkbcommon0 libdbus-1-3
LIBGL_ALWAYS_SOFTWARE=1 ./scripts/linux/preview.sh
```

The script uses an existing X11 display when available. Otherwise it starts a temporary display with Xvfb. The captured image stays under `build/` and does not replace the README image.

## Download a build from a VPS

Git excludes the generated `build/` directory. If you cloned the repository and have no ZIPs, skip to [Run from source](#run-from-source).

On the **VPS**, open the repository and check the absolute path and available builds.

```bash
pwd
ls -lh build/KineticOvercharge-*.zip
```

On your **Windows PC**, open PowerShell. Replace the SSH login and set the repository path to the output of `pwd`. The example uses the original workspace location. The SSH account must be able to read the archive at that path.

```powershell
$Server = "username@your-vps-host"
$Repo = "/config/workspace/projects/kinetic-overcharge"
Set-Location "$HOME\Downloads"
scp "${Server}:${Repo}/build/KineticOvercharge-windows.zip" .
Expand-Archive .\KineticOvercharge-windows.zip -DestinationPath .\KineticOvercharge
Set-Location .\KineticOvercharge
.\KineticOvercharge.exe
```

Use a new destination folder for each build to avoid mixing versions. If the repository lives inside a container that your SSH account cannot see, download the ZIP from the workspace file explorer instead.

## Launch a desktop build

The desktop archive includes the runtime. You only need Godot to edit or export the project.

- **Windows x86-64** — Extract the entire Windows ZIP and run `KineticOvercharge.exe`. The PowerShell example above already does this.
- **Linux x86-64 desktop** — Extract the Linux ZIP, open a terminal in the extracted directory and run the following.

```bash
chmod +x KineticOvercharge.x86_64
./KineticOvercharge.x86_64
```

With no game arguments the desktop build opens at home. Choose [Solo training](PLAY.md#solo-training) for class practice or [Bot match](PLAY.md#bot-match) for offline 2v2. For a runway start, select **Create lobby > Time trial > Overcharge > Hub Circuit > Launch game**. You should see the starting runway, a lime gate and a timer. The timer starts when you move. Check **Esc > Settings > Controls** before takeoff. Older layouts migrate to the new defaults while preserving custom bindings where possible. **Defaults > Save** replaces your layout. Try **Q** to boost and tap **Shift** in the air to deploy wings using the [first flight guide](PLAY.md#first-flight).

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

Run the opt-in check with `.\scripts\windows\godot.ps1 --headless --script res://tests/relay.gd`. It uses only the private file, exchanges only relay candidates and requires a ping and reply. A passing local check still leaves the two-network trial open.

To check gameplay through a relay, run `.\scripts\windows\godot.ps1 --headless --script res://tests/room_session.gd '--' --relay-only` using an isolated profile with the same private file. The local signaling fixture only forwards relay candidates. The test checks movement, a role swap, rejoining and a map change. It saves a test loadout in the selected profile.

If the room service is unavailable during an invite, the lobby stays local and you can try **Invite friends** again. After a room is published, a signaling outage hides the code while the host reconnects. Existing WebRTC sessions can continue. If a guest loses their game connection, the join screen keeps the previous code for a retry.

### Verify a session across networks

Use the same Windows build on two separate networks. Have pilot A host Pursuit and pilot B join by code. Take turns moving and have each pilot describe what they see. A presses **X** to swap roles. Confirm the change on both screens. B returns home, rejoins the same room and repeats the movement check with A. Record elapsed join and reconnect times and any failures in the [trial sheet](.scratch/private-playtest/trial.md). Remove names, addresses, codes and identifiers before sharing evidence.

### Developer network checks

The command-line ENet server and local WebRTC signaling fixtures support regression tests only. Keep their test addresses and tokens separate from in-game room codes. Run `.\scripts\windows\test.ps1 -WebRTCOnly` for the two local game processes and `.\scripts\rtc\test-signal.ps1` for the standalone signaling checks. See [loopback commands](game/README.md#manual-commands) for direct ENet tests. For a headless arena test, append `--arena=neon-district` to the executable’s game arguments after `--`.

The [room signaling client](game/peer_signaling.gd) defaults to PeerJS Cloud. [Public ICE configuration](game/public_ice.gd) uses Cloudflare STUN and Metered Open Relay public static authentication. The public TURN credentials are shared. For isolated tests, `KO_PEER_SERVER` overrides the signaling endpoint and `KO_ICE_SERVERS` overrides the ICE server list with a JSON array.

## Run from source

Use Git and **Godot 4.8 Standard**. The project uses GDScript and the Compatibility renderer. If you already have the repository, open its root and skip cloning.

```bash
git clone https://github.com/StanleyNeoh/kinetic-overcharge.git
cd kinetic-overcharge
```

[Install the local editor](#local-editor-setup), then follow the [Linux x86-64](docs/agents/godot-linux.md) or [Windows x64](docs/agents/godot-windows.md) guide to open the project and run the movement checks.

Import `game/project.godot` in the Godot Project Manager, open the project and press **F5**. For command-line use, put the Godot executable on your PATH as `godot`, or substitute its full path. Run these commands from the repository root.

```bash
godot --version
godot --headless --path game --import
godot --path game
```

The last command opens a graphical window. On a VPS without a display, use the headless tests or server instead.

### Verify the checkout

Run the import command above once before testing. From the repository root, run the movement checks.

```bash
godot --headless --path game --script res://tests/run.gd
```

Expect a completion line with zero failures. The [two-process test](game/README.md) also verifies movement and a replicated catch on loopback. Stop any existing game server on UDP 39125 first. A loopback pass leaves internet connectivity unverified.

## Export desktop builds

On Windows, install the matching [export templates](docs/agents/godot-windows.md#export-requirements) and run `.\scripts\windows\build.ps1 -Platform Both` from the repository root. Omit `-Platform Both` for Windows alone.

For packaged ZIPs on Linux, use the [automation scripts](#linux-automation). For a manual export with a separately installed Godot editor, install the **4.8** export templates through Godot’s **Editor → Manage Export Templates**. Run the import step first. From the repository root, use Bash on Linux or macOS.

```bash
mkdir -p build/windows build/linux
godot --headless --path game --export-release "Windows Desktop" ../build/windows/KineticOvercharge.exe
godot --headless --path game --export-release Linux ../build/linux/KineticOvercharge.x86_64
```

In PowerShell, create the folders with `New-Item -ItemType Directory -Force build/windows, build/linux`, then run the same Godot commands. Godot resolves these output paths relative to the project inside `game/`. The commands create executable and PCK pairs. They do not create ZIP archives. Keep platform outputs separate because the PCK filenames match.

## Contents and rollback

Arena geometry, flight suits and effects are generated by the game. Keep Godot's `Godot-Licenses.txt`, the matching [WebRTC native 1.2.2 library](game/addons/webrtc_native/README.md) and all `LICENSE.*` files beside each executable. Raw editor exports need the player guide and notices added before sharing.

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
