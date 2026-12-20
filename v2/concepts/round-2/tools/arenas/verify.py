from pathlib import Path
import bpy, json
root=Path(__file__).resolve().parents[5]
source=(root/"v2/docs/round-2/studies/arena-plans/plans.js").read_text(encoding="utf8")
districts=json.loads(source.split("const plans = ",1)[1].strip().removesuffix(";"))
for p in districts:
    d=root/"v2/concepts/round-2/maps"/p["id"]
    bpy.ops.wm.open_mainfile(filepath=str(d/"arena.blend"))
    flight=json.loads((d/"flight.json").read_text(encoding='utf8'))
    assert flight["name"]==p["name"] and flight["size"]==p["size"]
    names={c.name for c in bpy.context.scene.collection.children}
    assert all(f"{i+1:02} {site[0]}" in names for i,site in enumerate(p["sites"]))
    assert len([n for n in names if n.startswith("Link ")])==len(p["links"])
    for im in bpy.data.images:
        if im.filepath:
            assert Path(bpy.path.abspath(im.filepath)).is_file(), im.filepath
    for ob in bpy.context.scene.objects:
        assert ob.type=="MESH" and ob.data.uv_layers and ob.data.color_attributes
    assert any(c.startswith('Detail ') for c in names)
    for model in ('arena.glb','detail.glb'):
        with (d/model).open('rb') as stream:
            assert stream.read(4)==b'glTF'
    for a,b,y,label in p["links"]:
        for ix in (a,b):
            sector=flight["sectors"][ix-1]
            assert y in [flight["decks"][k]["at"][1] for k in sector["levels"]]
    print("VERIFIED",p["name"],len(names),len(bpy.context.scene.objects))
