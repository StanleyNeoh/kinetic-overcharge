# Arena materials · 21 December 2026

[Map sources](../README.md) · [Preview project](../../../../tooling/preview/project.godot)

The [Poly Haven asset license](https://polyhaven.com/license) identifies these scans and the sky as [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). They permit modification and redistribution, including commercial use, without required attribution. Artist credits follow the original entries.

| Local JPEG | Poly Haven source | Artist | Use in the preview |
| --- | --- | --- | --- |
| [asphalt_02](asphalt_02.jpg) | [Asphalt 02](https://polyhaven.com/a/asphalt_02) | Rob Tuytel | Runways and wet roofs |
| [concrete_panels](concrete_panels.jpg) | [Concrete Panels](https://polyhaven.com/a/concrete_panels) | Amal Kumar | Concrete panels, enamel and corrugated steel |
| [marble_01](marble_01.jpg) | [Marble 01](https://polyhaven.com/a/marble_01) | Rob Tuytel | Lobby floors and pale ruins |
| [rock_face_03](rock_face_03.jpg) | [Rock Face 03](https://polyhaven.com/a/rock_face_03) | Dario Barresi and Rico Cilliers | Cliffs, exposed mountain rock and wave breakup |
| [metal_plate](metal_plate.jpg) | [Metal Plate](https://polyhaven.com/a/metal_plate) | Rob Tuytel | Steel walkways, chains and pier decks |
| [snow_02](snow_02.jpg) | [Snow 02](https://polyhaven.com/a/snow_02) | Rob Tuytel | Valley floor, snow shed and falling water |
| [aerial_grass_rock](aerial_grass_rock.jpg) | [Aerial Grass Rock](https://polyhaven.com/a/aerial_grass_rock) | Rob Tuytel | Grassy shelves and planted ledges |
| [sky](sky.jpg) | [Kloofendal 48d Partly Cloudy, Pure Sky](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) | Greg Zaal and Jarod Guest | Sky, glass, cloud bank and planet |

The seven colour maps use the original 1K diffuse JPEGs. ImageMagick 7 recompressed them at quality 91. It converted the 2K Radiance HDR sky to an sRGB JPEG at quality 95. The original files are available from the asset pages. Keep this folder next to the arena folders for Blender’s relative image paths. Godot generates mipmaps at load time and applies the colour treatments in [finish.gdshader](../../../../tooling/preview/arenas/finish.gdshader).

The [Blender generator](../../tools/arenas/build.py) builds the environment meshes from project layouts and Study-01 references. The paintings are for comparison. The 3D preview uses the project’s existing [Rogue pilot rig](../../characters/rogue/ink-02/rogue.glb) as an optional scale reference. All arena revisions remain open for review.
