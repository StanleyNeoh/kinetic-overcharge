# Free World · Pilot hitboxes

21 December 2026 · V2.2 Ink · Godot 4.8 Standard on Windows x64

## Question

Does aiming at the face of each [Ink pilot](../../../../concepts/round-2/characters/README.md) register a headshot? The owner reported that the Operator appeared taller than his headshot zone. Open **Practice → Free World** with **Dummy** enabled and a nonzero population to compare all three pilots.

[View the spawn lineup](free-world.png) · [Operator](Operator-hitbox.png) · [Hacker](Hacker-hitbox.png) · [Rogue](Rogue-hitbox.png)

## Evidence

The [model test](../../../../game/tests/pilot_hits.gd) reads the transformed iris vertices of both team uniforms. It checks front and side shots while standing, crouched, running, wall-running and gliding. It also exercises class changes, the actual sniper damage calculation and shots above partial cover. All 248 checks passed in the exported pack.

| Pilot | Standing eye height | Headshot sample | Body sample | Miss above head |
| --- | ---: | ---: | ---: | ---: |
| Hacker | 1.532 m | 1.56 m | 1.33 m | 1.78 m |
| Operator | 1.897 m | 1.90 m | 1.67 m | 2.12 m |
| Rogue | 1.694 m | 1.72 m | 1.50 m | 1.94 m |

The example shots are measured from the floor. The cyan contours show where a ray qualifies for headshot damage. The [capture script](capture.gd) samples the [combat code](../../../../game/movement_utility.gd) every two pixels in a magnified view from spawn. Only the diagnostic captures show the outlines.

![Operator headshot test](Operator-hitbox.png)

## Findings

The old damage test used the same 1.8 m capsule for all three pilots. The Operator’s eyes sat about 9 cm above its top. A first pass with one oval covered the face but also gave headshots just beside his jaw. Two overlapping volumes follow the narrower face and wider crown. At 13.6 cm off centre a shot at 1.82 m now misses beside the jaw, while the same shot at 1.95 m hits the temple. The movement capsule remains common to all classes.

## Limits and next check

These are approximate volumes. The tests sample settled poses. A live player can still see brief differences during animation blends and multiplayer interpolation. Check rapid wing deployment and turns during a network match.

## Repeat

Use the [game checks](../../../../game/README.md#verify) for the headless tests. To refresh the four PNGs, run this from the repository root with a test profile and a graphical session.

```powershell
$study = "$PWD/v2/docs/round-2/studies/pilot-hitboxes"
& .\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe --path v2/game --windowed --resolution 1280x720 --script "$study/capture.gd" -- "$study"
```
