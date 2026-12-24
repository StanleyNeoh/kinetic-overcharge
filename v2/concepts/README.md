# V2 source assets

[V2 documentation](../docs/README.md) · [Art direction](../docs/art-direction.md) · [Field kit](../docs/field-kit/index.html)

The [game loader](../game/assets.gd) reads [pilot rigs](round-2/characters/README.md), [equipment](round-2/equipment/README.md), [arena art](round-2/maps/README.md) and material maps from `round-2/`. The [export plugin](../game/addons/v2_assets/plugin.gd) packs the runtime selection.

## Rebuild assets

- [Pilot generator](round-2/tools/ink-02/build.py) uses the [base rig generator](round-1/tools/flight-01/build.py), [MakeHuman anatomy and CC0 notices](round-1/tools/flight-01/anatomy.zip) and [Poly Haven materials](round-1/characters/rogue/materials/README.md). Keep these inputs in place for [rig checks](../docs/studies/pilots/README.md#rebuild-and-verify).
- [Equipment tools](round-2/tools/equipment/) produce the [props and camera views](../docs/studies/equipment/README.md).
- The [Blender map generator](round-2/tools/arenas/README.md) feeds a separate [Godot preview](../tooling/preview/project.godot). Open [Preview Arenas.cmd](../Preview%20Arenas.cmd) to inspect those models. Edit [district scripts](../game/district/worlds/) to change playable geometry.
