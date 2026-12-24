# Kinetic Overcharge

A first-person movement game for up to eight players. Dive to build speed, skim a wall, then flare your wings to make a pursuer overshoot. Race the clock, chase a friend in Pursuit or fight in teams of up to four.

[All field kits](docs/index.html) · [Documentation index](docs/README.md) · [Shared conventions](docs/agents/README.md)

**[V2.2 Ink](v2/game/README.md) is the active game.** Use V2 for gameplay, bot AI, tests, builds and art. The two versions can be built independently.

[Ink field kit](v2/docs/round-2/field-kit/index.html) · [Arena atlas](v2/docs/round-2/studies/arena-plans/index.html) · [50 flight courses](v2/docs/round-2/studies/arena-plans/index.html#flights) · [Art and generators](v2/concepts/README.md) · [Pilot models](v2/concepts/round-2/characters/README.md)

![Overcharge arena in Ink](v2/docs/round-2/studies/arenas/captures/overcharge-approach.webp)

## Play Ink

Open [Play Ink.cmd](v2/Play%20Ink.cmd) with the local editor installed or [launch the extracted desktop build](v2/scripts/PLAY.md). Choose **Explore** to visit the ten arenas alone. The [game guide](v2/game/README.md) covers lobbies, the art gallery and pilot showcase.

## Develop Ink

Run commands from the repository root. Follow [local editor setup](v2/game/README.md#local-editor-setup) for Godot 4.8 Standard. Open [v2/game/project.godot](v2/game/project.godot) and press **F5**.

| Task | Windows PowerShell | Linux or macOS Bash |
| --- | --- | --- |
| Install the editor and desktop templates, then import Ink | `.\v2\scripts\powershell\setup-godot.ps1` | `bash v2/scripts/bash/setup-godot.sh` |
| Build locally | `.\v2\scripts\powershell\build.ps1` | `bash v2/scripts/bash/build.sh` |
| Package all three desktops | `.\v2\scripts\powershell\release.ps1 all` | `bash v2/scripts/bash/release.sh all` |

See [Ink tests](v2/game/README.md#verify), [build and release options](v2/game/README.md#desktop-builds-and-releases) and [game and art studies](v2/docs/round-2/studies/README.md).

## V1 archive

[V1](v1/docs/README.md) remains available for historical comparisons. Its [play guide](v1/docs/v1.0/PLAY.md), [setup and builds](v1/docs/v1.0/SETUP.md) and [test tools](v1/tooling/tests/README.md) cover the original game.
