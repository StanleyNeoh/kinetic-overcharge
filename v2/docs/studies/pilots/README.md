# V2 pilot rigs and facial structure

[Study schema](../../../../docs/agents/schemas/art-study.md) · [Active direction](../../../../docs/agents/decisions/0005-pilot-art.md) · [Field kit](../../field-kit/index.html) · [Gallery](../../field-kit/gallery.html#models) · [Pilot files](../../../concepts/round-2/characters/README.md)

## Team colours

[Front and rear](teams.png) · [Wings deployed](team-flight.png) · [Models and individual profiles](../../../concepts/round-2/characters/README.md#team-uniforms)

Compare the [red](../../field-kit/pilots.html#trio/red) and [blue](../../field-kit/pilots.html#trio/blue) uniforms at the same scale. Check the lapels, jacket insignia, armour strips and wing panels on all six rigs. Review team recognition at chase distance in the game.

### Rebuild the uniforms

Run from the repository root after saving any changes to the three base rigs. This uses the tools listed under [Rebuild and verify](#rebuild-and-verify). To export one pilot, append `-- rogue`, `-- hacker` or `-- operator` to the Blender command. The review reads all six files.

```powershell
$study = "$PWD/v2/concepts/round-2/tools/ink-02"
$blender = 'D:/Blender Foundation/Blender 5.3/blender.exe'
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
& $blender --background --factory-startup --python-exit-code 1 --python "$study/teams.py"
if ($LASTEXITCODE) { throw 'Team export failed' }
$log = "$PWD/build/ink-team-review.log"
& $godot --rendering-method gl_compatibility --windowed --resolution 1920x1080 --audio-driver Dummy --quit-after 240 --path v2/tooling/preview --log-file $log --script "$study/review.gd" '--' $study teams
if ($LASTEXITCODE -or !(Select-String -Path $log -Pattern 'Team review PASS' -Quiet) -or (Select-String -Path $log -Pattern 'ERROR' -Quiet)) { throw 'Team review failed' }
$source = 'build/ink-teams'
$art = 'v2/concepts/round-2/characters'
$evidence = 'v2/docs/studies/pilots'
foreach ($team in 'red','blue') {
    Copy-Item -LiteralPath "$source/$team.png" -Destination "$art/trio/ink-02-$team.png"
    # Centres at 360, 960 and 1560 px in the 1920 x 1080 lineup.
    $x = 60
    foreach ($pilot in 'hacker','operator','rogue') {
        magick "$source/$team.png" "$source/$team-side.png" "$source/$team-back.png" -crop "600x1080+${x}+0" +repage +append "$art/$pilot/ink-02/$team.png"
        if ($LASTEXITCODE) { throw "Views failed for $pilot" }
        $x += 600
    }
}
magick "$source/red-flight.png" "$source/blue-flight.png" -crop 1920x540+0+270 +repage -append "$evidence/team-flight.png"
if ($LASTEXITCODE) { throw 'Wing sheet failed' }
magick montage "$source/red.png" "$source/blue.png" "$source/red-back.png" "$source/blue-back.png" -tile 2x2 -geometry 960x540+2+2 -background '#10141b' "$evidence/teams.png"
if ($LASTEXITCODE) { throw 'Comparison failed' }
```

For the model checks alone, run Godot with `--headless` in place of `--rendering-method gl_compatibility --windowed --resolution 1920x1080` and skip the image commands.

## What to inspect

The [pilot lineup](../../../concepts/round-2/characters/trio/ink.png) guides the costumes and poses. Use the green turnarounds to judge the face. Each profile strip uses three orthographic Godot renders in sequence at the same scale. Each view has its own 724-pixel panel. Small differences in framing reflect the original illustrations.

| Pilot and intended read | Front, profile and back | Test evidence |
| --- | --- | --- |
| Rogue · Confident half-smile, red jacket and coin flick | [Reference](../../../concepts/round-2/characters/rogue/references/turnaround.png) · [Godot](../../../concepts/round-2/characters/rogue/ink-02/profiles.png) | [Sculpt](rogue-sculpt.png) · [Movement](rogue-rig.png) · [Equipment](../../../concepts/round-2/characters/rogue/ink-02/views.png) · [Wings](../../../concepts/round-2/characters/rogue/ink-02/flight.png) |
| Hacker · Sharp teal gaze, iridescent optic and split lab coat | [Reference](../../../concepts/round-2/characters/hacker/references/turnaround.png) · [Godot](../../../concepts/round-2/characters/hacker/ink-02/profiles.png) | [Sculpt](hacker-sculpt.png) · [Movement](hacker-rig.png) · [Equipment](../../../concepts/round-2/characters/hacker/ink-02/views.png) · [Wings](../../../concepts/round-2/characters/hacker/ink-02/flight.png) |
| Operator · Crossed scar, broad jaw, armoured forearms and warning paint | [Reference](../../../concepts/round-2/characters/operator/references/turnaround.png) · [Godot](../../../concepts/round-2/characters/operator/ink-02/profiles.png) | [Sculpt](operator-sculpt.png) · [Movement](operator-rig.png) · [Equipment](../../../concepts/round-2/characters/operator/ink-02/views.png) · [Wings](../../../concepts/round-2/characters/operator/ink-02/flight.png) |

## Eyelids and the base of the skull

[Anatomy](../../../concepts/round-2/tools/ink-02/anatomy.py) defines the inner corner, the upper and lower edges and the outer bevel for each pilot. The surrounding skin, eye white, and strokes follow these same landmarks. Operator’s opening is taller with a flatter upper edge. Hacker’s upper lid rises from the tear duct to a sharper outer corner. Check [Hacker without the optic](hacker-gaze.png) and [Operator](operator-gaze.png) looking each way.

Hide the hair, armour and custom shading normals to check [Operator’s skull and neck](operator-sculpt.png) in profile. [Contours](../../../concepts/round-2/tools/ink-02/contours.py) opens the mesh between the ears and the underside of the jaw, then continues all 132 boundary edges into the neck. Blender checks that each edge joins two faces with consistent orientation. The weights blend from the skull and jaw into the neck, including the muscle lines. The last lock of the [undercut](../../../concepts/round-2/tools/ink-02/styles.py) tapers into the nape above the collar.

## Body proportions

Compare the [lineup](../../field-kit/pilots.html#trio/front), [side views](body-side.png) and [poses](body-poses.png) at one camera scale. Measurements are in centimetres in the rest pose. Height runs from sole to skull, excluding hair. Spans measure joint centres. See [combat volumes](../pilot-hitboxes/README.md) for the separate hit tests.

| Pilot | Height | Shoulders | Ankles | Hip to base of neck |
| --- | ---: | ---: | ---: | ---: |
| Hacker | 166.0 | 31.4 | 23.9 | 45.1 |
| Rogue | 182.4 | 44.1 | 37.1 | 49.5 |
| Operator | 202.0 | 60.7 | 48.5 | 65.0 |

- Hacker has a compact rib cage, narrow shoulders, slim calves and a close stance. The long split coat flares behind the legs. Each vial rack moves as a unit at the waist.
- Rogue’s long legs and a staggered stance support a wider upper back and a jacket that tapers to the belt.
- Operator has a deeper chest, longer torso, thicker forearms and broad thighs. His boots turn out under a wide stance. The thigh plates share a flat front surface with their warning bands. The arm pose brings his right fist against his left gauntlet.

[Physique](../../../concepts/round-2/tools/ink-02/physique.py) reshapes the dressed body and moves the rest joints before skinning. Use the [body check](../../../concepts/round-2/tools/ink-02/body_check.py) to verify the fitting.

## Face and rig controls

In Blender, hide **Hair** and, on Hacker, **Visor** to inspect **Portrait**. The **Expression** bone collection has nine controls. Rotate the two eye bones together for a gaze shift. Translate the brow, cheek and smile controls in small increments. Rotate the jaw at the ear. The rig supports restrained expressions. The mouth is closed, with no teeth or tongue, and the lids have no blink controls. The expression strip shows the rest pose and two views of the same test pose.

The two actions are **Deploy wings** on frames 0–24 and **Portrait** for the character pose. The outline is an orthographic Godot depth pass supplied by the [review script](../../../concepts/round-2/tools/ink-02/review.gd). It is separate from the GLB. [Blender checks](../../../concepts/round-2/tools/ink-02/proof.py) reopen the packed project, isolate the head and measure deformed vertices for each control, then verify the return to rest. The sculpt test removes the hair, custom shading normals and skin maps. It retains the eye and expression geometry.

## Rig checks

Reopen all three packed files in Blender. Confirm both actions and all images are present. Exercise the nine expression controls and check that the mesh returns to rest within 0.01 mm. Inspect [Rogue](rogue-gaze.png), [Hacker](hacker-gaze.png) and [Operator](operator-gaze.png) with both eyes rotated 9° each way. Check that the lids cover the tops of the irises from the front and at 48° on either side. The [jaw movement test](jaw-motion.png) shows a 2.5° rotation from rest at a 78° camera angle.

The [Godot review](../../../concepts/round-2/tools/ink-02/review.gd) checks the skeleton, animations, vertices, skin weights, baked colour and hair cutouts. Each head and figure turn contains 48 frames. The [pilot index](../../../concepts/round-2/characters/README.md) links all six turns and the source files.

## Sources and limitations

- The [anatomy archive](../../../concepts/round-1/tools/flight-01/anatomy.zip) includes the CC0 MakeHuman base mesh, skeleton, skin weights and shape targets. The shared generator constructs the underlying body, bones, clothing and wing deployment. [Wardrobe](../../../concepts/round-2/tools/ink-02/wardrobe.py) adapts the pieces, UVs and contact shading for V2.
- The original green turnarounds and [cloth](../../../concepts/round-2/characters/trio/ink-materials/cloth.png) and [equipment](../../../concepts/round-2/characters/trio/ink-materials/gear.png) atlases were created with OpenAI image generation for the project from the pilot concepts. [Rogue’s jacket](../../../concepts/round-2/characters/rogue/ink-02/twill.png) uses the project’s painted twill. The keyed PNGs preserve transparency for the locks. The drawings remain in each pilot’s references folder.
- Shared surface detail uses [existing Poly Haven inputs](../../../concepts/round-1/characters/rogue/materials/README.md) plus the CC0 1K OpenGL normal maps for [Metal Plate 02](https://polyhaven.com/a/metal_plate_02) and [Fabric Leather 01](https://polyhaven.com/a/fabric_leather_01). Texture filtering in the review generates missing mipmaps for cloth and gear.
- Check the [first-person art](../../field-kit/gallery.html#hands) against the [game poses](../../../game/flight_emitter.gd). The studio camera cannot establish readability at chase distance.

## Rebuild and verify

Run from the repository root with Blender 5.3.1, [Godot 4.8](../../../../docs/agents/godot-windows.md) and ImageMagick. The commands regenerate the current models and stills. The three current neck views are `clay90.png`, `nape.png` and `nape_turn.png` in `build/ink-operator`. Save hand edits separately before running them.

```powershell
$evidence = "$PWD/v2/docs/studies/pilots"
$study = "$PWD/v2/concepts/round-2/tools/ink-02"
$blender = 'D:/Blender Foundation/Blender 5.3/blender.exe'
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
foreach ($pilot in 'rogue','hacker','operator') {
    $out = "$PWD/v2/concepts/round-2/characters/$pilot/ink-02"
    $orbit = "$PWD/build/$pilot-orbit"
    & $blender --background --factory-startup --python-exit-code 1 --python "$study/build.py" -- $pilot final
    if ($LASTEXITCODE) { throw "Build failed for $pilot" }
    & $blender --background --factory-startup --python-exit-code 1 --python "$study/proof.py" -- $pilot
    if ($LASTEXITCODE) { throw "Rig check failed for $pilot" }
    magick "build/ink-$pilot/clay0.png" "build/ink-$pilot/clay43.png" "build/ink-$pilot/clay90.png" +append "$evidence/$pilot-sculpt.png"
    magick "build/ink-$pilot/neutral.png" "build/ink-$pilot/expression.png" "build/ink-$pilot/expression34.png" +append "$evidence/$pilot-rig.png"
    magick montage "build/ink-$pilot/gaze*.png" -geometry 465x156+2+2 -tile 3x2 "$evidence/$pilot-gaze.png"
    $log = "$PWD/build/$pilot-v2-check.log"
    & $godot --rendering-method gl_compatibility --windowed --resolution 1920x1080 --audio-driver Dummy --quit-after 480 --path v2/tooling/preview --log-file $log --script "$study/review.gd" -- $study $pilot $orbit
    if (!(Select-String -Path $log -Pattern 'V2 review PASS' -Quiet) -or (Select-String -Path $log -Pattern 'ERROR' -Quiet)) { throw "Review failed for $pilot" }
    foreach ($kind in 'turn','bust') {
        magick -delay 8 -loop 0 "$orbit/$kind*.png" -quality 85 "$out/$kind.webp"
    }
}
& $blender --background --factory-startup --python-exit-code 1 --python "$study/body_check.py"
if ($LASTEXITCODE) { throw "Body check failed" }
$log = "$PWD/build/trio-v2-check.log"
& $godot --rendering-method gl_compatibility --windowed --resolution 1920x1080 --audio-driver Dummy --quit-after 480 --path v2/tooling/preview --log-file $log --script "$study/review.gd" -- $study lineup
if (!(Select-String -Path $log -Pattern 'Lineup PASS' -Quiet) -or (Select-String -Path $log -Pattern 'ERROR' -Quiet)) { throw "Lineup failed" }
magick montage build/ink-rogue/jaw.png build/ink-hacker/jaw.png build/ink-operator/jaw.png -geometry 520x520+2+2 -tile 3x1 "$evidence/jaw-motion.png"
```
