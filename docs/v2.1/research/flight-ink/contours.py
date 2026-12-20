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


def neck(R,H,O,skin):
    shade=p.paint('Jaw penumbra',pigment=(.275,.092,.057) if O else (.36,.112,.073) if H else (.47,.184,.104),glow=.19)
    accent=p.paint('Neck | tendon shade',pigment=(.185,.055,.034) if O else (.33,.102,.059),glow=.16)
    ink=p.paint('Neck | contour',pigment=(.067,.018,.017) if O else (.135,.042,.028),glow=.16)
    knots=[(448,66,75,1084),(517,87,111,1076),(556,98,116,1070),
           (591,105,122,1077),(636,109,119,1060),(688,116,125,1062),
           (738,136,151,1071),(765,158,170,1080),(783,173,154,1084),
           (807,196,134,1084),(863,210,124,1081)]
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
            # Thick nape and flaring trapezius. Leave room for the mandibular
            # angle in front of the mastoid where the head meets the neck.
            # Tuck the nape into the armour below the rear collar rim.
            rx*=p.interp([(448,1.48),(510,1.54),(575,1.76),(630,1.82),(689,1.44),(738,1.29)],y)[0]
            tuck=min(1,max(0,(y-595)/69))
            rf*=1.27+(.22-.46*tuck)*max(0,-cos(a))
            cy=(1076-.113*(y-448))*(1-tuck)+(cy-19)*tuck
            ridge=exp(-((abs(a)-1.15+.0038*(y-480))/.17)**2)
            offset+=8*ridge*min(1,max(0,(y-475)/68))
        return Vector(p.pos((rx+offset)*sin(a),cy+(rf+offset)*cos(a),y))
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
        for y in range(path[0][0],path[-1][0]+1,4):
            angle,r=p.interp(path,y)
            radius=150 if O else (83 if H else 118)
            rows.append([(surface(side*(angle*pi/180+k*r/radius),y,lift),(0,0)) for k in (-1,0,1)])
        p.patch('Portrait | neck ink',rows,material,'neck',flip=side<0)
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
