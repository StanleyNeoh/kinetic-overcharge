# First-person legs when looking up

21 December 2026 · [Round 2 studies](../README.md)

## Question

What obstructed the sky when looking up in Ink V2.2?

## Evidence

At the Overcharge spawn in Explore, a strip of the suit crossed the upper half of the screen for Hacker, Operator and Rogue. Hiding only the first-person legs cleared the view. These Hacker frames use the same 89° upward pitch in Godot 4.8 Compatibility on Windows, 960 × 540, GeForce RTX 2060.

| Before | After |
| --- | --- |
| ![Stretched waist above the crosshair](up-before.png) | ![Clear view of the sky](up-after.png) |

## Findings

The [first-person rig](../../../../game/flight_legs.gd) placed the thighs below the camera but left the pelvis at the full-body model's rest height. Vertices attached to the pelvis stretched the waist overhead. The rig now positions the pelvis relative to the midpoint of the hips when the player selects a class.

An additional headless check sampled four stride phases in standing, running, crouching, jumping and gliding poses for each class. All 60 poses had vertices above eye level before the fix. All 60 kept the leg mesh below the eye afterward. The [Ink integration test](../../../../game/tests/ink.gd) checks the weighted vertices for each class.

## Limits and next check

The captures above use the default field of view. A separate crouching check at 110° also kept the sky clear and the boots visible when looking down. These checks sampled fixed poses. Recheck clearance if a future rig changes the hip spacing.
