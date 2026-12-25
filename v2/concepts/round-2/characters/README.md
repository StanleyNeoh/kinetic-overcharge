# The core trio

[V2 pilot viewer](../../../docs/field-kit/pilots.html) · [Art direction](../../../docs/art-direction.md) · [Full figures](trio/ink.png) · [First-person poses](../../../docs/field-kit/gallery.html#hands) · [Equipment](../equipment/README.md) · [Class abilities](../../../game/team_combat.gd)

Use the [field kit guide](../../../docs/field-kit/README.md) to compare the same view across pilots. Each pilot’s `references` folder holds the original drawings. The `ink-02` folder holds the current model work and its transparent hair texture. See the [checks](../../../docs/studies/README.md).

## Team uniforms

Compare the [two teams](../../../docs/field-kit/pilots.html#trio/teams) and [deployed wings](../../../docs/field-kit/pilots.html#trio/flight). Each GLB includes the complete pilot rig, materials and both actions. The [team generator](../tools/ink-02/teams.py) reads the original Blender files below. See the [colour study](../../../docs/studies/pilots/README.md#team-colours) for checks and rebuild steps.

| Pilot | Red team | Blue team |
| --- | --- | --- |
| Hacker | [GLB](hacker/ink-02/hacker-red.glb) · [Views](hacker/ink-02/red.png) | [GLB](hacker/ink-02/hacker-blue.glb) · [Views](hacker/ink-02/blue.png) |
| Operator | [GLB](operator/ink-02/operator-red.glb) · [Views](operator/ink-02/red.png) | [GLB](operator/ink-02/operator-blue.glb) · [Views](operator/ink-02/blue.png) |
| Rogue | [GLB](rogue/ink-02/rogue-red.glb) · [Views](rogue/ink-02/red.png) | [GLB](rogue/ink-02/rogue-blue.glb) · [Views](rogue/ink-02/blue.png) |

## Pilot rigs

Compare the three rigs on the same floor in the [front lineup](trio/ink-02.png), [side views](../../../docs/studies/pilots/body-side.png) and [signature poses](../../../docs/studies/pilots/body-poses.png). The [gallery](../../../docs/field-kit/gallery.html#models) switches between the reference drawings and the Godot models. The individual turns below frame each pilot separately.

| Pilot | Rig | Face | Full figure |
| --- | --- | --- | --- |
| Rogue | [Blender](rogue/ink-02/rogue.blend) · [GLB](rogue/ink-02/rogue.glb) | [Matched views](rogue/ink-02/profiles.png) · [Rotation](rogue/ink-02/bust.webp) · [Sculpt](../../../docs/studies/pilots/rogue-sculpt.png) | [Pose](rogue/ink-02/pose.png) · [Rotation](rogue/ink-02/turn.webp) · [Wings](rogue/ink-02/flight.png) |
| Hacker | [Blender](hacker/ink-02/hacker.blend) · [GLB](hacker/ink-02/hacker.glb) | [Matched views](hacker/ink-02/profiles.png) · [Rotation](hacker/ink-02/bust.webp) · [Sculpt](../../../docs/studies/pilots/hacker-sculpt.png) | [Pose](hacker/ink-02/pose.png) · [Rotation](hacker/ink-02/turn.webp) · [Wings](hacker/ink-02/flight.png) |
| Operator | [Blender](operator/ink-02/operator.blend) · [GLB](operator/ink-02/operator.glb) | [Matched views](operator/ink-02/profiles.png) · [Rotation](operator/ink-02/bust.webp) · [Sculpt](../../../docs/studies/pilots/operator-sculpt.png) | [Pose](operator/ink-02/pose.png) · [Rotation](operator/ink-02/turn.webp) · [Wings](operator/ink-02/flight.png) |

Check [Operator’s gaze](../../../docs/studies/pilots/operator-gaze.png) and [Hacker without the visor](../../../docs/studies/pilots/hacker-gaze.png). In Blender, hide **Hair** to inspect the underlying head. Open the **Expression** bone collection for the eyes, brows, cheeks, mouth corners and jaw. The [study notes](../../../docs/studies/pilots/README.md) cover controls and tests.

## Portrait references

Use the green-background drawings as likeness references. Open a pilot’s name for the complete turnaround. The individual PNGs preserve the source pixels and the original green background.

| Turnaround | Front | Profile | Rear |
| --- | --- | --- | --- |
| [Rogue](rogue/references/turnaround.png) | [Front](rogue/references/front.png) | [Side](rogue/references/side.png) | [Back](rogue/references/back.png) |
| [Hacker](hacker/references/turnaround.png) | [Front](hacker/references/front.png) | [Side](hacker/references/side.png) | [Back](hacker/references/back.png) |
| [Operator](operator/references/turnaround.png) | [Front](operator/references/front.png) | [Side](operator/references/side.png) | [Back](operator/references/back.png) |

[View the portrait gallery](../../../docs/field-kit/gallery.html#portraits). All three sheets were generated from the [V2 concept](trio/ink.png). Use their pupil spacing, eye shape, jaw planes and hair silhouette to guide the 3D heads.

## Design cues

One base design per pilot across all maps. Each pilot has a separate skeleton. Hacker has two additional bones for the coat tails.

| Pilot | Design starting point | Recognize in flight | Recognize in first person |
| --- | --- | --- | --- |
| Bram Ward · Operator · Order | Safety engineer who built the containment equipment. Controls space. | Broad paired housings, squared shoulder plates and a high neck guard | Armoured knuckles, striped wrist plate, launcher tube and rotary barrels |
| Iris Vale · Hacker · Justice | Experimental scientist who challenges protocol. Controls information. | Narrow wing fan, split white coat and a raised optic | Calibration gloves, light cuffs, scoped rifle and compact shotgun |
| Ren Calder · Rogue · Freedom | Professional test pilot who pushes past flight limits. Improvises. | Cropped flight jacket, diagonal harness and swept blades | Rolled sleeves, fingerless gloves, sword, revolver and coin |
