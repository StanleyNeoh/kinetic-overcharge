# District generator · V2.2

[Compact study](../../../../docs/round-2/studies/arena-plans/compact.html) · [Preview controls and tests](../../../../docs/round-2/studies/arenas/README.md) · [Materials](../../maps/materials/README.md)

[build.py](build.py) reads the archived compact layouts from [plans.js](../../../../docs/round-2/studies/arena-plans/plans.js). Keep the array valid JSON after the assignment so Blender and the offline field kit share one source.

Run from the repository root. Substitute the installed Blender path if needed. The first command replaces the named assembly, both GLB exports and flight data. Omit the slug to rebuild all ten. Save any hand edits separately before regeneration.

```powershell
$blender = 'D:/Blender Foundation/Blender 5.3/blender.exe'
$tools = "$PWD/v2/concepts/round-2/tools/arenas"
& $blender --background --factory-startup --python-exit-code 1 --python "$tools/build.py" -- neon-district
& $blender --background --factory-startup --python-exit-code 1 --python "$tools/verify.py"
```

The verifier opens all ten assemblies, checks site and link collections, material images, metric UVs, vertex colours and connection levels. Run the Godot checks after exporting.

- [district.py](district.py) centres plan coordinates, creates buildings and routes the bridges. X points east, Y up and Z south in metres. [mesh.py](mesh.py) converts the vertices into Blender coordinates and groups them in named collections.
- [features.py](features.py), [streets.py](streets.py) and [landmarks.py](landmarks.py) supply landmarks, foundations, cover, terrain and flight lines.
- `arena.blend` uses linked scans from `../materials`. The Godot preview loads `arena.glb` and creates static collision from the playable surfaces. All three quality levels use the same solid geometry.
- [ornament.py](ornament.py) builds the optional `Detail` collections after the base export. Blender exports just these selected meshes to `detail.glb`. Keep playable supports, walkable decks, cover and other solid geometry in the base export. The optional meshes supply visual fittings and distant scenery. The settings panel unloads them on Low.
- `flight.json` holds the name, size, camera view, flight route, sectors, decks, routes, bridges and stops. Each sector has a centre, default arrival, dimensions, symbol, name and deck indices. A deck has a position and sector number. Route pairs refer to sectors. Each bridge gives two endpoints, width and name. Stops give candidate hill names, sectors and positions. Runtime indices start at zero.
- `layout.json` is the earlier V1 reference snapshot from [review.gd](review.gd). Rebuilding the districts does not read or modify V1.
