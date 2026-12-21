# Arena survey · V2.2

[Atlas](index.html) · [Study and results](README.md) · [Survey writer](../../../../game/tests/world.gd) · [Converter](../../../../tooling/atlas.py)

## Coordinates and records

Each [world](../../../../game/district/worlds/) defines its geometry in Godot metres. A point is `[x, y, z]` with X east, Y up and Z south. The origin is the hill centre. The plan looks north with east on the right. Samples are rounded to 0.01 m. The [catalogue](../../../../game/arena_catalog.gd) supplies the ten stable folder names. The previous [compact plan data](plans.js) uses a different origin and belongs to the Blender study.

The isolated check writes `drawing.json` under `build/ink-game/worlds/<slug>/`. The browser file `worlds/<slug>.js` wraps the record plus clues in `register(...)` so local navigation works offline.

| Field | Value |
| --- | --- |
| `id` | Folder name used by the game and by the atlas URL fragment. |
| `paints` | Colour keys. A hexadecimal tint can include an alpha channel, end with `!` for an unshaded finish or include `@scan` for a material scan. |
| `shapes` | Rows of paint index, kind, structure flag, centre XYZ and full local size XYZ. Nonzero rotations append XYZ Euler angles in degrees, using Godot’s YXZ order. Kinds 0–3 represent a box, cylinder, sphere and rock. A flag of 1 identifies structure or a terrain proxy. Both structure and dressing have collision. |
| `gates` | The pilot centre at launch followed by the first listed course’s gate centres in order. The first point is 0.903 m above the floor. |
| `alternatives` | Additional courses in the same format. Courses follow the same order as the in-game selector. |
| `courses` | Rows of name, difficulty, description and radius in metres. The first row describes `gates`. The following rows describe `alternatives` in order. |
| `walks` | Arrays of connected floor points including changes in slope. The controller test runs each in both directions. |
| `channels` | Launch channel centres on the floor. |
| `stops` | Rows of name, X, Y and Z at walkable floor level. Use a unique name per location. |
| `clues` | Thirty prompt and answer pairs from the map’s Markdown notes. Inside the disclosure section use a numbered list with the prompt in bold and answer in plain text, or a two-column table. Only prompts enter [the game](../../../../game/district/clues.gd). |

The atlas projects the dominant faces of boxes, uses simplified outlines for curved surfaces and omits labels, water shaders, sky and moving effects. Rift submits extra survey samples for the sculpted ground and arches. Shape counts differ from game piece counts there. A cut filters surfaces by altitude and shows a band 24 m below it, extended to 40 m in the reactor shaft. It does not clip individual triangles. **All levels** restores the entire vertical range.

[Interior captions](interiors/photos.js) map each slug to two zero-based stop indices. The [photography script](../../../../game/tests/arena_views.gd) looks up these locations by name, takes a view 1.56 m above the floor and writes `interiors/<slug>-<index>.jpg`. Rerun it when the stop order changes. The [exterior views](../../../../game/previews/) are also used in Explore and the lobby.

## Rebuild

Run from the repository root with the local Godot 4.8 Windows installation and Python 3.10 or later. Substitute your Python executable for `python` if needed. A complete rebuild checks each world, updates the surveys, rewrites the course tables in the ten briefs and refreshes the optional hints. Each course link uses `#arena/course-name` with lowercase letters, digits and hyphens. The converter rejects duplicate course keys within an arena. The first point sets the start altitude and the remaining points count as gates.

```powershell
$plans = "$PWD/v2/docs/round-2/studies/arena-plans"
Get-ChildItem -LiteralPath "$plans/worlds" -Filter *.md | ForEach-Object {
    .\v2\tooling\check-world.ps1 -Map $_.BaseName -Survey
}
python v2/tooling/atlas.py
python v2/tooling/atlas.py --clues
```

The following commands replace the exterior and interior JPEGs. Use an isolated profile for the default graphics settings. A staged copy of the project can also run with `KO_INK_ART` pointing to the absolute `v2/concepts/round-2` directory.

```powershell
$godot = ".\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe"
$previous = $env:APPDATA
try {
    $env:APPDATA = "$PWD/build/ink-game/view-profile"
    New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
    & $godot --path v2/game --headless --import
    & $godot --path v2/game --windowed --resolution 1280x720 --script res://tests/arena_views.gd -- "$PWD/v2/game/previews"
    & $godot --path v2/game --windowed --resolution 1280x720 --script res://tests/arena_views.gd -- "$plans/interiors" --rooms
    & $godot --path v2/game --headless --import
} finally {
    $env:APPDATA = $previous
}
```

Open [All ten](index.html#all), wait for all ten cards and select **Print plans** to use the default route on each sheet. Save as `atlas.pdf` with backgrounds on, A3 landscape, no headers or footers and no added margins. Check for ten pages and confirm that each sheet lists five flight routes.
