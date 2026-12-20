"""Ink attached to the mandible and to the muscular planes of the neck."""
from math import cos, sin, pi, exp
from mathutils import Vector
import facial_rig
import portraits as p


def mandible(skull,face_pos,profile,heavy):
    # Follow the seam between the cheek grid and the underside of the jaw.
    # A small round cross-section keeps the stroke visible through a turn.
    ink=p.paint('Jaw | ink',pigment=(.019,.006,.009),glow=.16)
    widths=[(452,.02),(478,1.35),(516,2.56),(543,3.18),(580,2.5),(600,1.44),(609,.12)] if heavy else [
        (455,.05),(484,1.23),(521,1.96),(541,2.14),(575,1.76),(598,1.1),(608,.04)]
    for sign in (-1,1):
        centres=[]
        for y in range(452,609,2):
            w,m=profile(skull,y)[:2]
            centres.append(Vector((sign*w,m,y)))
        sections=[]
        for i,c in enumerate(centres):
            t=(centres[min(i+1,len(centres)-1)]-centres[max(0,i-1)]).normalized()
            u=t.cross(Vector((1,0,0))).normalized()
            v=t.cross(u)
            radius=p.interp(widths,c.z)[0]
            sections.append([c+radius*(u*cos(pi*j/4)+v*sin(pi*j/4)) for j in range(9)])
        obj=p.patch('Portrait | mandible',[[(face_pos(*q),(0,0)) for q in row] for row in sections],ink)
        facial_rig.deform(obj,'jaw',sections)


# The existing rear head grid has 48 intervals from temple to temple.
# Open the lower centre between the mastoids and the underside of the jaw.
EAR=6
CROWN_ROW=397
THROAT_ROW=552


def throat(rear):
    # Curve the anterior rim forward under the chin. Leave the visible jaw
    # edge and back of the chin in place on either side of the opening.
    for row in rear:
        y=row[0][2]
        if y<THROAT_ROW:continue
        centre=row[24][1]
        for j in range(EAR+1,48-EAR):
            x,d,_=row[j]
            u=cos((j-24)*pi/36)**2
            row[j]=(x,d+105*u*(1297-centre)/197,
                    y+46*u*(613-y)/(613-THROAT_ROW))


def join_nape(ob,rear,shade,surface):
    """Continue the same vertex loop from the skull into the neck."""
    import bmesh
    from math import radians
    from bisect import bisect_right

    mesh=ob.data
    group=ob.vertex_groups.new(name='neck').index
    mesh.materials.append(shade)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bm.verts.ensure_lookup_table()
    deform=bm.verts.layers.deform.active
    ys=[row[0][2] for row in rear]
    top,bottom=ys.index(CROWN_ROW),ys.index(THROAT_ROW)
    def at(i,j):
        return bm.verts[i*49+j]

    # Pin each polar angle to its vertex on the opening. The starting
    # height varies from the occipital bone to the throat under the jaw.
    rim=[]
    for j in range(EAR,49-EAR):
        rim.append(((j-24)*56/18,at(bottom,j)))
        rim.append((180-(j-24)*66/18,at(top,j)))
    for i in range(top+1,bottom):
        deg=114-58*((ys[i]-CROWN_ROW)/(THROAT_ROW-CROWN_ROW))**1.45
        rim.extend([(deg,at(i,48-EAR)),(-deg,at(i,EAR))])
    rim.sort(key=lambda item:item[0]%360)
    bmesh.ops.delete(bm,geom=[at(i,j) for i in range(top+1,bottom)
                            for j in range(EAR+1,48-EAR)],context='VERTS')
    angles=[radians(deg%360) for deg,v in rim]+[2*pi]
    def anchor(a,co,weights):
        y0=(p.pos(0,1100,0)[2]-co.z)*2050/p.scale
        return y0,co-surface(a,y0),weights
    anchors=[anchor(radians(deg if deg<=180 else deg-360),v.co,dict(v[deform])) for deg,v in rim]
    anchors.append(anchors[0])

    def neck_point(a,y,offset=0):
        # The strokes and the underlying skin use the same interpolation of
        # positions and weights so a head turn cannot peel the ink away.
        u=a%(2*pi)
        i=bisect_right(angles,u)-1
        t=(u-angles[i])/(angles[i+1]-angles[i])
        ya,da,wa=anchors[i]
        yb,db,wb=anchors[i+1]
        y0=ya+(yb-ya)*t
        y=max(y0,y)
        fade=facial_rig.smooth(y0,min(685,y0+105),y)
        point=surface(a,y,offset)+da.lerp(db,t)*(1-fade)
        f=facial_rig.smooth(y0,min(684,y0+226),y)
        weights={k:(1-f)*((1-t)*wa.get(k,0)+t*wb.get(k,0)) for k in wa.keys()|wb.keys()}
        weights[group]=f
        return point,weights

    last=[v for _,v in rim]
    edges={bm.edges.get((v,last[j-1])) for j,v in enumerate(last)}
    for i in range(1,32):
        row=[]
        for j,(deg,_) in enumerate(rim):
            a=radians(deg if deg<=180 else deg-360)
            y0=anchors[j][0]
            y=y0+(689-y0)*i/26 if i<=26 else [738,765,783,807,863][i-27]
            co,weights=neck_point(a,y)
            v=bm.verts.new(co)
            for key,w in weights.items():
                if w>0:v[deform][key]=w
            row.append(v)
        for j,v in enumerate(row):
            face=bm.faces.new((last[j-1],row[j-1],v,last[j]))
            face.smooth=True
            a=(angles[j-1]+angles[j])*.5 if j else (angles[-2]+2*pi)*.5
            split=p.interp([(0,673),(.42,642),(.84,564),(1.18,505),(1.52,469),(pi,382)],min(a,2*pi-a))[0]
            height=(p.pos(0,1100,0)[2]-face.calc_center_median().z)*2050/p.scale
            face.material_index=2 if height<split and min(a,2*pi-a)<1.62 else 0
        last=row
    assert all(e.is_contiguous for e in edges), 'Nape seam is open or reversed'
    print('Connected nape',len(edges),'shared edges')
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    return neck_point


def neck(R,H,O,skin,underside,rear):
    from anatomy import value
    shade=p.paint('Jaw penumbra',pigment=(.275,.092,.057) if O else (.36,.112,.073) if H else (.47,.184,.104),glow=.19)
    accent=p.paint('Neck | tendon shade',pigment=(.185,.055,.034) if O else (.33,.102,.059),glow=.16)
    ink=p.paint('Neck | contour',pigment=(.067,.018,.017) if O else (.135,.042,.028),glow=.16)
    knots=[(448,66,75,1084),(517,87,111,1076),(556,98,116,1070),
           (591,105,122,1077),(636,109,119,1060),(688,116,125,1062),
           (738,136,151,1071),(765,158,170,1080),(783,173,154,1084),
           (807,196,134,1084),(863,210,124,1081)]
    # Radius, throat, nape and centre in landmark space. Ease the skull
    # into the paired neck muscles and tuck them inside the collar rim.
    nape=[(350,166,1190,890,1090),(382,160,1190,909,1080),
          (417,151,1197,926,1069),(450,148,1199,930,1063),
          (492,149,1206,925,1060),(536,156,1210,915,1060),
          (575,166,1212,905,1059),(610,175,1206,902,1052),
          (654,170,1193,910,1044),(689,167,1202,914,1043)]
    def surface(a,y,offset=0):
        rx,rf,cy=p.interp(knots,y)
        if R or H:
            cy=p.interp([(448,1084),(591,1072),(688,1062),(765,1080),(863,1081)],y)[0]
        if R:
            rx*=1.13
            y+=max(0,cos(a))**2*(9+18*cos(3*a))*min(1,max(0,(y-689)/72))
        if H:
            rx*=.79
            rf*=.78
        if O:
            if y<=689:
                rx,front,back,cy=value(nape,y)
                rf=front-cy if cos(a)>=0 else cy-back
                # Subtle paired extensors on either side of the nuchal groove.
                offset+=4.3*exp(-((pi-abs(a)-.41)/.24)**2)*exp(-((y-541)/95)**2)
            else:
                rx*=1.29
                rf*=1.27-.24*max(0,-cos(a))
                cy-=19
            ridge=exp(-((abs(a)-1.15+.0038*(y-480))/.17)**2)
            offset+=8*ridge*min(1,max(0,(y-475)/68))
        return Vector(p.pos((rx+offset)*sin(a),cy+(rf+offset)*cos(a),y))
    if O:
        attach=join_nape(underside,rear,shade,surface)
    else:
        rings=[]
        for i in range(14):
            ring=[]
            for j in range(73):
                a=pi*(j-36)/36
                # The cast shadow falls towards the throat, leaving the side
                # planes light enough to read against the underside of the face.
                split=p.interp([(0,673),(.42,642),(.84,564),(1.18,505),(1.52,469),(pi,463)],abs(a))[0]
                if H:split-=12*max(0,cos(a))
                if i<=4:y=448+(split-448)*i/4
                elif i<=8:y=split+(689-split)*(i-4)/4
                else:y=[738,765,783,807,863][i-9]
                ring.append((surface(a,y),(0,0)))
            rings.append(ring)
        p.patch('Portrait | neck',rings[4:],skin,'neck')
        p.patch('Portrait | jaw shadow',rings[:5],shade,'neck')

    def stroke(side,path,material,lift=1.3):
        # Stroke landmarks are height, azimuth in degrees and half-width.
        rows=[]
        influences=[]
        for y in range(path[0][0],path[-1][0]+1,4):
            angle,r=p.interp(path,y)
            radius=150 if O else (83 if H else 118)
            row=[]
            for k in (-1,0,1):
                a=side*(angle*pi/180+k*r/radius)
                if O:
                    co,weights=attach(a,y,lift)
                    influences.append(weights)
                else:co=surface(a,y,lift)
                row.append((co,(0,0)))
            rows.append(row)
        stroke=p.patch('Portrait | neck ink',rows,material,'neck',flip=side<0)
        if O:
            stroke.vertex_groups.clear()
            for g in underside.vertex_groups:stroke.vertex_groups.new(name=g.name)
            for i,weights in enumerate(influences):
                for index,w in weights.items():
                    if w>0:stroke.vertex_groups[index].add([i],w,'REPLACE')
    for s in (-1,1):
        # Sternocleidomastoid runs from below the ear towards the clavicle.
        stroke(s,[(490,67,.01),(537,51,1.24),(594,34,1.67),(644,24,1.2),(714,13,.1)],ink,2.2)
        stroke(s,[(525,58,.1),(561,48,4.8 if O else 2.9),(614,32,1.42),(691,20,.01)],accent)
        if R or H:
            stroke(s,[(488,105,.04),(533,91,1.06),(608,81,.58),(694,75,.01)],accent,2)
            stroke(s,[(493,77,.04),(542,69,1.12),(580,61,.62),(625,52,.04)],ink,2)
        if O:
            stroke(s,[(482,94,.11),(539,85,1.1),(596,78,1.6),(677,70,.05)],ink,2.7)
            stroke(s,[(519,91,.08),(569,87,4.4),(637,84,12.2),(679,81,.2)],accent,2)
            stroke(s,[(540,111,.06),(572,120,1.49),(615,136,.11)],ink,2.6)
            stroke(s,[(560,66,.04),(590,61,1.21),(636,54,3.7),(682,48,.1)],accent,2)
            stroke(s,[(545,155,.09),(588,163,1.14),(671,170,.1)],ink,2)
            stroke(s,[(572,26,.01),(601,21,.98),(621,17,.06)],ink,2.6)
