# Studio hand and weapon prototypes

[Round 1 field kit](../../field-kit/index.html#toss) · [Storyboard](../../storyboard/README.md) · [Study index](../README.md) · [Study schema](../../../../../docs/agents/schemas/art-study.md)

## Rogue · Studio 02 · Coin toss

20 December 2026 · Archived test · [Godot animation](../../../../concepts/round-1/characters/rogue/studio-02-toss.webp) · [Still](../../../../concepts/round-1/characters/rogue/studio-02-godot.png) · [Cycles render](../../../../concepts/round-1/characters/rogue/studio-02.png) · [Blender](../../../../concepts/round-1/characters/rogue/studio-02.blend) · [GLB](../../../../concepts/round-1/characters/rogue/studio-02.glb)

Can the thumb hold a readable pose while the coin moves smoothly? The one-second clip keys the left wrist and thumb separately. Blender holds each major pose for at least two frames at 24 fps. At frame 8 the coin leaves the hand. Its trajectory is illustrative. In play, the game must own the coin’s motion after release.

The grip wraps farther around the revolver. The new angle exposes the cylinder, recessed barrel panels and chipped enamel. The glove and sleeve materials use [Poly Haven surface maps](../../../../concepts/round-1/characters/rogue/materials/README.md). The finger joints still read as separate forms, especially along the right grip. Only the left wrist and thumb have independent motion in this pose.

### Verification

Blender 5.3.1 exported seven meshes and one clip named `Rogue toss`. Godot 4.8 loaded 61,028 triangles from a 9,689,440-byte GLB. [The import check](../../../../concepts/round-1/tools/first-person/check_rogue.gd) verified colour, UVs, tangents, normal and roughness textures on both hands, motion at release and a held thumb during flight. Coin displacement was 2.88 m from first to last frame.

The first export split the clip, lost dye colours and lacked some tangents. A single scene clip, a supported colour multiply node and triangulation fixed those issues. The exporter sampled held poses linearly, so the generator writes STEP interpolation for the two joints. The initial canvas capture had incorrect alpha. [The preview](../../../../concepts/round-1/tools/first-person/preview_rogue.gd) places the [Overcharge painting](../../../../concepts/round-2/maps/overcharge/study-01.png) behind the model on an unlit plane instead.

The 1280 × 720 preview uses Godot Compatibility on a GeForce RTX 2060. The WebP adds pauses at both ends for review. No playable arena, network session or browser performance test was run.

### Reproduce from the repository root

The generator rewrites the Studio 02 files. Save hand edits under a separate name first. Set `$blender` to Blender 5.3.1 and `$godot` to the [Windows console executable](../../../../../docs/agents/godot-windows.md).

```powershell
$study = "$PWD/v2/concepts/round-1/tools/first-person"
$model = "$PWD/v2/concepts/round-1/characters/rogue"
& $blender --background --factory-startup --python-exit-code 1 --python "$study/build_rogue.py" -- final
& $godot --headless --path v2/tooling/preview --script "$study/check_rogue.gd" -- "$model/studio-02.glb"
& $godot --rendering-method gl_compatibility --windowed --resolution 1280x720 --path v2/tooling/preview --script "$study/preview_rogue.gd" -- $model "$PWD/build/rogue-toss"
```

## Rogue · Studio 01 · Static prototype

20 December 2026 · [Cycles render](../../../../concepts/round-1/characters/rogue/studio-01.png) · [Editable Blender file](../../../../concepts/round-1/characters/rogue/studio-01.blend) · [GLB](../../../../concepts/round-1/characters/rogue/studio-01.glb)

The first pose used procedural materials. The 1600 × 900 render leaves the centre clear. Finger shapes and sleeve folds still need refinement. The first GLB preserves base colours without grain. The [generator](../../../../concepts/round-1/tools/first-person/build_rogue.py) now builds Studio 02.

Godot 4.8 loaded six meshes with combined bounds of approximately 0.75 × 0.34 × 0.49 m. The first check read transforms before the scene entered the tree. Deferring the check fixed the measurement. The [headless check](../../../../concepts/round-1/tools/first-person/check_rogue.gd) accepts the absolute GLB path after `--`. This verifies loading and scale only. No rig, animation or gameplay integration yet.
