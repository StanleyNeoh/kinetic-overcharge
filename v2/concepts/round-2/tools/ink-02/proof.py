"""Blender deformation and clay checks on the portrait mesh."""
from pathlib import Path
from mathutils import Vector,Matrix
from math import sin,cos,radians
import bpy


def check(rig,scene,scale,name,here,clay=False):
    head=bpy.data.objects['Portrait']
    cam=scene.camera
    rig.animation_data.action=None
    for bone in rig.pose.bones:bone.matrix_basis.identity()
    scene.render.resolution_percentage=100
    scene.render.resolution_x=scene.render.resolution_y=720
    scene.cycles.samples=8
    cam.data.ortho_scale=.363*scale
    folder=here.parents[4]/'build'/('ink-'+name)
    folder.mkdir(exist_ok=True,parents=True)
    def shot(filename,deg,centre=(0,-.054,1.693)):
        a=radians(deg)
        target=Vector(centre)*scale
        target.z+=rig.data.bones['head'].head_local.z-1.61*scale
        cam.location=target+Vector((4*sin(a),-4*cos(a),0))
        cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler()
        scene.render.filepath=str(folder/(filename+'.png'))
        bpy.ops.render.render(write_still=True)

    if clay:
        for ob in rig.children:
            if ob!=head:ob.hide_render=True
        material=bpy.data.materials.new('Sculpt')
        shader=material.node_tree.nodes['Principled BSDF']
        shader.inputs['Base Color'].default_value=(.49,.424,.375,1)
        shader.inputs['Roughness'].default_value=.76
        for i,m in enumerate(head.data.materials):
            if m.name.startswith(('Ink | expression','Portrait | warm skin','Jaw penumbra')):
                head.data.materials[i]=material
        if head.data.has_custom_normals:
            bpy.ops.object.select_all(action='DESELECT')
            head.select_set(True)
            bpy.context.view_layer.objects.active=head
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
        for a in [0,43,90]:shot('clay'+str(a),a)
        if name=='operator':
            # Check the true posterior silhouette without the swept hair or collar.
            shot('nape',180,(0,.006,1.677))
            bone=rig.pose.bones['head']
            basis=bone.bone.matrix_local.to_3x3()
            turn=Matrix.Rotation(radians(24),3,'Z') @ Matrix.Rotation(radians(7),3,'X')
            bone.rotation_quaternion=(basis.inverted()@turn@basis).to_quaternion()
            shot('nape_turn',148,(0,.006,1.677))
            bone.matrix_basis.identity()
        return

    if name=='hacker':bpy.data.objects['Visor'].hide_render=True

    def deformed():
        bpy.context.view_layer.update()
        ob=head.evaluated_get(bpy.context.evaluated_depsgraph_get())
        return [v.co.copy() for v in ob.data.vertices]
    baseline=deformed()
    trial={}
    for bone in rig.pose.bones:
        key=bone.name.split('.')[0]
        if key not in ('eye','jaw','brow','smile','cheek'):continue
        assert bone.parent.name=='head' and bone.name in head.vertex_groups
        basis=bone.bone.matrix_local.to_3x3()
        if key in ('eye','jaw'):
            mat=Matrix.Rotation(radians(9 if key=='eye' else 2.5),3,'Z' if key=='eye' else 'X')
            bone.rotation_quaternion=(basis.inverted()@mat@basis).to_quaternion()
        else:
            offset={'smile':-.0048,'cheek':.0018,'brow':.0045}[key]
            bone.location=basis.inverted()@Vector((0,0,offset*scale))
        shifted=deformed()
        delta=max((a-b).length for a,b in zip(shifted,baseline))
        assert .0001<delta<.012,(bone.name,delta)
        print(bone.name,'max change in mm',round(delta*1000,2))
        trial[bone.name]=bone.matrix_basis.copy()
        bone.matrix_basis=Matrix.Identity(4)
    assert len(trial)==9
    assert max((a-b).length for a,b in zip(deformed(),baseline))<.00001
    shot('neutral',0)
    for key,matrix in trial.items():
        if key not in ('jaw','brow.L','smile.R'):rig.pose.bones[key].matrix_basis=matrix
    shot('expression',0)
    shot('expression34',41)
    # Rotate the mandible alone to inspect the sides of the jaw against the neck.
    for bone in rig.pose.bones:bone.matrix_basis.identity()
    rig.pose.bones['jaw'].matrix_basis=trial['jaw']
    shot('jaw',78)
    # Check the lid edge and highlights over both glances. The negative
    # rotation is the inverse of the measured 9 degree eye pose above.
    scene.render.resolution_x=620
    scene.render.resolution_y=208
    scene.cycles.samples=5
    cam.data.ortho_scale=.203*scale
    for bone in rig.pose.bones:bone.matrix_basis.identity()
    for row in (0,1):
        for key in ('eye.L','eye.R'):
            rig.pose.bones[key].matrix_basis=trial[key] if row else trial[key].inverted()
        for col,angle in enumerate((-48,0,48)):
            shot(f'gaze{row}{col}',angle,(0,-.100,1.708 if name=='operator' else 1.684 if name=='hacker' else 1.695))
    print('Deformation PASS',name)


if __name__=='__main__':
    import sys
    here=Path(__file__).resolve().parent
    name=sys.argv[sys.argv.index('--')+1]
    scale={'rogue':1,'operator':193/181,'hacker':169/181}[name]
    source=here.parents[1]/'characters'/name/'ink-02'/(name+'.blend')
    bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False)
    assert all(im.packed_file for im in bpy.data.images if im.source=='FILE' and im.users)
    rig=bpy.data.objects[name.title()]
    assert len(rig.data.bones)=={'rogue':73,'hacker':74,'operator':72}[name]
    assert {'Portrait','Deploy wings'}<=set(bpy.data.actions.keys())
    check(rig,bpy.context.scene,scale,name,here)
    check(rig,bpy.context.scene,scale,name,here,clay=True)
