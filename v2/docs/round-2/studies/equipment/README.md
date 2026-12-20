# Ink equipment · First-person poses and prop models

20 December 2026 · [Study schema](../../../../../docs/agents/schemas/art-study.md) · [Concept art](../../field-kit/gallery.html#hands) · [Model files](../../../../concepts/round-2/equipment/README.md) · [Rotations](../../field-kit/gallery.html#equipment)

Can the trio carry equipment forward without losing the center of the screen, then show its side clearly for inspection?

## Pose direction

The owner chose the [Studio carry angle](../../../../concepts/round-1/characters/trio/studio-hands.png) and the [Ink treatment](../../../../../docs/agents/decisions/0005-ink.md). Compare the two [ready](../../field-kit/index.html#trio/ready) [sets](../../field-kit/index.html#trio/ready2) with [Inspect 1](../../field-kit/index.html#trio/inspect) and [Inspect 2](../../field-kit/index.html#trio/inspect2). The numbers pair the drawings. Rogue’s katana remains his primary weapon.

- Hacker supports the shotgun pump from below. Her trigger hand drops out of sight [when aiming](../../field-kit/index.html#trio/aim2). Only the [sniper scope](../../field-kit/index.html#trio/aim) blacks out the surrounding view.
- Operator rests the launcher over his shoulder. The full-width front collar ends the tube. His left hand holds the minigun’s transverse handle during carry and moves underneath during inspection. Compare the [front quarter](minigun.png) with the [rear quarter](handle.png). The crossbar appears end-on in a side view.
- Rogue centers the katana with both hands and the edge down. In [Fan Shot](../../field-kit/index.html#trio/fan), his left hand passes palm down over the hammer with the thumb nearest the viewer. The pose follows [V1 fan fire](../../../../../v1/game/flight_emitter.gd).
- The shared [Grapple](../../field-kit/index.html#trio/hook) uses a single axis through the winch and anchor. Each pilot [inspects it one-handed](../../field-kit/index.html#trio/hookInspect).

## Inventory and evidence

The [V1 class abilities](../../../../../v1/docs/v1.0/PLAY.md#class-abilities), [first-person models](../../../../../v1/game/flight_emitter.gd) and [sensor](../../../../../v1/game/beacon_view.gd) informed the six class weapons, Grapple, Beacon, sentry and Ricochet Coin. The original coin already appears in the [Ink wardrobe](../../../../concepts/round-2/tools/ink-02/wardrobe.py) and [Studio toss](../../../round-1/studies/first-person/README.md). The standalone version uses the same approximate 52 mm diameter with a new two-sided stamp. The Power hammer comes from Capture the Hammer.

The inspection emote is a proposal. The [V1 team view](../../../../../v1/game/team_view.gd) also contains projectile visuals, smoke, a decoy pilot and the katana wave. Those remain separate from the equipment study.

[Godot model sheet](models.png) · [Carry on left and aim on right](cameras.png) · [Sniper carry](sniper-ready.png)

## Firearm detail pass · Awaiting review

The [profile and carry sheet](firearms.png) pairs each left-facing model with the player’s view. Compare the profiles with [Inspect 1](../../field-kit/index.html#trio/inspect) and [Inspect 2](../../field-kit/index.html#trio/inspect2). The aim is to make the materials and moving parts distinct while keeping the pilots’ silhouettes and color palette.

| Model | Triangles | What to inspect |
| --- | ---: | --- |
| [Launcher](launcher.png) | 30,104 | Segmented casing, front collar, stitched strap and sight supports |
| [Minigun](minigun.png) | 32,774 | Barrel clamps, feed cover, belt links and transverse grip |
| [Revolver](revolver.png) | 8,164 | Checkered grip, cylinder recesses and visible front sight above the hammer |
| [Shotgun](shotgun.png) | 10,692 | Ribbed pump, vented fore-end, receiver and iron sights |
| [Sniper rifle](sniper.png) | 19,620 | Open stock, bolt, wrapped fore-end and recessed amber lens |
| [Sentry](sentry.png) | 32,586 | Shared minigun with the belt offset around the elevation hinge |

[Procedural materials](../../../../concepts/round-2/tools/equipment/finishes.py) use repeating local UVs and 512 × 512 color maps. Each finish has its own roughness and metallic values. Blender 5.3.1 reopened the six revised sources and checked the packed images, UV layer, Ink colors, finite positions and nonzero triangle areas. The generator checks manifold edges per solid. Separate solids intersect by design.

Godot 4.8 Compatibility on an RTX 2060 loaded all eleven GLBs, checked colors, vertices and named pivots, and captured 48 views per rotation. The six revised imports also passed checks for UVs, texture size and vertex color use. The [pilot outline shader](../../../../concepts/round-2/tools/rogue-ink-01/contour.gdshader) uses a distance-relative threshold in perspective and a fixed depth gap in orthographic views. It runs in the preview camera. The GLBs contain the materials and painted shading.

The camera test uses a proposed 58° vertical field of view at 1280 × 720. For each handheld class weapon and the Grapple, the line through the mount and tip marker reached the center at 12 m within 0.25 pixels in both poses. The camera sheet shows the launcher, revolver, shotgun, minigun, katana and Grapple in order. The scope is an illustration. The test measures alignment only. The review models have no hands, gameplay collisions or animation clips. Pilot fit, clearance during motion, team contrast and browser performance remain open.

## Rebuild and verify

From the repository root on [Windows](../../../../../docs/agents/godot-windows.md), save manual edits separately. The generator replaces the model files. ImageMagick packages the rotations and comparison sheets.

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
