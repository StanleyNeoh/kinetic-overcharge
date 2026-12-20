# Field kit catalogue

[Refresh instructions](README.md) · [Gallery](gallery.js) · [Generator](../../../game/tests/field_kit.gd)

| Collection | Record | File convention |
| --- | --- | --- |
| Captures | Group and unique display label | Lowercase label with spaces replaced by hyphens in `captures/<slug>.png` |
| Arena previews | Arena label and zero-based catalogue position | The first ten arena entries load `v1/game/previews/<index>.jpg`. Underpass uses a capture. |
| Surfaces | Material ID and channel | `v1/game/surfaces/<material>_1K-JPG_<channel>.jpg`. Use available Color, NormalGL and Roughness channels. |
| Audio | Cue key and optional display label | `audio/<key>.wav` with the same key in [waves.js](audio/waves.js) |

Each waveform entry has a duration in seconds and an ordered array of peak values. Refresh the clips and waveforms together. Check the offline gallery for broken images, matching cue names and playback after generation. Keep the generator and gallery labels in sync.
