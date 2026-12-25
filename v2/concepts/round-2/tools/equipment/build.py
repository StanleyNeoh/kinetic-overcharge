"""Build standalone Blender files and Godot GLBs from the repository root."""
from pathlib import Path
import sys
import bpy
import math

here = Path(__file__).resolve().parent
sys.path.insert(0,str(here))
sys.dont_write_bytecode = True
from ink import *
import equipment
import ink as solids
import finishes

out = here.parents[1]/'equipment'
names = sys.argv[sys.argv.index('--')+1:] or list(equipment.assets)


def build(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    solids.textured = name in finishes.TEXTURED
    mat = bpy.data.materials.new('Ink enamel')
    nodes = mat.node_tree.nodes
    surface = next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
    paint = nodes.new('ShaderNodeVertexColor')
    paint.layer_name = 'Ink'
    paint.location = (-320,300)
    mat.node_tree.links.new(paint.outputs[0],surface.inputs['Base Color'])
    surface.inputs['Roughness'].default_value = .48
    equipment.assets[name]()
    bpy.context.view_layer.update()
    points = [ob.matrix_world @ V(p) for ob in bpy.context.scene.objects if ob.type=='MESH' for p in ob.bound_box]
    lo,hi = (V(f(p[i] for p in points) for i in range(3)) for f in (min,max))
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            view = area.spaces.active
            view.shading.color_type = 'VERTEX'
            if solids.textured:
                view.shading.type = 'MATERIAL'
            view.overlay.show_overlays = False
            view.clip_start = .0005
            view.region_3d.view_location = (lo+hi)*.5
            view.region_3d.view_distance = (hi-lo).length*1.08
            view.region_3d.view_rotation = V((.48,1,-.33)).to_track_quat('-Z','Y')
    for ob in bpy.context.scene.objects:
        del ob['origin']
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_animations=False,
                             export_vertex_color='ACTIVE',export_format='GLB')
    bpy.ops.wm.open_mainfile(filepath=str(out/(name+'.blend')))
    tris = 0
    for ob in bpy.context.scene.objects:
        if ob.type!='MESH':
            continue
        mesh = ob.data
        assert mesh.color_attributes.get('Ink') and mesh.materials[0].node_tree
        if solids.textured:
            assert mesh.uv_layers.get('Grain')
            for mat in mesh.materials:
                tex = next(n for n in mat.node_tree.nodes if n.type == 'TEX_IMAGE')
                assert tex.image.packed_file and tuple(tex.image.size) == (512,512)
        assert all(math.isfinite(v) for p in mesh.vertices for v in p.co)
        mesh.calc_loop_triangles()
        assert all(t.area>0 for t in mesh.loop_triangles), ob.name
        tris += len(mesh.loop_triangles)
    print('REOPEN PASS', name, tris, 'triangles', tuple(round(i,4) for i in hi-lo))


for name in names:
    build(name)
