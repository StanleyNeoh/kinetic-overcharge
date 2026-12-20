"""Head-local pivots and skin weights shared by the three ink rigs."""
from math import exp
import bpy


def controls(rig,pos,eye,d):
    joints={'jaw':((0,1063,437),(0,1278,587))}
    for s,side in [(1,'.L'),(-1,'.R')]:
        for part,x,y,z,length in [
                ('eye',eye,d,375,55),('brow',72,1287,342,39),
                ('cheek',102,1264,427,35),('smile',52,1280,510,40)]:
            joints[part+side]=((s*x,y,z),(s*x,y+length,z))
    bpy.context.view_layer.objects.active=rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bones=rig.data.edit_bones
    for name,(a,b) in joints.items():
        bone=bones.get(name) or bones.new(name)
        bone.head=pos(*a)
        bone.tail=pos(*b)
        bone.parent=bones['head']
        bone.use_connect=False
    bpy.ops.object.mode_set(mode='OBJECT')
    group=rig.data.collections.get("Expression") or rig.data.collections.new("Expression")
    for name in joints:
        bone=rig.data.bones[name]
        group.assign(bone)
        bone.color.palette='THEME03' if name.startswith('eye') else 'THEME04'


def smooth(a,b,t):
    u=max(0,min(1,(t-a)/(b-a)))
    return u*u*(3-2*u)


def deform(ob,label,rows):
    # Ink strokes and the skin beneath share fields, including across the lip line.
    is_eye=label in {'limbus','amber','iris crown','pupil','iris crescent','spark','fleck'}
    weights={}
    for i,(x,d,y) in enumerate(p for row in rows for p in row):
        s='.L' if x>=0 else '.R'
        if is_eye:
            part={'eye'+s:1}
        else:
            x=abs(x)
            jaw=smooth(472,567,y)*smooth(967,1130,d)
            side=smooth(1,29,x)
            smile=.84*side*exp(-((x-58)/35)**2-((y-510)/23)**2)
            cheek=.56*side*exp(-((x-94)/39)**2-((y-432)/31)**2)*smooth(397,426,y)*smooth(1124,1235,d)
            brow=.86*side*exp(-((x-78)/83)**4-((y-339)/22)**2)*smooth(361,346,y)*smooth(1150,1245,d)
            part={'jaw':jaw,'smile'+s:smile*(1-jaw),'brow'+s:brow,'cheek'+s:cheek}
            part={k:w for k,w in part.items() if w>.001}
            part['head']=max(0,1-sum(part.values()))
        for name,w in part.items():
            if w:weights.setdefault(name,[]).append((i,w))
    ob.vertex_groups.clear()
    for name,items in weights.items():
        vg=ob.vertex_groups.new(name=name)
        for i,w in items:vg.add([i],w,'REPLACE')
