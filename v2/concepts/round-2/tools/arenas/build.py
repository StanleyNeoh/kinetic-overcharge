"""Blender 5.3 --background --factory-startup --python build.py -- [arena-slug ...]"""
from pathlib import Path
import json
import sys
sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
MAPS = HERE.parents[1] / 'maps'
sys.path.insert(0, str(HERE))
from mesh import *
import landmarks
import mesh
import districts


def preview_textures():
    # Share scans between Blender materials, keep them relative to the saved assembly.
    inputs = {
        'Iron':('metal_plate',5), 'Road':('asphalt_02',9), 'Wet':('asphalt_02',8),
        'Marble':('marble_01',8), 'Crag':('rock_face_03',23), 'Sandstone':('rock_face_03',25),
        'Grass':('aerial_grass_rock',18), 'Snow':('snow_02',14), 'Alpine':('rock_face_03',55),
        'Porcelain':('concrete_panels',12), 'Enamel':('concrete_panels',7),
        'Container':('concrete_panels',8),
    }
    for kind, mat in materials.items():
        if kind not in inputs:
            continue
        asset, metres = inputs[kind]
        nodes, links = mat.node_tree.nodes, mat.node_tree.links
        base = next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
        paint = next(n for n in nodes if n.type=='VERTEX_COLOR')
        paint.location=(-630,330)
        tex = nodes.new('ShaderNodeTexImage')
        tex.image = bpy.data.images.load(str(MAPS/'materials'/(asset+'.jpg')),check_existing=True)
        tex.location=(-790,10)
        uv = nodes.new('ShaderNodeTexCoord')
        uv.location=(-1250,10)
        scale = nodes.new('ShaderNodeVectorMath')
        scale.location=(-1040,10)
        scale.operation='SCALE'
        scale.inputs['Scale'].default_value=1/metres
        links.new(uv.outputs['UV'],scale.inputs[0])
        links.new(scale.outputs[0],tex.inputs[0])
        wash = nodes.new('ShaderNodeMixRGB')
        wash.location=(-350,210)
        wash.blend_type='MULTIPLY'
        wash.inputs[0].default_value=.37
        links.new(paint.outputs[0],wash.inputs[1])
        links.new(tex.outputs[0],wash.inputs[2])
        links.new(wash.outputs[0],base.inputs['Base Color'])
    for image in bpy.data.images:
        if image.filepath:
            image.filepath='//../materials/'+Path(image.filepath).name


def finish(slug, color, size):
    w,h,d = size
    if color == '52f8ff':
        return 'Light', '45dfff'
    if slug == 'overcharge':
        if w > 750 or (w in [30,36] and d > 35):
            return 'Road', '515972'
        if color == 'ff521b':
            return 'Enamel', 'f5b629'
        if color == '3652da':
            return 'Enamel', '315b9c'
        if h > 45 and w >= 30:
            return 'Glass', '6f93bd'
    if slug == 'avalanche':
        if color in ('b9d4f1','bed5ef'):
            return 'Snow', 'e5f3ff'
        if color == '184c68':
            return 'Glass', '4b7398'
        if color == 'e53d26':
            return 'Enamel', 'ff6f12'
    if slug == 'rift':
        if color in ('c76e57','a35c59','f0b884','ea996f','d68061','ae513c','e29966'):
            return 'Sandstone', color
    if slug == 'freefall':
        if color == '99eb92':
            return 'Grass', '96bd53'
        if color in ('645f75','9a7e8b'):
            return 'Crag', 'beb2a6'
        if color == 'd7bc94':
            return 'Marble', 'fff1db'
    if slug == 'velocity':
        if w >= 890:
            return 'Road', '575973'
        if w == 22 and h == 8:
            return 'Container', color
    if slug in ('neon-district','vertigo'):
        if w >= 1000 or h < 13:
            return ('Wet', '474875') if slug == 'neon-district' else ('Marble','f2e1e5')
        if color in ('17172e','2d2751','29324a','577ca1','8ba7bf','33455b') and h > 40:
            return ('Neon', '364074') if slug == 'neon-district' else ('Glass', 'a096c0')
    if slug in ('reactor','undertow') and color in ('33455b','3f5369','1b2132'):
        return 'Iron', ('626e87' if color != '1b2132' else '394358')
    if color in ('e2e6eb','929db1'):
        return 'Porcelain', color
    return 'Enamel', color


def build(slug):
    dest = MAPS / slug
    layout = json.loads((dest/'layout.json').read_text())
    plan = json.loads((dest/'flight.json').read_text())
    reset('Ink-'+slug)
    mesh.CELL = 280
    for index,item in enumerate(layout['shapes']):
        if index in plan['omit']: continue
        p = V(item['at'])
        b = item['basis']
        rot = Matrix((b[:3], b[3:6], b[6:])).transposed()
        color = item['color']
        if 'tube' in item:
            r,t,h,n = item['tube']
            kind, paint = finish(slug, color, (2*r,h,2*r))
            if slug == 'reactor' and color == '52f8ff':
                kind = 'Arc'
            if slug == 'avalanche' and max(r,t) > 40:
                kind, paint = 'Alpine', 'bdd1ed'
            if kind in ('Alpine','Crag','Sandstone') and max(r,t)>8:
                landmarks.cliff(p,r,t,h,n,rot,paint,kind)
            else:
                tube(p,r,h,paint,kind,n,t,rot)
            landmarks.round_detail(slug, p, r, t, h, color)
        else:
            size = V(item['box'])
            kind, paint = finish(slug, color, size)
            if kind == 'Grass':
                # Merge the overlapping blocks visually at the broken crown.
                p.y += rng.uniform(0,.25)
            box(p,size,paint,kind,rot)
            landmarks.clad(slug, p, size, rot, kind)
    landmarks.dress(slug, layout)
    mesh.CELL = 960
    districts.build(slug,plan)
    commit()
    bpy.ops.export_scene.gltf(filepath=str(dest/'arena.glb'),export_animations=False,
        export_vertex_color='ACTIVE',export_tangents=False,export_yup=True)
    preview_textures()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(dest/'arena.blend'),compress=True,relative_remap=False)


args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for name in args or sorted(path.parent.name for path in MAPS.glob('*/layout.json')):
    build(name)
