# From concept art to first person

20 December 2026 · [Field kit](../../field-kit/index.html) · [Gallery](index.html) · [Study schema](../../../agents/schemas/art-study.md) · [Arena notes](../../maps/README.md)

[Ink](../../../agents/decisions/0005-ink.md) guides the pilots and first-person equipment. [Studio studies](archive.html) are deprecated. Can players recognize each pilot’s hands by the shape and material of the gloves and cuffs before looking at the weapon?

## Character studies

The [Ink 02 rigs](../flight-ink/README.md) are the current Blender and Godot studies. Compare their [builds and poses](../../field-kit/index.html#trio/pose), [eyelids](../../field-kit/index.html#trio/eyes) and [matched portrait views](index.html#models). Check Operator’s [bare neck](../../field-kit/index.html#operator/nape) with the hair and armour hidden.

The archived [Flight 01 models](../pilots/README.md) bring the Studio designs into Blender and Godot. Compare the [posed lineup](archive/trio/flight-01.png) with the concept sheets below.

| Revision | Views | What to carry into a test |
| --- | --- | --- |
| 01 · Studio (archived) | [Full figures](archive/trio/studio.png) · [First person](archive/trio/studio-hands.png) | Use the volume of the cuffs, buckles and plates to place real geometry. Keep wear concentrated on contact edges. |
| 02 · Ink (selected) | [Group portrait](../../characters/trio/ink.png) · [First person](../../characters/trio/ink-hands.png) | Character refinement reference. Compare how each style separates overlapping fingers. |

Both are AI-generated concept images based on the [lineup](../../../v2.0/worlds/overcharge/study-01.png) and [Early Start](../early-start/early-start-01.png). Poses differ between studies. Neither is a controlled renderer comparison. The drawings guide the current models. First-person rigs and gameplay readability remain open.

| Pilot | Gesture to preserve | First-person test |
| --- | --- | --- |
| Hacker | Check the optic with two fingertips | Keep yellow calibration pads distinct against the rifle wrap. The white cuff should clear the scope when aiming. |
| Operator | Brace the weight through both wrists | Place the stripe on the wrist so it survives when the launcher moves off screen. Check the armoured knuckles against the tube. |
| Rogue | Balance the coin with a loose wrist | Separate the exposed thumb from the brass rim. Check the left fingertips against the cylinder in shadow. |

Matched front, side and rear views, deployed wings, chase silhouettes, team colours, finger contact, rig clearance, gameplay sightlines and performance remain pending.

The ink study makes the striped wrist easy to spot, but the launcher fills much of the right side. Test a lower carry position before fixing its scale.

## Rogue · Studio 02 · Coin toss

20 December 2026 · Archived test · [Godot animation](archive/rogue/studio-02-toss.webp) · [Still](archive/rogue/studio-02-godot.png) · [Cycles render](archive/rogue/studio-02.png) · [Blender](archive/rogue/studio-02.blend) · [GLB](archive/rogue/studio-02.glb)

Can the thumb hold a readable pose while the coin moves smoothly? The one-second clip keys the left wrist and thumb separately. Blender holds each major pose for at least two frames at 24 fps. At frame 8 the coin leaves the hand. Its trajectory is illustrative. In play, the game must own the coin’s motion after release.

The grip wraps farther around the revolver. The new angle exposes the cylinder, recessed barrel panels and chipped enamel. The glove and sleeve materials use [Poly Haven surface maps](../../characters/rogue/materials/README.md). The finger joints still read as separate forms, especially along the right grip. Only the left wrist and thumb have independent motion in this pose.

### Verification

Blender 5.3.1 exported seven meshes and one clip named `Rogue toss`. Godot 4.8 loaded 61,028 triangles from a 9,689,440-byte GLB. [The import check](check_rogue.gd) verified colour, UVs, tangents, normal and roughness textures on both hands, motion at release and a held thumb during flight. Coin displacement was 2.88 m from first to last frame.

The first export split the clip, lost dye colours and lacked some tangents. A single scene clip, a supported colour multiply node and triangulation fixed those issues. The exporter sampled held poses linearly, so the generator writes STEP interpolation for the two joints. The initial canvas capture had incorrect alpha. [The preview](preview_rogue.gd) places the [Overcharge painting](../../maps/overcharge/study-01.png) behind the model on an unlit plane instead.

The 1280 × 720 preview uses Godot Compatibility on a GeForce RTX 2060. The WebP adds pauses at both ends for review. No playable arena, network session or browser performance test was run.

### Reproduce from the repository root

The generator rewrites the Studio 02 files. Save hand edits under a separate name first. Set `$blender` to Blender 5.3.1 and `$godot` to the [Windows console executable](../../../agents/godot-windows.md).

```powershell
$study = "$PWD/docs/v2.1/research/visual-target"
$model = "$PWD/docs/v2.1/research/visual-target/archive/rogue"
& $blender --background --factory-startup --python-exit-code 1 --python "$study/build_rogue.py" -- final
& $godot --headless --path game --script "$study/check_rogue.gd" -- "$model/studio-02.glb"
& $godot --rendering-method gl_compatibility --windowed --resolution 1280x720 --path game --script "$study/preview_rogue.gd" -- $model "$PWD/build/rogue-toss"
```

## Rogue · Studio 01 · Static prototype

20 December 2026 · [Cycles render](archive/rogue/studio-01.png) · [Editable Blender file](archive/rogue/studio-01.blend) · [GLB](archive/rogue/studio-01.glb)

The first pose used procedural materials. The 1600 × 900 render leaves the centre clear. Finger shapes and sleeve folds still need refinement. The first GLB preserves base colours without grain. The [generator](build_rogue.py) now builds Studio 02.

Godot 4.8 loaded six meshes with combined bounds of approximately 0.75 × 0.34 × 0.49 m. The first check read transforms before the scene entered the tree. Deferring the check fixed the measurement. The [headless check](check_rogue.gd) accepts the absolute GLB path after `--`. This verifies loading and scale only. No rig, animation or gameplay integration yet.

## Proposed first-person test

Rig the remaining fingers for single-shot coin recovery. Match the [existing camera pose](../../../v1.0/field-kit/captures/coin-reload.png). Give the recovered cartridge its own pivot and check the grip through the full motion.

In Godot’s Compatibility renderer, give the rolled sleeve a broad matte response, the leather a soft sheen and the brass a narrow highlight. Use contact shadows to separate fingers from the grip. Compare the bright runway, dark bridge and a busy skyline. Check that the sights stay visible and fine seams hold steady at browser resolution.

### Timing proposal

Start at 12 distinct poses per second for character acting. Hold local joint poses while updating the camera, aim, world movement, projectile positions and gameplay events continuously. Use shorter holds where a contact must land between beats. Keep the hand and held prop on the same clock.

For the [single-shot coin recovery](../../../../game/flight_emitter.gd), use the existing 200 ms duration and phase boundaries. These are proposed poses for the current motion, with no change to ammunition timing.

| Elapsed | Pose |
| --- | --- |
| 0–56 ms | On the ping, flash the cartridge between thumb and forefinger. |
| 56–122 ms | Hold its tip at the closed cylinder. Leave a sliver of brass visible. |
| 122–200 ms | Hide the round and snap the wrist back. Return to the ready pose at 200 ms. |

Skip this insert during fan fire. Compare the held poses with smooth motion at full speed before extending the treatment to other weapons.

### Tools and sourcing

Keep editable rigs in Blender and export a [glTF binary for Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html). The geometry is original. Studio 02 uses Poly Haven maps. No third-party hand rig was imported.
