"""Procedural costume workshop. Run in a fresh Blender 5.3 background process."""
import bpy
import bmesh
import sys
import zipfile
from collections import defaultdict
from mathutils import Vector as V, Matrix, Euler
from math import sin,cos,pi,tau,radians,exp
from random import Random
import json
from pathlib import Path
import numpy as np

here=Path(__file__).resolve().parent
data=zipfile.Path(here/'anatomy.zip')
dest=here.parents[1]/'characters'
args=sys.argv[sys.argv.index('--')+1:]
pilot=args[0]
H=pilot=='hacker'
O=pilot=='operator'
R=pilot=='rogue'
assert bpy.app.background and not bpy.data.filepath and (H or O or R)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
out=here.parent/'visual-target'/'archive'/pilot
out.mkdir(exist_ok=True)
size=dict(hacker=169,operator=193,rogue=181)[pilot]/181
rng=Random(879)

lines=(data/'base.obj').read_text().splitlines()
base=np.array([line.split()[1:4] for line in lines if line.startswith('v ')],float)
faces=[]
for line in lines:
    if line.startswith('g '): group=line.split()[1]
    if line.startswith('f ') and group=='body':
        faces.append([int(tok.split('/')[0])-1 for tok in line.split()[1:]])
skel=json.loads((data/'default.mhskel').read_text())
weights=json.loads((data/'default_weights.mhw').read_text())['weights']

def figure(pilot):
    v=base.copy()
    fem=pilot=='hacker'
    heavy=pilot=='operator'
    sex='female' if fem else 'male'
    tone=.97 if heavy else (0 if fem else .42)
    age=.42 if heavy else 0
    a=.62 if fem else (.07 if heavy else .28)
    for target,mix in [('asian-'+sex+'-young',a),('caucasian-'+sex+'-young',1-a-age),
                  ('caucasian-male-old',age),('universal-male-young-maxmuscle-averageweight',tone),
                  ('universal-'+sex+'-young-averagemuscle-averageweight',1-tone)]:
        if not mix:continue
        if not any(line[:1].isdigit() for line in (data/(target+'.target')).read_text().splitlines()):continue
        offsets=np.loadtxt((data/(target+'.target')).open('r'))
        v[offsets[:,0].astype(int)]+=mix*offsets[:,1:]
    v=v[:,[0,2,1]]*[1,-1,1]
    body=v[:13380]
    v[:,2]-=body[:,2].min()
    v*=181/np.ptp(body[:,2])
    def joint(j):return v[skel['joints'][j]].mean(0)
    bones={n:(joint(d['head']),joint(d['tail'])) for n,d in skel['bones'].items()}
    return v,bones

verts,joints=figure(pilot)
unit=size*.01
def rgb(code):
    return tuple((int(code[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
def material(name,color,metal=0,rough=.5,texture=None):
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=rgb(color)
    node=mat.node_tree.nodes['Principled BSDF']
    node.inputs['Base Color'].default_value=rgb(color)
    node.inputs['Roughness'].default_value=rough
    node.inputs['Metallic'].default_value=metal
    if texture:
        nodes=mat.node_tree.nodes
        tex=nodes.new('ShaderNodeTexImage')
        image=bpy.data.images.load(str(dest/'rogue'/'materials'/(texture+'_nor_gl_1k.jpg')),check_existing=True)
        image.colorspace_settings.name='Non-Color'
        if not image.packed_file:image.pack()
        tex.image=image
        norm=nodes.new('ShaderNodeNormalMap')
        norm.inputs['Strength'].default_value=.39
        tex.location=(-820,-150)
        norm.location=(-440,-150)
        mat.node_tree.links.new(tex.outputs[0],norm.inputs['Color'])
        mat.node_tree.links.new(norm.outputs[0],node.inputs['Normal'])
        rough=nodes.new('ShaderNodeTexImage')
        img=bpy.data.images.load(str(dest/'rogue'/'materials'/(texture+'_rough_1k.jpg')),check_existing=True)
        img.colorspace_settings.name='Non-Color'
        if not img.packed_file:img.pack()
        rough.image=img
        rough.location=(-850,260)
        mat.node_tree.links.new(rough.outputs[0],node.inputs['Roughness'])
        dye=nodes.new('ShaderNodeMix')
        dye.data_type='RGBA'
        dye.location=(-420,260)
        dye.blend_type='MULTIPLY'
        dye.inputs[0].default_value=1
        dye.inputs[7].default_value=tuple(min(1,v*1.24) for v in rgb(color))
        mat.node_tree.links.new(rough.outputs[0],dye.inputs[6])
        mat.node_tree.links.new(dye.outputs[2],node.inputs['Base Color'])
    return mat

def cloth(name,c):return material(name,c,0,.71,'denim_fabric_04')
skin=material('Complexion','f4b48a' if H else ('bf805c' if O else 'df976c'))
lip=material('Lip','ba5853' if H else '9f5743')
line=material('Crease','643432')
hair=material('Roots','221d27' if H else ('4d4749' if O else '442019'))
lock=material('Hair','332c3a' if H else ('90847b' if O else '763326'),0,.42)
sheen=material('Streaks','51445c' if H else ('d4c3ad' if O else 'a15131'))
ceramic=material('Ivory armour','d9cdbd',.38,.33)
light=material('Porcelain','f9ecdb',.18,.38)
steel=material('Fasteners','847e7b',.72,.3)
graph=material('Gunmetal','37333c',.62,.34)
black=material('Gasket','14131b',.1,.54)
gold=material('Brass','edac41',.65,.26)
yellow=material('Warning yellow','ffbd09',.18,.34)
ink=material('Ink','20181b')
teal=material('Sensor','38e1fb',.26,.23)
optic=material('Violet coating','845cdb',.33,.22)
leather=material('Distressed leather','49363a',0,.51,'brown_leather')
strap=material('Webbing','322833',0,.57,'brown_leather')
suit=cloth('Flight suit','423847' if H else ('353039' if O else '82604a'))
shell=cloth('Jacket','ede4d7' if H else ('534950' if O else 'a42e24'))
trim=cloth('Lining','bdb3ae' if H else ('705744' if O else '641f21'))
sand=cloth('Khaki','c29160')
accent=yellow if not R else shell
sidepairs=[(1,'.L'),(-1,'.R')]
bones={}
def bone(name,a,b,parent=None):
    bones[name]=(V(a),V(b),parent)
def rot(deg):return Euler(tuple(radians(i) for i in deg)).to_matrix()
def signpow(u,k):return (1 if u>=0 else -1)*abs(u)**k
def axis(a,b):return (V(b)-V(a)).to_track_quat('Z','Y').to_matrix()

# Mesh positions use centimetres. Store armature and mesh data in metres.
parts=[]
bind='chest'
category='Suit'
def mesh(name,vs,fs,m,smooth=False,bevel=0,sub=0,uv=None,influences=None,closed=True):
    md=bpy.data.meshes.new(name)
    md.from_pydata([V(p)*unit for p in vs],[],fs)
    if type(m)==list:
        mats=list(dict.fromkeys(m))
        for a in mats:md.materials.append(a)
        for f,ma in zip(md.polygons,m):f.material_index=mats.index(ma)
    else:md.materials.append(m)
    if uv:
        layer=md.uv_layers.new()
        for f in md.polygons:
            coords=[uv[j] for j in f.vertices]
            wrap=max(p[0] for p in coords)-min(p[0] for p in coords)>.5
            for idx,(u,v) in zip(f.loop_indices,coords):
                layer.data[idx].uv=((u+(wrap and u<.5))*1.7,v)
    if closed:
        bm=bmesh.new()
        bm.from_mesh(md)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(md)
        bm.free()
    for f in md.polygons:f.use_smooth=smooth
    obj=bpy.data.objects.new(name,md)
    scene.collection.objects.link(obj)
    if bevel:
        mod=obj.modifiers.new('Rounded edges','BEVEL')
        mod.width=bevel*unit
        mod.segments=2 if bevel>.12 else 1
        mod.harden_normals=True
        obj.modifiers.new('Plate normals','WEIGHTED_NORMAL')
    if sub:
        mod=obj.modifiers.new('Tailoring','SUBSURF')
        mod.levels=mod.render_levels=sub
    if influences is None:obj.vertex_groups.new(name=bind).add(list(range(len(vs))),1,'REPLACE')
    else:
        groups={}
        for i,row in enumerate(influences):
            for key,w in row.items():
                if key not in groups:groups[key]=obj.vertex_groups.new(name=key)
                groups[key].add([i],float(w),'REPLACE')
    parts.append((obj,category))
    return obj
def box(name,p,d,m,r=.18,angles=(0,0,0),matrix=None):
    mat=rot(angles) if matrix is None else matrix
    pts=[V(p)+mat@V((x*d[0]/2,y*d[1]/2,z*d[2]/2)) for z in [-1,1] for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    return mesh(name,pts,[(0,1,2,3),(4,5,6,7)]+[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)],m,bevel=r)
def plate(name,pts,depth,m,bevel=.25):
    n=len(pts)
    return mesh(name,pts+[V(p)+V(depth) for p in pts],[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],m,bevel=bevel)
def link(name,a,b,w,d,m,r=.15):
    box(name,(V(a)+V(b))/2,(w,d,(V(a)-V(b)).length),m,r,matrix=axis(a,b))
def rings(name,rows,m,smooth=True,sub=0,weights=None,bevel=0):
    n=len(rows[0])
    pts=[p for row in rows for p in row]
    faces=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(rows)-1) for j in range(n)]
    faces.extend([tuple(range(n)),tuple(range(len(pts)-n,len(pts)))])
    uv=[];dist=0
    for i,row in enumerate(rows):
        if i:dist+=(V(row[0])-V(rows[i-1][0])).length
        uv.extend([(j/n,dist/30) for j in range(n)])
    return mesh(name,pts,faces,m,smooth,bevel,sub,uv,[w for w in weights for _ in range(n)] if weights else None)
def loft(name,sections,m,k=.85,n=24,fold=0,sub=1,weights=None):
    rows=[]
    for i,(x,y,z,w,d) in enumerate(sections):
        row=[]
        for j in range(n):
            t=tau*j/n
            a=1+fold*(sin(t*5+i*1.45)*.68+cos(t*3-i*.38)*.31)
            row.append((x+a*w*signpow(sin(t),k),y-a*d*signpow(cos(t),k),z+fold*4*cos(4*t+i)))
        rows.append(row)
    return rings(name,rows,m,True,sub,weights)
def tube(name,pts,radii,m,n=8,flat=1,sub=0,normal=None):
    rows=[]; last=V(normal) if normal else None
    for i,p in enumerate(pts):
        t=(V(pts[min(i+1,len(pts)-1)])-V(pts[max(i-1,0)])).normalized()
        if last is None:last=t.orthogonal().normalized()
        u=t.cross(last).normalized()
        last=u.cross(t).normalized()
        r=radii[i] if type(radii) in (list,tuple) else radii
        rows.append([V(p)+r*(cos(tau*j/n)*u+sin(tau*j/n)*last*flat) for j in range(n)])
    return rings(name,rows,m,True,sub)
def disk(name,p,r,d,m,orient=(0,-1,0),n=12):
    vec=V(orient).normalized()*d/2
    tube(name,[V(p)-vec,V(p)+vec],r,m,n)
def ell(name,p,r,m,angle=(0,0,0),n=16):
    rows=[]
    for a in np.linspace(-1.54,1.54,11):
        rows.append([V(p)+rot(angle)@V((r[0]*cos(a)*sin(tau*j/n),-r[1]*cos(a)*cos(tau*j/n),r[2]*sin(a))) for j in range(n)])
    return rings(name,rows,m)
def bolt(x,y,z,r=.4):
    disk('Recess',(x,y,z),r,.21,black)
    disk('Rivet',(x,y-.11,z),r*.64,.15,steel,n=6)
def stripe(a,b,w,m):
    link('Inlay',a,b,w,.14,m,.04)
def blend(a,b,t):
    return {a:1-t,b:t} if 0<t<1 else {a if t<=0 else b:1}

bone('pelvis',(0,0,91),(0,0,104))
bone('waist',(0,0,104),(0,0,120),'pelvis')
bone('chest',(0,0,120),(0,0,148),'waist')
bone('neck',(0,0,148),(0,-3,161),'chest')
bone('head',(0,-3,161),(0,-4,180),'neck')


# Only use the exposed areas of the anatomy source; the suit has its own topology.
category='Face'
bind='head'
def surface(name,points,indices,shade,weight):
    fs=[];vs=[];mats=[];ws=[];idx={}
    for f in faces:
        if not all(i in indices for i in f):continue
        for i in f:
            if i not in idx:
                idx[i]=len(vs)
                vs.append(points[i])
                ws.append(weight(i))
        fs.append([idx[i] for i in f])
        mats.append(shade(f))
    obj=mesh(name,vs,fs,mats,True,sub=1,influences=ws,closed=False)
    if name=='Face and neck':
        # The face has an independent tint channel. The hands use plain skin.
        complexion_mat=skin.copy()
        obj.data.materials[0]=complexion_mat
        # Vertex dye is white on non-skin materials. The lip and eyelid gradients
        # follow the mesh as the head turns and survive the GLB conversion.
        paint=obj.data.color_attributes.new(name='Complexion tint',type='FLOAT_COLOR',domain='POINT')
        for dst,(x,y,z) in zip(paint.data,vs):
            u=abs(x)
            corner=(.81 if R else (-.37 if O else .24))*exp(-((u-2.55)/1.32)**2)
            lips=exp(-((z-162.03-corner)/.58)**2-(u/2.24)**4)*min(1,max(0,(-y-14.54)*1.45))
            blush=exp(-((z-166.49)/1.68)**2-((u-4.56)/2.11)**2)
            under=exp(-((z-161.95)/5.73)**2)*(.18 if O else .045)
            rim=exp(-((z-eye.z-.64)/1.17)**2-((u-eye.x)/2.04)**2)
            strength=(.66 if H else .43 if R else .38)*lips
            facing=min(1,max(0,(-y-8)/4))
            dst.color=(1-(.31*rim+under+strength*.38)*facing,
                       1-(.46*rim+blush*.21+under+strength)*facing,
                       1-(.29*rim+blush*.13+under*.61+strength*.72)*facing,1)
        node=complexion_mat.node_tree.nodes['Principled BSDF']
        tint=complexion_mat.node_tree.nodes.new('ShaderNodeVertexColor')
        tint.layer_name='Complexion tint'
        tint.location=(-660,210)
        mix=complexion_mat.node_tree.nodes.new('ShaderNodeMix')
        mix.data_type='RGBA'
        mix.blend_type='MULTIPLY'
        mix.inputs[0].default_value=1
        mix.inputs[7].default_value=skin.diffuse_color
        mix.location=(-410,180)
        complexion_mat.node_tree.links.new(tint.outputs[0],mix.inputs[6])
        complexion_mat.node_tree.links.new(mix.outputs[2],node.inputs['Base Color'])
eye=V(joints['eye.L'][0])
p=verts[:13380].copy()
# Adjust the jaw, eye sockets, and corners of the mouth.
for i,(x,y,z) in enumerate(p):
    if z<155:continue
    u=abs(x)
    socket=exp(-((u-eye.x)/2.7)**2-((z-eye.z)/2.1)**2)*min(1,max(0,(-y-9)/3))
    p[i,2]+=(z-eye.z)*socket*(.22 if O else .47)
    if z<158 and y<-9.2:p[i,1]+=min(1.0,(158-z)*.5)*max(0,-10-y)*.65
    p[i,0]*=1+(.11 if O else -.042)*exp(-((z-161)/3.8)**2)
    if y<-13:
        p[i,2]+=exp(-((u-2.55)/1.32)**2-((z-162.35)/1.04)**2)*(.81 if R else (-.37 if O else .24))
def complexion(f):
    x,y,z=p[f].mean(0)
    return skin
surface('Face and neck',p,{i for i,(x,y,z) in enumerate(p) if z>=149 and abs(x)<11.6},complexion,
        lambda i:blend('neck','head',(p[i,2]-154)/5))
for s,side in sidepairs:
    x,y,z=eye
    iris=teal if H else (gold if R else leather)
    for indices,thickness in [([6881,6880,6887,6879,6878,6877,6874,6873,6875,6876,6922,6923,6924],.153 if H else .112),
                               ([6865,6920,6919,6918,6917,6916,6915,6872],.031)]:
        points=[(s*p[i,0],p[i,1]-.094,p[i,2]-(.31 if thickness>.05 else -.63)) for i in indices]
        tube('Lid',points,[thickness*(.22+.92*sin(pi*j/(len(points)-1))) for j in range(len(points))],
             ink if thickness>.05 else line,6,1,1)
    ell('Sclera',(s*x,y+.05,z-.14),(1.79,1.94,1.47),light)
    ell('Limbal ring',(s*(x+.02),y-1.83,z-.24),(.72,.139,.82),ink)
    ell('Iris',(s*(x+.02),y-1.925,z-.25),(.59,.083,.71),iris)
    ell('Pupil',(s*(x+.02),y-1.995,z-.19),(.37,.055,.49),ink)
    ell('Catchlight',(s*(x+.02)-.19,y-2.078,z+.02),(.118,.071,.123),light,n=10)
    brow=[(s*(x+dx),y+dy,z+dz) for dx,dy,dz in [
        (-2.0,-2.72,.73 if O else (1.16 if R else 1.82)),(-1.37,-2.95,1.38 if not H else 2.14),
        (.56,-2.76,2.15), (1.6,-2.02,2.47),(2.88,-.82,2.03)]]
    tube('Brow',brow,[.08,.49 if O else .31,.54 if O else .38,.35,.03],hair,8,.58,1,(0,1,0))
    if H:
        disk('Piercing',(s*8.25,-6.31,165),.51,.51,gold)
        tube('Drop',[(s*8.25,-6.32,165),(s*8.44,-6.41,161.9)],[.23,.061],gold)
    if O:
        tube('Temple implant',[(s*6.43,-13.76,167.4),(s*5.16,-14.62,165.68),
            (s*5.18,-13.73,163.22),(s*4.9,-12.65,160.48)],.072,leather)
        for x0,y0,z0 in [(5.16,-14.59,165.68),(5.18,-13.67,163.22)]:
            disk('Implant',(s*x0,y0,z0),.2,.27,steel)
# Sculpt a directional hairline, then layer overlapping tapered ribbons.
category='Hair'
def tuft(coords,r,m=lock,normal=(0,-1,0),aspect=.54):
    tube('Lock',coords,r,m,9,aspect*.79,1,normal)
    if m==lock:
        highlight=[]
        for i,pt in enumerate(coords):
            a=V(coords[min(i+1,len(coords)-1)])-V(coords[max(i-1,0)])
            outer=V(normal)-a.normalized()*a.normalized().dot(V(normal))
            highlight.append(V(pt)+outer.normalized()*r[i]*aspect*.735)
        tube('Hair glint',highlight,[max(.009,w*.053) for w in r],sheen,5,1,1)
rows=[]
for a in range(12):
    row=[]
    for i in range(40):
        t=tau*i/40
        limit=(1.04 if O else 1.12)+1.32*(1-cos(t))*.5+.2*sin(t)**2
        u=.025+(limit-.025)*a/11
        row.append((8.92*sin(t)*sin(u),-5.25-11.9*cos(t)*sin(u),169.71+12.76*cos(u)))
    rows.append(row)
rings('Hairline',rows,hair,sub=1)
for i in range(22):
    t=tau*(i+.5)/22
    if cos(t)>.44:continue
    a,c=sin(t),cos(t)
    lift=rng.uniform(-1.4,1.5)
    m=lock if i%3 else hair
    if H:
        tuft([(3*a,-6-5*c,181),(8*a,-4-10*c,178),(9.5*a,-4-10*c,171),
              (6*a,4-5*c,171),(2*a,6,176)],[.65,2.52,2.27,2,.07],m,(a,-c,.1))
    else:
        fan=.7 if O else 1.38
        tuft([(5*a,-4-6*c,179),(8*a,-4-10*c,176),(9.35*a,-4-11*c,172+lift),
              (9.7*a,-2-10*c,168+lift),(fan*9.45*a,1-10*c,166+lift+3*c)],
             [1.1,2.5,2.3,1.5,.05],m,(a,-c,.01))
if R:
    for i in range(11):
        u=i-5
        a=(-1 if u<0 else 1)
        z=171+rng.uniform(-1.8,3.6)
        tuft([(-1+.51*u,-3,181),(-3+.94*u,-10,183+rng.uniform(-2,2)),(u*1.47,-16.2+abs(u)*.79,178.7),
              (u*1.83+1.76,-18.2+abs(u)*1.14,174.5),(u*2.13+1.1,-17.5+abs(u)*1.28,z)],
             [1.44,2.46,2.35,1.43,.035],lock if i%3 else hair)
    for s,_ in sidepairs:
        for i in range(5):
            t=1-i*.47
            tuft([(s*1,-8+t*4,180),(s*6,-6+t*4,183-i*.83),
                  (s*10,-4+t*5,179.1-i*1.1),(s*rng.uniform(11.6,14),1+t*5,178-i*2.16+rng.uniform(-1.8,1.2))],
                 [1,2.77,1.81,.02],lock if i%2 else hair,(0,0,1))
    tuft([(-3,-7,181),(-6,-8,183),(-5,-9,186),(-2,-10,186)],[1.2,1.35,.64,.035])
    tuft([(2,-7,181),(4,-10,184),(6,-9,184),(9,-8,183)],[1,1.34,.74,.01],hair)
elif O:
    for i in range(-6,7):
        a=i/6
        tuft([(a*7.65,-14.2+3*a*a,176.6-3*a*a+rng.uniform(-1,1)),(a*8+3.2,-15+4*a*a,180-2*a*a),
             (a*7-2,-6,184.9-4*a*a+rng.uniform(-1,1)),(a*9-4,5,182-4*a*a),(a*10-5,12,178+4*a)],
            [.18,1.77,2.35,1.78,.035],sheen if i%4==0 else lock,(0,0,1))
    for s,_ in sidepairs:
        for i in range(4):
            tuft([(s*6,-12,175-i),(s*8.7,-8,175-i),(s*9.1,2,173-i),(s*9.6,8,175-i)],
                 [.56,1.46,1.17,.01],sheen if i%2 else lock,(s,0,0))
else:
    for i in range(7):
        tuft([(3-i*.23,-3,180),(4-i,-11,183-i*.72),(-1-i*.75,-16.7+i*.57,178-i*.52),
              (-7-i*.48,-15+i*.57,172-i*.89),(-10.2-i*.46,-9+i*.32,168-i*.8)],
             [1.42,2.05,1.89,1.42,.03],hair if i%2 else lock)
    tuft([(3,-12,181),(7,-14,177),(8,-12,170),(9,-13,165),(7,-14,161)],[1.7,2.22,1.36,.8,.04])
    disk('Tie',(0,6,176),3.14,2.95,gold,(0,1,.32))
    for i in range(14):
        a=tau*i/14
        tuft([(-1,6,176),(-2+3*sin(a),10,180+3*cos(a)),(-5+6*sin(a),16,177+4*cos(a)),
              (-10+6*sin(a),19,172+6*cos(a)),(-14+6*sin(a),18,165+5*cos(a)),(-19+7*sin(a),14,168+6*cos(a))],
            [1.09,2.55,2.56,2.21,1.43,.025],lock if i%3 else hair,(sin(a),0,cos(a)))
    for s,_ in sidepairs:
        # Separate lenses with a narrow titanium bridge.
        glass=material('Optic '+str(s),'639fff' if s<0 else 'bf65fe',.31,.19)
        glass.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value=.39
        glass.surface_render_method='BLENDED'
        corners=[(s*x,y,z) for x,y,z in [(.38,-18.17,171.15),(5.8,-17.7,171.67),(8.15,-15.7,171.17),(7.59,-15.65,167.3),(1.22,-18.18,166.9)]]
        plate('Visor',corners,(0,.12,0),glass,.04)
        tube('Titanium rim',corners+[corners[0]],.083,graph)
        link('Headset rail',corners[2],(s*8.4,-6.27,169.18),.73,.47,graph)
        box('Display',(s*7.95,-14.79,169.42),(.71,2,2.29),gold)
    link('Bridge',(-1,-18.12,170),(1,-18.12,170),.36,.44,graph)


category='Torso'
bind='chest'
wide=1.14 if O else (.91 if H else 1)
def body_weight(z):
    return blend('pelvis','waist',(z-100)/12) if z<113 else blend('waist','chest',(z-114)/14)
def torso(name,rows,material,power=.82,fold=0):
    loft(name,[(0,y,z,w*wide,d) for z,w,d,y in rows],material,power,32,fold,1,[body_weight(r[0]) for r in rows])

torso('Underlayer',[(95,15,10,-2),(105,16,11,-2),(115,14,10,-2.4),(122,15.8,11,-2.5),
    (131,18,12.7,-2),(137,20.1,13,-2),(143,20.8,11.4,-1.5),(148,19.8,8,-1),
    (150,13,7.8,-1),(152,7.2,6,-2)],sand if R else suit,.83,.022)
torso('Flight collar',[(148,9.1,7.4,-2),(149,8.2,7.2,-2),(153,7.44,7.2,-2),(157,7.9,7.92,-2)],strap)
torso('Piping',[(154.6,8.22,8.27,-2),(155.1,8.43,8.44,-2),(155.52,8.28,8.22,-2)],gold)
torso('Collar seam',[(155,8.17,8.21,-2),(156.7,8.24,8.22,-2),(157.1,8.16,8.07,-2)],graph)
if not O:
    torso('Shoulder yoke',[(146,18.5,10,-.6),(148,19.71,9.79,-1),(151,15.43,9.56,-1),(153,9.2,8,-1.9)],shell)
    # Open jacket halves with edges inset along the chest.
    for s,side in sidepairs:
        sections=[(117 if R else 109,16.2,12.1,.47),(118 if R else 110,16.8,12.44,.49),
            (123,17.4,12.8,.48),(131,19.8,14,.42),(137,21.65,14.56,.39),
            (143,22.42,13.41,.31),(148,21.54,11.81,.28),(151,16.9,9.2,.24),(152,8.88,7.96,.2)]
        rows=[]
        for idx,(z,w,d,op) in enumerate(sections):
            row=[]
            for j in range(22):
                t=op+(pi+.055-op)*j/21
                rr=1+.027*cos(5*t+idx*1.7)
                row.append((s*wide*w*signpow(sin(t),.86)*rr,-1.84-d*signpow(cos(t),.86)*rr,z+.65*cos(4*t+idx)))
            row+=[(x*.908,y*.91,z) for x,y,z in reversed(row)]
            rows.append(row)
        rings('Bolero' if R else 'Lab coat',rows,shell,True,1,[body_weight(r[0]) for r in sections])
        tube('Placket',[row[0] for row in rows],.51,trim,8,1,1)
        for row in rows[2:6]:
            x,y,z=row[0]
            disk('Snap',(x,y-.35,z),.39,.19,steel)
        plate('Lapel',[(s*3.4,-12.6,149),(s*13,-11.75,148),(s*14.8,-13.16,143),
                       (s*7.66,-16.2,136)],(0,.74,.16),trim if R else light,.19)
        plate('Collar tip',[(s*6.7,-10,147),(s*8,-10.3,155),(s*14.1,-6,158),(s*13.87,-7.1,151)],
              (0,1.31,0),shell)
        tube('Seat belt',[(s*11,-9.4,150.7),(s*14,-12.87,143),(s*15,-13.13,132),(s*14,-11.4,121)],1.57,leather,8,.51,1,(0,1,0))
        box('Strap clip',(s*14,-13.39,142.15),(3.65,1.71,4.2),steel,.36,(0,-s*5,0))
        box('Webbing',(s*14,-14.31,142.15),(2.52,.64,2.8),strap,.08)
    disk('Ident',(0,-15.38,138),1.44,.64,gold)
    disk('Inset',(0,-15.77,138),1.02,.27,graph)
    if R:
        for s,_ in sidepairs:
            # Offset welt pockets and paired brass zipper pulls.
            link('Zipper',(s*10.13,-14.44,122),(s*16.34,-11.84,127.15),.47,.48,graph)
            box('Zip pull',(s*10.6,-14.74,121.65),(.8,.45,2.27),gold,.14,(0,-s*11,0))
            link('Jacket hem',(s*7.31,-13.21,119),(s*15.33,-9.22,119.7),.89,.84,trim)
        for s,_ in sidepairs:
            tube('Shirt seam',[(s*3,-14.36,114),(s*3,-14.31,120),(s*3,-15.61,129),
                 (s*3,-15.91,135),(s*3,-14.53,142)],.132,leather,6,1,1)
            for j in range(5):
                box('Stitch',(s*3.39,-14.67,116.44+j*.83),(.14,.22,.47),sand,.06)
            plate('Shirt collar',[(s*1.1,-12.52,146),(s*7.1,-11.19,150),(s*5,-14.75,141.6)],(0,.81,0),sand)
        for x,z in [(0,123),(0,128),(0,133)]:
            disk('Button',(x,-14.38-(z-123)*.14,z),.57,.37,leather)
        link('Diagonal harness',(-14.1,-14.31,146),(12,-15.02,119),4.3,1.49,leather,.38)
        link('Harness welt',(-15.51,-15.13,144.7),(10.63,-15.81,117.77),.23,.11,gold)
        box('Harness slide',(3,-15.52,128.4),(5.14,1.62,4.26),steel,.29,(0,-44,0))
        box('Tongue',(3,-16.38,128.4),(3.65,1.11,2.4),strap,.21,(0,-44,0))
        for k in [-1,1]:
            link('Lanyard',(k*5,-11.18,153),(0,-16.62,139),.24,.28,gold)
    else:
        box('Lab certification',(-13,-15.4,136.3),(5.46,.41,3.21),graph,.19)
        box('Bar code',(-13,-15.65,136.8),(4.3,.14,.51),yellow)
        for k in [-1,1]:
            link('Raised zip',(k*.33,-15.04,125),(k*.33,-15.67,141),.29,.33,steel)
else:
    torso('Armour gasket',[(117,16,12,-1.5),(120,18,12,-2),(139,22,14,-1.2),(146,20,12,-1),(148,15,10,0)],graph,.63)
    for i in range(3):
        z=119+i*4.73
        box('Abdominal louvre',(0,-13.2-i*.76,z),(27+1.5*i,4,5.2),steel if i==0 else graph,1.21,(-8,0,0))
        for s,_ in sidepairs:
            box('Abdominal pad',(s*8,-15.27-i*.78,z),(12,.8,3.7),leather,.38)
    plate('Chest frame',[(-21,-16,146),(-14,-16,150),(14,-16,150),(21,-16,146),
            (18,-16,135),(10,-16,130),(-10,-16,130),(-18,-16,135)],(0,9,0),ceramic,1.07)
    box('Warning field',(0,-16.54,140),(32,1.73,12.41),graph,.71)
    for x in [-11,0,11]:
        plate('Diagonal stripe',[(x-5,-17.46,134.3),(x,-17.46,134.3),(x+5,-17.46,145.7),(x,-17.46,145.7)],(0,.23,0),yellow,.05)
    for s,_ in sidepairs:
        plate('Gorget',[(s*5,-10,147),(s*6,-10,157.3),(s*13,-8,158),(s*16,-8,146)],(0,18,0),graph,.46)
        disk('Release',(s*9.78,-10.66,154),1.09,.64,yellow)
        for z in (135.6,144.5):bolt(s*14.25,-17.42,z,.5)

category='Belt'
bind='waist'
torso('Waist belt',[(108,16,11,-2),(108.4,17.81,13.47,-2),(114,17.81,13.47,-2),(115,16,11,-2)],strap,.74)
box('Buckle',(0,-15.7,111.64),(9,2.12,6.84),steel,.45)
box('Recess',(0,-16.8,111.64),(6.87,.36,4.91),leather)
box('Clasp',(1.9,-17,111.64),(3.61,.29,.61),gold)
for s,side in sidepairs:
    for x in (6.8,10.6):
        box('Keeper',(s*x,-14.91,111.75),(2.05,1.91,7.16),leather,.23)
        bolt(s*x,-15.9,113.48)
    for i in range(2):
        pos=(s*(16.7*wide+2.13*i),-8.77+i*8.41,107.8-i*1.3)
        mat=rot((0,s*5,s*(52+i*35)))
        for offset,dims,col,name in [((0,0,0),(8,5.32,12.8),leather,'Pack'),((0,-2.8,3.33),(8.12,1.1,5.22),trim,'Flap'),
                                    ((0,-3.53,.1),(1.78,.62,8.44),strap,'Latch'),((0,-3.87,-1.3),(2.31,.31,2.64),steel,'Lock')]:
            box(name,V(pos)+mat@V(offset),dims,col,.55,matrix=mat)
    if H:
        for j,color in enumerate((teal,optic)):
            x=s*(17.8+j*3.29)
            tube('Vial',[(x,-9,99),(x,-9,112)],1.65,color,12)
            for z in [99.5,104,111.49]:
                tube('Seal',[(x,-9,z-.74),(x,-9,z+.74)],1.87,steel)
        box('Sample pocket',(s*19.3,-9.58,96.4),(10.67,6,10),shell,.91,(0,-s*8,0))
        link('Pocket piping',(s*14.24,-12.64,99.2),(s*23.72,-12.64,100.54),.48,.34,trim)
        for i in (16,22):bolt(s*i,-12.7,97.47)
        box('Pen clip',(s*9.84,-15.83,106.2),(1.11,1.67,8.64),yellow,.31)
    if R:
        link('Suspender',(s*10.53,-15.52,110),(s*18.4,-11.31,88),2.11,.84,leather)
        box('Slider',(s*15.3,-13.63,96.84),(3.42,1.16,3.36),steel,.22,(0,-s*19,0))

if R:
    bind='pelvis'
    # Loose tail of Rogue's harness with an open frame buckle.
    tube('Harness tail',[(-19,-9,107),(-23,-11,94),(-27,-8,87),(-28,-6,79),(-32,-3,72)],2.1,strap,8,.15,1,(0,1,0))
    for i in [-1,1]:
        link('Slide',(-32+i*2.59,-3,73),(-34+i*2.59,-2,68),.82,1.14,steel)
    for x,y,z in [(-32,-3,73),(-34,-2,68)]:
        box('Keeper',(x,y,z),(5.67,.94,.77),steel)


category='Legs'
bind='pelvis'
bulk=1.09 if O else (.92 if H else 1)

# A single pair of trousers. The legs share the inseam and split into two
# mirrored half-waists above the crotch, so bending never reveals an open hip.
def trousers():
    vs=[];fs=[];ws=[];uv=[]
    seams={}
    def add(co,w,tex,join=False):
        key=tuple(round(x,4) for x in co)
        if join and key in seams:return seams[key]
        i=len(vs)
        if join:seams[key]=i
        vs.append(co);ws.append(w);uv.append(tex)
        return i
    for s,side in sidepairs:
        prev=[]
        for ix,(z,width,d) in enumerate([(21,4.7,5.22),(26,5.1,5.63),(29,6.42,7.44),(32,7.86,8.52),
                (34,6.38,7.51),(37,8.6,9.22),(40,8.18,8.77),(44,7.4,8.12),(47,8.7,8.9),(50,6.74,7.22),
                (53,7.41,8.02),(56,8,8),(59,9.4,9.2),(61,8.31,8.4),(66,9.64,10.2),(73,9.3,10.5),
                (80,9.8,11.15),(85,10.2,11.58),(89,10.3,12.2),(94,20.4,13.1),(98,20.2,13.76),
                (101,19.63,13.74),(104,18.4,12.87),(110,16.62,11.73),(112,16,11)]):
            row=[]
            x=(17-(z-9)*2.5/44) if z<53 else 14.5-(z-53)*.103
            y=-4+abs(z-53)*.056
            for j in range(21 if z>89 else 24):
                t=(j-4)*tau/24
                fold=(.111 if z<64 else .043)*(sin(t*4+ix*1.72)*.72+.37*cos(3*t-ix))
                m=bulk*(1+fold)
                xx=x+width*m*signpow(sin(t),.84)
                yy=y-d*m*signpow(cos(t),.84)
                zz=z+fold*14+.93*sin(ix+t)
                w=blend('shin'+side,'thigh'+side,(z-47)/12) if z<67 else blend('thigh'+side,'pelvis',(z-85)/14)
                if z>=89:
                    a=pi*j/20
                    xx=width*signpow(sin(a),.87)*(1+fold)
                    yy=-1.8-d*signpow(cos(a),.87)
                    zz=z
                    if z==89:
                        xx=10.88+10.39*signpow(sin(t),.84)
                        yy=-1.85-11.91*signpow(cos(t),.84)
                        zz=z-1.1*cos(2*t)
                        if j==0 or j>=20:
                            xx,zz=0,88
                            w={'pelvis':1}
                    elif j in (0,20):w={'pelvis':1}
                row.append(add((s*xx,yy,zz),w,(j/24,z/26),z>=89 and (j==0 or j>=20)))
            if prev:
                for j in range(20 if z>89 else 24):
                    nxt=(j+1)%len(row)
                    fs.append((prev[j],prev[nxt],row[nxt],row[j]))
            prev=row
    mesh('Flight trousers',vs,fs,suit,True,sub=1,uv=uv,influences=ws)
trousers()
tube('Fly',[(0,-14.3,91),(2.7,-15.73,94),(2.73,-15.87,102),(2.77,-14.17,108)],.19,leather)
for s,_ in sidepairs:
    link('Pocket welt',(s*6.6,-14.4,106.7),(s*15.07,-11.61,97.89),.76,.53,leather)
    bolt(s*6.71,-14.76,106.46)
    box('Seat pocket',(s*9.51,10.48,99.19),(11.23,2.98,10.12),suit,.91,(0,0,s*-16))
    box('Fold',(s*9.51,11.47,102.16),(11.81,2.76,3.62),leather,.6,(0,0,s*-16))
if O:
    plate('Pelvic shield',[(-7,-16.6,107),(7,-16.6,107),(6.13,-16.6,97),(2,-16.6,90),
          (-2,-16.6,90),(-6.13,-16.6,97)],(0,5,0),ceramic,.69)
    for s,_ in sidepairs:bolt(s*4.8,-16.78,104.6,.56)
    box('Inset',(0,-16.82,98),(5.73,.56,1.08),graph)
for s,side in sidepairs:
    hip=V((s*10,-.35,96))
    knee=V((s*14.5,-4,53))
    boot=V((s*17,-1.22,9))
    bone('thigh'+side,hip,knee,'pelvis')
    bone('shin'+side,knee,boot,'thigh'+side)
    bone('foot'+side,boot,(s*17,-14,4),'shin'+side)
    bind='thigh'+side
    def leg(name,rows,col,fold=.04,k=.82,sub=1):
        result=[];ws=[]
        for z,w,d in rows:
            t=min(1,max(0,(z-53)/43))
            v=knee.lerp(hip,t) if z>=53 else boot.lerp(knee,(z-9)/44)
            result.append((v.x,v.y,z,w*bulk,d*bulk))
            ws.append(blend('shin'+side,'thigh'+side,(z-47)/12) if z<67 else blend('thigh'+side,'pelvis',(z-86)/14))
        loft(name,result,col,k,24,fold,sub,ws)
    for z in ([] if O else [77,87]):
        rows=[]
        for h,r in [(-1.58,.96),(-1.51,1), (1.51,1),(1.58,.96)]:
            row=[]
            for j in range(32):
                a=tau*j/32
                x=(11.35 if z==87 else 12.25)+(10.91 if z==87 else 10.75*bulk)*r*signpow(sin(a),.8)
                row.append((s*max(.56,x),-2.24-(13.12 if z==87 else 12.09*bulk)*r*signpow(cos(a),.79),z+h))
            rows.append(row)
        rings('Thigh strap',rows,strap,True,1)
        if not O:
            y=-15.42 if z==87 else -2.31-12.12*bulk
            box('Slide',(s*14.32,y,z),(4.54,1.18,4.04),steel,.35)
            box('Tape',(s*14.32,y-.62,z),(3.07,.42,2.31),strap)
            for x in (8.22,9,9.78):
                box('Topstitch',(s*x,y+.1,z+.79),(.45,.16,.12),sand,.04)
    tube('Inseam',[(s*20.5,-8.4,76),(s*20.85,-9.7,71),(s*21.17,-9.42,66),(s*20.44,-9.23,62)],
        .14,trim)
    box('Thigh pocket',(s*22.41,-5.2,76.9),(5.56,12.42,17.34),leather if O else suit,.88,(0,s*-7,s*-3))
    # Folded pocket gusset and two inset canvas panels.
    bind='thigh'+side
    box('Stowage',(s*19.5,-10.24,72.06),(7.86,4.71,13.42),suit,.94,(0,s*3,s*14))
    box('Gusset',(s*19.21,-12.44,74.17),(7.71,1.41,4.81),suit,.53,(0,s*4,s*14))
    for u in [17,21]:
        bolt(s*u,-13.44+(u-18)*.22,73.26,.34)
    box('Pocket trim',(s*23.87,-10.9,77),(2.52,1.13,10.93),strap,.33,(0,-s*6,0))
    bolt(s*23.84,-11.52,75.2,.55)
    box('Thigh flap',(s*22.17,-5,83.5),(7.12,13.46,5.77),ceramic if O else trim,.72)
    if O:
        for z in [76,86]:
            leg('Rear webbing',[(z-2,9.53,10.48),(z-1.55,10.16,11.43),(z+1.55,10.16,11.43),(z+1.9,9.53,10.51)],strap,.004,.77)
        plate('Thigh shield',[(s*x,-15,z) for x,z in [(5,91),(8,99),(19,95),(23,83),(23,67),(15,62),(7,67)]],(0,5,0),ceramic,.82)
        for i in range(2):
            plate('Warning band',[(s*x,-15.24,z+7*i) for x,z in [(7.28,66.96),(7.28,70.93),(22.51,78.33),(22.51,74.35)]],(0,.42,0),yellow,.06)
        box('Mount',(s*14,-15.63,91),(7,1.8,8.44),graph,.44)
        box('Latch',(s*14,-16.61,91),(4.32,1.12,6.41),steel,.44)
        bolt(s*14,-17.26,92,.67)
    bind='shin'+side
    if not H:
        leg('Knee wrap',[(49,7.71,8.17),(49.4,8.62,8.94),(55.8,8.62,9.06),(56.34,7.71,8.16)],strap,.01)
        plate('Patella guard',[(s*x,-14.52,z) for x,z in [(8.44,57.2),(11,61),(18.16,61.4),(21.2,56.9),
             (20.73,48.79),(17.25,45.5),(10,47.48)]],(0,5.16,0),ceramic,.69)
        leg('Pad liner',[(45,7.63,8.2),(47,8.46,9.5),(55,8.75,9.44),(59,8.38,9.2)],graph,.024,.7)
        box('Ridge',(s*14.88,-14.99,53.9),(8.52,1.87,10.1),light,.91,(0,s*-4,0))
        for z in [50.7,56.64]:bolt(s*18,-15.96,z)
        for j in range(3):box('Notch',(s*(11+j*1.1),-15.98,51.08),(.42,.3,1.72),steel,.08,(0,s*25,0))
    bind='shin'+side
    leg('Boot upper',[(6,5.86,6.72),(11,6.18,7),(19,6.14,6.88),(23,7.46,7.82),(26,7.72,8.48),
        (27,7.74,8.53),(27.6,6.91,7.43)],leather,.016,.67)
    leg('Boot rim',[(24,7.71,8.31),(24.6,8.04,8.72),(27,8.15,8.99),(27.6,7.51,8.11)],graph,.01,.7)
    if O:
        leg('Calf case',[(13,6.22,7.51),(22,7.63,8.21),(34,9.39,10.52),(42,9,9.3),(44,8.53,8.77)],graph,.01,.62)
        plate('Greave',[(s*x,-13.8,z) for x,z in [(7.24,43.62),(21,45.19),(24,36.77),(21.6,15.69),
              (13,14.6),(9.33,23.7)]],(0,6.12,0),ceramic,.88)
        for z in [21,38]:
            bolt(s*14,-13.95,z,.63)
            box('Vent',(s*17.77,-13.95,z),(3.14,.46,.57),graph)
        plate('Inlaid bevel',[(s*x,-14.08,z) for x,z in [(9.25,42),(11.32,26),(15,19),(15,32),(12,40)]],(0,.62,0),light,.1)
        for z in (25,26.3,27.6):
            box('Shin vent',(s*20.3,-13.94,z),(3.12,.5,.56),graph,.15,(0,-s*28,0))
        leg('Ankle',[(7,6.54,6.55),(8,7.44,7.48),(12.35,7.21,7.47),(13,6.84,6.81)],ceramic,.01,.64)
    else:
        for z in [11.9,15.81,19.74,23.66]:
            for k in [-1,1]:
                disk('Lace ring',(s*17+k*4,-10.35,z),.68,.63,gold)
                disk('Eyelet',(s*17+k*4,-10.71,z),.36,.13,ink)
                link('Stitch',(s*17+4.86*k,-9.21,z),(s*17+4.86*k,-9.21,z+2.57),.13,.14,sand)
    for z in [14,21]:
        if not O:
            box('Tongue',(s*17,-9,z),(8,2.84,6.5),graph,.44)
            for j in [-1,1]:
                link('Laces',(s*17-4.5,-10.66,z-1.74*j),(s*17+4.5,-10.66,z+1.74*j),.56,.48,shell if R else gold)
        disk('Cuff stud',(s*23.62,-3.1,z),1.3,1.34,gold,(s,0,0))
    bind='foot'+side
    def shoe(name,rows,col):
        loft(name,[(s*(17-(y+2)*.11),y,z,w,d) for z,y,w,d in rows],col,.56,24,0,1)
    shoe('Outsole',[(0,-6,6.81,12.7),(.42,-6.7,7.36,13.86),(2.91,-6.71,7.57,14.16),(4.1,-6.62,7.49,13.97)],black)
    shoe('Welt',[(3.2,-6.77,7.4,14.21),(3.82,-6.84,7.65,14.51),(4.83,-6.82,7.32,13.88)],steel)
    shoe('Boot',[(3.44,-6.76,7.18,13.91),(7,-6.71,7.31,13.82),(8.64,-6.26,7.12,12.84),(9,-3.21,6.51,9.66),(14,-1.55,6.13,6.61)],graph if not R else leather)
    box('Toe bumper',(s*18.7,-16.64,6.24),(13.82,8.81,5.36),ceramic if not R else graph,1.86,(0,0,s*6))
    for k in (-1,1):
        box('Heel brace',(s*17+6.23*k,.46,7.23),(2.1,10.6,6.42),ceramic if not R else strap,.81,(0,0,s*6))
        disk('Hinge',(s*17+7.44*k,-1,7.7),1.59,.86,gold if not O else graph,(k,0,0))
        disk('Socket',(s*17+7.96*k,-1,7.7),.61,.22,steel,(k,0,0),6)
        for j in range(2):
            box('Bumper tread',(s*18.79+k*(2+j*2.41),-20.91+s*k*.38,5.96),(.71,.74,3.28),steel,.22,(0,0,s*6))
    for j in range(5):
        box('Sole lug',(s*(18.63-.49*j),-18.58+5.33*j,1.2),(14.22,3.26,2.34),black,.43,(0,0,s*6))
if H:
    category='Coat tails'
    for s,side in sidepairs:
        bind='coat'+side
        bone(bind,(s*12,4,107),(s*28,11,40),'pelvis')
        rows=[]
        for i,(z,w,d) in enumerate([(111,20,15),(102,22,18),(88,24,18),(68,29,21),(39,35,22),(33,36,24)]):
            row=[]
            for j in range(26):
                t=.7+(pi-.73)*j/25
                l=i/5
                row.append((s*(w+2.37*l*sin(7*t))*sin(t),-1-d*cos(t)+l*l*14+1.4*l*cos(t*8),
                       z+(13*cos(t*2.8)+18*(1-j/25)**4)*l*l))
            row+=[(x*.98,y*.976,z+.15) for x,y,z in reversed(row)]
            rows.append(row)
        rings('Split tails',rows,shell,True,1)
        tube('Back piping',[row[20] for row in rows],.51,trim,8,1,1)
        tube('Hem',[row[0] for row in rows],.42,trim,6,1,1)

        tube('High visibility tape',[row[3] for row in rows[:-1]],.63,yellow,8,1,1)


category='Sleeves'
source_weights=defaultdict(dict)
for key,items in weights.items():
    for index,value in items:
        if index<13380:source_weights[index][key]=value
for s,side in sidepairs:
    shoulder=V((s*(22.32 if O else (18.2 if H else 20.12)),-1,144.31))
    elbow=shoulder+V((s*(10.3 if O else 9.32),1.31,-25.9))
    wrist=elbow+V((s*8.19,-10.7,-23.44))
    upper='upperarm'+side
    lower='forearm'+side
    palm='wrist'+side
    bone('clavicle'+side,(s*3,-1,146),shoulder,'chest')
    bone(upper,shoulder,elbow,'clavicle'+side)
    bone(lower,elbow,wrist,upper)
    bind=upper
    def arm(name,a,b,rows,m,fold=.01,power=.86):
        normal=(b-a).normalized()
        radial=normal.cross(V((0,1,0))).normalized()
        back=normal.cross(radial)
        rings_list=[]
        for i,(t,r) in enumerate(rows):
            row=[]
            for j in range(20):
                angle=tau*j/20
                radius=r*(1+fold*(sin(4*angle+i*1.68)+.34*cos(3*angle+i*.43)))
                row.append(a.lerp(b,t)+radius*(radial*signpow(cos(angle),power)+back*signpow(sin(angle),power)))
            rings_list.append(row)
        rings(name,rings_list,m,True,1)
    arm('Upper sleeve',shoulder,elbow,[(-.21,4),(-.17,7.9),(.1,8.17),(.32,7.62),(.47,8.06),
        (.61,6.47),(.73,7.74),(.86,6.23),(.93,6.38),(1.08,5.67)],suit if O else shell,.091)
    arm('Bicep strap',shoulder,elbow,[(.35,7.11),(.37,8.97),(.39,8.96),(.5,8.92),(.51,8.87),(.53,7.2)],strap)
    box('Rank',(s*(abs(shoulder.x)+4),-9.44,133),(5.73,2.64,4.15),steel,.44,(0,-s*20,0))
    for j in range(2):
        box('Bars',(s*(abs(shoulder.x)+3.66+j*1.66),-10.88,133),(1.1,.43,3.94),yellow,.06,(0,-s*20,0))
    if R or H:
        # Wing badge on the upper sleeve.
        for i in range(3):
            z=140.17+i*1.4
            link('Squadron badge',(s*(shoulder.x*s+2.8),-9.23,z),(s*(shoulder.x*s+6.2-i*.52),-8.29,z+1.99),
                 .77,.47,light if R else graph)
        tube('Cuff seam',[shoulder.lerp(elbow,.56)+V((s*2.3,-6.48,0)),
            shoulder.lerp(elbow,.71)+V((s*1.66,-7.38,0)),shoulder.lerp(elbow,.95)+V((s*2,-6.01,0))],.19,trim)
    if not O:
        for j in range(2):
            box('Fastener',(s*(abs(shoulder.x)+.48+j*2.31),-9.62,132.74),(1.38,1.55,3.69),graph,.31,(0,-s*19,0))
    if O:
        box('Pauldron',shoulder+V((s*1,-.5,.5)),(19,23.94,17.83),ceramic,3.86,(0,-s*17,0))
        box('Inset',shoulder+V((s*2,-12.4,.04)),(12.81,2.94,12.2),light,1.33,(0,-s*17,0))
        for dx in [-1,1]:bolt(shoulder.x+s*2+dx*4,-15,144.7,.58)
        for i in range(3):
            box('Cooling port',shoulder+V((s*(.32+1.75*i),-14,-1.04+.46*i)),(.8,.52,4),
                 graph,.15,(0,-s*17,0))
        disk('Actuator',shoulder+V((s*10,0,0)),5.76,2.13,graph,(s,0,0))
        disk('Decal',shoulder+V((s*11.25,0,0)),3.47,.46,yellow,(s,0,0))
    bind=lower
    if O:
        arm('Elbow',elbow,wrist,[(-.19,5.23),(-.09,6.21),(.17,6.32),(.98,4.43)],suit)
        arm('Vambrace',elbow,wrist,[(.03,6.2),(.06,7.55),(.27,8.7),(.47,7.77),(.81,5.82),(.89,6.52)],ceramic,.016,.64)
        for i in range(3):
            box('Wrist stripe',elbow.lerp(wrist,.49)+V((s*(-1.41+1.91*i),-7.41,2.98)),
                (1.53,1.08,6.66),yellow,.22,(-24,s*22,0))
        for t in [.26,.71]:
            r=8.98 if t<.5 else 7.13
            arm('Hardpoint',elbow,wrist,[(t-.07,r-.74),(t-.055,r),(t+.06,r),(t+.08,r-.88)],graph,.004,.64)
    else:
        arm('Folded sleeve',elbow,wrist,[(-.23,6.1),(-.13,7.51),(-.03,6.43),(.03,8.05),(.14,7.51),
              (.23,8.13),(.25,5.16),(.25,4.6)],shell,.096)
        arm('Turned lining',elbow,wrist,[(.14,7.06),(.16,8.1),(.24,8.14),(.27,7.45),(.28,5.66)],trim,.056)
    arm('Wrist',elbow,wrist,[(.79,3.7),(.81,4.66),(.91,4.55),(.95,4.92),(1.05,4.43),(1.08,3.61)],strap,.012,.73)
    arm('Wrist ring',elbow,wrist,[(.88,4.27),(.9,4.92),(.96,5.17),(.98,4.45)],graph,.006,.7)
    box('Wrist module',wrist+V((-s*.81,-3.12,2.54)),(6.66,3.6,4.47),graph,.61,(24,-s*19,0))
    for i in range(3 if O else 1):
        box('Pulse',wrist+V((s*(-1.12+i*1.73),-5.12,2.66)),(1 if O else 2.8,.61,2.38),yellow,.16,(24,-s*19,0))
    # Transfer MakeHuman weights in a new, relaxed forearm orientation.
    orig=V(joints['lowerarm01'+side][0])
    tip=V(joints[palm][0])
    rotation=(tip-orig).rotation_difference(wrist-elbow).to_matrix()
    def move(p):return wrist+rotation@(V(p)-tip)
    selected={i for i,(x,y,z) in enumerate(verts[:13380]) if s*x>30 and
              (V((x,y,z))-orig).dot((tip-orig).normalized())>(19 if O else 1)}
    hand=verts[:13380].copy()
    for i in selected:hand[i]=move(hand[i])
    valid={palm}
    for k,(a,b) in joints.items():
        if k.endswith(side) and k.startswith(('wrist','finger','metacarpal')):
            valid.add(k)
            bone(k,move(a),move(b),lower if k==palm else skel['bones'][k]['parent'])
    def hand_weight(i):
        result=defaultdict(float)
        for k,t in source_weights[i].items():result[k if k in valid else lower]+=t
        if not result:return {lower:1}
        return {k:v/sum(result.values()) for k,v in result.items()}
    def glove(f):
        center=V(verts[f].mean(0))
        if (center-tip).dot((tip-orig).normalized())<-.31:return skin if not O else strap
        influence=max(hand_weight(f[0]),key=hand_weight(f[0]).get)
        if influence.startswith('finger'):
            if '-3' in influence:return skin if R else (yellow if H else black)
            if '-2' in influence:return skin if R else graph
        return strap
    category='Gloves'
    surface('Glove and fingers',hand,selected,glove,hand_weight)
    for finger in range(2,6):
        bind=f'finger{finger}-1'+side
        a,b,_=bones[bind]
        normal=rotation@V((.84*s,.13,.54))
        pad=a.lerp(b,.24)+normal*.79
        box('Knuckle',pad,(1.66,1.47,2.36),ceramic if O else (yellow if H else leather),.39,matrix=axis(a,b))
    category='Sleeves'


# Three common pack mounts. Housings and articulated blades differ by pilot.
bind='chest'
category='Pack'
box('Spine rail',(0,13,132),(20,11.83,34),graph,2.32)
box('Power core',(0,19.15,132),(14.8,5.22,30.91),leather,1.79)
box('Spine fairing',(0,21.32,134),(11.21,3.23,26.78),ceramic,1.48)
box('Heat sink',(0,23,135),(6.6,1.76,18.65),graph,.59)
for z in range(128,143,3):
    box('Louvre',(0,24,z),(5.9,1.73,1.08),steel,.26,(-19,0,0))
box('Charge',(0,23.36,123),(3.4,.91,3.71),yellow,.31)
hinges={}
for s,side in sidepairs:
    bind='chest'
    box('Mount',(s*12.41,15.29,138.52),(11.63,12.66,22.16),graph,2.02,(0,s*10,0))
    link('Stay',(s*7,16,120),(s*20,20,144),5,5,steel)
    tube('Cable',[(s*7,19,121),(s*13,24,125),(s*15,21,132),(s*18,19,138)],.99,black,10,1,1)
    for i in range(3):
        center=V((s*(16+4*i),19.7+4.32*i,143-2.57*i))
        name='wing'+str(i)+side
        bone(name,center,center+V((0,0,-12)),'chest')
        bind='chest'
        link('Strut',(s*11,15,140),center,4,5,graph,.38)
        disk('Hub',center,5.32,5.34,graph,(0,1,0))
        bind=name
        angle=([17,24,31] if R else ([9,11,15] if H else [5,9,16]))[i]
        deployed=([112,90,66] if R else ([113,100,87] if H else [104,86,69]))[i]
        hinges[name]=-s*(deployed-angle)
        sweep=rot((0,-s*angle,0))
        def local(u,v,y=0):
            return center+sweep@V((s*u,y,-v))
        def wingplate(label,outline,y,d,col,b=.34):
            plate(label,[local(x,z,y) for x,z in outline],(0,d,0),col,b)
        length=([61,54,44] if R else ([51,46,38] if H else [63,55,43]))[i]
        w=(8.42 if O else 5.57 if R else 4.06)-.21*i
        tip=w*.88 if O else w*1.33
        shape=[(-w*.73,-5),(-w,-1),(-w,22),(-w*.78,length-(4 if O else 18)),
            (tip,length),(w*1.03,length-3 if O else length-14),(w,3),(w*.6,-5)]
        wingplate('Blade frame',shape,-1.64,3.28,graph)
        for sign in (-1,1):
            def skinplate(label,outline,h,col):
                wingplate(label,outline,sign*h,.51*sign,col,.15)
            skinplate('Ceramic shield',[(-w*.65,-4),(-w*.88,1),(-w*.82,18),
                (-w*.66,length-(6 if O else 20)),(tip*.93,length-1.8),
                (w*.92,length-(5 if O else 15)),(w*.89,4),(w*.49,-4)],1.66,ceramic)
            skinplate('Blade root',[(-w*.66,1),(-w*.67,13),(w*.75,20),(w*.8,4),(.39*w,-4),(-.55*w,-4)],2.19,light)
            skinplate('Channel',[(-w*.7,14),(w*.85,21),(w*.85,23),(-w*.68,16)],2.24,graph)
            if O:
                for h in ([22,31] if i<2 else [22]):
                    skinplate('Hazard',[(-w*.63,h),(-w*.63,h+5.1),(w*.82,h+12.1),(w*.82,h+7)],2.24,yellow)
            else:
                skinplate('Flash',[(-w*.75,18),(.88*w,25),(.89*w,29),(.27*w,26),
                    (tip*.78,length-6),(-.39*w,24),(-.73*w,23)],2.26,shell if R else graph)
                skinplate('Trim',[(.52*w,6),(.81*w,7),(.81*w,17),(.51*w,16)],2.73,yellow if H else strap)
            for u,v in [(-.54*w,11),(.55*w,18),(.51*w,29)]:
                disk('Blade screw',local(u,v,sign*2.68),.39,.16,graph)
            disk('Bearing',local(0,0,sign*2.63),3.45,.8,graph)
            disk('Spindle',local(0,0,sign*3.13),2.3,.42,steel,n=8)
            disk('Socket',local(0,0,sign*3.36),1.38,.26,yellow,n=6)


def character_pose(rig):
    # Change the arm directions in character space and curl each finger toward its palm.
    def rotate(name,matrix):
        pb=rig.pose.bones[name]
        rest=pb.bone.matrix_local.to_3x3()
        pb.rotation_quaternion=(rest.inverted()@matrix@rest).to_quaternion()
    def point_bone(name,axis):
        src=bones[name][1]-bones[name][0]
        return src.rotation_difference(V(axis)).to_matrix()
    rotate('head',rot((-6 if O else -3,3 if R else 0,10 if H else 15)))
    for s,side in sidepairs:
        if H and s==1:
            upper_dir=(6,-19,-17)
            lower_dir=(-11,-8,24)
        elif R:
            upper_dir=(s*13,-9,-22)
            lower_dir=(s*20,-17,-11)
        elif O:
            upper_dir=(s*12,-2,-23)
            lower_dir=(s*3,-12,-25)
        else:
            upper_dir=(s*7,1,-28)
            lower_dir=(s*5,-14,-23)
        a=point_bone('upperarm'+side,upper_dir)
        rotate('upperarm'+side,a)
        b=point_bone('forearm'+side,lower_dir)
        rotate('forearm'+side,a.inverted()@b)
        across=(bones['finger5-1'+side][0]-bones['finger2-1'+side][0]).normalized()
        along=(bones['finger3-1'+side][0]-bones['wrist'+side][0]).normalized()
        curl=across if across.cross(along).x*s<0 else -across
        if H and s==1:
            rotate('wrist'+side,along.rotation_difference(b.inverted()@V((-.18,-.12,.95))).to_matrix())
        if R:
            # Roll the palms open at the wrist.
            rotate('wrist'+side,Matrix.Rotation(radians(-92*s),3,along))
        if O:
            rotate('finger1-1'+side,Matrix.Rotation(radians(21*s),3,'Z'))
        for d in range(2,6):
            amount=(.045 if R else (.28 if H else .82))
            for seg,angle in enumerate([51,67,39]):
                f=radians((angle+3*(d-2))*amount)
                rotate(f'finger{d}-{seg+1}'+side,Matrix.Rotation(f,3,curl))
    if 'pose_pilot' in globals():
        pose_pilot(globals(),rotate,point_bone)


def rig_model():
    # Preserve seam and finger weights through modifier evaluation.
    bpy.ops.object.select_all(action='DESELECT')
    for obj,_ in parts:obj.select_set(True)
    bpy.context.view_layer.objects.active=parts[0][0]
    bpy.ops.object.convert(target='MESH')
    meshes=[]
    for label in dict.fromkeys(label for _,label in parts):
        objects=[obj for obj,tag in parts if tag==label]
        bpy.ops.object.select_all(action='DESELECT')
        for obj in objects:obj.select_set(True)
        obj=objects[0]
        bpy.context.view_layer.objects.active=obj
        if len(objects)>1:bpy.ops.object.join()
        obj.name=label
        obj.data.name=label
        # Normalize interpolated weights after smoothing and limit to four bones.
        bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
        bpy.ops.object.vertex_group_normalize_all(lock_active=False)
        assert all(g.name in bones for g in obj.vertex_groups)
        assert all(len(v.groups)>0 for v in obj.data.vertices),label
        meshes.append(obj)
    arm=bpy.data.armatures.new('Flight skeleton')
    rig=bpy.data.objects.new(pilot.title(),arm)
    scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.object.mode_set(mode='EDIT')
    for name,(a,b,_) in bones.items():
        joint=arm.edit_bones.new(name)
        joint.head=a*unit
        joint.tail=b*unit
    for name,(_,_,parent) in bones.items():
        if parent:arm.edit_bones[name].parent=arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    arm.display_type='STICK'
    for obj in meshes:
        obj.parent=rig
        obj.modifiers.new('Flight skeleton','ARMATURE').object=rig
    scene.render.fps=24
    scene.frame_start=0
    scene.frame_end=24
    for name,degrees in hinges.items():
        pose=rig.pose.bones[name]
        spin=pose.bone.matrix_local.to_3x3().inverted()@V((0,1,0))
        for frame,mult in [(0,0),(4,0),(6,.07),(8,.45),(10,.81),(12,1.027),(14,1),(24,1)]:
            pose.rotation_quaternion=Matrix.Rotation(radians(degrees*mult),3,spin).to_quaternion()
            pose.keyframe_insert(data_path='rotation_quaternion',frame=frame)
    action=rig.animation_data.action
    action.name='Deploy wings'
    for curve in action.layers[0].strips[0].channelbags[0].fcurves:
        for point in curve.keyframe_points:point.interpolation='CONSTANT'
    scene.frame_set(0)
    action.use_fake_user=True
    rig.animation_data.action=None
    for pb in rig.pose.bones:pb.matrix_basis=Matrix.Identity(4)
    character_pose(rig)
    for pb in rig.pose.bones:
        if pb.rotation_quaternion.angle>.0001:
            for frame in [0,24]:
                pb.keyframe_insert(data_path='rotation_quaternion',frame=frame)
    ready=rig.animation_data.action
    ready.name='Portrait'
    ready.use_fake_user=True
    rig.animation_data.action=action
    for pb in rig.pose.bones:pb.matrix_basis=Matrix.Identity(4)
    scene.frame_set(0)
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [rig,*meshes]:obj.select_set(True)
    return rig
if 'dress_pilot' in globals():
    dress_pilot(globals())
rig=rig_model()


def aim(obj,target):
    obj.rotation_euler=(V(target)-obj.location).to_track_quat('-Z','Y').to_euler()
def lightbox(name,pos,energy,width,color):
    light=bpy.data.lights.new(name,'AREA')
    light.energy=energy
    light.shape='DISK'
    light.size=width
    light.color=color
    o=bpy.data.objects.new(name,light)
    scene.collection.objects.link(o)
    o.location=pos
    aim(o,(0,0,1.35))

def studio():
    scene.render.engine='CYCLES'
    scene.cycles.samples=5 if 'draft' in args else 16
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=3
    scene.world=bpy.data.worlds.new('Slate')
    scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.38,.4,.52,1)
    scene.view_settings.look='AgX - Medium High Contrast'
    lightbox('Key',(-2.2,-2.2,3.75),172,1.8,(1,.78,.62))
    lightbox('Fill',(2,-2,1.9),75,2,(.76,.85,1))
    lightbox('Edge',(1,1.2,2.65),243,1.5,(1,.91,.81))
    lightbox('Cool edge',(-2,1,1.52),102,1.2,(.56,.74,1))
    camera=bpy.data.cameras.new('Studio')
    scene.camera=bpy.data.objects.new('Studio',camera)
    scene.collection.objects.link(scene.camera)
    camera.type='ORTHO'
    return camera

def frame(angle=12,scale=2.14,high=.98):
    scene.camera.location=(4*sin(radians(angle)),-4*cos(radians(angle)),high+.16)
    scene.camera.data.ortho_scale=scale
    aim(scene.camera,(0,0,high))
def render(file,w,h):
    scene.render.resolution_x=w
    scene.render.resolution_y=h
    scene.render.resolution_percentage=100
    scene.render.filepath=str(file)
    bpy.ops.render.render(write_still=True)



if __name__ == '__main__':
    camera=studio()
    scene.frame_set(0)
    frame(15)
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_perspective='CAMERA'
            area.spaces.active.overlay.show_overlays=False
            area.spaces.active.shading.color_type='MATERIAL'
    scene.render.resolution_x=1080
    scene.render.resolution_y=1600
    scene.render.resolution_percentage=100
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(out/'flight-01.blend'))
    bpy.ops.export_scene.gltf(filepath=str(out/'flight-01.glb'),use_selection=True,export_animations=True,
        export_animation_mode='ACTIONS',export_force_sampling=False,export_skins=True,export_all_influences=False)
    if 'export' not in args:
        render(out/'flight-01.png',900,1320)
        frame(-14,.495 if H else .437,1.698*size)
        if H:camera.shift_x=-.098
        render(out/'portrait-01.png',660,660)
        camera.shift_x=0
        frame(90)
        render(out/'profile-01.png',650,1024)
        frame(180)
        render(out/'rear-01.png',650,1024)
        scene.frame_set(18)
        frame(180,2.3)
        render(out/'wings-01.png',1152,1000)
