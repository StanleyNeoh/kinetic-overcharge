# Kinetic Overcharge

A first-person movement game about turning a chase around. Dive to build speed, skim a wall, then flare your wings to make a pursuer overshoot.

**Playable prototype** · Godot 4.8 Standard · Windows and Linux x86-64 · Offline practice, bot matches, time trials, two-pilot Pursuit or private teams up to 4v4

[Setup guide](SETUP.md) · [Controls](PLAY.md) · [Play with friends](PLAY.md#play-with-friends) · [Playtest backlog](.scratch/private-playtest/README.md)

![First-person view from the starting runway towards the lime course gate and central ring](docs/images/pursuit-prototype.png)

## Start playing

- **Have a build?** Extract the ZIP, keep all files together, and launch KineticOvercharge. [Download an existing build from your VPS](SETUP.md#download-a-build-from-a-vps).
- **Have the source?** Use the bundled Godot 4.8 Standard editor for [Linux](docs/agents/godot-linux.md) or [Windows](docs/agents/godot-windows.md). Open [game/project.godot](game/project.godot) and press **F5**. [Set up development](SETUP.md#run-from-source).
- **Sharing with friends?** Send the full ZIP and checksum privately. Everyone should match the revision in `BUILD.txt`. See the [Windows handoff](WINDOWS_HANDOFF.md).

## First flight

Pick **Choose arena → Overcharge** at home. For a runway start, choose **Time trial → Hub Circuit → Start trial → Enter arena**. Sprint with **W + Shift**, jump with **Space** and release both Shift and Space. Look slightly up, press **Q** to boost and tap **Shift** in the air to open your wings. Hold **Space** to steer with the mouse. Release it to look around and hold **S** to brake. **W** steers the glide. Dive or boost to gain speed. Climbing costs speed, so let the nose drop if you stall. Boosts stack without a cooldown and cost 10 HP each. At 10 HP or less, the next pulse kills you. Press **Esc** to check **Controls**. Offline play pauses while online play continues.

Press **Backspace** to restart the trial. Choose **Esc → Home** to switch maps. Explore [12 timed routes across ten arenas](PLAY.md#time-trial) with the launcher or optional grapple in [slot 3](PLAY.md#movement-tools).

Use [Solo training](PLAY.md#solo-training) to try all three classes against two passive targets, or join a bot for a [2v2 Bot match](PLAY.md#bot-match). Press **E** for the weapon ability in **1** or **2**, or a melee strike in **3**.

## Start a room

Use matching builds and an Internet connection. The host chooses the mode, arena and [modifier](PLAY.md#private-room-modifiers), selects **Host room**, then uses **Copy code** on the flight brief or under **Esc**. Share the code privately. Guests choose **Join room**, type or paste the eight characters and press **Enter**. Everyone selects **Enter arena**. No Steam or Epic account required. See [room setup and privacy](SETUP.md#room-codes).

Stay in unarmed Pursuit for a two-player chase, or open **Tab > Team sandbox** before a third pilot joins. Choose Hacker, Operator or Rogue and try Last Team Standing or Elimination. See [controls and match rules](PLAY.md).

[Local checks](.scratch/private-playtest/README.md#local-evidence) cover eight-pilot loopback and reconnects. Play across separate networks, relay connectivity and experienced 4v4 sessions remain unverified.

## Test and build on Windows

In PowerShell, run `.\scripts\windows\test.ps1` from the repository root. Use `.\scripts\windows\build.ps1` for a Windows export after installing the [export templates](docs/agents/godot-windows.md#export-requirements).

## Build on a Linux VPS

After installing the [prerequisites](SETUP.md#linux-automation), run this command from the repository root on Linux x86-64.

```bash
./scripts/linux/verify-playtest.sh
```

Find the two ZIP archives and SHA-256 checksums in `build/`. [Download the build](SETUP.md#download-a-build-from-a-vps) and [start a room](#start-a-room) from home. The scripts install Godot in `.tools/` inside this checkout.

## Project guide

| Goal | Start here |
| --- | --- |
| Run tests or export desktop builds | [Developer commands](game/README.md) |
| Understand movement and class terminology | [Glossary](GLOSSARY.md) |
| Review design choices and tuning targets | [Design decisions](docs/design-decisions.md) and [prototype plan](docs/prototype.md) |
| Review playtest sequencing | [Original Pursuit trial](docs/adr/0001-unarmed-online-pursuit.md) and [private team trial](docs/adr/0002-private-team-trial.md) |
| Pick up remaining work | [Private playtest spec](.scratch/private-playtest/spec.md) and [44 tickets](.scratch/private-playtest/README.md) |
| See the original visual direction | [Design handoff and concept art](docs/initial-draft/Kinetic_Overcharge_Handoff_v3.md) |
