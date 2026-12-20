# Rogue · Ink 01

20 December 2026 · [Character study schema](../../../../../docs/agents/schemas/art-study.md) · [Decision](../../../../../docs/agents/decisions/0005-ink.md) · [Gallery and outline toggle](index.html#rogue-ink)

Can a shaped head with illustrated textures get closer to [Rogue in the Ink concept](../../../../concepts/round-2/characters/trio/ink.png) than individually modelled locks? **Archived first pass.** The new head and jacket use the [Flight 01](../../../round-1/studies/flight-01/README.md) body and rig.

![Matched Godot captures of Flight 01 on the left and Ink 01 on the right.](compare.png)

[Blender file](../../../../concepts/round-2/characters/rogue/ink-01/rogue.blend) · [GLB](../../../../concepts/round-2/characters/rogue/ink-01/rogue.glb) · [Godot turntable](../../../../concepts/round-2/characters/rogue/ink-01/turn.webp) · [Blender portrait](../../../../concepts/round-2/characters/rogue/ink-01/portrait.png) · [Jacket](../../../../concepts/round-2/characters/rogue/ink-01/jacket.png)

## What carries the resemblance

The 2009 [Gearbox artist interviews in Computer Graphics World](https://www.cgw.com/Publications/CGW/2009/Volume-32-Issue-11-Nov-2009-/A-Fine-Line.aspx) describe painted marks inside surfaces and automatic exterior contours. The [Borderlands 3 team](https://magazine.artstation.com/2019/09/gearbox-software-borderlands-3-art-blast/) explains how illustrated texture work coexists with physically based materials. [A Gearbox environment artist](https://www.exp-points.com/borderlands-3-qa) describes adding ink before the shaders and post-processing finish the effect. These are process references. All artwork here derives from the Kinetic Overcharge concepts.

Ink is the more practical target for a first pass at this particular face. The [Studio sheet](../../../../concepts/round-1/characters/trio/studio.png) relies heavily on volume, subtle fabric tension and highlights that travel over the hair. Ink can hold an angular expression and groups of hair together with drawn shadows. Each version still needs a convincing profile. This comparison changes both shape and texture. It does not measure artist hours or isolate a shader change.

- **Shape** — Cross sections control the brow, cheek, nose, lips and jaw. The crown has a solid core with curved, alpha-tested surfaces extending the swept silhouette. The outer tips still need some geometry.
- **Texture** — The eye shape, smirk, strand groups and broken highlights follow the head through the turn. The cuff creases and printed sleeve chevrons replace small surface geometry. A small emission contribution keeps painted features visible on the shaded side.
- **Contour** — Compare [plain](plain.png) with [outlines](contour.png). The optional [Godot shader](../../../../concepts/round-2/tools/rogue-ink-01/contour.gdshader) uses four depth samples and an orthographic camera. It defines the chin, cuffs and overlapping equipment. The GLB contains the painted detail. The shader runs separately in the review scene.

## Evidence

Godot 4.8 stable `6b1d9928d` on Windows x64, Compatibility renderer, OpenGL 3.3, GeForce RTX 2060, 1600 × 900, 4× MSAA. The first comparison uses the same lights, 22° yaw, folded pose and camera, with outlines disabled for both. The [angle check](angles.png) shows the front, profile and back. The [full figure](full.png) shows the remaining Flight 01 costume.

| Godot import | Head including neck and hair | Whole model | GLB bytes |
| --- | ---: | ---: | ---: |
| Flight 01 | 59,428 triangles | 174,328 triangles | 13,364,176 |
| Ink 01 | 14,920 triangles | 129,172 triangles | 16,818,552 |

The head uses 74.9% fewer triangles and the complete model uses 25.9% fewer. The GLB grew by 3.45 MB. This is a reduction in geometry only. More texture data and overlapping hair surfaces can cost memory and rendering time. Browser performance is unmeasured.

The [check](../../../../concepts/round-2/tools/rogue-ink-01/review.gd) loaded both GLBs, verified 63 bones, both actions, finite mesh positions and cutout hair, then rendered the rotation. The initial export used blended transparency. A threshold node changed the export to glTF MASK with cutoff 0.49. Early angles exposed disconnected tips and a neck intersection. The revised surfaces overlap and the neck tapers under the jaw. Blender reported a shared image sampler on export. Both users of the head atlas use the same sampling settings.

**Remaining work.** Some temple lines stretch in profile and the texture transitions near the crown and under the ear remain visible at close range. The expression and catchlights are fixed. The cutout surfaces are open and intended for rendering. They need checks at steep camera angles and during extreme head poses. Validate a second expression, moving lights, team colours, lower-body materials and chase views before extending this approach to the other pilots. The first-person rig stays separate.

## Texture record

[Source concept](../../../../concepts/round-2/characters/trio/ink.png) · [Asset record fields](../../../../../.agents/skills/create-game-assets/assets/asset-manifest.json)

| Asset | Source and processing | Verification |
| --- | --- | --- |
| [Turnaround](../../../../concepts/round-2/characters/rogue/references/turnaround.png) | OpenAI built-in image generation, 20 December 2026. Original Rogue concept as input. Front, right-facing profile and rear aligned on a green field, strong jaw, narrow amber eyes, windswept chestnut hair, confident smirk. | 2172 × 724 source. The three views informed the geometry and UV landmarks. |
| [Head atlas](../../../../concepts/round-2/characters/rogue/ink-02/hair.png) | Keyed the turnaround with ImageMagick. One shared atlas, opaque for the face and alpha-tested for the tips. | RGBA, 2172 × 724. Asset report passed with 756,365 transparent pixels. |
| [Jacket atlas](../../../../concepts/round-2/characters/rogue/ink-02/twill.png) | OpenAI built-in image generation, same date and concept. Two red twill panels with printed cream chevrons, angular dark creases, edge wear and stitching. | RGB, 1254 × 1254. Asset report passed. |

Both generated inputs are project studies pending art and release review. Retain their AI provenance for any release disclosure. Existing body inputs and surface credits are in the [Flight study](../../../round-1/studies/flight-01/README.md#sources-and-reproduction).

## Reproduction

Run from the repository root with Blender 5.3.1 and ImageMagick 7 on PATH and the [Windows Godot setup](../../../../../docs/agents/godot-windows.md). This replaces Ink 01 outputs. The baseline files are read-only inputs.

```powershell
$study = "$PWD/v2/concepts/round-2/tools/rogue-ink-01"
$art = "$PWD/v2/concepts/round-2/characters/rogue/ink-02"
New-Item -ItemType Directory -Force build/ink-turn | Out-Null
Push-Location $art
magick ../references/turnaround.png -alpha on -channel A -fx "g>r+0.04 && g>b+0.04 ? 0 : 1" +channel -background "#21141c" -alpha background -strip PNG32:hair.png
Pop-Location
blender --background --factory-startup --python-exit-code 1 --python "$study/build.py" -- final
if ($LASTEXITCODE) { throw "Blender failed" }
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path v2/tooling/preview --quit-after 10 --log-file "$PWD/build/ink-compile.log" --script "$study/review.gd" -- $study
& $godot --rendering-method gl_compatibility --windowed --resolution 1600x900 --audio-driver Dummy --quit-after 180 --path v2/tooling/preview --log-file "$PWD/build/ink-test.log" --script "$study/review.gd" -- $study "$PWD/build/ink-turn"
if (!(Select-String -Path build/ink-test.log -Pattern 'Rogue Ink PASS' -Quiet) -or (Select-String -Path build/ink-*.log -Pattern 'ERROR' -Quiet)) { throw 'Check failed' }
magick -delay 8 -loop 0 build/ink-turn/*.png -quality 85 "$PWD/v2/concepts/round-2/characters/rogue/ink-01/turn.webp"
```

The [Blender script](../../../../concepts/round-2/tools/rogue-ink-01/build.py) reads the packed baseline. The turntable uses 48 Godot frames, each held for 80 ms. The outline toggle switches between two rendered captures.
