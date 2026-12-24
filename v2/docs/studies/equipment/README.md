# V2 equipment · First-person poses and prop models

[Study schema](../../../../docs/agents/schemas/art-study.md) · [Concept art](../../field-kit/gallery.html#hands) · [Model files](../../../concepts/round-2/equipment/README.md) · [Rotations](../../field-kit/gallery.html#equipment)

Check each weapon in two poses. Keep the centre of the screen clear while carrying it and show the side profile during inspection.

## Pose direction

Compare the two [ready](../../field-kit/pilots.html#trio/ready) [sets](../../field-kit/pilots.html#trio/ready2) with [Inspect 1](../../field-kit/pilots.html#trio/inspect) and [Inspect 2](../../field-kit/pilots.html#trio/inspect2). The numbers pair the drawings. Rogue’s katana remains his primary weapon.

- Hacker supports the shotgun pump from below. Her trigger hand drops out of sight [when aiming](../../field-kit/pilots.html#trio/aim2). Only the [sniper scope](../../field-kit/pilots.html#trio/aim) blacks out the surrounding view.
- Operator rests the launcher over his shoulder. The full-width front collar ends the tube. His left hand holds the minigun’s transverse handle during carry and moves underneath during inspection. Compare the [front quarter](minigun.png) with the [rear quarter](handle.png). The crossbar appears end-on in a side view.
- Rogue centers the katana with both hands and the edge down. In [Fan Shot](../../field-kit/pilots.html#trio/fan), his left hand passes palm down over the hammer with the thumb nearest the viewer. The pose follows [fan fire](../../../game/flight_emitter.gd).
- The shared [Grapple](../../field-kit/pilots.html#trio/hook) uses a single axis through the winch and anchor. Each pilot [inspects it one-handed](../../field-kit/pilots.html#trio/hookInspect).

## Inventory and evidence

[The asset loader](../../../game/assets.gd) loads the six class weapons, Grapple, Beacon, sentry, Ricochet Coin and Power hammer. [Combat](../../../game/team_combat.gd) defines their gameplay behaviour. The inspection drawings provide side views for modelling.

[Godot model sheet](models.png) · [Carry on left and aim on right](cameras.png) · [Sniper carry](sniper-ready.png)

## Firearm details

The [profile and carry sheet](firearms.png) pairs each left-facing model with the player’s view. Compare the profiles with [Inspect 1](../../field-kit/pilots.html#trio/inspect) and [Inspect 2](../../field-kit/pilots.html#trio/inspect2). The aim is to make the materials and moving parts distinct while keeping the pilots’ silhouettes and color palette.

| Model | Triangles | What to inspect |
| --- | ---: | --- |
| [Launcher](launcher.png) | 30,104 | Segmented casing, front collar, stitched strap and sight supports |
| [Minigun](minigun.png) | 32,774 | Barrel clamps, feed cover, belt links and transverse grip |
| [Revolver](revolver.png) | 8,164 | Checkered grip, cylinder recesses and visible front sight above the hammer |
| [Shotgun](shotgun.png) | 10,692 | Ribbed pump, vented fore-end, receiver and iron sights |
| [Sniper rifle](sniper.png) | 19,620 | Open stock, bolt, wrapped fore-end and recessed amber lens |
| [Sentry](sentry.png) | 32,586 | Shared minigun with the belt offset around the elevation hinge |

[Procedural materials](../../../concepts/round-2/tools/equipment/finishes.py) use repeating local UVs and 512 × 512 color maps. Each finish has its own roughness and metallic values. In Blender 5.3.1, reopen the six weapon files and check the packed images, UV layer, vertex colors, finite positions and nonzero triangle areas. The generator checks manifold edges per solid. Separate solids intersect by design.

In Godot 4.8 Compatibility, check all eleven GLBs for colors, vertices and named pivots. Each rotation has 48 views. For the six weapons, also check UVs, texture size and vertex color use. The [pilot outline shader](../../../concepts/round-2/tools/rogue-ink-01/contour.gdshader) uses a distance-relative threshold in perspective and a fixed depth gap in orthographic views. It runs in the preview camera. The GLBs contain the materials and painted shading.

The preview camera uses a 58° vertical field of view at 1280 × 720. The camera sheet shows the launcher, revolver, shotgun, minigun, katana and Grapple in order. Check moving grips and clearance in the [game](../../../game/flight_emitter.gd).

## Rebuild and verify

From the repository root on [Windows](../../../../docs/agents/godot-windows.md), save manual edits separately. The generator replaces the model files. ImageMagick packages the rotations and comparison sheets.

```powershell
$study = "$PWD/v2/concepts/round-2/tools/equipment"
$models = "$PWD/v2/concepts/round-2/equipment"
$frames = "$PWD/build/ink-equipment"
New-Item -ItemType Directory -Force -Path $frames | Out-Null
$env:BLENDER_USER_EXTENSIONS = "$frames/extensions"
& 'D:/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python "$study/build.py" '--'
if ($LASTEXITCODE) { throw 'Equipment build failed' }
& .tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe --rendering-method gl_compatibility --windowed --resolution 1280x720 --audio-driver Dummy --quit-after 2600 --path v2/tooling/preview --log-file "$frames/review.log" --script "$study/review.gd" '--' $models $frames turns
if ($LASTEXITCODE) { throw 'Godot review failed' }
& "$study/publish.ps1"
```
