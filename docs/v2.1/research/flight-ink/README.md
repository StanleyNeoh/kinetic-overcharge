# Ink 02 · Full-body rigs and facial structure

20 December 2026 · [Study schema](../../../agents/schemas/art-study.md) · [Active direction](../../../agents/decisions/0005-ink.md) · [Gallery](../visual-target/index.html#models) · [Pilot files](../../characters/README.md)

## What to inspect

The [Ink lineup](../../characters/trio/ink.png) guides the costumes and poses. Use the green turnarounds to judge the face. Each profile strip uses three orthographic Godot renders in sequence at the same scale. Each view has its own 724-pixel panel. Small differences in framing reflect the original illustrations.

| Pilot and intended read | Front, profile and back | Test evidence |
| --- | --- | --- |
| Rogue · Confident half-smile, red jacket and coin flick | [Reference](../../characters/rogue/references/turnaround.png) · [Godot](../../characters/rogue/ink-02/profiles.png) | [Sculpt](rogue-sculpt.png) · [Movement](rogue-rig.png) · [Equipment](../../characters/rogue/ink-02/views.png) · [Wings](../../characters/rogue/ink-02/flight.png) |
| Hacker · Sharp teal gaze, iridescent optic and split lab coat | [Reference](../../characters/hacker/references/turnaround.png) · [Godot](../../characters/hacker/ink-02/profiles.png) | [Sculpt](hacker-sculpt.png) · [Movement](hacker-rig.png) · [Equipment](../../characters/hacker/ink-02/views.png) · [Wings](../../characters/hacker/ink-02/flight.png) |
| Operator · Crossed scar, broad jaw, armoured forearms and warning paint | [Reference](../../characters/operator/references/turnaround.png) · [Godot](../../characters/operator/ink-02/profiles.png) | [Sculpt](operator-sculpt.png) · [Movement](operator-rig.png) · [Equipment](../../characters/operator/ink-02/views.png) · [Wings](../../characters/operator/ink-02/flight.png) |

## What changed

The [earlier test](../ink/README.md) mapped a drawing onto a curved face. This revision builds the cranium, cheeks, nose, jaw, eye sockets and lids in Blender. The irises and highlights follow the curvature of the eyes, moving behind openings in the face. The ink along the mouth and brows sits on the sculpted surface. The keyed reference supplies the hair and local ear detail. All views use one mesh per head. There is no camera-dependent texture switch.

The [front comparison](face-comparison.png) shows the drawing, the previous model and the revised model at comparable eye-to-chin heights. The front views cover the full jaw revision. The side views isolate the later work on contours. Rogue’s and Hacker’s jaws now taper earlier. Rogue keeps a short flat chin while Hacker’s comes to a finer point. On Rogue, the skin, eye whites and ink share the same angled lid edges. The upper lid covers the rotating iris. Hacker’s earlobe now samples skin above the painted earring so her separate gold stud appears only once.

For the [earlier cheek test](rogue-cheeks.png), the outer columns show Godot and the centre shows Blender without hair or custom shading. Rogue’s far cheek curves gradually from the lower lid towards the mouth. Comparing the 22,434 vertices of those two **Portrait** meshes showed up to 3.2 mm less projection at the ridge and up to 6.3 mm more fullness below it. This test preceded the changes to jaw width and eyelids.

The [profile comparison](side-comparison.png) shows how the jaw separates from the neck. The [contours](contours.py) follow the mandible from below the ear towards the chin. Their weights follow the jaw. The tapered lines over the muscles of the neck move with the neck bone. Operator has a broader nape, a straighter plane below the lip, a shaded chin bevel and shallow depressions at the temples. Hacker’s heavier upper lid and outer lashes preserve the eye opening and pupil spacing.

In Blender, hide **Hair** and, on Hacker, **Visor** to inspect **Portrait**. The **Expression** bone collection has nine controls. Rotate the two eye bones together for a gaze shift. Translate the brow, cheek and smile controls in small increments. Rotate the jaw at the ear. The rig supports restrained expressions. The mouth is closed, with no teeth or tongue, and the lids have no blink controls. The expression strip shows the rest pose and two views of the same test pose.

The two actions are **Deploy wings** on frames 0–24 and **Portrait** for the character pose. The outline is an orthographic Godot depth pass supplied by the [review script](review.gd). It is separate from the GLB. [Blender checks](proof.py) reopen the packed project, isolate the head and measure deformed vertices for each control, then verify the return to rest. The sculpt test removes the hair, custom shading normals and skin maps. It retains the eye and expression geometry.

## Independent review

Five equally weighted scores cover identity and silhouette, anatomy and clothing volume, face and hair, costume and materials, and finish through the turn. Scores are visual judgements by the independent reviewer. The owner selected Ink. Individual model approval remains open.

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

All three packed Blender files reopened with their images and both actions. All nine expression controls moved the expected mesh and returned to rest within 0.01 mm. In the [Rogue gaze test](rogue-gaze.png) both eyes rotated 9° each way. The lids covered the tops of the irises in the frontal view and at 48° on either side. The [jaw movement test](jaw-motion.png) shows each mandible rotated 2.5° from rest at a 78° camera angle. The [Godot review](review.gd) loaded each GLB, checked its skeleton, animations, vertex coordinates, skin weights, baked colour and hair cutouts, then rendered the views above. Each head and figure turn contains 48 frames. The [pilot index](../../characters/README.md) links all six turns and the source files.

## Sources and limitations

- The [Flight rig study](../pilots/README.md) records the CC0 MakeHuman base, skeleton and weight inputs. The shared generator constructs the underlying body, bones, clothing and wing deployment. [Wardrobe](wardrobe.py) adapts the pieces, UVs and contact shading for Ink.
- The original green turnarounds and [cloth](../../characters/trio/ink-materials/cloth.png) and [equipment](../../characters/trio/ink-materials/gear.png) atlases were created with OpenAI image generation for the project from the Ink concepts. [Rogue’s jacket](../../characters/rogue/ink-02/twill.png) comes from the [first Ink study](../ink/README.md). The keyed PNGs preserve transparency for the locks. The drawings remain in each pilot’s references folder.
- Shared surface detail uses [existing Poly Haven inputs](../../characters/rogue/materials/README.md) plus the CC0 1K OpenGL normal maps for [Metal Plate 02](https://polyhaven.com/a/metal_plate_02) and [Fabric Leather 01](https://polyhaven.com/a/fabric_leather_01). Texture filtering in the review generates missing mipmaps for cloth and gear.
- The [Ink first-person equipment](../../characters/trio/ink-hands.png) is a concept. First-person rigs, chase-distance and team readability, grapple and animation clearance, sightlines and desktop and web gameplay performance remain pending. These detailed rigs are visual studies.

## Rebuild and verify

Run from the repository root with Blender 5.3.1, [Godot 4.8](../../../agents/godot-windows.md) and ImageMagick. The commands regenerate the current models and stills. Save hand edits separately before running them.

```powershell
$study = "$PWD/docs/v2.1/research/flight-ink"
$blender = 'D:/Blender Foundation/Blender 5.3/blender.exe'
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
foreach ($pilot in 'rogue','hacker','operator') {
    $out = "$PWD/docs/v2.1/characters/$pilot/ink-02"
    $orbit = "$PWD/build/$pilot-orbit"
    & $blender --background --factory-startup --python-exit-code 1 --python "$study/build.py" -- $pilot final
    if ($LASTEXITCODE) { throw "Build failed for $pilot" }
    & $blender --background --factory-startup --python-exit-code 1 --python "$study/proof.py" -- $pilot
    if ($LASTEXITCODE) { throw "Rig check failed for $pilot" }
    magick "build/ink-$pilot/clay0.png" "build/ink-$pilot/clay43.png" "build/ink-$pilot/clay90.png" +append "$study/$pilot-sculpt.png"
    magick "build/ink-$pilot/neutral.png" "build/ink-$pilot/expression.png" "build/ink-$pilot/expression34.png" +append "$study/$pilot-rig.png"
    if ($pilot -eq 'rogue') {
        magick montage "build/ink-rogue/gaze*.png" -geometry 465x156+2+2 -tile 3x2 "$study/rogue-gaze.png"
    }
    $log = "$PWD/build/$pilot-ink-check.log"
    & $godot --rendering-method gl_compatibility --windowed --resolution 1920x1080 --audio-driver Dummy --quit-after 480 --path game --log-file $log --script "$study/review.gd" -- $study $pilot $orbit
    if (!(Select-String -Path $log -Pattern 'Ink review PASS' -Quiet) -or (Select-String -Path $log -Pattern 'ERROR' -Quiet)) { throw "Review failed for $pilot" }
    foreach ($kind in 'turn','bust') {
        magick -delay 8 -loop 0 "$orbit/$kind*.png" -quality 85 "$out/$kind.webp"
    }
}
magick montage build/ink-rogue/jaw.png build/ink-hacker/jaw.png build/ink-operator/jaw.png -geometry 520x520+2+2 -tile 3x1 "$study/jaw-motion.png"
```
