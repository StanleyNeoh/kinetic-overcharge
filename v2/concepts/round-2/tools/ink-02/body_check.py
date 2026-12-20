"""Measure the clothed rest rigs in Blender and check the braced hand.

Optionally give a folder of earlier <pilot>/<pilot>.blend files after --
to compare unchanged facial landmarks, hair and optics relative to the head.
"""
from pathlib import Path
import sys
import bpy
import numpy as np
from mathutils.bvhtree import BVHTree


def positions(obj):
    verts=obj.data.vertices
    points=np.empty((len(verts),3),dtype=np.float32)
    verts.foreach_get('co',points.ravel())
    return points


def brace(rig):
    rig.animation_data.action=bpy.data.actions['Portrait']
    bpy.context.scene.frame_set(0)
    graph=bpy.context.evaluated_depsgraph_get()

    def selected(obj,key):
        groups={g.index for g in obj.vertex_groups if key(g.name)}
        return {v.index for v in obj.data.vertices
                if any(g.group in groups and g.weight>.45 for g in v.groups)}

    cuff=bpy.data.objects['Sleeves'].evaluated_get(graph)
    arm=selected(cuff,lambda name:name=='forearm.L')
    faces=[p.vertices[:] for p in cuff.data.polygons if all(i in arm for i in p.vertices)]
    assert faces
    surface=BVHTree.FromPolygons([cuff.matrix_world@v.co for v in cuff.data.vertices],faces)
    glove=bpy.data.objects['Gloves'].evaluated_get(graph)
    fist=selected(glove,lambda name:name.startswith('finger') and name.endswith('.R'))
    distances=[surface.find_nearest(glove.matrix_world@glove.data.vertices[i].co)[3] for i in fist]
    print('Operator knuckles to cuff, nearest mm',round(min(distances)*1000,3))
    assert min(distances)<.001, 'Fist misses the gauntlet'


def measure(file,name,reference=False):
    bpy.ops.wm.open_mainfile(filepath=str(file),load_ui=False)
    rig=bpy.data.objects[name.title()]
    bones=rig.data.bones
    def joint(b):
        return bones[b].head_local
    def across(b):
        return joint(b+'.L').x-joint(b+'.R').x
    face={o.name:positions(o)-tuple(joint('head')) for o in rig.children
          if o.name in ('Portrait','Hair','Visor')}
    assert len(face)==(3 if name=='hacker' else 2)
    legs=positions(bpy.data.objects['Legs'])
    ground=[legs[legs[:,0]*side>0,2].min() for side in (-1,1)]
    assert abs(ground[0]-ground[1])<.0001
    crown=face['Portrait'][:,2].max()+joint('head').z
    if name=='operator':
        # The lower hairline was fitted to the connected nape.
        face['Hair']=face['Hair'][face['Hair'][:,2]>.045]
    if name in ('operator','hacker'):
        # Their lids and Operator's nape were revised after the body check.
        # Compare the untouched mouth and jaw contour on the original head.
        mesh=bpy.data.objects['Portrait'].data
        points=face.pop('Portrait')
        for label in ('Portrait | mouth','Jaw | ink'):
            indices=sorted({i for poly in mesh.polygons
                            if mesh.materials[poly.material_index].name.startswith(label)
                            for i in poly.vertices})
            assert indices, (name,label)
            face[label]=points[indices]
    measures=(crown-min(ground), across('upperarm'), across('foot'),
              joint('neck').z-joint('thigh.L').z)
    print(name,'previous' if reference else 'current',
          'height, shoulders, ankles, hip to neck (cm)',np.round(np.array(measures)*100,2))
    if not reference:
        for parent,child in [('neck','head'),('thigh.L','shin.L'),('shin.L','foot.L'),
                             ('upperarm.L','forearm.L'),('forearm.L','wrist.L')]:
            assert (bones[parent].tail_local-joint(child)).length<.00001, (name,child)
        if name=='operator':brace(rig)
    return face,measures


root=Path(__file__).resolve().parents[2]/'characters'
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
rows=[]
for pilot in ('hacker','rogue','operator'):
    face,values=measure(root/pilot/'ink-02'/(pilot+'.blend'),pilot)
    rows.append(values)
    if args:
        old,_=measure(Path(args[0]).resolve()/pilot/(pilot+'.blend'),pilot,True)
        for key in face:
            error=np.linalg.norm(face[key]-old[key],axis=1).max()
            print(pilot,key,'largest relative displacement (mm)',round(error*1000,5))
            assert error<.00001, (pilot,key)
# Shoulder and ankle spans must also grow relative to each pilot's height.
stats=np.array(rows)
assert (np.diff(stats[:,0])>0).all()
assert (np.diff(stats[:,1:3]/stats[:,0:1],axis=0)>0).all()
print('Body check PASS')
