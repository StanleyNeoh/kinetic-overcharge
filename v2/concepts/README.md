# V2 art and preview tools

[Concept documentation](../docs/README.md) · [Current field kit](../docs/round-2/field-kit/index.html) · [Comparison gallery](../docs/round-2/studies/build-process/index.html) · [All field kits](../../docs/index.html)

V2 is in visual development. Each round keeps its source artwork and generators together. Keep findings, screenshots used as evidence and field kits under the matching round in [V2 documentation](../docs/README.md).

| Round | Source files | Reproduction and review |
| --- | --- | --- |
| V2.2 · Ink, current | [Pilots and turnarounds](round-2/characters/README.md) · [Maps](round-2/maps/README.md) · [Ink 02 generator](round-2/tools/ink-02/build.py) | [Current rigs and poses](../docs/round-2/studies/ink-02/README.md) · [Earlier Rogue test](../docs/round-2/studies/rogue-ink-01/README.md) |
| V2.1 · Studio, archived | [Studio models](round-1/characters/README.md) · [Base rig generator](round-1/tools/flight-01/build.py) · [Hand generator](round-1/tools/first-person/build_rogue.py) | [Flight 01](../docs/round-1/studies/flight-01/README.md) · [Coin toss](../docs/round-1/studies/first-person/README.md) |
| V2.0 · Original worlds, archived | [World boards and briefs](round-0/worlds/) · [Brief template](round-0/worlds/template.md) | [Storyboard](../docs/round-0/storyboard/README.md) · [Catalogue refresh](../docs/round-0/field-kit/README.md) |

## Review a model

The [Godot 4.8 preview project](../tooling/preview/project.godot) hosts review scripts and the [arena prototype](../docs/round-2/studies/arenas/README.md). Scripts load GLBs directly from the concept folders. Keeping the preview separate prevents the editor from importing the Blender sources and archived artwork.

Run the following from the repository root after [Windows editor setup](../../docs/agents/godot-windows.md). It checks the Studio hand mesh, materials, coin release and thumb motion without modifying any art.

```powershell
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
$studio = "$PWD/v2/concepts/round-1"
& $godot --headless --path v2/tooling/preview --script "$studio/tools/first-person/check_rogue.gd" -- "$studio/characters/rogue/studio-02.glb"
```

The [build catalogue](../docs/round-2/studies/build-process/README.md) explains which Studio rig inputs Ink still reads and which review images can be rebuilt. Keep those inputs available when working on Ink. Temporary renders go under the repository’s `build/` folder.
