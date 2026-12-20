"""Rogue Ink 01. Start with the saved Flight rig and replace the head and garment materials."""
import bpy
from pathlib import Path
from mathutils import Vector
from math import sin, cos, radians, pi, exp, atan2
import sys
import bmesh

here = Path(__file__).resolve().parent
rogue = here.parents[2]/'round-1'/'characters'/'rogue'
out = here.parents[1]/'characters'/'rogue'/'ink-01'
assert bpy.app.background and not bpy.data.filepath
bpy.ops.wm.open_mainfile(filepath=str(rogue/'flight-01.blend'), load_ui=False)
scene = bpy.context.scene
rig = bpy.data.objects['Rogue']
for name in ('Face','Hair'):
    old = bpy.data.objects[name]
    print('replacing', name, len(old.data.loop_triangles))
    bpy.data.objects.remove(old,do_unlink=True)
images = {}
def paint(name, image=None, pigment=(1,1,1), glow=.26, cut=False):
    m = bpy.data.materials.new(name)
    bs = m.node_tree.nodes['Principled BSDF']
    bs.inputs['Roughness'].default_value = .88
    bs.inputs['Specular IOR Level'].default_value = .06
    bs.inputs['Emission Strength'].default_value = glow
    for key in ['Base Color','Emission Color']:
        bs.inputs[key].default_value = (*pigment,1)
    if image:
        if image not in images:
            im = bpy.data.images.load(str(here.parents[1]/'characters'/'rogue'/'ink-02'/image))
            im.pack()
            images[image]=im
        tex = m.node_tree.nodes.new('ShaderNodeTexImage')
        tex.image=images[image]
        tex.location=(-440,250)
        for key in ['Base Color','Emission Color']:
            m.node_tree.links.new(tex.outputs['Color'],bs.inputs[key])
        if cut:
            gate = m.node_tree.nodes.new('ShaderNodeMath')
            gate.operation='GREATER_THAN'
            gate.inputs[1].default_value=.49
            gate.location=(-210,-110)
            m.node_tree.links.new(tex.outputs['Alpha'],gate.inputs[0])
            m.node_tree.links.new(gate.outputs[0],bs.inputs['Alpha'])
            m.surface_render_method='DITHERED'
            m.alpha_threshold=.55
    return m

face = paint("Ink | expression", "hair.png")
locks = paint("Ink | swept outline", "hair.png",cut=True)
neck = paint('Ink | neck',pigment=(.96,.49,.23),glow=.18)
cloth = paint('Ink | sleeve and flight jacket','twill.png',glow=.16)

def patch(name,sections,m,bone='head',flip=False):
    # Each section has matching coordinates and UV landmarks on the drawing.
    cols = len(sections[0])
    points = [p for row in sections for p,uv in row]
    coords = [(u/2172,1-v/724) for row in sections for p,(u,v) in row]
    faces=[]
    for i in range(len(sections)-1):
        for j in range(cols-1):
            a=i*cols+j
            f=(a,a+cols,a+cols+1,a+1)
            faces.append(f[::-1] if flip else f)
    md=bpy.data.meshes.new(name)
    md.from_pydata(points,[],faces)
    md.materials.append(m)
    layer=md.uv_layers.new()
    for f in md.polygons:
        f.use_smooth=True
        for idx in f.loop_indices:
            layer.data[idx].uv=coords[md.loops[idx].vertex_index]
    md.update()
    ob=bpy.data.objects.new(name,md)
    scene.collection.objects.link(ob)
    ob.parent=rig
    ob.vertex_groups.new(name=bone).add(list(range(len(points))),1,'REPLACE')
    ob.modifiers.new('Flight skeleton','ARMATURE').object=rig
    return ob

# Positions use drawing pixels and a shared scale. Positive depth is towards the nose.
def pos(x,d,y):
    return (x/2050,-.044-(d-1100)/2050,1.592+(611-y)/2050)
def interp(knots,y):
    for lo,hi in zip(knots,knots[1:]):
        if y<=hi[0]:
            a=max(0,(y-lo[0])/(hi[0]-lo[0]))
            return [x+(z-x)*a for x,z in zip(lo[1:],hi[1:])]
    return knots[-1][1:]

# Front and profile correspondence. Forehead, orbital rim, cheek, nose, lips and jaw
# are actual changes in cross section. Reserve texture contrast for smaller features.
# row, half breadth, temple depth, front, nose relief, rear, front UV radius, side UV
shape=[
 (43,2,1086,1088,0,1084,2,1086),
 (54,52,1086,1136,0,1029,53,1086),
 (72,82,1088,1184,0,990,83,1088),
 (102,129,1085,1250,0,944,128,1110),
 (135,165,1086,1299,0,893,164,1125),
 (185,194,1092,1330,0,859,193,1131),
 (244,205,1093,1341,0,845,197,1146),
 (300,189,1101,1322,0,852,186,1142),
 (330,174,1108,1318,0,854,170,1132),
 (354,160,1114,1303,6,860,153,1120),
 (374,157,1114,1288,17,864,148,1110),
 (400,154,1113,1297,24,875,146,1108),
 (434,148,1109,1307,44,892,141,1108),
 (451,145,1107,1309,55,902,139,1105),
 (470,141,1102,1311,33,915,136,1104),
 (482,137,1101,1311,11,927,133,1101),
 (498,131,1107,1311,9,943,130,1103),
 (509,126,1110,1310,15,957,125,1107),
 (525,119,1118,1309,6,982,117,1115),
 (538,108,1141,1306,10,1012,105,1134),
 (552,92,1178,1307,0,1065,89,1163),
 (574,71,1224,1311,0,1150,67,1225),
 (597,45,1263,1313,0,1220,44,1261),
 (607,30,1283,1305,0,1259,30,1273),
 (613,3,1287,1291,0,1282,3,1285)]
fore,back,sides=[],[],[[],[]]
rows=sorted(set([r[0] for r in shape]+list(range(78,607,13))))
for y in rows:
    w,mid,front,bump,rear,uw,side_u=interp(shape,y)
    row=[]
    for j in range(-18,19):
        a=pi*j/36
        x=w*sin(a)
        d=mid+(front-mid)*max(0,cos(a))**(.73 if y>325 else .95)
        d+=bump*exp(-(x/20)**2)
        if 340<y<560:
            d-=5*exp(-((abs(x)-75)/38)**2-((y-375)/22)**2)
        # Keep the cheek clear of the ear and jaw lines in the front projection.
        limit=interp([(329,0),(370,5),(411,4),(470,6),(495,6),(530,4),(575,4),(609,0)],y)[0]
        f=min(1,max(0,(y-306)/48))*min(1,max(0,(560-y)/70))
        u=(uw-limit)*((1-.21*f)*sin(a)+.21*f*j/18)
        row.append((pos(x,d,y),(371+u,max(59,min(y,612)))))
    fore.append(row)
    for k,s in enumerate([-1,1]):
        side=[]
        for j in range(11):
            a=pi*j/32
            d=mid-(mid-rear)*sin(a)
            ear=35*exp(-((d-1047)/40)**2-((y-407)/55)**2)*min(1,j*.8)
            x=s*(w*cos(a)+ear)
            v=y-5*min(1,max(0,(y-265)/100))
            side.append((pos(x,d,y),(side_u-(mid-d),v)))
        sides[k].append(side)
    rear_row=[]
    for j in range(-10,11):
        a=pi*j*6/320
        x=w*sin(a)
        d=mid-(mid-rear)*cos(a)
        rear_row.append((pos(x,d,y),(1810+x*1.22,max(62,min(627,y*1.04)))))
    back.append(rear_row)
patch('Portrait | brow to chin',fore,face)
for k in (0,1):
    patch('Portrait | temple',sides[k],face,flip=k==0)
patch('Portrait | nape',back,face,flip=True)

# Neck intersects the jaw from behind. Taper the underside up towards the ears.
neck_rows=[]
for y,rx,rf,cy in [(467,66,75,1100),(508,84,89,1108),(540,90,108,1092),(574,105,124,1077),
                    (645,110,118,1060),(688,116,114,1050),(730,116,116,1030)]:
    ring=[]
    for j in range(41):
        a=pi*(j-20)/20
        ring.append((pos(rx*sin(a),cy+rf*cos(a),y),(371+sin(a)*110, max(545,min(694,y+10)))))
    neck_rows.append(ring)
patch('Portrait | neck',neck_rows,neck,'neck')

# The lower rear hairline follows the rear plate into a shallow point.
nape=[]
for y,r,depth in [(374,146,865),(449,148,878),(509,141,912),(553,130,925),(591,111,931),(625,44,932),(629,2,934)]:
    strip=[]
    for j in range(-12,13):
        a=pi*j/25
        x=r*sin(a)
        strip.append((pos(x,depth+168*(1-cos(a)),y+22*(1-cos(a))),(1810+x,y)))
    nape.append(strip)
patch('Hair | nape',nape,face,flip=True)


# The crown and side tufts share a swept, curved surface on each side.
# Transparent areas trim only the silhouette. The solid volume underneath
# supplies the hair at shallow angles.
for rear_view in (False,True):
    crown=[]
    for y in range(0,186,10):
        row=[]
        for j in range(-18,19):
            x=j*10
            d=1090+(1 if not rear_view else -1)*(48+(y-54)*.9-.00065*x*x)
            z=y+max(0,96-y)*(.42 if rear_view else .12)
            row.append((pos(x,d,z),((1810 if rear_view else 371)+x,y)))
        crown.append(row)
    patch('Hair | crown',crown,locks,flip=rear_view)
    for k,s in enumerate((-1,1)):
        sweep=[]
        for y,root,end,middle,offset in [
            (72,103,328,1128,1068),(155,125,334,1210,1050),
            (225,155,337,1226,1034),(294,169,337,1209,999),
            (342,184,337,1178,962),(362,201,337,1105,931),
            (397,201,337,1041,893),(442,200,337,1004,892),
            (477,187,337,978,887),(515,148,337,972,892),
            (580,145,337,948,921)]:
            strip=[]
            for j in range(11):
                t=j/10
                x=root+(end-root)*t
                d=middle+(offset-middle)*t
                if rear_view:
                    d=1075-74*min(1,max(0,(y-72)/94))-135*t+38*t*t
                if rear_view:
                    spread=interp([(72,44),(132,107),(220,145),(350,137),(480,116),(530,86),(580,56)],y)[0]
                    width=spread+(286-spread)*t-36*(1-t)**2
                else:
                    width=x*.91+5-min(1,max(0,(y-300)/100))*(1-t)*50-29*(1-t)**2
                strip.append((pos(s*width,d,y),((1810 if rear_view else 371)+s*x,y)))
            sweep.append(strip)
        patch('Hair | sweep',sweep,locks,flip=(k==0)!=rear_view)

# Rearward silhouette, extending across the nape in profile.
for k,s in enumerate((-1,1)):
    plume=[]
    for y,end,x in [(3,1000,18),(45,1010,25),(78,1040,40),(130,1046,90),(184,979,134),
                    (258,940,127),(334,919,116),(419,939,97),(482,976,92),
                    (547,1015,82),(608,914,60)]:
        row=[]
        for j in range(11):
            t=j/10
            d=730+(end-730)*t
            row.append((pos(s*(x-42*(1-t)),d,y+max(0,85-y)*.27),(d,y)))
        plume.append(row)
    patch('Hair | profile',plume,locks,flip=k==1)

# Bridge from the side part over the crown, keeping brush marks in profile.
for k,s in enumerate((-1,1)):
    bridge=[]
    for y,reach in [(12,43),(53,99),(80,127),(117,150),(165,162),(209,156),(246,114)]:
        row=[]
        for j in range(-10,11):
            t=j*.1
            x=((max(0,interp(shape,y)[0])+19)*(.96-.48*t*t))
            if y<54: x=17+t*11
            d=1094+t*reach
            row.append((pos(s*x,d,y+max(0,95-y)*.28),(d,y)))
        bridge.append(row)
    patch('Hair | part',bridge,locks,flip=k==1)


# Replace the old raised sleeve bars with printed chevrons on the cloth.
# Keep the material groups editable, with a single skinned head in the GLB.
bpy.ops.object.select_all(action='DESELECT')
for ob in rig.children:
    if ob.name.startswith(('Portrait |','Hair |')):
        ob.select_set(True)
head=bpy.data.objects['Portrait | brow to chin']
bpy.context.view_layer.objects.active=head
bpy.ops.object.join()
head.name='Portrait and hair'
head.data.name=head.name
print('New head triangles', len(head.data.loop_triangles))

for ob in (bpy.data.objects['Sleeves'],bpy.data.objects['Torso']):
    md=ob.data
    arm=ob.name=='Sleeves'
    if arm:
        bm=bmesh.new()
        bm.from_mesh(md)
        bars=[f for f in bm.faces if md.materials[f.material_index].name=='Porcelain'
              and f.calc_center_median().z>1.37]
        bmesh.ops.delete(bm,geom=bars,context='FACES')
        bm.to_mesh(md)
        bm.free()
    if not arm:
        # Lift the shoulder webbing off the front panel.
        web={vi for f in md.polygons if md.materials[f.material_index].name in
             ('Distressed leather','Webbing','Fasteners') for vi in f.vertices}
        for vi in web:
            v=md.vertices[vi]
            x,y,z=v.co*100
            if 9<abs(x)<17 and 121<z<152 and y<-8:
                v.co.y-=.019*min(1,(z-121)/13)
    uv=md.uv_layers.active
    if not uv:uv=md.uv_layers.new()
    idx=len(md.materials)
    md.materials.append(cloth)
    for f in md.polygons:
        if md.materials[f.material_index].name!='Jacket':continue
        f.material_index=idx
        center=f.center*100
        for i in f.loop_indices:
            x,y,z=md.vertices[md.loops[i].vertex_index].co*100
            if arm:
                dx=abs(x)-20.12
                h=144.31-z
                along=(.94*h+.338*dx+6)/33
                a=atan2(.94*dx-.338*h,-y-1)-.64
                a=(a+pi)%(2*pi)-pi
                if center.z>134.2:
                    center_a=atan2(.94*(abs(center.x)-20.12)-.338*(144.31-center.z),-center.y-1)-.64
                    a=center_a+(a-center_a+pi)%(2*pi)-pi
                    u=.25+a*.255
                    v=1.03-along*1.62
                    if not (0<u<.492):
                        u=.489 if a>0 else .004
                else:
                    u=.258+.066*a
                    v=.398-(along-.47)*.63
            else:
                u=.512+.475*min(1,max(0,(abs(x)-5)/19))
                v=(z-116)/43
            uv.data[i].uv=(u,min(.99,max(.018,v)))
    md.update()


cam=scene.camera
def frame(deg=26,scale=.52,h=1.669):
    a=radians(deg)
    cam.location=(4*sin(a),-4*cos(a)-.04,h+.025)
    cam.rotation_euler=(Vector((0,-.04,h))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    cam.data.shift_x=0
scene.view_settings.view_transform='Standard'
scene.view_settings.look='None'
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.41,.46,.54,1)
for ob in scene.objects:
    if ob.type=='LIGHT':ob.data.energy*=.27
scene.cycles.samples=4 if 'draft' in sys.argv else 16
scene.render.resolution_percentage=100
def shot(file,w=580,h=580):
    scene.render.resolution_x=w
    scene.render.resolution_y=h
    scene.render.filepath=str(file)
    bpy.ops.render.render(write_still=True)
frame()
if 'draft' in sys.argv:
    for angle in (0,38,82,146,180):
        frame(angle)
        shot(here.parents[4]/'build'/('ink%d.png'%angle),460,460)
    frame(-29,.92,1.49)
    shot(here.parents[4]/'build'/'inkcoat.png',650,650)
else:
    scene.render.resolution_x=1024
    scene.render.resolution_y=1024
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.object.select_all(action='DESELECT')
    for ob in [rig,*rig.children]:ob.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.wm.save_as_mainfile(filepath=str(out/'rogue.blend'))
    bpy.ops.export_scene.gltf(filepath=str(out/'rogue.glb'),use_selection=True,
        export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=False,
        export_skins=True,export_all_influences=False)
    shot(out/'portrait.png',1024,1024)
    frame(-34,.93,1.476)
    shot(out/'jacket.png',1100,1100)
