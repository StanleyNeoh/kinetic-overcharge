# Kinetic Overcharge

A first-person movement game about turning a chase around. Dive to build speed, skim a wall, then flare your wings to make a pursuer overshoot.

**Playable prototype** · Godot 4.8 Standard · Windows and Linux x86-64 · Solo or two players

[Setup guide](SETUP.md) · [Controls](PLAY.md) · [Host on a VPS](SETUP.md#host-on-a-linux-vps) · [Playtest backlog](.scratch/private-playtest/README.md)

![First-person view from the starting runway towards the lime course gate and central ring](docs/images/pursuit-prototype.png)

## Start playing

- **Have a build?** Extract the ZIP, keep all files together, and launch KineticOvercharge. [Download an existing build from your VPS](SETUP.md#download-a-build-from-a-vps).
- **Have the source?** Use the bundled Godot 4.8 Standard editor for [Linux](docs/agents/godot-linux.md) or [Windows](docs/agents/godot-windows.md). Open [game/project.godot](game/project.godot) and press **F5**. [Set up development](SETUP.md#run-from-source).
- **Playing with a friend?** Try [account-free WebRTC rooms](SETUP.md#webrtc-rooms), [direct LAN hosting](SETUP.md#play-on-a-lan) or [a dedicated Linux server](SETUP.md#host-on-a-linux-vps). Both players need compatible builds.

## Test and build on Windows

In PowerShell, run `.\scripts\windows\test.ps1` from the repository root. Use `.\scripts\windows\build.ps1` for a Windows export after installing the [export templates](docs/agents/godot-windows.md#export-requirements).

## Build on a Linux VPS

After installing the [prerequisites](SETUP.md#linux-automation), run this command from the repository root on Linux x86-64.

```bash
./scripts/linux/verify-playtest.sh
```

Find the two ZIP archives and SHA-256 checksums in `build/`. To play together, [start the Linux server](SETUP.md#start-the-server) and [download the Windows build](SETUP.md#download-a-build-from-a-vps). The scripts install Godot in `.tools/` inside this checkout.

## First flight

Follow the lime gates in order. Hold **W**, jump with **Space**, look slightly upward and press **V** to boost. Tap **Shift** to deploy the wings. Hold **Alt** to steer with the mouse and release it to look around freely. **Ctrl** brakes in flight and slides on landing.

Press **T** in solo practice to disable impact damage while learning the eight-gate course. **R** restarts the run. **Esc** opens the session menu. See [PLAY.md](PLAY.md) for blast direction, wall runs, tag and other controls.

## What works today

Solo time trials, free pursuit and proximity tag share the same greybox arena. Players can chain boosts, glide backwards, ride launch channels and carry momentum through shallow landings. A direct host or dedicated server runs the two-player session.

The next milestone is a sustained chase between two friends on separate networks. Windows loopback checks cover movement and a catch. Play across separate networks still needs validation. Class abilities, combat and team matches are planned for later.

## Project guide

| Goal | Start here |
| --- | --- |
| Run tests or export desktop builds | [Developer commands](game/README.md) |
| Understand movement and class terminology | [Glossary](GLOSSARY.md) |
| Review design choices and tuning targets | [Design decisions](docs/design-decisions.md) and [prototype plan](docs/prototype.md) |
| Understand why pursuit comes first | [Decision record](docs/adr/0001-unarmed-online-pursuit.md) |
| Pick up remaining work | [Private playtest spec](.scratch/private-playtest/spec.md) and [44 tickets](.scratch/private-playtest/README.md) |
| See the original visual direction | [Design handoff and concept art](docs/initial-draft/Kinetic_Overcharge_Handoff_v3.md) |
