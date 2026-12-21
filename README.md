# Kinetic Overcharge

A first-person movement game for up to eight players. Dive to build speed, skim a wall, then flare your wings to make a pursuer overshoot. Race the clock, chase a friend in Pursuit or fight in teams of up to four.

[All field kits](docs/index.html) · [Documentation index](docs/README.md) · [Shared conventions](docs/agents/README.md)

| Game | Source | Documentation |
| --- | --- | --- |
| V1 · Playable | [Godot project](v1/game/README.md) · [Build scripts](v1/scripts/) · [Test tools](v1/tooling/tests/README.md) | [V1.0 guide](v1/docs/README.md) · [Play](v1/docs/v1.0/PLAY.md) · [Setup](v1/docs/v1.0/SETUP.md) |
| V2.2 · Playable Ink | [Godot project](v2/game/README.md) · [Build scripts](v2/scripts/) · [Art and generators](v2/concepts/README.md) · [Pilot models](v2/concepts/round-2/characters/README.md) | [Concept rounds](v2/docs/README.md) · [Current Ink field kit](v2/docs/round-2/field-kit/index.html) · [Arena atlas](v2/docs/round-2/studies/arena-plans/index.html) · [50 flight courses](v2/docs/round-2/studies/arena-plans/index.html#flights) |

![Sniper view across the arena](v1/docs/v1.0/field-kit/captures/sniper.png)

## Play Ink

Open [Play Ink.cmd](v2/Play%20Ink.cmd) with the local editor installed or [launch the extracted desktop build](v2/scripts/PLAY.md). Choose **Explore** to visit the ten arenas alone. The [game guide](v2/game/README.md) covers lobbies, the art gallery and pilot showcase.

To [build Ink for all three desktops](v2/game/README.md#desktop-builds-and-releases), run `.\v2\scripts\powershell\release.ps1 all` on Windows or `bash v2/scripts/bash/release.sh all` on Linux or macOS.

## Play V1

Extract the entire ZIP. Open **index.html** in desktop Chrome for the [browser build](v1/docs/v1.0/SETUP.md#browser-build-on-windows) or launch **KineticOvercharge** for a desktop build. Choose **Practice → First flight** to learn takeoff and landing. Open **Practice → School** for guided drills.

To [play with friends](v1/docs/v1.0/PLAY.md#play-with-friends), use matching builds, create a lobby and share the room code privately. Choose a team and class before the host launches the match.

## Develop V1

Set up [Godot 4.8 Standard](v1/docs/v1.0/SETUP.md#local-editor-setup), open [v1/game/project.godot](v1/game/project.godot) and press **F5**. See [tests and builds](v1/docs/v1.0/SETUP.md#desktop-commands) for Windows and Linux commands and [release packaging](v1/docs/v1.0/SETUP.md#versioned-releases) for desktop ZIPs.

Run commands from the repository root. Use `.\v1\scripts\powershell\build.ps1` on Windows or `bash v1/scripts/bash/build-linux.sh` on Linux. Local editor installs live in `.tools/` and generated files go to `build/`.
