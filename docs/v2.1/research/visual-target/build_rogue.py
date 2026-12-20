"""Build Rogue's first-person pose in a fresh background Blender session."""
import bpy as b
from mathutils import Vector, Matrix
from math import sin, cos, tau, radians, pi
from pathlib import Path
import sys
from random import Random

rng = Random(21)

assert b.app.background and not b.data.filepath, "Run in a fresh background session"
b.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parent / 'archive' / 'rogue'
scene = b.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 5 if 'draft' in sys.argv else 24
scene.cycles.max_bounces = 4
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 1600,900
scene.render.resolution_percentage = 55 if 'draft' in sys.argv else 100
scene.world = b.data.worlds.new('Sky')

scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.17,.26,.41,1)
scene.view_settings.look='AgX - Medium High Contrast'

def mat(name,hexval,metal=0,rough=.46,cloth=None):
    m=b.data.materials.new(name)
    p=m.node_tree.nodes['Principled BSDF']
    color=tuple((int(hexval[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
    m.diffuse_color=color
    p.inputs['Base Color'].default_value=color
    p.inputs['Metallic'].default_value=metal
    p.inputs['Roughness'].default_value=rough
    if cloth:
        # Retain tangent-space normals and roughness across the glTF boundary.
        nodes, links=m.node_tree.nodes, m.node_tree.links
        def sample(kind,y):
            tex=nodes.new('ShaderNodeTexImage')
            tex.location=(-890,y)
            source=out.parents[3]/'characters'/'rogue'/'materials'/f'{cloth}_{kind}_1k.jpg'
            image=b.data.images.load(str(source),check_existing=True)
            image.colorspace_settings.name='Non-Color'
            if not image.packed_file:
                image.pack()
            tex.image=image
            return tex.outputs['Color']
        normal=nodes.new('ShaderNodeNormalMap')
        normal.location=(-450,-340)
        normal.inputs['Strength'].default_value=.74 if cloth=='brown_leather' else .58
        links.new(sample('nor_gl',-340),normal.inputs['Color'])
        links.new(normal.outputs['Normal'],p.inputs['Normal'])
        roughness=sample('rough',80)
        links.new(roughness,p.inputs['Roughness'])
        # Grain modulates the local dye while retaining Rogue's palette.
        mix=nodes.new('ShaderNodeMix')
        mix.data_type='RGBA'
        mix.location=(-420,140)
        mix.blend_type='MULTIPLY'
        mix.inputs[0].default_value=1
        mix.inputs[7].default_value=color
        links.new(roughness,mix.inputs[6])
        links.new(mix.outputs[2],p.inputs['Base Color'])
    return m

skin=mat('Sun tan','ca7e51',0,.49)
nail=mat('Nail','db977c',0,.37)
crease=mat('Creases','955739')
hide=mat('Graphite leather','39333a',cloth='brown_leather')
edge=mat('Binding','161621',0,.45)
pad=mat('Padded leather','52454a',cloth='brown_leather')
red=mat('Brick twill','94241c',cloth='denim_fabric_04')
scarlet=mat('Rolled hem','bf3926',cloth='denim_fabric_04')
ivory=mat('Warm enamel','e5d8bc',.32,.32)
gold=mat('Machined brass','e6a43a',.81,.25)
high=mat('Polished rim','ffd579',.75,.21)
dark=mat('Blued steel','353442',.7,.32)
steel=mat('Titanium','827a76',.74,.31)
ink=mat('Recess','100f17',.25,.5)
thread=mat('Saddle stitch','b58b58')
wear=mat('Scuffed coating','766353',.42,.52)
patina=mat('Recessed brass','865021',.67,.36)
wood=mat('Walnut','66301d')
def group(name,pos=(0,0,0),parent=None):
    o=b.data.objects.new(name,None)
    scene.collection.objects.link(o)
    o.empty_display_size=.5
    o.parent=parent
    o.location=pos
    return o
root=group('Rogue | centimetres')
root.scale=(.01,)*3
def finish(o,name,m,pos,rot=(0,0,0),bevel=0):
    o.name=name
    o.parent=part
    o.location=pos
    o.rotation_euler=rot
    o.data.materials.append(m)
    if bevel:
        mod=o.modifiers.new('Edge radius','BEVEL')
        mod.width=bevel
        mod.segments=1 if bevel<.07 else (2 if bevel<.19 else 3)
        mod.harden_normals=True
        o.modifiers.new('Face normals','WEIGHTED_NORMAL')
    return o
def box(name,p,d,m,r=.08,rot=(0,0,0)):
    b.ops.mesh.primitive_cube_add(size=1)
    o=b.context.object
    for v in o.data.vertices:
        v.co=Vector(a*c for a,c in zip(v.co,d))
    return finish(o,name,m,p,rot,r)
Y=(pi/2,0,0)
X=(0,pi/2,0)
def cyl(name,p,r,h,m,rot=Y,n=24,bevel=.035):
    b.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=h)
    return finish(b.context.object,name,m,p,rot,bevel)
def ball(name,p,d,m,rot=(0,0,0)):
    b.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10)
    o=b.context.object
    o.scale=d
    if m==nail:
        # A shallow curved plate with rounded corners seated in the fingertip.
        for vert in o.data.vertices:
            vert.co=Vector((1 if a>=0 else -1)*abs(a)**.65 for a in vert.co)
    for f in o.data.polygons:f.use_smooth=True
    return finish(o,name,m,p,rot)
def path(name,pts,r,m,loop=False):
    c=b.data.curves.new(name,'CURVE')
    c.dimensions='3D'
    c.bevel_depth=r
    c.bevel_resolution=1
    c.use_fill_caps=True
    s=c.splines.new('POLY')
    s.points.add(len(pts)-1)
    for v,p in zip(s.points,pts):v.co=(*p,1)
    s.use_cyclic_u=loop
    o=b.data.objects.new(name,c)
    scene.collection.objects.link(o)
    return finish(o,name,m,(0,0,0))
def tube(name,rows,m,steps=12,angular=1,fold=0):
    vs=[]; fs=[]; last=None
    for i,row in enumerate(rows):
        p=Vector(row[:3])
        axis=(Vector(rows[min(len(rows)-1,i+1)][:3])-Vector(rows[max(0,i-1)][:3])).normalized()
        if m in (red,scarlet):
            # Hold the cross-section axis through folds that double back.
            axis=(Vector(rows[-1][:3])-Vector(rows[0][:3])).normalized()
        if last is None:last=Vector((0,1,0)) if abs(axis.y)<.93 else Vector((1,0,0))
        side=axis.cross(last).normalized()
        last=side.cross(axis)
        for j in range(steps):
            t=tau*j/steps
            def profile(u):
                return (1 if u>=0 else -1)*abs(u)**angular
            radius=1+fold*(.54*cos(5*t+i*.91)+.32*cos(3*t-i*.58)+.26*sin(9*t+i*.3))
            vs.append(p+radius*(last*(row[3]*profile(cos(t)))+side*(row[-1]*profile(sin(t))))
                      +axis*(fold*row[3]*sin(3*t+i*.12)))
            a=i*steps+j; d=i*steps+(j+1)%steps
            if i:fs.append((a-steps,d-steps,d,a))
    fs.extend([tuple(reversed(range(steps))),tuple(range(len(vs)-steps,len(vs)))])
    mesh=b.data.meshes.new(name)
    mesh.from_pydata(vs,[],fs)
    # Arc length around the tube and along the centreline, in centimetres.
    uv=mesh.uv_layers.new(name='UVMap')
    scale=19 if m in (red,scarlet) else 25
    width=tau*sum(row[3] for row in rows)/len(rows)/scale
    v=0
    for i in range(1,len(rows)):
        dv=(Vector(rows[i][:3])-Vector(rows[i-1][:3])).length/scale
        for j in range(steps):
            face=mesh.polygons[(i-1)*steps+j]
            for idx,(du,d) in zip(face.loop_indices,((0,0),(1,0),(1,1),(0,1))):
                uv.data[idx].uv=((j+du)*width/steps, v+dv*d)
        v+=dv
    for face in mesh.polygons[-2:]:
        for idx in face.loop_indices:
            pt=mesh.vertices[mesh.loops[idx].vertex_index].co
            uv.data[idx].uv=(pt.x/scale,pt.z/scale)
    o=b.data.objects.new(name,mesh)
    scene.collection.objects.link(o)
    for f in mesh.polygons:f.use_smooth=True
    o.modifiers.new('Soft forms','SUBSURF').levels=1
    o.modifiers[-1].render_levels=1
    return finish(o,name,m,(0,0,0))

part=gun=group('Revolver',(13.4,-2,-.5),root)
gun.rotation_euler=(.155,-.06,.47)
box('Spine',(0,6,3.85),(3.1,12.6,3.3),dark,.4)
box('Top strap',(0,6.2,6.05),(3.25,12.8,.86),ivory,.17)
box('Rail',(0,12.7,6.56),(1.35,21,.25),dark)
box('Barrel jacket',(0,17.6,4.85),(3.46,12.8,3.05),ivory,.48)
box('Barrel collar',(0,11.06,4.78),(3.98,1.56,3.5),dark,.37)
box('Retaining band',(0,11.5,4.78),(4.06,.56,3.6),ivory,.21)
box('Muzzle band',(0,23.64,4.85),(3.64,1.04,3.13),steel,.28)
box('Rib',(0,17.4,6.55),(1.85,11.4,.47),dark,.14)
for y in (4.1,7.7,12.5,16.8,21.2):
    box('Rail cut',(0,y,6.7),(1.53,.14,.11),ink,.03)
for side in (-1,1):
    box('Shroud recess',(side*1.73,17.45,4.83),(.1,10.36,1.47),dark,.05)
    box('Shroud flat',(side*1.79,17.5,4.94),(.12,9.65,.94),steel,.055)
    for y in (12.23,22.64):
        cyl('Tension screw',(side*1.795,y,5.37),.17,.09,ink,X,8)
    for y in (12.1,15.8,19.6,22.9):
        box('Panel joint',(side*1.69,y,5.97),(.12,.09,.59),wear,.034)
    for i in range(33):
        y=rng.uniform(12,23)
        z=rng.choice([3.82,5.91])+rng.uniform(-.12,.12)
        box('Enamel chip',(side*1.727,y,z),(.023,rng.uniform(.045,.37),rng.uniform(.028,.12)),
            rng.choice([wear,dark,steel]),.008,(rng.uniform(-.44,.44),0,0))
cyl('Barrel',(0,18,4.95),1.04,13.25,dark)
cyl('Crown',(0,24.55,4.95),.86,.35,gold)
box('Underlug',(0,17,3.15),(2.42,12.5,1.15),steel,.23)
for s in [-1,1]:
    box('Inlay',(s*1.75,17.7,3.99),(.09,11,.2),gold)
    for i in range(4):box('Vent',(s*1.86,19+i,4.94),(.12,.56,.38),ink,.05,(-.25,0,0))
    box('Rear notch',(s*.76,1.25,6.8),(.92,1.18,.8),dark)
    box('Sight dot',(s*.69,.65,6.87),(.25,.06,.23),high)
box('Blade',(0,23,6.99),(.45,1.35,.85),gold,.06)
box('Breech',(0,.22,3.5),(3.92,3,5.2),ivory,.52)
box('Tang',(0,-1.21,3.2),(2.6,.43,4.2),steel,.18)
box('Grip',(0,-1,-4.3),(3.7,4.3,10),wood,.82,(.27,0,0))
box('Backstrap',(0,-2.1,-.32),(3.5,2.5,3.3),dark,.53,(.24,0,0))
box('Collar',(0,-1.87,.52),(3.7,2.77,.51),gold,.18,(.24,0,0))
for i in range(5):
    box('Grip groove',(-1.85,-1.69-i*.13,-4.21-i*.53),(.14,1.9,.14),dark,.05,(.2,0,0))
box('Heel',(0,-2.25,-9.15),(3.95,4.5,.73),dark,.21,(.27,0,0))
box('Heel trim',(0,-2.39,-9.51),(3.79,4.32,.21),gold,.08,(.27,0,0))
for s in [-1,1]:
    box('Grip slab',(s*1.84,-1.45,-5.81),(.31,3.71,6.46),dark,.15,(.27,0,0))
    box('Grip inset',(s*2,-1.47,-5.8),(.09,3.11,5.7),wood,.04,(.27,0,0))
    for i in range(9):
        box('Grip check',(s*2.06,-2.64+i*.125,-7.78+i*.44),(.08,1.8,.09),wear,.032,(.66,0,0))
    cyl('Grip medallion',(s*2.1,-2.58,-7.83),.45,.15,gold,X,12)
    cyl('Grip fastener',(s*2.19,-2.58,-7.83),.23,.04,dark,X,6)
path('Trigger bow',[(0,1,-3),(0,4,-2.8),(0,5,-1.7),(0,5,1.8)],.27,dark)
path('Trigger',[(0,2,1),(0,2,-.8),(0,2.6,-1.5)],.26,gold)
part=group('Hammer',(0,-1.45,4.8),gun)
box('Hammer shank',(0,-.36,.65),(1,.98,2.6),dark,.15,(.44,0,0))
box('Spur',(0,-1.43,1.72),(1.3,1.88,.48),gold,.12,(-.28,0,0))
for i in range(5):box('Checkering',(0,-2+i*.26,2.12-i*.07),(1.14,.09,.07),dark,.02)
part=group('Cylinder',(0,6.15,3.52),gun)
cyl('Drum',(0,0,0),2.56,6.4,steel)
for y in (-2.7,-2.48,2.48,2.7):
    cyl('Cylinder score',(0,y,0),2.58,.085,dark)
for y in [-3.13,3.13]:
    cyl('Rim',(0,y,0),2.63,.27,gold)
for i in range(6):
    t=i*tau/6
    box('Flute',(2.53*sin(t),.3,2.53*cos(t)),(1.13,4.48,.2),dark,.095,(0,t,0))
    box('Flute floor',(2.63*sin(t),.36,2.63*cos(t)),(.85,4.06,.07),steel,.034,(0,t,0))
    box('Index cut',(2.56*sin(t+.28),-1.83,2.56*cos(t+.28)),(.43,.7,.15),ink,.07,(0,t+.28,0))
    cyl('Chamber',(1.8*sin(t),-3.26,1.8*cos(t)),.57,.17,ink)
    cyl('Cartridge',(1.8*sin(t),-3.4,1.8*cos(t)),.44,.16,gold)
part=gun
for s in [-1,1]:
    box('Side plate',(s*1.98,.1,2.4),(.32,4,3.8),ivory,.15)
    for y,z in [(-1,3.5),(1.3,1.4)]:
        cyl('Pin',(s*2.16,y,z),.3,.18,steel,X,8)
    path('Lightning',[(s*2.18,-1.5,1.88),(s*2.18,0,3),(s*2.18,.1,2.28),(s*2.18,1.7,3.48)],.13,gold)
    for i in range(18):
        y=rng.uniform(-1.56,1.71)
        z=rng.choice([.74,4.01])+rng.uniform(-.08,.14)
        box('Nick',(s*2.145,y,z),(.022,rng.uniform(.06,.22),.06),wear,.01,(rng.uniform(-1,1),0,0))
    for y,z in [(-1,3.5),(1.3,1.4)]:
        cyl('Pin recess',(s*2.26,y,z),.14,.04,ink,X,6)
    cyl('Hinge',(s*2.12,1.22,3.56),.45,.19,dark,X)
    cyl('Brass ring',(s*2.22,1.22,3.56),.31,.08,gold,X)
    cyl('Hex',(s*2.29,1.22,3.56),.18,.08,ink,X,6)
for z in [1.95,2.56]:path('Chevron',[(-.83,-1.47,z),(0,-1.47,z+.5),(.83,-1.47,z)],.14,gold)

def sleeve(s,x,y,z):
    def at(d,r):
        lift=max(0,d-4)*.31
        return (x+s*d*.66,y-d*.68,z-d*.34+lift,r,r*1.13)
    tube('Forearm',[at(d,r) for d,r in [(0,2.67),(3,2.7),(5,2.78),(8,3.2),(10,3.65),(16,4.21)]],
         skin,16,.84,.043)
    tube('Jacket',[at(d,r) for d,r in [(8.8,4),(9,5.42),(10,5.1),(12,6.58),(13,5.35),
         (15,6.86),(17,6.09),(22,7.6),(31,7)]],red,36,.83,.195)
    tube('Roll',[at(d,r) for d,r in [(9.2,3.3),(7.86,3.66),(7.4,4.43),(7.33,5.29),(7.55,5.52),
         (8,5.54),(9.6,5.98),(10.9,5.75),(11.2,5.33),(11.5,5)]],scarlet,36,.76,.117)
    tube('Fold',[at(d,r) for d,r in [(9.8,5.6),(10.88,6.49),(11.14,6.84),
         (11.73,6.8),(12.64,6.37),(12.67,5.09)]],red,36,.74,.15)
    tube('Glove cuff',[at(d,r) for d,r in [(-1,3.1),(0,3.48),(3,3.24),(4,3.6),(4.5,2.85)]],hide,20,.79)
    tube('Strap',[at(d,r) for d,r in [(.68,3.28),(.73,3.74),(1,3.82),(3.14,3.83),(3.45,3.73),(3.51,3.31)]],pad,20,.8)
    for d in [.11,3.58]:
        tube('Leather piping',[at(d,3.36),at(d+.09,3.73),at(d+.24,3.73),at(d+.35,3.41)],edge,20,.8)
    # Buckle and rivets sit in the local plane of the strap.
    origin=Vector((x,y,z))
    along=Vector((s*.66,-.68,-.34)).normalized()
    outward=Vector((-.14*s,-.85,.82))
    normal=(outward-along*along.dot(outward)).normalized()
    cross=normal.cross(along)
    pivot=origin+2.02*along+3.89*normal
    basis=Matrix((along,cross,normal)).transposed()
    def plate(name,a,c,n,width,height,depth,m):
        o=box(name,pivot+basis@Vector((a,c,n)),(width,height,depth),m,.072,basis.to_euler())
        return o
    plate('Keeper',0,0,0,2.76,3.94,.52,edge)
    plate('Buckle',0,0,.25,2.46,3.48,.35,steel)
    plate('Webbing',0,0,.43,1.92,2.54,.25,hide)
    plate('Gold tab',.02,0,.57,1.52,1.02,.13,gold)
    for k in (-1,1):
        cyl('Rivet',pivot+basis@Vector((0,k*1.52,.46)),.143,.08,ink,basis.to_euler(),8)
        for i in range(4):
            c=k*(2.25+i*.29)
            plate('Waxed thread',.9,c,-.126*c*c,.06,.19,.088,thread)

def finger_nail(x,y,z,size,angle):
    ball('Fingernail',(x,y+.07,z),(.53*size,.16,.48*size),nail,(0,angle,.1))
    # Fold at the last joint.
    path('Crease',[(x+.96*size,y+.21,z+.31*size),(x+1.03*size,y+.175,z+.03),
                   (x+1.03*size,y+.19,z-.23*size)],.018,crease)

part=group('Right | grip',parent=gun)
sleeve(1,1.8,-4.4,-5.2)
ball('Wrist',(1.36,-4.71,-5.1),(2.94,2.67,2.91),hide)
ball('Thumb seam',(-.34,-4.63,-2.85),(1.74,.95,1.74),pad,(0,-.43,0))
for i in range(8):
    t=i*.25
    box('Stitch',(-1.91+.56*t,-4.95-.35*t,-1.88-t),(.065,.08,.14),thread,.02,(0,-.48,0))
ball('Palm',(2,-1.72,-4.5),(2.26,3.22,4.42),hide)
ball('Thenar',(0,-3.46,-3.45),(2.47,1.84,3.27),hide,(0,-.35,0))
for i in range(3):
    z=[-3.64,-5.62,-7.38][i]
    r=[1,.96,.83][i]
    y=-i*.53
    tube('Finger guard',[(3,-2,z,1.22),(3.35,.36+y,z,1.17),(2.63,1.8+y,z,1.1),
         (1.37,2.11+y,z,1.04),(.51,2.19+y,z,1.03)],hide,12,.78)
    tube('Finger',[(1.55,2+y,z,.84),(-.52,2.34+y,z,.93),(-2.5,1.87+y,z+.11,.97*r),
         (-2.97,1+y,z+.18,1.04*r),(-3.04,.41+y,z+.21,.93*r),(-3.01,-.89+y,z+.17,.95*r),
         (-2.85,-1.22+y,z+.12,.86*r),(-2.79,-1.96+y,z+.06,.83*r),
         (-2.57,-2.33+y,z,.62*r),(-2.49,-2.4+y,z,.32*r)],skin,16,.72)
    ball('Nail',(-3.02,-2.39+y,z+.03),(.19,.53*r,.48*r),nail,(0,.04,.82))
    path('Knuckle fold',[(-3.84,-.82+y,z+.25),(-3.89,-.87+y,z),(-3.85,-.84+y,z-.26)],.022,crease)
tube('Index guard',[(2.68,-1,-1.6,1.45),(3,1,-1.13,1.25),(2.53,3.6,-.46,1.12),(1.3,4,-.38,1)],hide)
tube('Index',[(1.94,3.9,-.4,.88),(.5,3.95,-.5,.95),(-.95,3.58,-.6,.9),(-1.31,2.74,-.78,.74),(-1.26,2.44,-.88,.4)],skin)
tube('Thumb guard',[(1,-4.45,-4,1.92),(-.53,-4.73,-2.94,1.99),(-1.37,-4.42,-1.74,1.88),
    (-2.31,-3.43,-.61,1.61),(-2.48,-2.55,-.42,1.41),(-2.53,-2.21,-.39,1.32)],hide,16,.76)
tube('Glove edge',[(-2.25,-3.09,-.64,1.48),(-2.47,-2.64,-.46,1.55),
    (-2.56,-2.36,-.45,1.51),(-2.62,-2.17,-.38,1.3)],edge,16,.78)
tube('Thumb',[(-2.42,-3.21,-.48,1.26),(-2.79,-1.88,-.66,1.3),(-3.02,-.97,-.92,1.19),
     (-3.07,-.27,-1.4,1.1),(-3.06,.53,-1.92,.98),(-2.95,1.56,-2.24,.9),
     (-2.83,1.96,-2.24,.63),(-2.78,2.07,-2.22,.29)],skin,16,.76)
ball('Thumbnail',(-3.8,.85,-1.98),(.17,.73,.56),nail,(-.38,0,.18))
path('Seam',[(-2.88,-3.9,.03),(-2.29,-4.99,-.7),(-1.69,-5.89,-1.71),(-.75,-6.47,-2.96),(.33,-6.6,-4.25)],.056,edge)
for i in range(8):
    u=i/8
    box('Seam stitch',(-2.09+1.85*u,-5.31-1.17*u,-.91-2.65*u),(.065,.065,.2),thread,.02,(-.4,-.58,0))
part=left=group('Left | toss',(1.55,-1.1,-.75),root)
sleeve(-1,-14,-4,-6.5)
ball('Palm',(-12.6,-1,-4.32),(4.32,2.5,4.91),hide,(0,.43,0))
for i in range(4):
    z=[-.95,-2.99,-4.92,-6.67][i]
    a=[-9.62,-9.4,-9.84,-10.54][i]
    r=[.99,1.02,.93,.8][i]
    tube('Glove finger',[(-14.2,.02,z-.8,1.22),(a-2.25,1,z,1.17),(a,.94,z,1.09),
        (a+1.78,.37,z+.18,1.02*r),(a+2,-.28,z+.22,1.01*r)],hide,12,.8)
    tube('Curled digit',[(a+1.54,.42,z,.93*r),(a+2.52,-.29,z+.3,1*r),(a+2.61,-1.52,z+.37,1.05*r),
        (a+2.32,-2.13,z+.3,.95*r),(a+1.77,-2.57,z+.19,.88*r),(a+1.52,-2.75,z+.11,.91*r),
        (a+1.07,-2.86,z+.03,.94*r),(a+.27,-2.96,z-.08,.89*r),(a-.4,-2.98,z-.13,.8*r),
        (a-.64,-2.94,z-.17,.57*r),(a-.67,-2.92,z-.18,.24*r)],skin,16,.69)
    finger_nail(a+.25,-2.93-.83*r,z-.04,r,-.16)
    ball('Knuckle binding',(a-1.14,-2.61,z-.34),(.91,.81,.97*r),hide)
tube('Thenar pad',[(-15,-3,-6,2.55),(-15,-3.32,-3,2.45),(-14.32,-3.54,-.9,1.98),
     (-13.49,-3.4,.02,1.6),(-12.95,-3.24,.43,1.46)],hide,16,.77)
tube('Thumb binding',[(-13.99,-3.3,-.39,1.71),(-13.38,-3.2,.23,1.73),(-12.97,-3.14,.56,1.59),
     (-12.79,-3.11,.69,1.36)],edge,16,.74)
part=thumb=group('Thumb pivot',(-13.17,-3.2,.48),left)
tube('Thumb',[(-13.99,-3.23,-.34,1.29),(-13.1,-3.2,.94,1.33),(-12.38,-3.16,1.61,1.23),
    (-11.75,-3.15,1.93,1.09),(-11.4,-3.15,1.95,1.08),(-10.65,-3.14,2.01,1.14),
    (-9.65,-3.09,1.96,1.06),(-9.15,-3.08,1.91,.85),(-8.91,-3.1,1.88,.38)],skin,16,.72)
ball('Thumbnail',(-10.09,-4.12,2.09),(.74,.16,.56),nail,(.15,-.09,.1))
path('Thumb fold',[(-11.69,-4.16,2.34),(-11.55,-4.22,2.1),(-11.57,-4.24,1.75)],.022,crease)
for piece in thumb.children:
    piece.location-=thumb.location
part=left
path('Welt',[(-16,-4.5,-5),(-14.62,-5.59,-3),(-13.42,-5.34,-1.31),(-12.98,-4.71,-.33)],.082,edge)
for i in range(9):
    u=i/8
    box('Stitch',(-14.73+1.41*u,-5.7+.46*u,-3.57+2.63*u),(.067,.069,.19),thread,.02,(0,.5,0))
box('Thumb armour',(-16.24,-4.65,-1.8),(1.68,.76,3.65),dark,.28,(.26,.34,-.24))
box('Guard trim',(-16.38,-5.12,-1.84),(.51,.21,2.39),gold,.095,(.26,.34,-.24))
part=coin=group('Ricochet Coin',(-8.86,-4.26,4.61),root)
part.rotation_euler=(-.12,-.13,.12)
cyl('Coin blank',(0,0,0),2.36,.37,gold,Y,64)
for i in range(56):
    a=tau*i/56
    box('Reed',(2.35*sin(a),0,2.35*cos(a)),(.1,.28,.07),high,.018,(0,a,0))
for s in [-1,1]:
    cyl('Field',(0,s*.18,0),2.09,.05,patina,Y,64)
    for r in [2.21,1.91,.84]:
        path('Mint rim',[(r*cos(tau*i/60),s*.22,r*sin(tau*i/60)) for i in range(60)],.072,high,True)
    for i in range(12):
        a=tau*i/12
        box('Index',(1.64*sin(a),s*.21,1.64*cos(a)),(.1,.09,.24),high,.025,(0,a,0))
    for k in [-1,1]:
        path('Flight mark',[(0,s*.24,1.6),(k*1.33,s*.24,-1.21),(0,s*.24,-.4)],.125,high)
    cyl('Hub',(0,s*.25,0),.29,.15,high)
# Isolate the wrist pivot from the sleeve's local geometry.
pivot=Vector((-15,-5,-6.5))
left.location+=pivot
for o in left.children:
    o.location-=pivot
scene.render.fps=24
scene.frame_start,scene.frame_end=0,24
scene.name='Rogue toss'
def pose(o,f,location,rotation,interpolation):
    o.location=location
    o.rotation_euler=rotation
    for prop in ('location','rotation_euler'):
        o.keyframe_insert(data_path=prop,frame=f-1)
    for curve in o.animation_data.action.layers[0].strips[0].channelbags[0].fcurves:
        curve.keyframe_points[-1].interpolation=interpolation

# Animate in centimetres. The coin follows the loaded thumb until release.
home=left.location.copy()
rest=coin.location.copy()
tilt=coin.rotation_euler.copy()
for frame,offset,wrist,bend in [
    (1,(0,0,0),0,0),(5,(0,0,-.72),5,6),(7,(-.3,0,-1.4),9,9),
    (9,(0,.55,.36),-5,-17),(11,(.2,1,1.02),-8,-29),
    (13,(.06,1,.66),-6,-22),(15,(-.4,.8,-.38),0,-10),
    (17,(-.8,.5,-1.9),6,0),(19,(-1,.1,-2.9),8,1),(23,(-1,.1,-2.64),7,1)]:
    pose(left,frame,home+Vector(offset),(0,radians(wrist),0),'CONSTANT')
    pose(thumb,frame,thumb.location,(0,radians(bend),0),'CONSTANT')
    if frame<=9:
        q=Matrix.Rotation(radians(bend),3,'Y')
        release=left.location+left.rotation_euler.to_matrix()@(thumb.location+q@(rest-home-thumb.location))
        pose(coin,frame,release,tilt,'CONSTANT' if frame<9 else 'LINEAR')
for frame in range(10,26):
    t=(frame-9)/24
    pos=release+Vector((59*t,410*t,204*t-490.5*t*t))
    pose(coin,frame,pos,(tilt.x+tau*3*t,tilt.y,tilt.z+2*t),'LINEAR')
scene.frame_set(0)
def point(o,target):
    o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
b.ops.object.camera_add(location=(0,-.54,.109))
cam=scene.camera=b.context.object
cam.data.lens=32
cam.data.clip_start=.005
point(cam,(0,.02,.055))
def light(name,pos,w,size,color):
    b.ops.object.light_add(type='AREA',location=pos)
    o=b.context.object
    o.name=name
    o.data.energy=w
    o.data.shape='DISK'
    o.data.size=size
    o.data.color=color
    point(o,(0,0,0))
light('Sunbox',(-.32,-.26,.65),16,.16,(1,.76,.58))
light('Rim',(.22,.48,.31),18,.44,(.76,.85,1))
light('Bounce',(.28,-.44,.06),2,.32,(1,.83,.75))
scene.render.filepath=str(out/'studio-02.png')
if 'export-only' not in sys.argv:
    b.ops.render.render(write_still=True)

if 'draft' not in sys.argv:
    b.context.preferences.filepaths.save_version=0
    for area in b.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_perspective='CAMERA'
            area.spaces.active.overlay.show_overlays=False
            area.spaces.active.shading.color_type='MATERIAL'
    b.ops.wm.save_as_mainfile(filepath=str(out/'studio-02.blend'))
    # Keep close-up bevels on the hero forms but omit micro-bevels at runtime.
    for o in scene.objects:
        bevel=o.modifiers.get('Edge radius')
        if bevel and bevel.width<.055:
            o.modifiers.remove(bevel)
        if o.type=='CURVE':
            o.data.bevel_resolution=0
    # Collapse decorative pieces after saving the editable source.
    groups=[o for o in scene.objects if o.type=='EMPTY' and o!=root]
    for g in groups:
        b.ops.object.select_all(action='DESELECT')
        pieces=[o for o in g.children if o.type in {'MESH','CURVE'}]
        for o in pieces:o.select_set(True)
        b.context.view_layer.objects.active=pieces[0]
        b.ops.object.convert(target='MESH')
        b.ops.object.join()
        obj=b.context.object
        triangulate=obj.modifiers.new('Export triangles','TRIANGULATE')
        triangulate.keep_custom_normals=True
        b.ops.object.modifier_apply(modifier=triangulate.name)
        obj.name=g.name+' geometry'
        b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    b.ops.object.select_all(action='DESELECT')
    for o in [root,*root.children_recursive]:o.select_set(True)
    b.ops.export_scene.gltf(filepath=str(out/'studio-02.glb'),use_selection=True,
        export_animations=True,export_animation_mode='SCENE',export_frame_range=True,
        export_anim_scene_split_object=False,export_force_sampling=True,export_tangents=True)
    # Blender samples scene clips linearly. Keep the two held joints on twos
    # while leaving the coin free to interpolate between flight samples.
    import json, struct
    target=out/'studio-02.glb'
    data=target.read_bytes()
    length,kind=struct.unpack_from('<II',data,12)
    assert data[:4]==b'glTF' and kind==0x4e4f534a
    gltf=json.loads(data[20:20+length])
    clip,=gltf['animations']
    for channel in clip['channels']:
        node=gltf['nodes'][channel['target']['node']]
        if node['name'] in {left.name,thumb.name}:
            clip['samplers'][channel['sampler']]['interpolation']='STEP'
    payload=json.dumps(gltf,separators=(',',':')).encode()
    payload+=b' '*(-len(payload)%4)
    binary=data[20+length:]
    target.write_bytes(data[:8]+struct.pack('<III',20+len(payload)+len(binary),len(payload),kind)
                       +payload+binary)
