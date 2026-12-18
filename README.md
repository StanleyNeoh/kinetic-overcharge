# Kinetic Overcharge

A first-person movement game about turning a chase around. Dive to build speed, skim a wall, then flare your wings to make a pursuer overshoot.

[1.4.0 development](CHANGELOG.md#140-development) · Godot 4.8 Standard · Windows and Linux x86-64, macOS universal · Offline practice, bot matches, time trials, two-pilot Pursuit or private teams up to 4v4

[Setup guide](SETUP.md) · [Controls](PLAY.md) · [Play with friends](PLAY.md#play-with-friends) · [Changelog](CHANGELOG.md) · [Playtest progress](.scratch/private-playtest/README.md)

![First-person view from the starting runway towards the lime course gate and central ring](docs/images/pursuit-prototype.png)

## Start playing

- **Have a build?** Extract the ZIP, keep all files together, and launch KineticOvercharge. [Download an existing build from your VPS](SETUP.md#download-a-build-from-a-vps).
- **Have the source?** [Set up Godot 4.8 Standard](SETUP.md#local-editor-setup) for your platform, open [game/project.godot](game/project.godot) and press **F5**.
- **Sharing with friends?** Send the full ZIP and checksum privately. Everyone should match the revision in `BUILD.txt`. See the [Windows handoff](WINDOWS_HANDOFF.md).

## First flight

For a runway start, choose **Create lobby > Time trial > Overcharge > Hub Circuit > Launch game**. Sprint with **W + Shift**, hold **Space** to jump and glide, then aim slightly up and press **Q** to boost. Steer with the mouse and hold **S** to brake. Passing close alongside a wall switches you into a wall run. Keep holding **Space** past the edge to glide again or release to fold your wings. Dive or boost to gain speed. Climbing costs speed, so let the nose drop if you stall. Boosts stack without a cooldown and cost 16 HP each. At 16 HP or less, the next pulse kills you. Press **Esc** to check **Settings > Controls**. Offline play pauses while online play continues.

Press **Backspace** to restart. Choose **Esc > Return to lobby** to switch maps. Explore [14 timed routes](PLAY.md#time-trial) solo or with friends.

Choose **First flight** on Home or in **Practice** for a guided takeoff and landing. Open [Practice → School](PLAY.md#school) for 47 guided drills across six chapters. Choose **Receive attack** to experience an opponent's weapons and skills in first person.

Open [Practice → Training](PLAY.md#training) for Free World, three timed drills and five combat obstacle courses, or join a bot for a [2v2 Bot match](PLAY.md#bot-match). Press **E** for the weapon ability in **1** or **2**, or a melee strike in **3**.

## Start a room

Choose **Create lobby** to set the mode, arena and [modifier](PLAY.md#private-room-modifiers). Add bots to either team or use **Invite friends** and share the code privately. Guests choose **Join lobby** and start as spectators. Pick a team and class, then have the host choose **Launch game**. Set your callsign in **Settings** and press **F11** for fullscreen. Hold **V** for team voice or **B** for match voice, including spectators. Press **Y** for team text or **Enter** for match chat. See [room setup and privacy](SETUP.md#room-codes).

Stay in unarmed Pursuit for a two-player chase, or open **Tab > Team sandbox** before a third pilot joins. Choose Hacker, Operator or Rogue and try Last Team Standing or Elimination. See [controls and match rules](PLAY.md).

[Local checks](.scratch/private-playtest/README.md#local-evidence) cover eight-pilot loopback and reconnects. Play across separate networks, relay connectivity and experienced 4v4 sessions remain unverified.

## Create a release ZIP

Run `.\scripts\windows\release.ps1` in PowerShell or `bash scripts/linux/release.sh` in Bash. Append `macos` for Apple silicon and Intel Macs, `both` for Windows and Linux or `all` for all three. Find versioned ZIPs and SHA-256 checksums in `build/releases/`. See [release setup and versioning](SETUP.md#versioned-releases).

## Test and build on Windows or Linux

From the repository root, run the command for your platform. Install the [Linux prerequisites](SETUP.md#prepare-the-machine) first on Linux.

| Task | Windows PowerShell | Linux Bash |
| --- | --- | --- |
| Editor and import | `.\scripts\windows\setup-godot.ps1 -EditorOnly` | `bash scripts/linux/setup-godot.sh --editor-only` |
| Movement and loopback | `.\scripts\windows\test.ps1` | `bash scripts/linux/test.sh` |
| Local WebRTC | `.\scripts\windows\test-webrtc.ps1` | `bash scripts/linux/test-webrtc.sh` |
| Eight-player teams | `.\scripts\windows\test-team-network.ps1` | `bash scripts/linux/test-team-network.sh` |
| Full setup, tests and both releases | `.\scripts\windows\verify-playtest.ps1` | `bash scripts/linux/verify-playtest.sh` |

See the [complete command table](SETUP.md#desktop-commands) for individual checks, server launchers and previews. Full verification installs Godot and both desktop templates, then writes the ZIPs and their checksums to `build/releases/`. [Download a remote build](SETUP.md#download-a-build-from-a-vps).

## Project guide

| Goal | Start here |
| --- | --- |
| Run tests or export desktop builds | [Developer commands](game/README.md) |
| Understand movement and class terminology | [Glossary](GLOSSARY.md) |
| Review design choices and tuning targets | [Design decisions](docs/design-decisions.md) and [prototype plan](docs/prototype.md) |
| Review playtest sequencing | [Original Pursuit trial](docs/adr/0001-unarmed-online-pursuit.md) and [private team trial](docs/adr/0002-private-team-trial.md) |
| Pick up remaining work | [Private playtest spec](.scratch/private-playtest/spec.md) and [final playtest #45](.scratch/private-playtest/issues/45-final-playtest.md) |
| See the original visual direction | [Design handoff and concept art](docs/initial-draft/Kinetic_Overcharge_Handoff_v3.md) |
