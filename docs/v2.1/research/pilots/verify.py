"""Reopen each Blender deliverable and exercise the independent joint chains."""
import bpy
from pathlib import Path

assert bpy.app.background and not bpy.data.filepath
root=Path(__file__).resolve().parents[1]/'visual-target'/'archive'
for pilot in ('hacker','operator','rogue','trio'):
    bpy.ops.wm.open_mainfile(filepath=str(root/pilot/'flight-01.blend'),load_ui=False)
    scene=bpy.context.scene
    rigs=[obj for obj in scene.objects if obj.type=='ARMATURE']
    assert len(rigs)==(3 if pilot=='trio' else 1)
    for image in bpy.data.images:
        if image.source=='FILE':
            assert image.packed_file and image.packed_file.size>0,image.name
    for rig in rigs:
        assert len(rig.children)>=8
        for part in rig.children:
            assert part.type=='MESH'
            assert part.find_armature()==rig
            assert all(0<len(v.groups)<=4 for v in part.data.vertices)
        bones=rig.data.bones
        for part in ['thigh','shin','upperarm','forearm','foot','wrist']:
            l,r=[bones[part+side].length for side in ['.L','.R']]
            assert abs(l-r)<.003,(part,l,r)
        for side in ('.L','.R'):
            arm=bones['upperarm'+side]
            fore=bones['forearm'+side]
            thigh=bones['thigh'+side]
            shin=bones['shin'+side]
            assert .8<arm.length/fore.length<1.3
            assert .8<thigh.length/shin.length<1.25
            assert (arm.tail_local-fore.head_local).length<.001
            assert (thigh.tail_local-shin.head_local).length<.001
            for d in range(1,6):
                chain=[bones[f'finger{d}-{i}'+side] for i in range(1,4)]
                assert .04<sum(b.length for b in chain)<.125
                assert all(child.parent==parent for parent,child in zip(chain,chain[1:]))
        if pilot=='trio':
            assert 'portrait' in rig.animation_data.action.name
            continue
        assert {'Portrait','Deploy wings'}.issubset(bpy.data.actions.keys())
        glove=next(o for o in rig.children if o.name.startswith('Gloves'))
        def sample(action):
            rig.animation_data.action=bpy.data.actions[action]
            scene.frame_set(0)
            deps=bpy.context.evaluated_depsgraph_get()
            geo=glove.evaluated_get(deps)
            return [v.co.copy() for v in geo.data.vertices]
        rest=sample('Deploy wings')
        posed=sample('Portrait')
        moved=sum((v-w).length>.001 for v,w in zip(rest,posed))
        assert moved>len(rest)*.4
        print(pilot,len(bones),'bones, deformed glove vertices',moved,'of',len(rest))
    print(pilot,'reopened',len(rigs),'rigs with packed images')
print("Blender trio checks passed")
