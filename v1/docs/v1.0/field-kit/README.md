# Field kit

[Catalogue and file schema](schema.md) · [V2.2 field kit for the Ink pilots](../../../../v2/docs/round-2/field-kit/index.html)

Open [index.html](index.html) locally in a browser. The dashboard works offline from the project checkout. Keep the folder in place so the links to the game assets resolve.

Choose a collection, click an image to enlarge it and use the arrow keys to browse. Escape closes the viewer. Sound plays individual clips or all 17 in sequence. Loop repeats the selected clip or playlist. Save WAV downloads the current clip. Each waveform scales to its own peak. Playback preserves relative cue levels.

## Find a loadout

| Class | Slot 1 | Slot 2 |
| --- | --- | --- |
| Hacker | [Sniper](captures/sniper.png) and Beacon Round | [Shotgun](captures/shotgun.png) and smoke decoy |
| Operator | [Rocket launcher](captures/rocket-launcher.png) and homing missile | [Minigun](captures/minigun.png) and sentry |
| Rogue | [Katana](captures/katana.png) and dash slash | [Revolver](captures/revolver.png), [fan fire](captures/fan-fire.png) and [Ricochet Coin indicator](captures/coin-active.png) |

Every class has the [grapple](captures/grapple.png) in slot 3. See the [School briefing](captures/school.png), [Free World setup](captures/practice.png) and [combat course options](captures/combat-courses.png). The [play guide](../PLAY.md#training) explains scoring and controls.

## Practice the mechanics

Use the V1 guide to choose from [14 lobby time trials](../PLAY.md#time-trial) and [five combat courses](../PLAY.md#training). For the newer maps, open [Ink’s 50 flight courses](../../../../v2/docs/round-2/studies/arena-plans/index.html#flights). Shared names can have different gate counts between versions.

- [Reel in](captures/reel-in.png) shows how to follow the line from a strong initial pull through the slowdown below 20 m. The reel stops at 4 m. In [Swing City](captures/swing-city.png), release earlier to carry speed across a gap.
- [Coin wall bounce](captures/coin-wall-bounce.png) teaches the timing of a bank shot. Shoot the marked coin before it lands. The [single-shot reload](captures/coin-reload.png) shows the left hand sliding a round into the side of the closed cylinder over 0.2 seconds. [Fan fire](captures/fan-fire.png) refunds every coin hit without a reload animation.

## What stays current

- Arenas and Surfaces read the JPEGs in [v1/game/previews](../../../game/previews/) and [v1/game/surfaces](../../../game/surfaces/) directly.
- The [capture script](../../../game/tests/field_kit.gd) renders the menus, combat HUD, pilots, gliding wings, weapons and underpass into `captures/`. It exports isolated previews from [effects.gd](../../../game/effects.gd) and waveform data into `audio/`. These snapshots reflect the last refresh. In-game volume and distance adjustments apply during gameplay.

## Refresh the snapshots

After [setting up Godot](../SETUP.md), run `./v1/scripts/powershell/refresh-field-kit.ps1` on Windows or `bash v1/scripts/bash/refresh-field-kit.sh` on Linux or macOS from the project root. This renders offscreen and writes the previews directly into this directory. On Linux, run `bash v1/scripts/bash/refresh-field-kit.sh` with a working display. Regular tests leave the snapshots alone. Remove retired PNGs and WAVs after a refresh. If you add a new collection or change a map name, update [gallery.js](gallery.js).

## Surface sources

The 1K JPEG textures in `v1/game/surfaces/` come from [ambientCG](https://ambientcg.com/license) under CC0. The filenames retain the original asset and channel names.

| Asset | Channels | Use |
| --- | --- | --- |
| [Concrete 023](https://ambientcg.com/view?id=Concrete023) | Color, OpenGL normal, roughness | Concrete, painted wall panels and decks |
| [Metal 009](https://ambientcg.com/view?id=Metal009) | OpenGL normal, roughness | Weapons, armor and cladding |
| [Fabric 036](https://ambientcg.com/view?id=Fabric036) | OpenGL normal, roughness | Hoodie and grips |
| [Rock 030](https://ambientcg.com/view?id=Rock030) | Color, OpenGL normal | Cliff faces, sandstone and snow relief |
| [Ground 037](https://ambientcg.com/view?id=Ground037) | Color, OpenGL normal | Moss |
