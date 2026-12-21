# From build outputs to the Ink pilots

20 December 2026 · [Comparison gallery](index.html) · [Field kits](../../../../../docs/index.html) · [Study schema](../../../../../docs/agents/schemas/art-study.md)

Which intermediate results explain how Studio became Ink? This catalogue links the source files and selected evidence in the checkout. Paths beginning with `build/` describe local working files. The gallery reads only versioned files and works without that directory.

## Generation and review

| Stage | Reusable source | What to inspect |
| --- | --- | --- |
| Original worlds · V2.0 | [World briefs](../../../round-0/README.md) and [catalogue builder](../../../round-0/field-kit/build.ps1) | The [Overcharge board](../../../../concepts/round-0/worlds/overcharge/study-01.png) established the trio. The fifteen-world campaign is archived. |
| Studio hand studies · V2.1 | [Blender generator](../../../../concepts/round-1/tools/first-person/build_rogue.py), [GLB check](../../../../concepts/round-1/tools/first-person/check_rogue.gd) and [Godot preview](../../../../concepts/round-1/tools/first-person/preview_rogue.gd) | [Studio 01 and 02](../../../round-1/studies/first-person/README.md) isolated the grip, materials, held thumb and coin release. The preview uses the [Overcharge painting](../../../../concepts/round-2/maps/overcharge/study-01.png). |
| Flight 01 · V2.1 | [Body generator](../../../../concepts/round-1/tools/flight-01/build.py), [lineup](../../../../concepts/round-1/tools/flight-01/lineup.py), [Blender verification](../../../../concepts/round-1/tools/flight-01/verify.py) and [Godot review](../../../../concepts/round-1/tools/flight-01/check.gd) | [Wing deployment and glove deformation](../../../round-1/studies/flight-01/README.md). Ink still imports the generator, [anatomy inputs](../../../../concepts/round-1/tools/flight-01/anatomy.zip) and [material maps](../../../../concepts/round-1/characters/rogue/materials/README.md). |
| Rogue Ink 01 · V2.2 | [Projection test](../../../../concepts/round-2/tools/rogue-ink-01/build.py), [review](../../../../concepts/round-2/tools/rogue-ink-01/review.gd) and [depth contour](../../../../concepts/round-2/tools/rogue-ink-01/contour.gdshader) | [Same lighting and camera](../rogue-ink-01/compare.png). The painted hair grouped the individual locks. The early eye treatment stretched at oblique angles. |
| Ink 02 heads | [Landmarks](../../../../concepts/round-2/tools/ink-02/portraits.py), [orbital geometry](../../../../concepts/round-2/tools/ink-02/anatomy.py), [hair](../../../../concepts/round-2/tools/ink-02/styles.py), [jaw and nape](../../../../concepts/round-2/tools/ink-02/contours.py), [expression weights](../../../../concepts/round-2/tools/ink-02/facial_rig.py) | [Earlier Rogue](rogue-early.png) and [current model](../../../../concepts/round-2/characters/rogue/ink-02/profiles.png). The eye aperture, sclera and liner now share edges. Compare the [eyelids](../ink-02/eye-comparison.png) and [neck without armour](../ink-02/operator-nape.png). |
| Ink 02 bodies | [Assembly](../../../../concepts/round-2/tools/ink-02/build.py), [wardrobe](../../../../concepts/round-2/tools/ink-02/wardrobe.py) and [body fitting](../../../../concepts/round-2/tools/ink-02/physique.py) | [Proportions](../ink-02/README.md#body-proportions) and [posed contact](../ink-02/body-poses.png). Refit the skeleton and clothing together. Widening the shoulders separated Operator’s fist from the cuff until the pose was corrected. |
| Export checks | [Quick face test](../../../../concepts/round-2/tools/ink-02/face_test.py), [deformation proof](../../../../concepts/round-2/tools/ink-02/proof.py), [body check](../../../../concepts/round-2/tools/ink-02/body_check.py) and [Godot review](../../../../concepts/round-2/tools/ink-02/review.gd) | [Rebuild commands](../ink-02/README.md#rebuild-and-verify). Check with the hair hidden, rotate the eyes, inspect the moving jaw, then review the exported turn and the trio at one scale. |

## Local output catalogue

| Local files in `build/` | Purpose and retained evidence |
| --- | --- |
| `ink/`, `KineticOverchargeInk-*.zip`, `releases/KineticOverchargeInk-*` | [Ink desktop builds and releases](../../../../game/README.md#desktop-builds-and-releases) for Windows, Linux and macOS. Keep the library and notices with the executable. |
| `ink-game/` | Temporary Godot imports, export staging, logs and [world surveys](../arena-plans/schema.md#rebuild). Refresh the atlas before clearing surveys. |
| `checkpoints/` | Local backups, older packages and original material inputs. Review these individually before removing anything. |
| `rogue-toss/`, `ink-turn/` | Raw Studio toss and first Ink turn frames. Keep the [toss](../../../../concepts/round-1/characters/rogue/studio-02-toss.webp) and [turn](../../../../concepts/round-2/characters/rogue/ink-01/turn.webp) for playback. |
| `ink-archive-02/rogue-old-render.png`, `check-ear.png`, `napehair.png`, `napehair2.png` | Saved here as [Rogue’s early head](rogue-early.png), [Hacker’s ear test](hacker-ear.png) and the [earlier](lock-before.png) and [revised](lock-after.png) lock. The ear test exposed a second painted stud behind the separate earring. The lock test caught a striped edge against the neck. |
| `accepted-hacker-2011/`, `accepted-operator-2009/`, `contours/`, `jaw-compare/`, `rogue-before-cheeks/` | Historical script snapshots and intermediate crops. [Cheeks](../ink-02/rogue-cheeks.png), [jaws](../ink-02/face-comparison.png) and [profile contours](../ink-02/side-comparison.png) preserve the comparisons. Use the versioned generators above for new builds. |
| `bodies-before/`, `body-approved/` | Saved rigs from before the body fit and before the latest eye and neck changes. [Earlier lineup](../ink-02/body-before.png) and [bare neck](../ink-02/operator-nape.png) retain both stages. The second directory was a local checkpoint during the body pass. |
| `ink-<pilot>/`, `<pilot>face.glb` | Draft angles, clay, expressions, jaw, gaze and isolated face exports. Inspect [the three sculpts and controls](../../field-kit/gallery.html#models). |
| `<pilot>-orbit/`, `reviewer/`, `field-review/` | Source frames, contact sheets and regenerated comparisons. The [Ink field kit](../../field-kit/index.html) opens the finished turns. |
| `<pilot>3log.txt`, `<pilot>proof.txt`, `<pilot>-ink-check.log`, `trio-ink-check.log` | Local build and verification diagnostics. See [recorded results](../ink-02/README.md#verification-results). |
| Browser profiles, tool dependencies, temporary GLBs and unlabelled montages | Scratch data. They are unnecessary for browsing the four kits. Playable builds and release archives have a [separate workflow](../../../../../v1/docs/v1.0/SETUP.md#versioned-releases). |

## Recreate the contact sheets

Run [compare.ps1](compare.ps1) from the repository root with PowerShell and ImageMagick. It writes to `build/field-review/` and leaves the versioned art untouched.

```powershell
./v2/docs/round-2/studies/build-process/compare.ps1
```

The default run uses only committed input images. It produces the earlier and current lineup, the lock detail, paired Studio and Ink portraits, and one likeness sheet per pilot. Add `-IncludeFrames` after generating the orbit frames to sample eight angles from each head and body turn. Studio and Ink portraits use different framing, so use the lineup for relative heights.

## Revision trail

Before the split, both directions lived under `docs/v2.1/`. The Studio baseline was `9a65a8c`, the first full Ink 02 comparison was `4ab8abf`, and the body and facial revisions were `83c8f04`. These are historical locations and commits. Use the links above for current scripts. The original art comparison covered the rigs in isolation. See the later [pilot hitbox tests](../pilot-hitboxes/README.md) and [arena collision checks](../arena-plans/README.md) for evidence from the playable game.
