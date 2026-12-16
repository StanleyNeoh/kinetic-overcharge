# Kinetic Overcharge setup

**Playing a downloaded build?** Extract the whole ZIP into a fresh folder. Follow the [player guide](PLAY.md) or the [Windows handoff](WINDOWS_HANDOFF.md). Share the ZIP and checksum privately. No editor or game account required.

| Starting point | Instructions |
| --- | --- |
| Windows x64 development PC | [Run PowerShell tests and exports](#windows-automation) |
| Linux VPS or development container | [Install Godot, test and package both platforms](#linux-automation) |
| The game was built on a VPS and you play on Windows | [Download a build](#download-a-build-from-a-vps), then [launch it locally](#launch-a-desktop-build) |
| Friends on the same network | [WebRTC rooms](#webrtc-rooms) or [direct LAN play](#play-on-a-lan) |
| Friends on different networks | [Private invites](#private-internet-invites) or [host on a Linux VPS](#host-on-a-linux-vps) |
| Fresh Git checkout | [Run from source](#run-from-source) or [export desktop builds](#export-desktop-builds) |

> [!IMPORTANT]
> **Upgrading an existing checkout:** Close the editor and stop the old server. Run setup again, then rebuild both clients and the server using Godot 4.8 Standard. Older clients cannot join the new session. The scripts keep each engine version in a separate directory.

## Windows automation

From the checkout root in PowerShell, run the bundled editor and tests without installing Godot system-wide.

```powershell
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

Run the scripts as your normal user. To skip the editor download, follow the [bundled Linux editor guide](docs/agents/godot-linux.md) first. You can stop there for development and headless tests.

For full verification and packaging, run the command below. Setup reuses the editor installed in `.tools/godot/4.8/`. It downloads missing components from the [Godot 4.8 Standard release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) and verifies each downloaded archive against its pinned SHA-512 hash. The separate export template archive is approximately 1.3 GB.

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
| `./scripts/linux/start-server.sh practice42` | Run the Linux build in the foreground until Ctrl+C. Replace the example room code. |
| `./scripts/linux/preview.sh` | Capture the startup view in `build/Preview.png`. Requires [graphics support](#optional-rendered-preview). |

### Installation and build outputs

The scripts select the editor under `.tools/godot/4.8/` and keep Godot’s data, configuration and caches there. No PATH changes, temporary environment script or system Godot install are required. Rerun setup from a fresh checkout or after losing the tool directory. On a container, persist the checkout on a volume to reuse the installation.

If you have downloaded the original release archives already, set `KO_ARCHIVES` to the directory containing `Godot_v4.8-stable_linux.x86_64.zip` and `Godot_v4.8-stable_export_templates.tpz`. For example, run `KO_ARCHIVES="$HOME/Downloads" ./scripts/linux/setup-godot.sh`. Installed files are reused. To force a clean reinstall, move the version directory aside first.

Exports use separate `build/windows/` and `build/linux/` folders. Each ZIP contains the matching executable and PCK, play instructions, Godot licence notices and a build identifier. Rebuild after source changes. Share the whole ZIP. To check both ZIPs on Linux, run

```bash
(cd build && sha256sum -c KineticOvercharge-windows.zip.sha256 KineticOvercharge-linux.zip.sha256)
```

On Windows, compare `Get-FileHash .\KineticOvercharge-windows.zip -Algorithm SHA256` against the matching checksum from the build machine. The ZIPs, checksums, test logs and local tools are ignored by Git.

For native Windows verification, launch the extracted executable on Windows, select **Choose arena > Overcharge**, then **Time trial > Hub Circuit > Start trial > Enter arena**, move on the runway, open the menu and quit. Record the revision, PCK SHA-256, Windows version, CPU, GPU and outcome in the included trial sheet. Keep this check pending until someone completes it.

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

With no game arguments the desktop build opens at home. Choose [Solo training](PLAY.md#solo-training) for class practice or [Bot match](PLAY.md#bot-match) for offline 2v2. For a runway start, select **Choose arena > Overcharge**, then **Time trial > Hub Circuit > Start trial**. Review the flight brief and select **Enter arena**. You should see the starting runway, a lime gate and a timer. The timer starts when you move. Check **Esc > Controls** before takeoff. Older layouts migrate to the new defaults while preserving custom bindings where possible. **Defaults > Save** replaces your layout. Try **Q** to boost and tap **Shift** in the air to deploy wings using the [first flight guide](PLAY.md#first-flight).

## Arena and room rules

Use the same `ko-12` build on all peers. At home select **Choose arena** for local play and hosted rooms. Choose a multiplayer mode and cycle **Modifier** before hosting. Guests receive the host’s arena and rule on connection. Changing maps requires a new room. See the [course list](PLAY.md#time-trial) and [private modifiers](PLAY.md#private-room-modifiers).

## Private Internet invites

Use matching builds. From offline play, choose **Esc > Home**. The host picks a multiplayer mode. Both players open **Internet invites / WebRTC > Internet / Private invite** at home. The host selects **Create invite**, then **Copy invite** and sends the complete text privately. The guest copies that text, selects **Paste invite**, then **Copy reply** and sends the result back. The host copies the reply and selects **Paste reply** within 120 seconds. The host can open **Esc > Internet invites** to repeat with a fresh invitation for each guest.

The default Internet exchange contacts Cloudflare STUN at `stun.cloudflare.com:3478`. Invites and replies contain network addresses and temporary credentials. Share only with trusted friends. The exchange needs no signaling account. STUN helps find a direct route. There is no built-in relay and no guarantee of connectivity across networks. For a restricted network, consider a [dedicated host](#host-on-a-linux-vps) or configure your own TURN service below.

Direct hosts can choose a team mode at home. For a two-pilot room, before pilot three joins the host selects **Tab > Team sandbox**. On a dedicated server, the first guest manages the room. Wait for the full roster before starting the match.

## WebRTC rooms

Use matching current builds with the WebRTC DLL or shared library. The earlier `4a007db` packages support ENet only. On a trusted LAN, both players open **Home > Internet invites / WebRTC > LAN / Direct**. As host, leave the address at `127.0.0.1`, select **WebRTC Create** and open **Esc > Copy LAN invite**. Guests copy the shared text and select **Paste LAN invite**. The embedded signaling service listens on all IPv4 interfaces on TCP 9080. Keep access limited to the test network. The host can also choose a code of 6 to 12 letters or digits.

For a command-line session, run the first command on the host and the second on the guest from the Windows export directory.

```powershell
.\KineticOvercharge.exe -- --rtc --host --room=DEMO42
.\KineticOvercharge.exe -- --rtc --join=192.168.1.20 --room=DEMO42
```

Replace the guest’s example address with the host’s LAN IP and choose a fresh code.

### Optional separate signaling service

With Godot 4.8 on PATH, start the service from the repository root.

```sh
godot --headless --script scripts/rtc/signal.gd -- --bind=127.0.0.1 --port=9080
```

This listens locally. For a trusted LAN, bind to the service machine’s LAN IP and enter its full URL such as `ws://192.168.1.30:9080` on **both** PCs. For remote tests, use a reachable TLS proxy with WebSocket support and a URL such as `wss://signal.example.org`. On the command line, add `--signal=URL` to both commands. Keep the service running throughout the session. Stop it with Ctrl+C afterward.

Signaling pairs the pilots. The creator runs the simulation. The LAN and separate signaling paths have no ICE servers configured by default. The Internet invite path uses the default STUN service above. Across networks, STUN can help find a direct route and TURN can relay traffic when that fails. To override the defaults, set `KO_ICE_SERVERS` on both PCs before launching from the same shell. Replace the examples with your provider’s endpoints and temporary credentials.

```powershell
$env:KO_ICE_SERVERS = '[{"urls":["stun:ice.example.org:3478"]},{"urls":["turn:ice.example.org:3478"],"username":"temporary","credential":"replace-me"}]'
```

Two-network WebRTC play remains unverified. For local Windows checks from the checkout root, run `.\scripts\windows\test.ps1 -WebRTCOnly` for the two game processes and `.\scripts\rtc\test-signal.ps1` for the standalone signaling protocol.

## Play on a LAN

For direct ENet play without signaling, use UDP 39125.

1. Launch the same version on both computers. Choose **Pursuit** for two pilots or a team mode for a larger group.
2. Select **Host room**. For an optional room code, instead open **Internet invites / WebRTC** at home, enter a temporary code under **LAN / Direct** and select **Host on this PC**.
3. On the guest, select **Join room** at home. Enter the host’s LAN address and any matching code and select **Join room**.
4. Look for **Connected** on the guest. Select **Enter arena** on the flight brief. In Pursuit, the host presses **G** to toggle tag and **X** to swap roles. The online menu leaves the session running.

## Host on a Linux VPS

Use a Linux x86-64 machine with a reachable address. The VPS runs the simulation without a display. Both players run desktop clients. The server supports two pilots in Pursuit and up to eight in Team sandbox.

> [!IMPORTANT]
> The dedicated server uses direct ENet connections on **UDP 39125**. It has no managed relay or NAT traversal. Use a trusted private network or restrict inbound UDP 39125 to the players’ addresses in both the VPS provider’s network rules and the operating system firewall. Use a throwaway room code of at most 32 characters. It is visible in process arguments and provides no encrypted authentication.

### Start the server

With a checkout and the [scripted Linux build](#linux-automation), start the server from the repository root.

```bash
./scripts/linux/start-server.sh practice42
```

You can also supply the code via `KO_ROOM`. The launcher passes it to the game as an argument. Stop and restart the server after rebuilding. If it runs inside Docker, publish UDP 39125 on the container, for example with `-p 39125:39125/udp` when creating it. If you cannot publish a port from the workspace, copy the Linux ZIP to the VPS host and launch it there.

**Archive only:** From the directory containing `build/`, extract the Linux archive into an empty folder and launch it directly.

```bash
unzip build/KineticOvercharge-linux.zip -d build/server
cd build/server
chmod +x KineticOvercharge.x86_64
./KineticOvercharge.x86_64 --headless -- --server --room=practice42
```

To choose a map on a dedicated server, append `--arena=orbit` or `--arena=neon-district` to the executable command after `--`. The [arena names](PLAY.md#time-trial) are case-insensitive. Use a hyphen for the space in Neon District. The default is Overcharge. The launcher script only accepts a room code, so use the executable directly for other maps.

If you exported from source, use the same launch command inside `build/linux/`. When transferring a build to another machine, copy the entire export directory.

Look for `Hosting on UDP 39125`. Leave the process running. **Ctrl+C** stops it and disconnects all players. For a session that survives closing SSH, start the server inside a terminal multiplexer such as tmux.

### Join from both PCs

Choose **Join room** at home, enter the VPS address or hostname without a URL scheme or port, enter the matching code and select **Join room**. Both players join as guests. The server prints `Pilot joined` for each connection. Dedicated sessions start in tag mode. The first guest controls **G** and **X**. For teams, that guest must select **Tab > Team sandbox** before pilot three joins. Alternatively append `--teams` to the server command to begin in the sandbox.

To check the session, move both pilots, approach within two metres with an unobstructed path and verify that both displays count one catch. Separate before trying again. The [online pursuit acceptance test](.scratch/private-playtest/issues/14-prove-unarmed-pursuit-with-friends.md) describes the longer playtest.

### Verify a session across networks

Before renting, check the rate and billing increment. Estimate cost as billable hours rounded up to the provider’s increment times hourly rate, plus storage, address and transfer charges. For example, 75 minutes billed by whole hours at a hypothetical $0.10/hour costs $0.20 before extras. Record the quote and final charge separately. Keep the public hostname or IP and UDP 39125 private. Give both players that endpoint and a fresh code privately. Neither client needs port forwarding.

1. Use the same Windows ZIP on two separate networks. From the extracted directory in PowerShell, run the following for each attempt. Leave PowerShell open, join through the menu and exit the game when done.

   ```powershell
   $log = Join-Path $env:TEMP ("ko-" + [guid]::NewGuid() + ".log")
   (Get-FileHash .\KineticOvercharge.pck -Algorithm SHA256).Hash
   Start-Process .\KineticOvercharge.exe -ArgumentList "--log-file `"$log`"" -Wait
   Get-Content -LiteralPath $log | Where-Object { $_ -cmatch '^(Connected|Host disconnected|LINK tick=[0-9]+ rtt_ms=[0-9]+ corrections=[0-9]+|CHASE [0-9]+\.[0-9]{2}s P[12] (catch|swap|tag|free|death|reset))$' }
   ```

2. Have A join first, then B. Take turns moving while the other reports the direction. A presses **X** once. Verify CHASE and EVADE exchange sides. B exits. Wait for the server to report `Pilot left`, then B relaunches and rejoins. Repeat movement and swap. Record failures and elapsed reconnect time. Identify players by join order per attempt since slot numbers can change.
3. Save only reviewed, filtered lines in the [trial record](.scratch/private-playtest/trial.md). Compare swap timestamps on both PCs with the server console. Each guest logs a LINK sample every 60 simulated ticks. Record the round-trip estimate in milliseconds and cumulative position corrections larger than 1 cm since joining. Treat missing lines as missing evidence. Keep raw logs private and delete them after review.
4. Stop the server with **Ctrl+C**, remove both firewall exceptions and any container port mapping, and release rented instances, disks and reserved addresses. Check billing for remaining resources and record the UTC end time.

## Run from source

Use Git and **Godot 4.8 Standard**. The project uses GDScript and the Compatibility renderer. If you already have the repository, open its root and skip cloning.

```bash
git clone https://github.com/StanleyNeoh/kinetic-overcharge.git
cd kinetic-overcharge
```

The checkout includes Godot 4.8 Standard for [Linux x86-64](docs/agents/godot-linux.md) and [Windows x64](docs/agents/godot-windows.md). Follow the guide for your platform to open the project and run the movement checks without a system Godot installation.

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
| Invite rejected | Use the correct LAN or Internet panel. Copy the full message, avoid expired or replaced invites and pair each reply with its own host invitation. |
| Connection stalls | Retry with a fresh exchange. Check for the WebRTC library and a reachable route. A successful local run cannot prove Internet connectivity. |
| Room full | Open Team sandbox before adding a third pilot. Check the size and join before starting a match. |
| Port unavailable | Stop the previous server or local host before starting another on the same machine. |
| ENet connection failed | Confirm the server is running and UDP 39125 is reachable from the player’s network. Loopback addresses only reach the current machine. |
| Session ended or code rejected | Check the exact room code, matching builds, available slots and server log. |
| No display on the VPS | Use the headless server command, including the standalone `--` before game arguments. |
