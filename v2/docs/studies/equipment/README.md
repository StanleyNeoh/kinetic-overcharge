# V2 equipment · First-person poses and prop models

[Study schema](../../../../docs/agents/schemas/art-study.md) · [Concept art](../../field-kit/gallery.html#hands) · [Model files](../../../concepts/round-2/equipment/README.md) · [Rotations](../../field-kit/gallery.html#equipment)

Check each weapon in two poses. Keep the centre of the screen clear while carrying it and show the side profile during inspection.

## Pose direction

Compare the two [ready](../../field-kit/pilots.html#trio/ready) [sets](../../field-kit/pilots.html#trio/ready2) with [Inspect 1](../../field-kit/pilots.html#trio/inspect) and [Inspect 2](../../field-kit/pilots.html#trio/inspect2). The numbers pair the drawings. Rogue can equip the katana or Twin Fang as his primary.

- Hacker supports the shotgun pump from below. Her trigger hand drops out of sight [when aiming](../../field-kit/pilots.html#trio/aim2). Only the [sniper scope](../../field-kit/pilots.html#trio/aim) blacks out the surrounding view. The [Mirage SMG](../../field-kit/pilots.html#trio/mirage) has a short fore-end and an open stock. Aim switches to the clone. The centered preview tests alignment only. The [marksman rifle](../../field-kit/pilots.html#trio/marksman) keeps the periphery open while aiming.
- Operator rests the launcher over his shoulder. The full-width front collar ends the tube. His left hand holds the minigun’s transverse handle during carry and moves underneath during inspection. Compare the [front quarter](minigun.png) with the [rear quarter](handle.png). The crossbar appears end-on in a side view. The [Autocannon](../../field-kit/pilots.html#trio/autocannon) rests on the left palm under the red shroud.
- Rogue centers the katana with both hands and the edge down. In [Fan Shot](../../field-kit/pilots.html#trio/fan), his left hand passes palm down over the hammer with the thumb nearest the viewer. The pose follows [fan fire](../../../game/flight_emitter.gd).
- With [Twin Fang](fangs.png), hold Fire to alternate blades. In **Practice → School → Interception → Double cut**, hold Aim at **CATCH NOW**. The [crossed guards](fangs-catch.png) should keep the target visible as the Catch meter drains. Release to refill. After a catch, [gold edges on both swords](fangs-primed.png) and the **DOUBLE CUT** cue show that a second strike is ready. Vault straight past the bot 10 m away. Check that both blades connect at the top of the arc, the counter drops to 2/3 and a new charge returns after two seconds.
- In **Rogue → Katana guard**, hold Aim past the first second. Check that the pose stays raised while the meter empties and **REFLECT** changes to **GUARD / 50% REDUCTION**. Lower the blade briefly and raise it again to use the recovered charge.
- Open **Practice → School → Operator → Proximity Mine**. Aim to one side of the bot and tap Ability at the floor every two seconds. Check that the [cyan lights on the breech](mines.png) count active mines independently of the five grenades. Hold Ability to see [the orange lights and progress bar](mines-hold.png). The bar fills in 0.4 seconds. Tap Fire five times rapidly to empty the drum. The in-game checks use the Linux Godot 4.8 Compatibility renderer at 1280 × 720.
- In **Interception → Fan the coin**, hold Aim and toss a coin. A separate gold segment below the reticle represents each queued round. Follow the ring while firing. After [two redirects](fan-coin.png), the target should have 30 HP and the coin should stay on its arc. Check that a small spark leaves the coin visible for the next shot.
- Repeat **Fan the coin** with level and steep throws. Press Aim and Ability together, then release Aim when the sixth segment appears. The blue ring should appear after 0.2 seconds, stay visible as the coin crosses the throw line or passes overhead, and remain clear of hit markers and nameplates through round six. Check for a full cylinder even after the target falls. Repeat while aiming away mid-burst to verify that missed rounds still cost ammunition.
- The shared [Grapple](../../field-kit/pilots.html#trio/hook) uses a single axis through the winch and anchor. Each pilot [inspects it one-handed](../../field-kit/pilots.html#trio/hookInspect).

## Inventory and evidence

[The asset loader](../../../game/assets.gd) loads the twelve class weapons, Grapple, Beacon, sentry, Ricochet Coin, Power hammer, a grenade and a mine casing, Wings and winch. [Combat](../../../game/team_combat.gd) defines their gameplay behaviour. The inspection drawings provide side views for modelling.

[Godot model sheet](models.png) · [Carry on left and aim on right](cameras.png) · [Sniper carry](sniper-ready.png)

## Weapon details

The [profile and carry sheet](firearms.png) pairs each left-facing model with the player’s view. Compare the profiles with [Inspect 1](../../field-kit/pilots.html#trio/inspect) and [Inspect 2](../../field-kit/pilots.html#trio/inspect2). The aim is to make the materials and moving parts distinct while keeping the pilots’ silhouettes and color palette.

| Model | Triangles | What to inspect |
| --- | ---: | --- |
| [Launcher](launcher.png) | 30,104 | Segmented casing, front collar, stitched strap and sight supports |
| [Demolisher](demolisher.png) | 6,624 | Orange drum, recessed muzzle, shoulder pad and ladder sight |
| [Minigun](minigun.png) | 32,774 | Barrel clamps, feed cover, belt links and transverse grip |
| [Autocannon](autocannon.png) | 5,140 | Split red shroud, exposed shells, sliding barrel and paired sight posts |
| [Marksman rifle](marksman.png) | 6,196 | Open aperture, cyan inserts, magazine and reciprocating bolt |
| [Flashpoint](revolver.png) | 3,140 | Separate slide, magazine and cyan underbarrel emitter |
| [Demolisher grenade](grenade.png) | 952 | Raised gold bands around the barrel |
| [Proximity Mine casing](web.png) | 1,288 | Six cyan ports. The deployed model adds an arming light |
| [Wings](wings.png) | 256 | Segmented flight surfaces and central mount |
| [Winch](winch.png) | 940 | Two spools and cable guides |
| [Frontier](frontier.png) | 7,324 | Long black barrel, fluted cylinder, half-moon sight, curved wood grip and star medallion |
| [Shotgun](shotgun.png) | 10,692 | Ribbed pump, vented fore-end, receiver and iron sights |
| [Mirage SMG](mirage.png) | 4,432 | Open stock, cyan chevrons, short shroud, separate bolt and magazine |
| [Twin Fang](fangs.png) | 2,256 | Hooked tips, separate grips, gold guards and red fullers |
| [Sniper rifle](sniper.png) | 19,620 | Open stock, bolt, wrapped fore-end and recessed amber lens |
| [Sentry](sentry.png) | 32,586 | Shared minigun with the belt offset around the elevation hinge |

[Procedural materials](../../../concepts/round-2/tools/equipment/finishes.py) use repeating local UVs and 512 × 512 color maps. Each finish has its own roughness and metallic values. In Blender 5.3.1, reopen the twelve textured files and check the packed images, UV layer, vertex colors, finite positions and nonzero triangle areas. The generator checks manifold edges per solid. Separate solids intersect by design.

In Godot 4.8 Compatibility, check all 21 GLBs for colors, vertices and named pivots. Each rotation has 48 views. For the twelve textured models, also check UVs, texture size and vertex color use. The [pilot outline shader](../../../concepts/round-2/tools/rogue-ink-01/contour.gdshader) uses a distance-relative threshold in perspective and a fixed depth gap in orthographic views. It runs in the preview camera. The GLBs contain the materials and painted shading.

The preview camera uses a 58° vertical field of view at 1280 × 720. The camera sheet shows the launcher, Demolisher, Flashpoint, Frontier, shotgun, Mirage, minigun, Autocannon, marksman rifle, katana, Twin Fang and Grapple in order. Check moving grips and clearance in the [game](../../../game/flight_emitter.gd).

[Swing checks](../../../game/tests/swing_forecast.gd) verify the slot 3 Grapple during guest replay and compare the forecast while reeling with the actual swing after release. [Team checks](../../../game/tests/team_rules.gd) cover blade damage, partial guard refills, chained vaults, rapid grenades, collision and momentum on landing. [School checks](../../../game/tests/training_range.gd) run both sides of the drills, including Vaulting Cut, Double cut and Proximity Mine.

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
& .tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe --rendering-method gl_compatibility --windowed --resolution 1920x560 --audio-driver Dummy --quit-after 30 --path v2/tooling/preview --script "$study/sidearms.gd" '--' $models
if ($LASTEXITCODE) { throw 'Sidearm sheet failed' }
foreach ($sheet in 'ordnance','mobility') {
    & .tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe --rendering-method gl_compatibility --windowed --resolution 1920x560 --audio-driver Dummy --quit-after 30 --path v2/tooling/preview --script "$study/sidearms.gd" '--' $models $sheet
    if ($LASTEXITCODE) { throw "Sheet failed for $sheet" }
}
& "$study/publish.ps1"
```
