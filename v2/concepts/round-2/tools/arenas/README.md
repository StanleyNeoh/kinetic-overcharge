# Arena preview 01 · Reproduction notes

[Review and runtime checks](../../../../docs/round-2/studies/arenas/README.md) · [Material sources](../../maps/materials/README.md) · [Study schema](../../../../../docs/agents/schemas/art-study.md)

These scripts reproduce the earlier large V2 experiment. The [compact plans](../../../../docs/round-2/studies/arena-plans/README.md) are review documents and have no connection to the generator.

## Inputs

Each [arena folder](../../maps/README.md) keeps its source painting and two local snapshots in Godot metres. Coordinates use X east, Y up and Z south. Indices are zero-based.

- `layout.json` contains the original arena name, start, ordered route and shapes. Each shape stores a centre in `at`, three basis vectors, a hex colour and either box dimensions or the two radii, height and segment count of a tube.
- `flight.json` holds the large experiment's name, intent, omitted shape indices, sectors, route pairs, decks, bridges and blocks. Each sector has a position and deck indices by level. A deck records position, dimensions, kind and sector. Sector −1 identifies an unassigned surface. A block records position, dimensions and kind. Bridge records give the two endpoints and width. Rotation lists a candidate sector, stops and transfer lengths for the plan illustration.
- [mesh.py](mesh.py) converts Godot coordinates to Blender coordinates. [landmarks.py](landmarks.py) adds features to the original routes and [districts.py](districts.py) builds the expanded geometry. Keep the shared materials beside the arena folders so the Blender texture links resolve.

## Reproduce the previous experiment

Run from the repository root. The first two commands replace the V2 layout snapshots, district plans and SVG evidence for all ten maps. The snapshot uses the windowed renderer to read batched transforms. Skip those commands when reusing the saved inputs. The Blender command replaces the named assembly and GLB. Omitting the slug processes the whole roster. Save any hand edits separately first.

```powershell
$godot = '.tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe'
$tools = "$PWD/v2/concepts/round-2/tools/arenas"
$maps = "$PWD/v2/concepts/round-2/maps"
$blender = 'D:/Blender Foundation/Blender 5.3'
& $godot --windowed --audio-driver Dummy --path v1/game --script "$tools/review.gd" -- $maps
& "$blender/5.3/python/bin/python.exe" "$tools/plans.py"
& "$blender/blender.exe" --background --factory-startup --python-exit-code 1 --python "$tools/build.py" -- neon-district
```

Use the [V2 preview checks](../../../../docs/round-2/studies/arenas/README.md#run-and-verify-from-the-repository-root) to validate the result. The runtime reads the exported GLB and the two snapshots directly.
