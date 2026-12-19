# Field kit

Open [index.html](index.html) locally in a browser. The dashboard works offline from the project checkout. Keep the folder in place so the links to the game and archive resolve.

Choose a collection, click an image to enlarge it and use the arrow keys to browse. Escape closes the viewer. Sound plays individual clips or all 16 in sequence. Loop repeats the selected clip or playlist. Save WAV downloads the current clip. Each waveform scales to its own peak. Playback preserves relative cue levels.

## What stays current

- Arenas and Surfaces read the JPEGs in [game/previews](../../game/previews/) and [game/surfaces](../../game/surfaces/) directly.
- The [capture script](../../game/tests/field_kit.gd) renders the menus, combat HUD, pilots, gliding wings, weapons and underpass into `captures/`. It exports isolated previews from [effects.gd](../../game/effects.gd) and waveform data into `audio/`. These snapshots reflect the last refresh. In-game volume and distance adjustments apply during gameplay.

## Refresh the snapshots

After [setting up Godot](../../SETUP.md), run `./scripts/powershell/refresh-field-kit.ps1` on Windows or `bash scripts/bash/refresh-field-kit.sh` on Linux or macOS from the project root. This renders offscreen and writes the previews directly into this directory. Regular tests leave them alone. If you add a new collection or change a map name, update [gallery.js](gallery.js).

## Surface sources

The 1K JPEG textures in `game/surfaces/` come from [ambientCG](https://ambientcg.com/license) under CC0. The filenames retain the original asset and channel names.

| Asset | Channels | Use |
| --- | --- | --- |
| [Concrete 023](https://ambientcg.com/view?id=Concrete023) | Color, OpenGL normal, roughness | Concrete, painted wall panels and decks |
| [Metal 009](https://ambientcg.com/view?id=Metal009) | OpenGL normal, roughness | Weapons, armor and cladding |
| [Fabric 036](https://ambientcg.com/view?id=Fabric036) | OpenGL normal, roughness | Hoodie and grips |
| [Rock 030](https://ambientcg.com/view?id=Rock030) | Color, OpenGL normal | Cliff faces, sandstone and snow relief |
| [Ground 037](https://ambientcg.com/view?id=Ground037) | Color, OpenGL normal | Moss |
