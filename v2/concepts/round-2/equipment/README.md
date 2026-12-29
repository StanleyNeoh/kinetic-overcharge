# V2 equipment

[Hands](../../../docs/field-kit/gallery.html#hands) · [Equipment gallery](../../../docs/field-kit/gallery.html#equipment) · [Review and rebuild](../../../docs/studies/equipment/README.md) · [Pilot models](../characters/README.md)

The [Asset loader](../../../game/assets.gd) reads the exported GLBs. Open a rotation to inspect the silhouette, the Blender source to edit the mesh or the GLB for a Godot preview. Each file uses metres. The Blender meshes face −X with Z up. The GLBs face −X with Y up. Grip markers are possible hand positions. Check them against the pilot rigs after each edit.

| Prop | Files | Pose and pivot notes |
| --- | --- | --- |
| [Sniper rifle](../../../docs/studies/equipment/sniper.png) | [Turn](sniper.webp) · [Blender](sniper.blend) · [GLB](sniper.glb) | The long optic has an amber eyepiece and twin mounts. The scope view hides the weapon. |
| [Marksman rifle](../../../docs/studies/equipment/marksman.png) | [Profile](marksman.png) · [Turn](marksman.webp) · [Blender](marksman.blend) · [GLB](marksman.glb) | The cyan aperture sits above the receiver. Bolt slides along X and Magazine drops away from the sightline. |
| [Pump shotgun](../../../docs/studies/equipment/shotgun.png) | [Turn](shotgun.webp) · [Blender](shotgun.blend) · [GLB](shotgun.glb) | Move Pump under the fore-end. Support it with the left palm. |
| [Mirage SMG](../../../docs/studies/equipment/mirage.png) | [Profile](mirage.png) · [Turn](mirage.webp) · [Blender](mirage.blend) · [GLB](mirage.glb) | Hacker can carry Mirage for Body switch. GripL supports the short fore-end. Bolt slides along X and Magazine drops clear for a reload. |
| [Rocket launcher](../../../docs/studies/equipment/launcher.png) | [Turn](launcher.webp) · [Blender](launcher.blend) · [GLB](launcher.glb) | The broad collar ends the tube. Keep the rear nozzle behind the right shoulder. |
| [Demolisher](../../../docs/studies/equipment/demolisher.png) | [Profile](demolisher.png) · [Turn](demolisher.webp) · [Blender](demolisher.blend) · [GLB](demolisher.glb) | Operator’s four-shot grenade launcher. Drum rotates about X beneath the sights. GripL sits under the front shroud. |
| [Minigun](../../../docs/studies/equipment/minigun.png) | [Turn](minigun.webp) · [Blender](minigun.blend) · [GLB](minigun.glb) | GripL sits over the transverse handle. GripR sits behind the motor. Rotor turns about X. |
| [Autocannon](../../../docs/studies/equipment/autocannon.png) | [Profile](autocannon.png) · [Turn](autocannon.webp) · [Blender](autocannon.blend) · [GLB](autocannon.glb) | The heavy barrel recoils inside the split shroud. Magazine drops with the exposed rounds. GripL sits under the front heat shield. |
| [Sentry](../../../docs/studies/equipment/sentry.png) | [Turn](sentry.webp) · [Blender](sentry.blend) · [GLB](sentry.glb) | The same motor and rotor sit on Elevation and Swivel. The base stays on the floor. |
| [Flashpoint](../../../docs/studies/equipment/revolver.png) | [Turn](revolver.webp) · [Blender](revolver.blend) · [GLB](revolver.glb) | Rogue’s semi-automatic pistol has an underbarrel flash emitter, moving Bolt and detachable Magazine. The file key stays compatible with existing inventories. |
| [Frontier](../../../docs/studies/equipment/frontier.png) | [Turn](frontier.webp) · [Blender](frontier.blend) · [GLB](frontier.glb) | Rogue’s black Western revolver pairs fan fire with a throwable coin. The fan animation uses the GripR, Cylinder and Hammer pivots. |
| [Katana](../../../docs/studies/equipment/katana.png) | [Turn](katana.webp) · [Blender](katana.blend) · [GLB](katana.glb) | GripR is near the guard. GripL is near the pommel. Keep the cutting edge down. |
| [Twin Fang](../../../docs/studies/equipment/fangs.png) | [Profile](fangs.png) · [Turn](fangs.webp) · [Blender](fangs.blend) · [GLB](fangs.glb) | FangR and FangL pivot independently. GripR and GripL follow the hilts as the blades alternate strikes. |
| [Ricochet Coin](../../../docs/studies/equipment/coin.png) | [Turn](coin.webp) · [Blender](coin.blend) · [GLB](coin.glb) | The origin sits at the center of the reeded rim. Both faces carry the wing and orbit mark. |
| [Demolisher grenade](../../../docs/studies/equipment/grenade.png) | [Turn](grenade.webp) · [Blender](grenade.blend) · [GLB](grenade.glb) | Gold bands and raised ribs show tumble and bounce. |
| [Proximity Mine casing](../../../docs/studies/equipment/web.png) | [Turn](web.webp) · [Blender](web.blend) · [GLB](web.glb) | In play the casing spreads out on landing and a sensor lights on top. See [planted mines](../../../docs/studies/equipment/mines.png). |
| [Wings](../../../docs/studies/equipment/wings.png) | [Turn](wings.webp) · [Blender](wings.blend) · [GLB](wings.glb) | Every pilot can spread their wings while tethered. |
| [Grapple winch](../../../docs/studies/equipment/winch.png) | [Turn](winch.webp) · [Blender](winch.blend) · [GLB](winch.glb) | The paired spools appear on the pilot’s back when they draw Grapple. |
| [Grapple](../../../docs/studies/equipment/grapple.png) | [Turn](grapple.webp) · [Blender](grapple.blend) · [GLB](grapple.glb) | Reel and Anchor move independently. Keep the tip on the winch axis. |
| [Beacon](../../../docs/studies/equipment/beacon.png) | [Turn](beacon.webp) · [Blender](beacon.blend) · [GLB](beacon.glb) | Sweep rotates above the housing. The origin sits on the mounting plane. |
| [Power hammer](../../../docs/studies/equipment/hammer.png) | [Turn](hammer.webp) · [Blender](hammer.blend) · [GLB](hammer.glb) | Both grips sit on the shaft at right angles to the head. |

## Firearm finishes

[Compare profiles with first-person views](../../../docs/studies/equipment/firearms.png). Use Material Preview in Blender to inspect the finishes. All ten guns, Twin Fang and the sentry embed their texture maps in both file formats. The Godot preview adds the pilots’ plum outlines in screen space.

The [surface generator](../tools/equipment/finishes.py) creates the original 512 × 512 tiles for worn enamel, brushed metal, checkered rubber and leather grain. Material slots combine the tiles with the vertex colors. The [detail meshes](../tools/equipment/detail.py) carry the raised seams, fasteners, vents and trim. No third-party assets are required.

## Image references

[Rogue’s sidearms](sidearms.png) shows Frontier with the Ricochet Coin and the Flashpoint pistol. Compare [grenade silhouettes](ordnance.png) and [mobility gear](mobility.png). The [Godot sheet generator](../tools/equipment/sidearms.gd) renders the original Blender models for the gallery. Character select previews the same models in the inventory. The earlier hand studies below show a pre-redesign revolver.

| Pose | Hacker rifle, Operator launcher, Rogue revolver | Hacker shotgun, Operator minigun, Rogue katana | Grapple |
| --- | --- | --- | --- |
| Ready | [Ready 1](../characters/trio/ink-hands-ready.png) | [Ready 2](../characters/trio/ink-hands-ready-2.png) | [Ready](../characters/trio/ink-hands-grapple-ready.png) |
| Aim | [Aim 1](../characters/trio/ink-hands-aim.png) | [Aim 2](../characters/trio/ink-hands-aim-2.png) | [Aim](../characters/trio/ink-hands-grapple-aim.png) |
| Inspect | [Inspect 1](../characters/trio/ink-hands-inspect.png) | [Inspect 2](../characters/trio/ink-hands-inspect-2.png) | [One hand](../characters/trio/ink-hands-grapple-inspect.png) |

[Fan Shot](../characters/trio/ink-hands-fan-shot.png) shows Rogue’s fan fire. [Utility sheet](utilities.png) groups the deployed sentry, Beacon Round sensor and Ricochet Coin. The [Power hammer](power-hammer.png) belongs to Capture the Hammer.

The concept sheets were created with OpenAI ImageGen from the project’s hand study, [Studio camera reference](../../round-1/characters/trio/studio-hands.png) and local equipment previews. Selected panels were assembled with ImageMagick. The [generator](../tools/equipment/equipment.py) builds original geometry and vertex colors without external mesh or texture files. Save hand edits separately before rebuilding.
