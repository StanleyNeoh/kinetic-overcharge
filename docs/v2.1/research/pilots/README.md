# Flight 01 · Full-body pilot rigs

20 December 2026 · [Study schema](../../../agents/schemas/art-study.md) · [Character files and views](../../characters/README.md) · [Gallery](../visual-target/index.html#flight)

Do the three pilots keep their distinctive shapes and joint motion when the Blender models reach Godot?

**Review status** — [Studio 01](../../../agents/decisions/0004-studio.md) sets the direction. The owner requested that Flight 01 be preserved as a baseline for further visual refinement. The three GLBs passed the desktop import and pose checks below. Visual and gameplay approval remain open.

[Open the posed Blender scene](../../characters/trio/flight-01.blend) · [Compare the concept sheet](../../characters/trio/studio.png)

![The three pilots posed under the same studio lights.](../../characters/trio/flight-01.png)

## Design review

The [front](captures/front.png), [profile](captures/profile.png) and [rear](captures/rear.png) captures use the same orthographic scale across pilots. The [deployment view](captures/deployed.png) widens the frame. The [small silhouettes](captures/silhouette.png) remove surface colour and lighting.

| Pilot | What distinguishes the model | Pose and equipment |
| --- | --- | --- |
| [Hacker](../../characters/hacker/flight-01.glb) | Narrow wing fan, offset ponytail and a split white coat extending below the knees | Raises a calibration glove toward the tinted visor. Two additional bones control the coat tails. |
| [Operator](../../characters/operator/flight-01.glb) | Tallest frame, raised collar, broad wing panels and a deep chest plate | Braces with closed fists. Hazard stripes repeat at the chest, wrists, thighs and wings. |
| [Rogue](../../characters/rogue/flight-01.glb) | Cropped red jacket, diagonal harness and sharply swept wing blades | Opens both hands to show the exposed fingertips. Thigh straps and a loose belt end interrupt the straight leg outline. |

The coat, broad panels and swept blades remain visible in the silhouette view. The folded packs rely more on clothing and body proportions for recognition. A moving chase camera, team colours and the shared grapple still need an in-game test.

## Measured results

Godot 4.8 stable, build `6b1d9928d`, Windows x64, Compatibility renderer, OpenGL 3.3 on GeForce RTX 2060, 1600 × 900. Heights include footwear and hair. A weighted bone has at least one vertex influence above 0.01. Both clavicles act as parents without direct skin weights.

| Pilot | Meshes | Triangles | Bones | Weighted bones | Folded height | Glove vertices moved over 1 mm in Blender |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hacker | 9 | 178,672 | 65 | 63 | 1.712 m | 14,910 / 14,910 |
| Operator | 8 | 163,532 | 63 | 61 | 1.979 m | 13,914 / 13,914 |
| Rogue | 8 | 174,328 | 63 | 61 | 1.861 m | 15,022 / 15,022 |

- [Blender verification](verify.py) reopened each individual file and the combined scene in Blender 5.3.1. All referenced images were packed. Left and right limb lengths matched within 3 mm. The elbow and knee joint endpoints met within 1 mm. Each hand has five chains of three finger bones. The glove comparison measures the change between the folded stance and Portrait, including wrist and arm movement.
- [Godot verification](check.gd) loaded each GLB through GLTFDocument. Positions were finite and vertex weights summed to one within 0.002. The test found weighted limbs, wrists, all 30 finger segments and six wing hinges. The left middle fingertip moved over 25 mm between poses.
- **Deploy wings** runs for one second at 24 fps. The moving section holds poses for two frames and settles after a slight overshoot. All six hinges rotated over 0.52 radians and held the frame 8 pose through frame 9.5. Returning to frame 0 restored the sampled left hinge. The [joint test](captures/flex.png) adds a temporary right knee bend to **Portrait**.
- **Earlier test failures** included false missing influences when the importer used numeric bone bindings. The checker now resolves those indices through the skeleton. The first knee test also bent the leg forward. The corrected test transforms the bend axis into the joint's rest space.

These are high-detail character models. The two actions cover a posed stance and wing deployment. Expressions are fixed. Hair and clothing follow the skeleton without simulation. Weapon grips, locomotion, extreme poses, collision clearance, browser performance and levels of detail remain untested. [Rogue’s first-person hands and revolver](../visual-target/README.md) use a separate rig. First-person models for Hacker and Operator are pending.

## Sources and reproduction

[Anatomy inputs](anatomy.zip) preserve the [MakeHuman base mesh](https://github.com/makehumancommunity/makehuman/blob/master/makehuman/data/3dobjs/base.obj), [default skeleton and skin weights](https://github.com/makehumancommunity/makehuman/tree/master/makehuman/data/rigs) and eight [body shape targets](https://github.com/makehumancommunity/makehuman/tree/master/makehuman/data/targets/macrodetails) with their CC0 notices. [The Blender script](build.py) derives the body and joint positions, sets the base heights to 169, 193 and 181 cm respectively, and builds the faces, hair, outfits, equipment and wing mechanisms. The cloth and leather use the [shared Poly Haven normal and roughness maps](../../characters/rogue/materials/README.md).

Open the saved Blender files directly for editing. To reproduce the study, run the following from the repository root in PowerShell with Blender 5.3.1 on PATH and the [Windows Godot installation](../../../agents/godot-windows.md). Rebuilding replaces the Flight 01 files and captures. Save manual edits under another revision first.

```powershell
$study = "$PWD/docs/v2.1/research/pilots"
foreach ($pilot in 'hacker','operator','rogue') {
    blender --background --factory-startup --python-exit-code 1 --python "$study/build.py" -- $pilot final
    if ($LASTEXITCODE) { throw "Build failed for $pilot" }
}
foreach ($script in 'lineup.py','verify.py') {
    blender --background --factory-startup --python-exit-code 1 --python "$study/$script"
    if ($LASTEXITCODE) { throw "$script failed" }
}
& '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe' --rendering-method gl_compatibility --windowed --resolution 1600x900 --audio-driver Dummy --quit-after 180 --path game --script "$study/check.gd" -- "$PWD/docs/v2.1/characters" "$study/captures"
if ($LASTEXITCODE) { throw "Godot verification failed" }
```

The [lineup script](lineup.py) assembles the three poses and renders the shared scene. A successful run prints `Blender trio checks passed` and `Trio check PASS`.
