"""Quick turn on the actual saved rig, using geometry and no image postprocessing."""
from pathlib import Path
from math import radians,cos,sin
from mathutils import Vector
import sys, bpy
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here))
sys.dont_write_bytecode=True
import portraits
name=sys.argv[sys.argv.index('--')+1]
folder=here.parents[1]/'characters'/name/'ink-02'
source=folder/(name+'.blend')
if not source.exists():source=here.parents[2]/'round-1'/'characters'/name/'flight-01.blend'
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False)
rig=bpy.data.objects[name.title()]
scene=bpy.context.scene
if 'Hair' in bpy.data.objects:bpy.data.objects.remove(bpy.data.objects['Hair'],do_unlink=True)
if 'Visor' in bpy.data.objects:bpy.data.objects.remove(bpy.data.objects['Visor'],do_unlink=True)
if 'Portrait' in bpy.data.objects:bpy.data.objects['Portrait'].name='Face'
if 'Portrait and hair' in bpy.data.objects:bpy.data.objects['Portrait and hair'].name='Face'
def rgb(code):return tuple((int(code[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
scale={'rogue':1,'operator':193/181,'hacker':169/181}[name]
g=dict(R=name=='rogue',H=name=='hacker',O=name=='operator',size=scale,rig=rig,scene=scene,rgb=rgb,skin=bpy.data.materials.get('Ink | skin'))
portraits.install(g,folder)
if source.name=='flight-01.blend':
    scene.view_settings.view_transform='Standard'
    scene.view_settings.look='None'
    for ob in scene.objects:
        if ob.type=='LIGHT':ob.data.energy*=.32
if 'clay' in sys.argv or 'proof' in sys.argv:
    import proof
    proof.check(rig,scene,scale,name,here,clay='clay' in sys.argv)
    sys.exit(0)
if 'export' in sys.argv:
    bpy.ops.object.select_all(action='DESELECT')
    for ob in [rig,*rig.children]:ob.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.export_scene.gltf(filepath=str(here.parents[4]/'build'/(name+'face.glb')),
        use_selection=True,export_animations=False,export_skins=True,export_vertex_color="ACTIVE")
    sys.exit(0)
scene.cycles.samples=4
scene.render.resolution_percentage=100
scene.render.resolution_x=scene.render.resolution_y=560
cam=scene.camera
cam.data.ortho_scale=.422*scale
for deg in (0,31,-48,75,-90,143):
    a=radians(deg)
    cam.location=(4*sin(a),-4*cos(a)-.048,1.691*scale+portraits.lift)
    cam.rotation_euler=(Vector((0,-.048,1.685*scale+portraits.lift))-cam.location).to_track_quat('-Z','Y').to_euler()
    scene.render.filepath=str(here.parents[4]/'build'/(name+'head'+str(deg)+'.png'))
    bpy.ops.render.render(write_still=True)
