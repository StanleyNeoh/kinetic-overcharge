# The core trio

[Ready, aim and inspection poses](../../../docs/round-2/field-kit/gallery.html#hands) · [Equipment models and rotations](../equipment/README.md)

[Study schema](../../../../docs/agents/schemas/art-study.md) · [Studies](../../../docs/round-2/studies/README.md)

[V2.2 direction](../../../docs/round-2/README.md) · [Existing abilities](../../../../v1/docs/v1.0/PLAY.md#class-abilities) · [Original lineup](../../round-0/worlds/overcharge/study-01.png)

[V2.2 field kit](../../../docs/round-2/field-kit/index.html) · [Ink direction](../../../../docs/agents/decisions/0005-ink.md) · [Full figures](trio/ink.png) · [Ready 1](trio/ink-hands-ready.png) · [Ready 2](trio/ink-hands-ready-2.png) · [Gallery](../../../docs/round-2/field-kit/gallery.html)

Use the [field kit guide](../../../docs/round-2/field-kit/README.md) to compare the same view across pilots. Each pilot’s `references` folder holds the original drawings. The `ink-02` folder holds the current model work and its transparent hair texture. Earlier tests live in [studies](../../../docs/round-2/studies/README.md).

## Team uniforms

Compare the [two teams](../../../docs/round-2/field-kit/index.html#trio/teams) and [deployed wings](../../../docs/round-2/field-kit/index.html#trio/flight). Each GLB includes the complete Ink 02 rig, materials and both actions. The [team generator](../tools/ink-02/teams.py) reads the original Blender files below. See the [colour study](../../../docs/round-2/studies/ink-02/README.md#team-colours) for checks and rebuild steps.

| Pilot | Red team | Blue team |
| --- | --- | --- |
| Hacker | [GLB](hacker/ink-02/hacker-red.glb) · [Views](hacker/ink-02/red.png) | [GLB](hacker/ink-02/hacker-blue.glb) · [Views](hacker/ink-02/blue.png) |
| Operator | [GLB](operator/ink-02/operator-red.glb) · [Views](operator/ink-02/red.png) | [GLB](operator/ink-02/operator-blue.glb) · [Views](operator/ink-02/blue.png) |
| Rogue | [GLB](rogue/ink-02/rogue-red.glb) · [Views](rogue/ink-02/red.png) | [GLB](rogue/ink-02/rogue-blue.glb) · [Views](rogue/ink-02/blue.png) |

## Ink 02 · Current model studies

Compare the three rigs on the same floor in the [front lineup](trio/ink-02.png), [side views](../../../docs/round-2/studies/ink-02/body-side.png) and [signature poses](../../../docs/round-2/studies/ink-02/body-poses.png). The [gallery](../../../docs/round-2/field-kit/gallery.html#models) switches between the previous and current builds. The individual turns below frame each pilot separately.

| Pilot | Rig | Face | Full figure |
| --- | --- | --- | --- |
| Rogue | [Blender](rogue/ink-02/rogue.blend) · [GLB](rogue/ink-02/rogue.glb) | [Matched views](rogue/ink-02/profiles.png) · [Rotation](rogue/ink-02/bust.webp) · [Sculpt](../../../docs/round-2/studies/ink-02/rogue-sculpt.png) | [Pose](rogue/ink-02/pose.png) · [Rotation](rogue/ink-02/turn.webp) · [Wings](rogue/ink-02/flight.png) |
| Hacker | [Blender](hacker/ink-02/hacker.blend) · [GLB](hacker/ink-02/hacker.glb) | [Matched views](hacker/ink-02/profiles.png) · [Rotation](hacker/ink-02/bust.webp) · [Sculpt](../../../docs/round-2/studies/ink-02/hacker-sculpt.png) | [Pose](hacker/ink-02/pose.png) · [Rotation](hacker/ink-02/turn.webp) · [Wings](hacker/ink-02/flight.png) |
| Operator | [Blender](operator/ink-02/operator.blend) · [GLB](operator/ink-02/operator.glb) | [Matched views](operator/ink-02/profiles.png) · [Rotation](operator/ink-02/bust.webp) · [Sculpt](../../../docs/round-2/studies/ink-02/operator-sculpt.png) | [Pose](operator/ink-02/pose.png) · [Rotation](operator/ink-02/turn.webp) · [Wings](operator/ink-02/flight.png) |

Review the [revised eyes](../../../docs/round-2/studies/ink-02/eye-comparison.png), [Hacker without the visor](../../../docs/round-2/studies/ink-02/hacker-gaze.png) and [Operator’s bare neck](../../../docs/round-2/studies/ink-02/operator-nape.png). Compare the earlier [front views](../../../docs/round-2/studies/ink-02/face-comparison.png) and [side profiles](../../../docs/round-2/studies/ink-02/side-comparison.png) with the drawings and previous models. In Blender, hide **Hair** to inspect the underlying head. Open the **Expression** bone collection for the eyes, brows, cheeks, mouth corners and jaw. The [study notes](../../../docs/round-2/studies/ink-02/README.md) cover controls, tests and remaining work.

## Portrait references

The owner selected the original green-background drawings as likeness references on 20 December 2026. Open a pilot’s name for the complete turnaround. The individual PNGs preserve the source pixels and the original green background.

| Turnaround | Front | Profile | Rear |
| --- | --- | --- | --- |
| [Rogue](rogue/references/turnaround.png) | [Front](rogue/references/front.png) | [Side](rogue/references/side.png) | [Back](rogue/references/back.png) |
| [Hacker](hacker/references/turnaround.png) | [Front](hacker/references/front.png) | [Side](hacker/references/side.png) | [Back](hacker/references/back.png) |
| [Operator](operator/references/turnaround.png) | [Front](operator/references/front.png) | [Side](operator/references/side.png) | [Back](operator/references/back.png) |

[View the portrait gallery](../../../docs/round-2/field-kit/gallery.html#portraits). All three sheets were generated from the [Ink concept](trio/ink.png). Use their pupil spacing, eye shape, jaw planes and hair silhouette to guide the 3D heads.

## Design cues

One base design per pilot across all maps. Each pilot has a separate skeleton. Hacker has two additional bones for the coat tails.

| Pilot | Design starting point | Recognize in flight | Recognize in first person |
| --- | --- | --- | --- |
| Operator · Order | Safety engineer who built the containment equipment. Controls space. | Broad paired housings, squared shoulder plates and a high neck guard | Armoured knuckles, striped wrist plate, launcher tube and rotary barrels |
| Hacker · Justice | Experimental scientist who challenges protocol. Controls information. | Narrow wing fan, split white coat and a raised optic | Calibration gloves, light cuffs, scoped rifle and compact shotgun |
| Rogue · Freedom | Professional test pilot who pushes past flight limits. Improvises. | Cropped flight jacket, diagonal harness and swept blades | Rolled sleeves, fingerless gloves, sword, revolver and coin |
