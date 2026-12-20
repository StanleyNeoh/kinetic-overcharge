"""Blender 5.3 --background --factory-startup --python build.py -- [arena-slug ...]"""
from pathlib import Path
import sys
sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
MAPS = HERE.parents[1] / 'maps'
sys.path.insert(0, str(HERE))
from mesh import *
import district
import ornament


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


def export(dest, sites, flight):
    bpy.ops.export_scene.gltf(filepath=str(dest/'arena.glb'),export_animations=False,
        export_vertex_color='ACTIVE',export_tangents=False,export_yup=True)
    ornament.build(sites,flight)
    bpy.ops.export_scene.gltf(filepath=str(dest/"detail.glb"),use_selection=True,export_animations=False,
        export_vertex_color="ACTIVE",export_tangents=False,export_yup=True)
    preview_textures()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(dest/'arena.blend'),compress=True,relative_remap=False)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    plans = district.read_plans()
    unknown = set(args) - {plan['id'] for plan in plans}
    if unknown:
        raise ValueError('Unknown arenas '+str(sorted(unknown)))
    for plan in plans:
        if not args or plan['id'] in args:
            district.assemble(plan, MAPS/plan['id'], export)
