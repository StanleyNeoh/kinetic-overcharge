# Ink 02 · Full-body rigs and facial structure

20 December 2026 · [Study schema](../../../../../docs/agents/schemas/art-study.md) · [Active direction](../../../../../docs/agents/decisions/0005-ink.md) · [Field kit](../../field-kit/index.html) · [Gallery](../../field-kit/gallery.html#models) · [Pilot files](../../../../concepts/round-2/characters/README.md)

## Team colours

20 December 2026 · [Front and rear](teams.png) · [Wings deployed](team-flight.png) · [Models and individual profiles](../../../../concepts/round-2/characters/README.md#team-uniforms)

The owner chose red and blue for clothing and armour. The shades and placement are for review. Switch between [red](../../field-kit/index.html#trio/red) and [blue](../../field-kit/index.html#trio/blue) at the same camera scale as the [original lineup](../../field-kit/index.html#trio/front).

The first pass put too much saturated colour on the trousers. The [team generator](../../../../concepts/round-2/tools/ink-02/teams.py) now uses darker fabric beneath the bright outer layers. Hacker’s sleeves and split tails frame the white lapels. Operator’s plates surround the black and yellow chest stripes. Rogue’s jacket keeps the cream insignia. All three carry the same team colour on their wing panels.

Godot 4.8 loaded all six GLBs and checked the skeletons, skin weights, vertex shading and both actions. A binary comparison against the base exports found identical mesh and animation data for all six. In the static front, profile and rear views the outer layers stay visible with the wings folded. The deployed blades carry the colour beyond the body. These are studio views. Recognition in motion against arena backgrounds and first-person play remain untested.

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
$evidence = 'v2/docs/round-2/studies/ink-02'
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

The [Ink lineup](../../../../concepts/round-2/characters/trio/ink.png) guides the costumes and poses. Use the green turnarounds to judge the face. Each profile strip uses three orthographic Godot renders in sequence at the same scale. Each view has its own 724-pixel panel. Small differences in framing reflect the original illustrations.

| Pilot and intended read | Front, profile and back | Test evidence |
| --- | --- | --- |
| Rogue · Confident half-smile, red jacket and coin flick | [Reference](../../../../concepts/round-2/characters/rogue/references/turnaround.png) · [Godot](../../../../concepts/round-2/characters/rogue/ink-02/profiles.png) | [Sculpt](rogue-sculpt.png) · [Movement](rogue-rig.png) · [Equipment](../../../../concepts/round-2/characters/rogue/ink-02/views.png) · [Wings](../../../../concepts/round-2/characters/rogue/ink-02/flight.png) |
| Hacker · Sharp teal gaze, iridescent optic and split lab coat | [Reference](../../../../concepts/round-2/characters/hacker/references/turnaround.png) · [Godot](../../../../concepts/round-2/characters/hacker/ink-02/profiles.png) | [Sculpt](hacker-sculpt.png) · [Movement](hacker-rig.png) · [Equipment](../../../../concepts/round-2/characters/hacker/ink-02/views.png) · [Wings](../../../../concepts/round-2/characters/hacker/ink-02/flight.png) |
| Operator · Crossed scar, broad jaw, armoured forearms and warning paint | [Reference](../../../../concepts/round-2/characters/operator/references/turnaround.png) · [Godot](../../../../concepts/round-2/characters/operator/ink-02/profiles.png) | [Sculpt](operator-sculpt.png) · [Movement](operator-rig.png) · [Equipment](../../../../concepts/round-2/characters/operator/ink-02/views.png) · [Wings](../../../../concepts/round-2/characters/operator/ink-02/flight.png) |

## Eyelids and the base of the skull

The [eye comparison](eye-comparison.png) shows the drawing, the previous rig and the revised rig, from left to right. Operator is on the first row and Hacker is on the second. Each row uses equal-size crops. [Anatomy](../../../../concepts/round-2/tools/ink-02/anatomy.py) defines the inner corner, the upper and lower edges and the outer bevel for each pilot. The surrounding skin, eye white, and strokes follow these same landmarks. Operator’s opening is taller with a flatter upper edge. Hacker’s upper lid rises from the tear duct to a sharper outer corner. Check [Hacker without the optic](hacker-gaze.png) and [Operator](operator-gaze.png) looking each way.

In the [neck comparison](operator-nape.png), the top row shows the former join and the bottom row shows the revised sculpt. The columns show the side, rear and a rear three-quarter view with 24° of head rotation and 7° of tilt. The hair, armour and custom shading normals are hidden. Originally a separate neck surface ended against the back of the skull. [Contours](../../../../concepts/round-2/tools/ink-02/contours.py) now opens the mesh between the ears and the underside of the jaw, then continues all 132 boundary edges into the neck. Blender checks that each edge joins two faces with consistent orientation. The weights blend from the skull and jaw into the neck, including the muscle lines. The last lock of the [undercut](../../../../concepts/round-2/tools/ink-02/styles.py) tapers into the nape above the collar. The revised GLBs contain 183,708 triangles for Operator and 198,892 for Hacker.

## Body proportions

Compare [the earlier bodies](body-before.png) with the [current lineup](../../../../concepts/round-2/characters/trio/ink-02.png), [side views](body-side.png) and [signature poses](body-poses.png). The [gallery](../../field-kit/gallery.html#models) switches between the two front views. Both use one orthographic Godot camera, identical lighting and the GLBs at their exported size. The boots share a floor. The individual turns frame each pilot separately.

The owner approved the faces and asked for different heights and builds. The dimensions below are proposed for visual review. All measurements are in centimetres in the rest pose. Height runs from the boot sole to the top of the skull, excluding hair. Spans measure the horizontal separation of joint centres, so shoulder armour and boot width are excluded.

| Pilot | Earlier height | Height | Shoulders | Ankles | Hip to base of neck |
| --- | ---: | ---: | ---: | ---: | ---: |
| Hacker | 170.3 | 166.0 | 31.4 | 23.9 | 45.1 |
| Rogue | 182.4 | 182.4 | 44.1 | 37.1 | 49.5 |
| Operator | 194.5 | 202.0 | 60.7 | 48.5 | 65.0 |

- Hacker has a compact rib cage, narrow shoulders, slim calves and a close stance. The long split coat flares behind the legs. Each vial rack moves as a unit at the waist.
- Rogue keeps his earlier height. Longer legs and a staggered stance support a wider upper back and a jacket that tapers to the belt.
- Operator has a deeper chest, longer torso, thicker forearms and broad thighs. His boots turn out under a wide stance. The thigh plates share a flat front surface with their warning bands. The arm pose brings his right fist against his left gauntlet.

[Physique](../../../../concepts/round-2/tools/ink-02/physique.py) reshapes the dressed body and moves the rest joints with it before skinning. It fits the boots, knees, hips, rib cage, shoulders and arms separately. A single translation moves each wing assembly. Each approved head follows its new neck height. The [body check](../../../../concepts/round-2/tools/ink-02/body_check.py) compares the geometry to the earlier Blender files when given their folder. In the initial body pass, all face, hair and visor vertices stayed within 0.001 mm of their original positions relative to the head joint. After the eye and nape revisions, the comparison covers Rogue’s full head, Hacker’s and Operator’s mouths and jaw outlines, the hair above Operator’s undercut, Hacker’s hair and the visor. The rest rigs and poses are visual studies. Gameplay eye height, collision shapes and reach remain open.

The first fit left a 59 mm gap between Operator’s fist and his opposite sleeve. Moving the elbows inward reduced the nearest distance to 0.05 mm in the reloaded Blender pose. The first review also caught a break in the thigh stripe and tilted vials. The revised fit gives the thigh markings the same slope as the armour and keeps Hacker’s glass upright. Before the eyelid and neck revisions the rigs contained 199,500 triangles for Hacker, 176,264 for Rogue and 179,588 for Operator.

## Face and rig development

The [earlier test](../rogue-ink-01/README.md) mapped a drawing onto a curved face. This revision builds the cranium, cheeks, nose, jaw, eye sockets and lids in Blender. The irises and highlights follow the curvature of the eyes, moving behind openings in the face. The ink along the mouth and brows sits on the sculpted surface. The keyed reference supplies the hair and local ear detail. All views use one mesh per head. There is no camera-dependent texture switch.

The [front comparison](face-comparison.png) shows the drawing, the previous model and the revised model at comparable eye-to-chin heights. The front views cover the full jaw revision. The side views isolate the later work on contours. Rogue’s and Hacker’s jaws now taper earlier. Rogue keeps a short flat chin while Hacker’s comes to a finer point. On Rogue, the skin, eye whites and ink share the same angled lid edges. The upper lid covers the rotating iris. Hacker’s earlobe now samples skin above the painted earring so her separate gold stud appears only once.

For the [earlier cheek test](rogue-cheeks.png), the outer columns show Godot and the centre shows Blender without hair or custom shading. Rogue’s far cheek curves gradually from the lower lid towards the mouth. Comparing the 22,434 vertices of those two **Portrait** meshes showed up to 3.2 mm less projection at the ridge and up to 6.3 mm more fullness below it. This test preceded the changes to jaw width and eyelids.

The [profile comparison](side-comparison.png) shows how the jaw separates from the neck. The [contours](../../../../concepts/round-2/tools/ink-02/contours.py) follow the mandible from below the ear towards the chin. Their weights follow the jaw. The tapered lines over the muscles of the neck move with the neck bone. Operator has a broader nape, a straighter plane below the lip, a shaded chin bevel and shallow depressions at the temples. This earlier pass darkened Hacker’s upper lid and outer lashes.

In Blender, hide **Hair** and, on Hacker, **Visor** to inspect **Portrait**. The **Expression** bone collection has nine controls. Rotate the two eye bones together for a gaze shift. Translate the brow, cheek and smile controls in small increments. Rotate the jaw at the ear. The rig supports restrained expressions. The mouth is closed, with no teeth or tongue, and the lids have no blink controls. The expression strip shows the rest pose and two views of the same test pose.

The two actions are **Deploy wings** on frames 0–24 and **Portrait** for the character pose. The outline is an orthographic Godot depth pass supplied by the [review script](../../../../concepts/round-2/tools/ink-02/review.gd). It is separate from the GLB. [Blender checks](../../../../concepts/round-2/tools/ink-02/proof.py) reopen the packed project, isolate the head and measure deformed vertices for each control, then verify the return to rest. The sculpt test removes the hair, custom shading normals and skin maps. It retains the eye and expression geometry.

## Independent review before the body sculpt

Five equally weighted scores cover identity and silhouette, anatomy and clothing volume, face and hair, costume and materials, and finish through the turn. Scores are visual judgements by the independent reviewer. These scores describe the earlier bodies with the approved faces. They do not rate the new proportions.

The reviewer compared the green front, side and back drawings and the Ink lineup to Blender stills, Godot captures and both 48-frame turns. The overall score is the arithmetic mean. The review target is 9.00 out of 10 before rounding.

| Rig | Identity | Volume | Face and hair | Materials | Finish | Overall | Bones | GLB triangles |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Rogue | 9.5 | 9.1 | 9.3 | 9.0 | 8.9 | **9.16** | 73 | 176,264 |
| Hacker | 9.4 | 9.1 | 9.3 | 8.9 | 8.9 | **9.12** | 74 | 199,500 |
| Operator | 9.4 | 9.2 | 9.0 | 8.9 | 8.8 | **9.06** | 72 | 179,492 |

Rogue’s early Ink 01 baseline scored 5.2. The first full Ink 02 pass scored 7.0. Successive reviews scored 7.8 after the new eyes, 8.2 after the temple and collar corrections, 8.4 after the glove and fabric work, and 8.5 after the facial rig. The earlier matched front comparison placed pupil spacing at about 26.3% of head height against 26.5% in the drawing. The lower eyelid line and pupil size also affected perceived spacing. Changes to orbital curvature, bangs, the coin-directed gaze and fabric took the score through 8.7, 8.8 and 8.8 to 9.0. Softening the cheek brought the score to 9.04. The angular eyes and new jaw took it to 9.12 before the neck pass. After narrowing the jaw and reshaping the lids the reviewer measured widths within two pixels of the green portrait at rows 480, 515, 530 and 550 in the 724-pixel front panel. The profile smile still runs slightly short and the shadow beneath the chin comes to a sharper point than in the drawing. Fine edges overlap at the rear crown in frames 15 and 34 of the bust turn. The thigh straps pinch the trousers in places.

Hacker’s early scores went from 7.2 through 7.8, 8.0, 8.4 and 8.5 to 8.6. The reviewer measured pupil separation near 26% of head height, close to the drawing. We preserved the eyes while moving the upper lip forward, shrinking the earrings and shaping the ponytail around a single clasp. The reference has no visor, so the Blender movement strip hides the visor to expose both eyes. Later passes scored 8.7, 8.8 and 8.9 as the hairline and tapered side locks improved. The revised portrait pose fits the wrist, index finger and thumb independently. Lowering the wrist so the raised fingers can pinch the visor took the score to 8.96. Tapering the crown highlight and lowering two raised edges brought it to 9.00. The narrower jaw reduced the width at lip level from 208 to 182 pixels. Relative to the distance from pupils to chin, that puts the model at about 0.94 against 0.93 in the drawing. The jaw change earned 9.06 before the neck and eyeliner pass. The muscle lines look straighter than the ones in the reference. A fine gap remains beneath the forelock in bust frames 14–16 and 39–40. The lock below the visor bends more sharply, the upper lip projects less and the chin is rounder than in the drawing. The rear clasp and nape are simpler.

Operator’s early scores went from 6.9 through 8.0, 8.2, 8.5 and 8.7 to 8.8. The upper lids needed more clearance for the moving irises. Changes to the nose, brow and scar brought the expression closer to the drawing. The glove pose needed checking from the front and both sides because perspective hid a gap between the fist and the opposite forearm. The braced hand and ear backs improved the rating to 8.9 on two passes. A test with separate hair spikes fell to 8.8. We removed those pieces and changed the curves of the existing locks. That pass earned 8.96. Adding a dark inner layer beneath the crown closed the last visible gap in both profiles and brought the score to 9.00. The first wider neck passed through the rear collar and scored 8.96. Tapering the neck inside the armour cleared the collar in frames 18–36 of the head turn and with both folded and deployed wings. The temple creases are more symmetrical, the side eye is narrower and the scar sits a little farther forward than in the drawing. The tufts are shorter and the nape is more sharply cut.

## Verification results

All three packed Blender files reopened with their images and both actions. All nine expression controls moved the expected mesh and returned to rest within 0.01 mm. In the [Rogue](rogue-gaze.png), [Hacker](hacker-gaze.png) and [Operator](operator-gaze.png) gaze tests both eyes rotated 9° each way. The lids covered the tops of the irises in the frontal view and at 48° on either side. The [jaw movement test](jaw-motion.png) shows each mandible rotated 2.5° from rest at a 78° camera angle. The [Godot review](../../../../concepts/round-2/tools/ink-02/review.gd) loaded each GLB, checked its skeleton, animations, vertex coordinates, skin weights, baked colour and hair cutouts, then rendered the views above. Each head and figure turn contains 48 frames. The [pilot index](../../../../concepts/round-2/characters/README.md) links all six turns and the source files.

## Sources and limitations

- The [Flight rig study](../../../round-1/studies/flight-01/README.md) records the CC0 MakeHuman base, skeleton and weight inputs. The shared generator constructs the underlying body, bones, clothing and wing deployment. [Wardrobe](../../../../concepts/round-2/tools/ink-02/wardrobe.py) adapts the pieces, UVs and contact shading for Ink.
- The original green turnarounds and [cloth](../../../../concepts/round-2/characters/trio/ink-materials/cloth.png) and [equipment](../../../../concepts/round-2/characters/trio/ink-materials/gear.png) atlases were created with OpenAI image generation for the project from the Ink concepts. [Rogue’s jacket](../../../../concepts/round-2/characters/rogue/ink-02/twill.png) comes from the [first Ink study](../rogue-ink-01/README.md). The keyed PNGs preserve transparency for the locks. The drawings remain in each pilot’s references folder.
- Shared surface detail uses [existing Poly Haven inputs](../../../../concepts/round-1/characters/rogue/materials/README.md) plus the CC0 1K OpenGL normal maps for [Metal Plate 02](https://polyhaven.com/a/metal_plate_02) and [Fabric Leather 01](https://polyhaven.com/a/fabric_leather_01). Texture filtering in the review generates missing mipmaps for cloth and gear.
- The [Ink first-person equipment](../../../../concepts/round-2/characters/trio/ink-hands.png) is a concept. First-person rigs, chase-distance and team readability, grapple and animation clearance, sightlines and desktop and web gameplay performance remain pending. These detailed rigs are visual studies.

## Rebuild and verify

Run from the repository root with Blender 5.3.1, [Godot 4.8](../../../../../docs/agents/godot-windows.md) and ImageMagick. The commands regenerate the current models and stills. The before-and-after sheets preserve earlier renders. The three current neck views are `clay90.png`, `nape.png` and `nape_turn.png` in `build/ink-operator`. Save hand edits separately before running them.

```powershell
$evidence = "$PWD/v2/docs/round-2/studies/ink-02"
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
    $log = "$PWD/build/$pilot-ink-check.log"
    & $godot --rendering-method gl_compatibility --windowed --resolution 1920x1080 --audio-driver Dummy --quit-after 480 --path v2/tooling/preview --log-file $log --script "$study/review.gd" -- $study $pilot $orbit
    if (!(Select-String -Path $log -Pattern 'Ink review PASS' -Quiet) -or (Select-String -Path $log -Pattern 'ERROR' -Quiet)) { throw "Review failed for $pilot" }
    foreach ($kind in 'turn','bust') {
        magick -delay 8 -loop 0 "$orbit/$kind*.png" -quality 85 "$out/$kind.webp"
    }
}
& $blender --background --factory-startup --python-exit-code 1 --python "$study/body_check.py"
if ($LASTEXITCODE) { throw "Body check failed" }
$log = "$PWD/build/trio-ink-check.log"
& $godot --rendering-method gl_compatibility --windowed --resolution 1920x1080 --audio-driver Dummy --quit-after 480 --path v2/tooling/preview --log-file $log --script "$study/review.gd" -- $study lineup
if (!(Select-String -Path $log -Pattern 'Lineup PASS' -Quiet) -or (Select-String -Path $log -Pattern 'ERROR' -Quiet)) { throw "Lineup failed" }
magick montage build/ink-rogue/jaw.png build/ink-hacker/jaw.png build/ink-operator/jaw.png -geometry 520x520+2+2 -tile 3x1 "$evidence/jaw-motion.png"
```

For the optional comparison, place the previous files from `4ab8abf` under `build/bodies-before/<pilot>/<pilot>.blend` and `<pilot>.glb`. Append `-- "$PWD/build/bodies-before"` to the Blender body check and append `"$PWD/build/bodies-before"` after `lineup` for Godot. The latter writes `ink-02.png` in the previous files folder. Keep that image as the baseline in `body-before.png`.
