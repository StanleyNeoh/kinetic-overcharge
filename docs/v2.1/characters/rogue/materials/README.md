# Rogue · Studio 02 surface maps

3D assets from [Poly Haven](https://polyhaven.com), free and [CC0](https://polyhaven.com/license) thanks to [donations](https://polyhaven.com/support-us).

Downloaded 20 December 2026. The four original 1K JPEGs were verified against the file metadata from Poly Haven. Each pair contains a tangent-space OpenGL normal map and a roughness map.

| Source | Local maps | Use |
| --- | --- | --- |
| [Brown Leather](https://polyhaven.com/a/brown_leather) | [Normal](brown_leather_nor_gl_1k.jpg) · [Roughness](brown_leather_rough_1k.jpg) | Graphite gloves and padded wrist straps |
| [Denim Fabric 04](https://polyhaven.com/a/denim_fabric_04) | [Normal](denim_fabric_04_nor_gl_1k.jpg) · [Roughness](denim_fabric_04_rough_1k.jpg) | Brick red twill and rolled cuffs |

The [Blender generator](../../../research/visual-target/build_rogue.py) uses roughness to vary the dye slightly and packs the maps into the scene. The GLB embeds its own textures. The source leather and denim colours are unused.
