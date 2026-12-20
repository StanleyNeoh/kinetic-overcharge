# Ink equipment · Round 2

[Hands](../../../docs/round-2/field-kit/gallery.html#hands) · [Equipment gallery](../../../docs/round-2/field-kit/gallery.html#equipment) · [Review and rebuild](../../../docs/round-2/studies/equipment/README.md) · [Pilot models](../characters/README.md)

These are editable prop studies for review. Open a rotation to inspect the silhouette, the Blender source to edit the mesh or the GLB for a Godot preview. Each file uses metres. The Blender meshes face −X with Z up. The GLBs face −X with Y up. Grip markers are possible hand positions. Test them with the pilot rigs before gameplay use.

| Prop | Files | Pose and pivot notes |
| --- | --- | --- |
| [Sniper rifle](../../../docs/round-2/studies/equipment/sniper.png) | [Turn](sniper.webp) · [Blender](sniper.blend) · [GLB](sniper.glb) | The long optic has an amber eyepiece and twin mounts. The scope view hides the weapon. |
| [Pump shotgun](../../../docs/round-2/studies/equipment/shotgun.png) | [Turn](shotgun.webp) · [Blender](shotgun.blend) · [GLB](shotgun.glb) | Move Pump under the fore-end. Support it with the left palm. |
| [Rocket launcher](../../../docs/round-2/studies/equipment/launcher.png) | [Turn](launcher.webp) · [Blender](launcher.blend) · [GLB](launcher.glb) | The broad collar ends the tube. Keep the rear nozzle behind the right shoulder. |
| [Minigun](../../../docs/round-2/studies/equipment/minigun.png) | [Turn](minigun.webp) · [Blender](minigun.blend) · [GLB](minigun.glb) | GripL sits over the transverse handle. GripR sits behind the motor. Rotor turns about X. |
| [Sentry](../../../docs/round-2/studies/equipment/sentry.png) | [Turn](sentry.webp) · [Blender](sentry.blend) · [GLB](sentry.glb) | The same motor and rotor sit on Elevation and Swivel. The base stays on the floor. |
| [Revolver](../../../docs/round-2/studies/equipment/revolver.png) | [Turn](revolver.webp) · [Blender](revolver.blend) · [GLB](revolver.glb) | Hammer and Cylinder move separately. Leave room over the spur for the left palm. |
| [Katana](../../../docs/round-2/studies/equipment/katana.png) | [Turn](katana.webp) · [Blender](katana.blend) · [GLB](katana.glb) | GripR is near the guard. GripL is near the pommel. Keep the cutting edge down. |
| [Ricochet Coin](../../../docs/round-2/studies/equipment/coin.png) | [Turn](coin.webp) · [Blender](coin.blend) · [GLB](coin.glb) | The origin sits at the center of the reeded rim. Both faces carry the wing and orbit mark. |
| [Grapple](../../../docs/round-2/studies/equipment/grapple.png) | [Turn](grapple.webp) · [Blender](grapple.blend) · [GLB](grapple.glb) | Reel and Anchor move independently. Keep the tip on the winch axis. |
| [Beacon](../../../docs/round-2/studies/equipment/beacon.png) | [Turn](beacon.webp) · [Blender](beacon.blend) · [GLB](beacon.glb) | Sweep rotates above the housing. The origin sits on the mounting plane. |
| [Power hammer](../../../docs/round-2/studies/equipment/hammer.png) | [Turn](hammer.webp) · [Blender](hammer.blend) · [GLB](hammer.glb) | Both grips sit on the shaft at right angles to the head. |

## Firearm finishes

[Compare profiles with first-person views](../../../docs/round-2/studies/equipment/firearms.png). Use Material Preview in Blender to inspect the finishes. The five guns and sentry embed their texture maps in both file formats. The Godot preview adds the pilots’ plum outlines in screen space.

The [surface generator](../tools/equipment/finishes.py) creates the original 512 × 512 tiles for worn enamel, brushed metal, checkered rubber and leather grain. Material slots combine the tiles with the Ink vertex colors. The [detail meshes](../tools/equipment/detail.py) carry the raised seams, fasteners, vents and trim. No third-party assets are required.

## Image references

| Pose | Hacker rifle, Operator launcher, Rogue revolver | Hacker shotgun, Operator minigun, Rogue katana | Grapple |
| --- | --- | --- | --- |
| Ready | [Ready 1](../characters/trio/ink-hands-ready.png) | [Ready 2](../characters/trio/ink-hands-ready-2.png) | [Ready](../characters/trio/ink-hands-grapple-ready.png) |
| Aim | [Aim 1](../characters/trio/ink-hands-aim.png) | [Aim 2](../characters/trio/ink-hands-aim-2.png) | [Aim](../characters/trio/ink-hands-grapple-aim.png) |
| Inspect | [Inspect 1](../characters/trio/ink-hands-inspect.png) | [Inspect 2](../characters/trio/ink-hands-inspect-2.png) | [One hand](../characters/trio/ink-hands-grapple-inspect.png) |

[Fan Shot](../characters/trio/ink-hands-fan-shot.png) shows Rogue’s fan fire. [Utility sheet](utilities.png) groups the deployed sentry, Beacon Round sensor and Ricochet Coin. The [Power hammer](power-hammer.png) belongs to Capture the Hammer.

The concept sheets were created with OpenAI ImageGen from the project’s [Ink hands](../characters/trio/ink-hands.png), [Studio camera reference](../../round-1/characters/trio/studio-hands.png) and local equipment previews. Selected panels were assembled with ImageMagick. The [generator](../tools/equipment/equipment.py) builds original geometry and vertex colors without external mesh or texture files. Save hand edits separately before rebuilding.
