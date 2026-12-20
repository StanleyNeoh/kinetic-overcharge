"""Assemble the three saved Blender characters and render their Portrait poses."""
import bpy
from pathlib import Path
from mathutils import Vector as V
from math import radians

assert bpy.app.background and not bpy.data.filepath
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
base=Path(__file__).resolve().parents[1]/'visual-target'/'archive'
for name,x,y,z in [('hacker',-.987,0,18),('operator',-.056,.084,8),('rogue',1.067,0,12)]:
    with bpy.data.libraries.load(str(base/name/'flight-01.blend'),link=False) as (src,dst):
        dst.objects=src.objects
        dst.actions=['Portrait']
    group=bpy.data.collections.new(name.title())
    scene.collection.children.link(group)
    for obj in dst.objects:
        if obj.type in ('MESH','ARMATURE'):
            group.objects.link(obj)
        if obj.type=='ARMATURE':
            obj.animation_data.action=dst.actions[0]
            obj.location=(x,y,0)
            obj.rotation_euler.z=radians(z)
    dst.actions[0].name=name.title()+' portrait'
scene.frame_set(0)
scene.world=bpy.data.worlds.new('Studio')
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.32,.33,.45,1)
scene.view_settings.look='AgX - Medium High Contrast'
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.0006))
ground=bpy.context.object
ground.name='Sweep'
material=bpy.data.materials.new('Pewter')
material.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.42,.44,.53,1)
ground.data.materials.append(material)
def aim(obj,center):
    obj.rotation_euler=(V(center)-obj.location).to_track_quat('-Z','Y').to_euler()
for name,power,pos,size,color in [
        ('Main',310,(-3,-3,4.2),2.1,(1,.76,.57)),
        ('Fill',126,(2,-3,2.5),3,(.81,.87,1)),
        ('Rim',390,(2.3,1.6,3),1.9,(1,.84,.73)),
        ('Edge',380,(-3,1.6,2.5),1.6,(.69,.76,1)),
        ('Wash',174,(0,1.6,3.9),3.7,(.93,.89,1))]:
    bpy.ops.object.light_add(type='AREA',location=pos)
    lamp=bpy.context.object
    lamp.name=name
    lamp.data.energy=power
    lamp.data.size=size
    lamp.data.color=color
    aim(lamp,(0,0,1.32))
bpy.ops.object.camera_add(location=(0,-9,1.66))
cam=scene.camera=bpy.context.object
cam.data.type='ORTHO'
cam.data.ortho_scale=3.54
aim(cam,(.12,0,1.0))
scene.render.engine='CYCLES'
scene.cycles.samples=22
scene.cycles.max_bounces=4
scene.cycles.use_denoising=True
scene.render.resolution_x=2048
scene.render.resolution_y=1344
scene.render.resolution_percentage=100
scene.render.filepath=str(base/'trio'/'flight-01.png')
bpy.context.preferences.filepaths.save_version=0
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.region_3d.view_perspective='CAMERA'
        area.spaces.active.overlay.show_overlays=False
        area.spaces.active.shading.color_type='MATERIAL'
bpy.ops.wm.save_as_mainfile(filepath=str(base/'trio'/'flight-01.blend'))
bpy.ops.render.render(write_still=True)
