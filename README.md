# Kinetic Overcharge

A first-person movement game for up to eight players. Dive to build speed, skim a wall, then flare your wings to make a pursuer overshoot. Race the clock, chase a friend in Pursuit or fight in teams of up to four.

[All field kits](docs/index.html) · [V2 code map](v2/docs/README.md) · [Documentation](docs/README.md) · [Shared conventions](docs/agents/README.md)

**[V2](v2/game/README.md) is the active game.** Use V2 for gameplay, bot AI, tests, builds and art. Each game owns its code, tests and build scripts. See [standalone checks](v2/docs/studies/standalone/README.md).

[V2 field kit](v2/docs/field-kit/index.html) · [Arena atlas](v2/docs/studies/arena-plans/index.html) · [50 flight courses](v2/docs/studies/arena-plans/index.html#flights) · [Art and generators](v2/concepts/README.md) · [Pilot models](v2/concepts/round-2/characters/README.md)

![Overcharge arena in V2](v2/game/previews/overcharge.jpg)

## Play V2

[Download the latest desktop release](https://github.com/StanleyNeoh/kinetic-overcharge/releases/latest) · [Build the landing page](v2/docs/landing.md)

Open [Play V2.cmd](v2/Play%20V2.cmd) with the local editor installed or [launch the extracted desktop build](v2/scripts/PLAY.md). Choose **Explore** to visit the ten arenas alone. The [game guide](v2/game/README.md) covers lobbies, the art gallery and pilot showcase.

## Develop V2

Run commands from the repository root. Follow [local editor setup](v2/game/README.md#local-editor-setup) for Godot 4.8 Standard. Open [v2/game/project.godot](v2/game/project.godot) and press **F5**.

| Task | Windows PowerShell | Linux or macOS Bash |
| --- | --- | --- |
| Install the editor and desktop templates, then import V2 | `.\v2\scripts\powershell\setup-godot.ps1` | `bash v2/scripts/bash/setup-godot.sh` |
| Build locally | `.\v2\scripts\powershell\build.ps1` | `bash v2/scripts/bash/build.sh` |
| Package all three desktops | `.\v2\scripts\powershell\release.ps1 all` | `bash v2/scripts/bash/release.sh all` |

See [V2 tests](v2/game/README.md#verify), [build and release options](v2/game/README.md#desktop-builds-and-releases) and [game and art studies](v2/docs/studies/README.md).

## V1 · Original game

[V1](v1/docs/README.md) runs independently. Its [play guide](v1/docs/v1.0/PLAY.md), [setup and builds](v1/docs/v1.0/SETUP.md) and [test tools](v1/tooling/tests/README.md) cover the original game.
