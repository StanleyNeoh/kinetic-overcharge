"""Shaped faces and curved hair surfaces, bound to the Flight rig."""
import bpy
from math import pi,sin,cos,exp
from pathlib import Path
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
            im = bpy.data.images.load(str(out/image))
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

def patch(name,sections,m,bone='head',flip=False):
    # Each section has matching coordinates and UV landmarks on the drawing.
    cols = len(sections[0])
    points = [p for row in sections for p,uv in row]
    coords = [(u/width,1-v/height) for row in sections for p,(u,v) in row]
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
    return (x/2050*scale,(-.044-(d-1100)/2050)*scale,(1.577+(611-y)/2050)*scale+lift)
def interp(knots,y):
    for lo,hi in zip(knots,knots[1:]):
        if y<=hi[0]:
            a=max(0,(y-lo[0])/(hi[0]-lo[0]))
            return [x+(z-x)*a for x,z in zip(lo[1:],hi[1:])]
    return knots[-1][1:]


def install(g,dest):
    global rig,scene,scale,out,width,height,face,locks,neck,lift
    rig,scene,scale=g['rig'],g['scene'],g['size']
    # Position the original head as a unit at the tailored neck joint.
    lift=rig.data.bones['head'].head_local.z-1.61*scale
    bpy.data.objects.remove(bpy.data.objects['Face'],do_unlink=True)
    out=dest
    face=paint('Ink | expression','hair.png')
    locks=paint('Ink | swept outline','hair.png',cut=True)
    neck=g['skin']
    width,height=images['hair.png'].size
    sculpt(g)
    bpy.ops.object.select_all(action='DESELECT')
    # Keep the hair and optics independently hideable for facial sculpting.
    groups={}
    for ob in rig.children:
        if not ob.name.startswith(('Portrait |','Hair |')):continue
        group='Portrait'
        if ob.name.startswith('Hair |'):
            group='Hair'
            if ob.name.startswith(('Hair | lens','Hair | rim','Hair | coating')):group='Visor'
        groups.setdefault(group,[]).append(ob)
    for label,objects in groups.items():
        bpy.ops.object.select_all(action='DESELECT')
        for ob in objects:ob.select_set(True)
        head=bpy.data.objects['Portrait | brow to chin'] if label=='Portrait' else objects[0]
        bpy.context.view_layer.objects.active=head
        if len(objects)>1:bpy.ops.object.join()
        head.name=label
        head.data.name=head.name
        print(label,'triangles',len(head.data.loop_triangles))

def sculpt(g):
    R,H,O=g['R'],g['H'],g['O']
    import anatomy, contours, facial_rig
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
     (222,190,1093,1318,0,845,184,1146),
     (244,175,1093,1314,0,845,174,1146),
     (300,158,1101,1308,0,852,186,1142),
     (330,154,1108,1305,0,854,170,1132),
     (354,154,1114,1296,11,860,153,1120),
     (374,154,1114,1289,13,864,148,1110),
     (400,154,1113,1299,19,875,146,1108),
     (434,151,1109,1306,38,892,141,1108),
     (444,149.4,1108,1307,53,899,140,1106),
     (451,148,1107,1307,49,902,139,1105),
     (470,144,1102,1311,33,915,136,1104),
     (482,141,1101,1311,11,927,133,1101),
     (498,137,1107,1311,9,943,130,1103),
     (509,133.5,1111,1310,12,957,125,1107),
     (525,127,1121,1309,6,982,117,1115),
     (538,119,1141,1306,10,1012,105,1134),
     (552,101,1178,1307,0,1065,89,1163),
     (574,77,1224,1311,0,1150,67,1225),
     (597,47,1252,1317,0,1217,44,1261),
     (607,36,1273,1307,0,1243,30,1273),
     (611,29,1281,1299,0,1265,27,1280),
     (613,3,1287,1291,0,1282,3,1285)]
    if H or O:
        contour=[(400,0),(450,-4),(512,-10),(555,-12),(594,-11),(613,0)] if H else [
            (400,0),(478,7),(525,17),(552,29),(574,27),(597,24),(607,19),(613,0)]
        shape=[(y,w+interp(contour,y)[0],m,f,n*(.74 if H else 1.16),r,a,b) for y,w,m,f,n,r,a,b in shape]
    fore,back,sides=[],[],[[],[]]
    rows=sorted(set([r[0] for r in shape]+list(range(78,607,13))))
    for y in rows:
        w,mid,front,bump,rear,uw,side_u=anatomy.value(shape,y)
        row=[]
        for j in range(-18,19):
            a=pi*j/36
            x=w*sin(a)
            d=mid+(front-mid)*max(0,cos(a))**(.7 if y>325 else .95)
            d+=bump*exp(-(x/20)**2)
            if 340<y<560:
                d-=5*exp(-((abs(x)-75)/38)**2-((y-375)/22)**2)
            # Keep the cheek clear of the ear and jaw lines in the front projection.
            limit=interp([(329,0),(370,5),(411,4),(470,6),(495,6),(530,4),(575,4),(609,0)],y)[0]
            f=min(1,max(0,(y-306)/48))*min(1,max(0,(560-y)/70))
            u=(uw-limit)*((1-.41*f)*sin(a)+.41*f*j/18)
            uv=(371+u,max(59,min(y,612)))
            if H:uv=(353+u*.96,100+.55*y)
            if O:uv=(390+u*.9,56+.47*y)
            row.append((pos(x,d,y),uv))
        if y<=222:fore.append(row)
        for k,s in enumerate([-1,1]):
            side=[]
            if y>=374:
                # Overlap inside the cheek to close the independently sampled grids.
                side.append((pos(s*(w-4),mid+min(24,(front-mid)*.45),y),(side_u,y)))
            for j in range(11):
                a=pi*j/32
                d=mid-(mid-rear)*sin(a)
                ear=1*exp(-((d-1047)/40)**2-((y-407)/55)**2)*min(1,j*.8)
                x=s*(w*cos(a)+ear)
                v=y-5*min(1,max(0,(y-265)/100))
                if y>476: v=471+(y-476)*.75
                uv=(side_u-(mid-d),v)
                if H:uv=(d,100+.60*y)
                if O:uv=(d-42,62+.54*y)
                side.append((pos(x,d,y),uv))
            sides[k].append(side)
        rear_row=[]
        for j in range(-10,11):
            a=pi*j*6/320
            x=w*sin(a)
            d=mid-(mid-rear)*cos(a)
            rear_row.append((pos(x,d,y),(1810+x*1.22,max(62,min(627,y*1.04)))))
        back.append(rear_row)
    if R:patch('Hair | crown backing',fore,face)
    # The hair shell continues under the swept tufts, independent of the skull.
    end=rows.index(374)
    for k in (0,1):
        if O or H:continue
        patch('Hair | temple',[r[-11:] for r in sides[k][:end+1]],face,flip=k==0)
    if R:patch('Hair | rear cap',back[:rows.index(434)+1],face,flip=True)
    skull=[
        (104,.01,1082,1082.01,0,1081.99,0,0),
        (108,32,1081,1123,0,1031,0,0),
        (121,65,1080,1169,0,988,0,0),
        (145,101,1079,1214,0,948,0,0),
        (181,133,1080,1255,0,910,0,0),
        (222,150,1086,1283,0,888,0,0),
        (263,156,1092,1300,0,874,0,0),
        (300,155,1101,1305,0,870,0,0)]
    # Half-widths in portrait coordinates. Both sides of the jaw use the
    # same curve as the face so the contour stays closed when the head turns.
    rogue_jaw=[(400,154),(434,147),(451,142.5),(482,133),(509,125),
               (525,118),(538,106),(552,92),(574,69),(597,45),(607,34),(611,28),(613,3)]
    hacker_jaw=[(400,154),(434,141),(451,134),(470,127),(498,115),(509,109),
                (525,98),(538,86),(552,73.5),(574,51.5),(597,27),(607,16),(611,10),(613,1)]
    for y,w,m,f,n,r,a,b in shape:
        if y<=300:continue
        if y>=400 and (R or H):
            w=interp(rogue_jaw if R else hacker_jaw,y)[0]
        occiput=interp([(300,870),(349,878),(395,898),(440,936),(479,984),
            (514,1035),(535,1088),(552,1130),(574,1175),(597,1217),(607,1243),(613,1282)],y)[0]
        if R and y>520:
            inset=min(10,(y-520)*.16)
            m-=inset
            f-=inset
            occiput-=inset
        if H:
            k=interp([(400,0),(488,12),(547,21),(613,26)],y)[0]
            m-=k
            f-=k+max(0,(y-543)/70)*14-9*exp(-((y-514)/20)**2)
            # Sharpen the underside in profile and close the chin with the
            # rear rim still behind the front surface at the smallest ring.
            occiput+=interp([(552,0),(574,6),(597,13),(607,12),(611,4),(613,-8)],y)[0]-k
            m=min(m,f-1)
        if O and y>=434:
            # Keep the jaw broad up to its corner. In profile the lower lip
            # leads down one shallow plane to the bevel at the chin.
            m=interp([(434,1109),(470,1091),(509,1084),(525,1087),(538,1095),
                      (552,1131),(574,1202),(597,1276),(607,1305),(613,1309)],y)[0]
            if y>=482:
                f=interp([(482,1312),(498,1318),(509,1320),(525,1322),(538,1319),
                          (552,1321),(574,1323),(597,1334),(607,1326),(613,1312)],y)[0]
            w+=interp([(541,0),(552,6),(574,5),(597,2),(607,7),(611,11),(613,0)],y)[0]
            occiput=interp([(434,930),(479,984),(509,1020),(525,1046),(538,1068),
                            (552,1100),(574,1142),(597,1193),(607,1220),(611,1246),(613,1297)],y)[0]
        skull.append((y,w,m,f,n,occiput,a,b))
    def face_pos(x,d,y):
        if H:y+=interp([(104,0),(244,4),(375,17),(514,12),(613,0)],y)[0]
        if O:
            x*=1.09
            y-=interp([(104,0),(210,25),(375,33),(463,41),(514,24),(613,7)],y)[0]
        return pos(x,d,y)
    anatomy.make(g,patch,face_pos,paint,skull)
    jaw=bpy.data.materials['Portrait | warm skin']
    # Join the two contours at the temple and continue to the base of the skull.
    rear=[]
    for y in sorted(set([r[0] for r in skull]+[110,120,134,154,169,181,195,210,230,244,260,280,315,326,335,345,354,361,367,370,373,375,377,381,388,397,407,418,428,436,444,457,463,469,474,479,485,492,499,505,513,517,521,529,534,546,556,567,578,587,596,602,611])):
        w,m,f,n,r,_,_=anatomy.value(skull,y)
        rear.append([(-w*cos(pi*j/48),m-(m-r)*sin(pi*j/48),y) for j in range(49)])
    if O:contours.throat(rear)
    underside=patch('Portrait | under jaw',[[(face_pos(*q),(0,0)) for q in row] for row in rear],jaw,flip=True)
    # Skin the underside in the same landmark coordinates as the outline.
    facial_rig.deform(underside,'jaw',rear)
    underside.data.materials.append(paint('Jaw | core shadow',pigment=(.114,.031,.024) if O else (.255,.081,.054),glow=.12))
    for poly in underside.data.polygons:
        index=poly.index//48
        # The underside takes the cast shadow below the mandibular angle.
        if rear[index][0][2] >= (538 if O else 534):
            poly.material_index=1
    contours.mandible(skull,face_pos,anatomy.value,O)
    contours.neck(R,H,O,jaw,underside,rear)

    if H or O:
        import styles
        styles.crown(g,shape)
        return

    # The lower rear hairline follows the rear plate into a shallow point.
    nape=[]
    for y,r,depth in [(374,146,865),(449,148,878),(509,131,913),(553,116,935),(591,78,948),(614,32,939),(626,2,944)]:
        strip=[]
        for j in range(-12,13):
            a=pi*j/25
            x=r*sin(a)
            strip.append((pos(x,depth+138*(1-cos(a))-max(0,y-440)*.45*(1-cos(a)),y-65*(1-cos(a))),(1810+x*.90,y-43*(1-cos(a)))))
        nape.append(strip)
    patch('Hair | nape',nape,face,flip=True)

    # Taper the nape in profile along the ink locks just behind each ear.
    for s in (-1,1):
        for anchor in [0,29]:
            sections=[]
            for y,l,r,x in [(391,919,1006,134),(441,909,1017,138),
                            (475,911,1013,133),(498,925,1011,121),
                            (520,959,1005,108),(539,1005,1012,101),(548,1025,1026,94)]:
                row=[]
                for i in range(9):
                    t=i/8
                    u=l+(r-l)*t
                    row.append((pos(s*(x+6*sin(pi*t)-anchor*.45),u-anchor,y+anchor*.86),(u,y)))
                sections.append(row)
            patch('Hair | nape points',sections,face,flip=s==1)

    # The crown and side tufts share a swept, curved surface on each side.
    # Transparent areas trim only the silhouette. The solid volume underneath
    # supplies the hair at shallow angles.
    # One uninterrupted painted rear mass, curved in depth. The central lock
    # stands proud of the nape and leaves the outside of both helices clear.
    curl=[]
    for y,w,d in [(14,200,1017),(56,231,952),(91,268,876),(139,295,805),
            (190,321,762),(239,326,736),(288,330,731),(333,326,743),
            (353,293,759),(370,207,776),(385,181,786),(417,155,808),
            (453,143,828),(484,139,855),(510,130,873),(552,113,901),
            (585,76,917),(613,33,925),(628,3,935)]:
        row=[]
        for j in range(-36,37):
            t=j/36
            x=t*w
            edge=min(958,d+138)
            depth=d+(edge-d)*t*t+104*min(1,max(0,(y-74)/90))*min(1,max(0,(500-y)/170))
            if y<180:depth+=max(0,180-y)*.77*t*t
            row.append((pos(x*.89,depth,y),(1810+x,y)))
        curl.append(row)
    patch('Hair | rear curl',curl,locks,flip=True)
    for rear_view in (False,):
        crown=[]
        for y in range(0,186,10):
            row=[]
            for j in range(-18,19):
                x=j*10
                d=1090+(1 if not rear_view else -1)*(48+(y-54)*.9-.00065*x*x)
                d-=(1 if not rear_view else -1)*130*(abs(x)/180)**4
                z=y+max(0,96-y)*(.42 if rear_view else .12)+32*(abs(x)/180)**4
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
                (477,206,337,978,887),(515,199,337,972,892),
                (552,184,337,948,921)]:
                strip=[]
                for j in range(11):
                    t=j/10
                    x=root+(end-root)*t
                    d=middle+(offset-middle)*t-84*t*t
                    if rear_view:
                        d=1075-74*min(1,max(0,(y-72)/94))-135*t+38*t*t
                    if rear_view:
                        spread=interp([(72,44),(132,107),(220,145),(350,137),(480,116),(530,86),(580,56)],y)[0]
                        width=spread+(267-spread)*t-47*(1-t)**2
                        d+=64*sin(pi*t)**2
                    else:
                        width=x*.92+5-min(1,max(0,(y-300)/100))*(1-t)*57-49*(1-t)**2
                    if not rear_view and y<355:d-=72*t
                    if y<360:width+=31*t-47*sin(pi*t)**2
                    if y>350:width-=min(38,(y-350)*.44)*(1-t)**2
                    if y>445:width-=min(37,(y-445)*.5)
                    if y>360:d+=min(31,(y-360)*1.32)*t
                    if y>=397:d+=27*(1-t)**1.6
                    d-=(65 if not rear_view else -36)*(1-t)**4
                    strip.append((pos(s*width,d,y),((1810 if rear_view else 371)+s*x,y)))
                sweep.append(strip)
            patch('Hair | sweep',sweep,locks,flip=(k==0)!=rear_view)

    # Rearward silhouette, extending across the nape in profile.
    for k,s in enumerate((-1,1)):
        plume=[]
        for y,end,x in [(3,1000,18),(45,1010,25),(78,1040,40),(130,1046,90),(184,979,134),
                        (258,940,127),(334,919,116),(419,927,97),(482,931,92),
                        (547,945,74),(581,917,53)]:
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
                x=(interp(shape,y)[0]+18)*(.96-.48*t*t)-max(0,y-162)*.36
                if y<54: x=17+t*11
                d=1094+t*reach
                row.append((pos(s*x,d,y+max(0,95-y)*.28),(d,y)))
            bridge.append(row)
        patch('Hair | part',bridge,locks,flip=k==1)
        # Carry the temple highlight all the way around to the trailing point.
        # The outer ridge arches over the helix and tapers down to the sideburn.
        lock=[]
        for y,left,right,ridge,peak in [
            (74,989,1115,1070,73),(95,944,1184,1100,131),
            (123,909,1221,1105,176),(158,860,1245,1093,203),
            (192,796,1229,1055,221),(214,780,1216,1030,226),
            (239,783,1208,1025,226),(265,780,1199,1023,219),
            (282,768,1193,1027,213),(301,737,1188,1040,211),
            (318,734,1185,1053,201),(329,772,1182,1084,192),
            (335,991,1181,1120,186),(350,1080,1173,1130,178),
            (365,1090,1156,1122,169),(398,1105,1143,1132,165),
            (420,1123,1148,1145,161),(430,1150,1152,1151,156)]:
            strip=[]
            for j in range(49):
                t=j/48
                u=left+(right-left)*t
                x=peak-30*max(0,(u-ridge)/145)**2-82*max(0,(ridge-u)/338)**1.7
                x-=max(0,(u-1160)/65)**2*42
                if y<135:x-=((u-ridge)/155)**2*50
                d=u+22+(.33*(u-1130) if u>1130 else 0)
                strip.append((pos(s*x,d,y+max(0,210-y)*.12),(u,y)))
            lock.append(strip)
        patch('Hair | temple sweep',lock,locks,flip=k==1)

    # Arched fringe and side locks have separate depth and taper at the line of the cut.
    for profile in [
        [(86,310,443,1182),(122,250,458,1288),(149,232,459,1356),(180,210,453,1370),
         (209,210,445,1369),(230,204,442,1362),(246,191,431,1353),(261,181,423,1350),
         (290,167,410,1344),(327,161,400,1335),(362,169,392,1322),(407,193,380,1299),
         (426,216,383,1288)],
        [(93,425,465,1188),(125,428,517,1314),(164,448,538,1347),(212,458,556,1353),
         (245,469,568,1345),(274,481,577,1342),(308,491,582,1338),(353,497,593,1326),
         (388,501,575,1310),(417,494,557,1291),(434,491,543,1266)]
    ]:
        # A separate side sweep leaves the sclera and brows unobscured.
        outer=profile[0][1]<350
        arch=[]
        for y,l,r,d in profile:
            if y>261:break
            row=[]
            for j in range(25):
                t=j/24
                x=(l+(r-l)*t)-371
                row.append((pos(x,d-.0043*x*x-.000000051*x**4,y),(x+371,min(236,y))))
            arch.append(row)
        patch('Hair | hairline',arch,face)
    patch('Hair | widow peak',[
        [(pos(x,d,y),(371+x,v)) for x in [l,(l+r)/2,r]]
        for y,l,r,d,v in [(205,30,102,1321,194),(230,44,98,1328,208),
                         (246,56,96,1321,221),(255,66,92,1317,229),(271,77,78,1317,230)]
        ],face)
    # Individual large shapes follow ink boundaries and curve into the temples.
    for profile in [
        [(99,342,426,1174),(147,291,441,1352),(182,263,410,1384),(223,238,373,1384),
         (265,212,338,1372),(288,203,316,1360),(308,196,284,1352),(322,190,263,1331),(339,189,245,1310),
         (361,188,240,1300),(386,193,225,1304),(410,207,228,1290),(430,226,230,1289)],
        [(97,372,415,1192),(135,344,437,1354),(177,330,434,1386),(211,326,432,1401),
         (240,328,428,1406),(272,334,418,1407),(305,342,404,1400),(336,346,396,1386),
         (361,352,386,1378),(381,361,376,1370),(392,354,367,1356),(402,337,338,1339)],
        [(171,408,452,1326),(209,373,426,1358),(254,372,420,1369),(302,370,403,1372),(342,368,392,1363),(370,368,384,1349),(386,378,393,1341),(395,390,399,1335),(401,403,405,1332)],
        [(159,473,522,1321),(199,466,535,1374),(246,480,545,1370),(286,497,558,1362),
         (314,509,564,1350),(347,519,568,1334),(376,518,560,1327),(407,507,537,1314),(426,490,493,1301)]
    ]:
        strip=[]
        for y,l,r,d in profile:
            row=[]
            for i in range(17):
                t=i/16
                u=l+(r-l)*t
                x=u-371
                depth=d-0.0040*x*x-0.000000042*x**4+min(14,(r-l)*.22)*sin(pi*t)
                if profile[0][0]==97:depth+=13*sin(pi*t)*min(1,max(0,(y-279)/42))*min(1,(405-y)/29)
                row.append((pos(x,depth,y),(u,y)))
            strip.append(row)
        patch('Hair | bangs',strip,face)
