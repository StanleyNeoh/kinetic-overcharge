# Kinetic Overcharge setup

Choose the steps that match what you have.

| Starting point | Instructions |
| --- | --- |
| The game was built on a VPS and you play on Windows | [Download a build](#download-a-build-from-a-vps), then [launch it locally](#launch-a-desktop-build) |
| Two players on the same network | [Play on a LAN](#play-on-a-lan) |
| Two players on different networks | [Host on a Linux VPS](#host-on-a-linux-vps) |
| Fresh Git checkout | [Run from source](#run-from-source) or [export desktop builds](#export-desktop-builds) |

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

You should see the starting runway, a lime gate and a timer. Move off the start to begin the run. See [controls and first flight](PLAY.md).

## Play on a LAN

1. Launch the same version on both computers. Press **Esc** on each.
2. On the host, enter a temporary room code and select **Host on this PC**.
3. On the guest, replace `127.0.0.1` with the host’s LAN address, enter the same code and select **Join room**.
4. Look for **Connected** on the guest. The host presses **G** to toggle tag and **X** to swap roles. The online menu leaves the session running.

## Host on a Linux VPS

Use a Linux x86-64 machine with a reachable address. The VPS runs the simulation without a display. Both players run desktop clients. The server supports two clients.

> [!IMPORTANT]
> The prototype uses direct ENet connections on **UDP 39125**. It has no managed relay or NAT traversal. Use a trusted private network or restrict inbound UDP 39125 to the players’ addresses in both the VPS provider’s network rules and the operating system firewall. Use a throwaway room code of at most 32 characters. It is visible in process arguments and provides no encrypted authentication.

### Start the server

From the repository root on the VPS, use the existing Linux archive. Choose an empty extraction directory.

```bash
unzip build/KineticOvercharge-linux.zip -d build/server
cd build/server
chmod +x KineticOvercharge.x86_64
./KineticOvercharge.x86_64 --headless -- --server --room=practice42
```

If you exported from source, use the same launch command inside `build/linux/`. When transferring a build to another machine, copy the executable and its matching `KineticOvercharge.pck` together.

Look for `Hosting on UDP 39125`. Leave the process running. **Ctrl+C** stops it and disconnects both players. For a session that survives closing SSH, start the server inside a terminal multiplexer such as tmux.

### Join from both PCs

Press **Esc**, enter the VPS address or hostname without a URL scheme or port, enter the matching code and select **Join room**. Both players join as guests. The server prints `Pilot joined` for each connection. Dedicated sessions start in tag mode. The first guest controls **G** and **X**.

To check the session, move both pilots, approach within two metres with an unobstructed path and verify that both displays count one catch. Separate before trying again. The [online pursuit acceptance test](.scratch/private-playtest/issues/14-prove-unarmed-pursuit-with-friends.md) describes the longer playtest.

## Run from source

Use Git and **Godot 4.5.1 Standard**. The project uses GDScript and the Compatibility renderer. If you already have the repository, open its root and skip cloning.

```bash
git clone https://github.com/StanleyNeoh/kinetic-overcharge.git
cd kinetic-overcharge
```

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

Install the **4.5.1** export templates through Godot’s **Editor → Manage Export Templates**. Run the import step first. From the repository root, use Bash on Linux or macOS.

```bash
mkdir -p build/windows build/linux
godot --headless --path game --export-release "Windows Desktop" ../build/windows/KineticOvercharge.exe
godot --headless --path game --export-release Linux ../build/linux/KineticOvercharge.x86_64
```

In PowerShell, create the folders with `New-Item -ItemType Directory -Force build/windows, build/linux`, then run the same Godot commands. Godot resolves these output paths relative to the project inside `game/`. The commands create executable and PCK pairs. They do not create ZIP archives. Keep platform outputs separate because the PCK filenames match.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| No ZIP after cloning | Run the source project or export it. Build archives are local artifacts. |
| Missing game data | Extract both files from the same archive into one directory. Keep their original names. |
| Port unavailable | Stop the previous server or local host before starting another on the same machine. |
| Connection failed | Confirm the server is running and UDP 39125 is reachable from the player’s network. Loopback addresses only reach the current machine. |
| Session ended or code rejected | Check the exact room code, matching builds, available slots and server log. |
| No display on the VPS | Use the headless server command, including the standalone `--` before game arguments. |
