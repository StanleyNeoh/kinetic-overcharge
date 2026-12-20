"""Run one Blender process per pilot. All new assets live under ink-02."""
from pathlib import Path
from math import radians,sin,cos
from mathutils import Vector as V
import bpy
import sys
import runpy

here=Path(__file__).resolve().parent
sys.path.insert(0,str(here))
sys.dont_write_bytecode=True
import wardrobe,portraits

g=runpy.run_path(str(here.parents[2]/'round-1'/'tools'/'flight-01'/'build.py'),init_globals={'dress_pilot':wardrobe.dress,'pose_pilot':wardrobe.portrait})
rig,scene,pilot=g['rig'],g['scene'],g['pilot']
out=here.parents[1]/'characters'/pilot/'ink-02'
out.mkdir(exist_ok=True)
portraits.install(g,out)
if g['R']:
    # Key a separate eye aim on the portrait action, with the neutral gaze
    # retained for deployment. Use the animated coin location in rig space.
    from mathutils import Matrix
    rig.animation_data.action=bpy.data.actions['Portrait']
    scene.frame_set(0)
    bpy.context.view_layer.update()
    bones=rig.pose.bones
    for key in ('eye.L','eye.R'):
        eye=bones[key]
        aim=(bones['coin'].head-eye.head).normalized()
        normal=(bones['head'].matrix.to_3x3() @ bones['head'].bone.matrix_local.to_3x3().inverted())
        current=normal@V((.19 if key=='eye.L' else -.19,-1,-.037))
        q=current.normalized().rotation_difference(aim)
        if q.angle>radians(19):q=q.slerp(Matrix.Identity(3).to_quaternion(),1-radians(19)/q.angle)
        basis=eye.matrix.to_3x3()
        eye.rotation_quaternion=(basis.inverted()@q.to_matrix()@basis).to_quaternion()
        for frame in (0,24):eye.keyframe_insert(data_path='rotation_quaternion',frame=frame)
    rig.animation_data.action=bpy.data.actions['Deploy wings']
    for pb in bones:pb.matrix_basis=Matrix.Identity(4)
    scene.frame_set(0)
if g['H']:
    # Fit the pad of the index finger to the visor hinge in the posed rig.
    from mathutils import Matrix
    rig.animation_data.action=bpy.data.actions['Portrait']
    scene.frame_set(0)
    bpy.context.view_layer.update()
    bones=rig.pose.bones
    head=bones['head']
    def reach(tip,chain,landmark,iterations):
        target=head.matrix @ head.bone.matrix_local.inverted() @ V(portraits.pos(*landmark))
        for i in range(iterations):
            for key in chain:
                bone=bones[key]
                q=(bones[tip].tail-bone.head).rotation_difference(target-bone.head)
                basis=bone.matrix.to_3x3()
                bone.rotation_quaternion=bone.rotation_quaternion @ (basis.inverted()@q.to_matrix()@basis).to_quaternion()
                bpy.context.view_layer.update()
        print(tip,'target error mm',1000*(bones[tip].tail-target).length)
        for key in chain:
            for frame in (0,24):bones[key].keyframe_insert(data_path='rotation_quaternion',frame=frame)
    reach('forearm.L',('forearm.L','upperarm.L'),(343,1350,585),9)
    reach('finger2-3.L',('finger2-2.L','finger2-1.L'),(202,1184,312),11)
    reach('finger1-3.L',('finger1-2.L','finger1-1.L'),(198,1203,415),11)
    rig.animation_data.action=bpy.data.actions['Deploy wings']
    for pb in bones:pb.matrix_basis=Matrix.Identity(4)
    scene.frame_set(0)

def ink_shadows():
    """Add painted contact and fold shadows in rest space. Preserve face linework."""
    from mathutils.bvhtree import BVHTree
    import math
    import numpy as np
    objects=[ob for ob in rig.children if ob.type=='MESH' and ob.name not in ('Portrait','Hair','Visor')]
    points=[]
    polys=[]
    for ob in objects:
        mesh=ob.data
        offset=len(points)
        points.extend(v.co.copy() for v in mesh.vertices)
        polys.extend(tuple(i+offset for i in p.vertices) for p in mesh.polygons)
    tree=BVHTree.FromPolygons(points,polys)
    for ob in objects:
        mesh=ob.data
        tex=mesh.color_attributes.new(name='Ink shading',type='BYTE_COLOR',domain='POINT')
        key=V((-.4,-.38,.85)).normalized()
        baked=[]
        normals=[v.normal.copy() for v in mesh.vertices]
        for v,n in zip(mesh.vertices,normals):
            p=v.co.copy()
            t=n.orthogonal().normalized()
            b=n.cross(t)
            origin=p+.001*n
            occ=0.0
            for i in range(9):
                theta=2.4*i
                a=.24+(.078*i)
                direction=(n*a+(t*math.sin(theta)+b*math.cos(theta))*(1-a*a)**.5)
                dist=tree.ray_cast(origin,direction,.058)[3]
                if dist is not None:occ+=1-.62*dist/.058
            dot=n.dot(key)
            dark=.16*max(0,1-dot*2) if dot>.0 else .18+min(.32,-dot*.43)
            if ob.name=='Gloves':dark*=.83
            loss=min(.86,dark+.081*occ)
            baked.extend((1-.92*loss,1-1.06*loss,1-1.01*loss,1.))
        tex.data.foreach_set("color",np.array(baked,dtype=np.float32))
        print('Baked',ob.name,flush=True)
        mesh.color_attributes.active_color=tex
    for m in set(m for ob in objects for m in ob.data.materials):
        if not m or not m.node_tree:continue
        node=m.node_tree.nodes.get('Principled BSDF')
        if not node:continue
        base=node.inputs['Base Color']
        tint=m.node_tree.nodes.new('ShaderNodeVertexColor')
        tint.layer_name='Ink shading'
        tint.location=(-560,580)
        mix=m.node_tree.nodes.new('ShaderNodeMix')
        mix.data_type='RGBA'
        mix.blend_type='MULTIPLY'
        mix.inputs[0].default_value=1
        mix.location=(-235,400)
        m.node_tree.links.new(tint.outputs[0],mix.inputs[6])
        if base.links:
            m.node_tree.links.new(base.links[0].from_socket,mix.inputs[7])
        else:mix.inputs[7].default_value=base.default_value
        m.node_tree.links.new(mix.outputs[2],base)
    print('Tinted',len(points),'vertices')

ink_shadows()
cam=g['studio']()
scene.view_settings.view_transform='Standard'
scene.view_settings.look='None'
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.47,.5,.57,1)
for ob in scene.objects:
    if ob.type=='LIGHT':ob.data.energy*=.32
scene.cycles.samples=5 if 'draft' in sys.argv else 16
scene.render.resolution_percentage=100
scale=g['size']
def shot(name,angle,h,w,z,size):
    if size>1.8:
        z+=.5*portraits.lift/scale
        size+=portraits.lift/scale
    else:
        z+=portraits.lift/scale
    a=radians(angle)
    scene.camera.location=(4*sin(a),-4*cos(a)-.04,z*scale+.015)
    scene.camera.rotation_euler=(V((0,-.04,z*scale))-scene.camera.location).to_track_quat('-Z','Y').to_euler()
    cam.ortho_scale=size*scale
    scene.render.resolution_x=w
    scene.render.resolution_y=h
    folder=here.parents[4]/'build'/('ink-'+pilot) if 'draft' in sys.argv else out
    folder.mkdir(exist_ok=True)
    scene.render.filepath=str(folder/(name+'.png'))
    if name!='start':bpy.ops.render.render(write_still=True)

def pose(action):
    rig.animation_data.action=bpy.data.actions[action]
    for pb in rig.pose.bones:pb.rotation_quaternion=(1,0,0,0)
    scene.frame_set(0)

scene.frame_set(0)
shot('start',-18,1560,1160,.96,2.09)
bpy.context.preferences.filepaths.save_version=0
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.region_3d.view_perspective='CAMERA'
        area.spaces.active.overlay.show_overlays=False
        area.spaces.active.shading.color_type='TEXTURE'
if 'draft' in sys.argv:
    shot('draft',0,1100,795,.965,2.04)
    shot('side',90,1030,670,.965,2.04)
    shot('rear',167,1040,770,.965,2.04)
    pose('Portrait')
    shot('pose',-17,1070,932,.965,2.04)
else:
    bpy.ops.object.select_all(action='DESELECT')
    for ob in [rig,*rig.children]:ob.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(pilot+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(out/(pilot+'.glb')),use_selection=True,
        export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=False,
        export_skins=True,export_vertex_color="ACTIVE",export_all_influences=False)
    if 'export' not in sys.argv:
        shot('portrait',-32,1024,1024,1.64,.565)
        shot('figure',-21,1660,1180,.955,2.035)
        shot('detail',20,1200,1200,1.432,1.04)
        pose('Portrait')
        shot('pose',-17,1600,1450,.955,2.06)
