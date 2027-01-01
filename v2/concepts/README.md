# V2 source assets

[V2 documentation](../docs/README.md) · [Art direction](../docs/art-direction.md) · [Field kit](../docs/field-kit/index.html)

The [game loader](../game/assets.gd) reads [pilot rigs](round-2/characters/README.md), [equipment](round-2/equipment/README.md), [arena art](round-2/maps/README.md) and material maps from `round-2/`. The [export plugin](../game/addons/v2_assets/plugin.gd) packs the runtime selection.

The [landing page illustrations and recordings](landing/README.md) are used only by the website. See the [capture instructions](../docs/landing.md#record-the-game).

## Rebuild assets

- [Pilot generator](round-2/tools/ink-02/build.py) uses the [base rig generator](round-1/tools/flight-01/build.py), [MakeHuman anatomy and CC0 notices](round-1/tools/flight-01/anatomy.zip) and [Poly Haven materials](round-1/characters/rogue/materials/README.md). Keep these inputs in place for [rig checks](../docs/studies/pilots/README.md#rebuild-and-verify).
- [Equipment tools](round-2/tools/equipment/) produce the [props and camera views](../docs/studies/equipment/README.md).
- The [Blender map generator](round-2/tools/arenas/README.md) feeds a separate [Godot preview](../tooling/preview/project.godot). Open [Preview Arenas.cmd](../Preview%20Arenas.cmd) to inspect those models. Edit [district scripts](../game/district/worlds/) to change playable geometry.

## Game audio

Keep `v2/concepts/round-2/audio/` when clearing local builds. The game reads `flight.ogg` and `reviewed.bank` here. The local `private/` directory holds original generated recordings, review files and editable mixes. Back up the whole audio folder separately before removing ignored files or replacing a checkout. Git ignores both the bank and `private/`.

[Flight](round-2/audio/flight.ogg) is an original instrumental generated with OpenAI Sound for V2. A six-second crossfade between the outro and intro creates the 66-second stereo loop. The [pistol shot](round-2/audio/sidearm.wav) and [rocket detonation](round-2/audio/explosion.wav) are separate OpenAI Sound effects edited to mono at 48 kHz. The builder combines them with edits from the local Sonniss GDC 2026 Part 9 collection. Keep the original Sonniss recordings, audition copies and standalone bank private. The [export plugin](../game/addons/v2_assets/plugin.gd) embeds the game edits when building from a workstation with the bank.

Run the [audio builder](round-2/tools/audio/build-bank.ps1) from the repository root in a fresh PowerShell session. It looks for FFmpeg on PATH and under `.tools/windows`. Supply `-FFmpeg` with the path to the executable to override discovery.

```powershell
.\v2\concepts\round-2\tools\audio\build-bank.ps1 -Library 'D:\_x'
```

The builder writes `v2/concepts/round-2/audio/reviewed.bank` and refreshes the local [listening page](../tooling/sonniss/README.md). Later runs can reuse the catalog without `-Library`. The [audio check](../game/tests/audio_mix.gd) accepts `--capture` after Godot's `--` separator. It records a scripted Reactor flight to `user://audio-mix.wav`. Pass the resulting path with `-Capture` when building to include the master output in the listening page.
