# Proposed first-person test · Ink

20 December 2026 · [Round 2 studies](../README.md) · [Art direction](../../art-direction/README.md) · [Hands and weapons](../../field-kit/gallery.html#ink) · [Study schema](../../../../../docs/agents/schemas/art-study.md)

Can Rogue’s glove hold a readable pose during the short coin recovery while the camera and aim remain responsive? This test is a proposal. The [Studio toss](../../../round-1/studies/first-person/README.md) covers a different action.

Rig the remaining fingers for single-shot coin recovery. Match the [existing camera pose](../../../../../v1/docs/v1.0/field-kit/captures/coin-reload.png). Give the recovered cartridge its own pivot and check the grip through the full motion.

In Godot’s Compatibility renderer, give the rolled sleeve a broad matte response, the leather a soft sheen and the brass a narrow highlight. Use contact shadows to separate fingers from the grip. Compare the bright runway, dark bridge and a busy skyline. Check that the sights stay visible and fine seams hold steady at browser resolution.

## Timing proposal

Start at 12 distinct poses per second for character acting. Hold local joint poses while updating the camera, aim, world movement, projectile positions and gameplay events continuously. Use shorter holds where a contact must land between beats. Keep the hand and held prop on the same clock.

For the [single-shot coin recovery](../../../../../v1/game/flight_emitter.gd), use the existing 200 ms duration and phase boundaries. These are proposed poses for the current motion, with no change to ammunition timing.

| Elapsed | Pose |
| --- | --- |
| 0–56 ms | On the ping, flash the cartridge between thumb and forefinger. |
| 56–122 ms | Hold its tip at the closed cylinder. Leave a sliver of brass visible. |
| 122–200 ms | Hide the round and snap the wrist back. Return to the ready pose at 200 ms. |

Skip this insert during fan fire. Compare the held poses with smooth motion at full speed before extending the treatment to other weapons.

## Tools and sourcing

Keep editable rigs in Blender and export a [glTF binary for Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html). The [Studio 02 hand study](../../../round-1/studies/first-person/README.md) uses original geometry and Poly Haven maps. No third-party hand rig was imported.
