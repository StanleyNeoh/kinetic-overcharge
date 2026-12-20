"""Architectural details in arena coordinates. Paint and machinery carry no collision."""
from mesh import *

BOTH = (-1,1)
HORIZONTAL = turn(X, pi/2)


def cliff(p,r,t,h,n,rot,paint,kind):
    # Break up the flanks between the exact V1 polygon corners. End caps remain level.
    from mathutils import noise
    length = 4 if kind=='Alpine' else 2
    count = n*length
    levels = max(3,min(16,round(h/24)))
    points = []
    rays = [rot@(Z*cos(i*tau/n)+X*sin(i*tau/n)) for i in range(n)]
    for j in range(levels+1):
        f=j/levels
        rad=r*(1-f)+t*f
        for i in range(count):
            k=i//length
            ray=rays[k].lerp(rays[(k+1)%n],(i%length)/length)
            q=p+ray*rad+Y*(f-.5)*h
            ridges=noise.noise(q*V((.033,.009,.033)))
            detail=noise.noise(q*.133)
            drift=(ridges*.23+detail*.08)*min(1,j,levels-j)
            q+=ray*drift*min(160,rad)
            if kind=='Alpine':
                q+=ray*rad*.15*abs(sin(i*1.7))*min(1,j,levels-j)
                q+=Y*(ridges*4+detail*2)*min(1,j,levels-j)
            points.append(q)
    faces=[]
    for j in range(levels):
        for i in range(count):
            a=j*count+i
            b=j*count+(i+1)%count
            faces.extend([(a,b,b+count),(a,b+count,a+count)])
    for j in [0,levels]:
        center = len(points)
        points.append(p+Y*(.5 if j else -.5)*h)
        for i in range(count):
            tri = (center,j*count+i,j*count+(i+1)%count)
            faces.append(tri if j else tri[::-1])
    solid(points,faces,paint,kind)


def beacon(p, hue, k=1):
    for y,r,h,c,kind in [(.07,.34,.14,INK,'Enamel'),(.2,.22,.2,GUN,'Enamel'),
                          (.56,.17,.65,hue,'Light'),(.94,.21,.11,INK,'Enamel'),
                          (1.01,.14,.06,hue,'Light')]:
        tube(p+Y*y*k, r*k, h*k, c, kind, 8)


def lane(p, width, length, hue, rot=I):
    for side in BOTH:
        x = side*width*.5
        for offset,w,c,kind in [(0,.14,WHITE,'Enamel'),(.32,.13,hue,'Light'),(.83,.67,INK,'Enamel')]:
            box(p+rot@V((x+side*offset,.062,0)),(w,.035,length),c,kind,rot)
        for i in range(0,int(length)-3,7):
            at = p+rot@V((x+side*.88,.08,i-length*.5+2))
            box(at,(.42,.05,1.4),hue,'Light',rot)
        for i in range(0,int(length)-3,14):
            beacon(p+rot@V((x+side*1.6,.075,i-length*.5+2)),hue,.86)
        for i in range(0,int(length)-3,5):
            at = p+rot@V((side*1.1,.067,i-length*.5+2))
            box(at,(2.64,.034,.52),hue,'Enamel',rot@turn(Y,-side*.49))


def truss(p, length, height, color, rot=I, bays=10, w=.46):
    for s in BOTH:
        box(p+rot@Y*(height*.5*s),(length,w*1.7,w*1.5),color,'Enamel',rot)
    for i in range(bays):
        a = V((length*(i/bays-.5),(-1)**i*height*.5,0))
        b = V((length*((i+1)/bays-.5),-a.y,0))
        beam(p+rot@a,p+rot@b,w,color)


def dish(p,k):
    # Receiver bowl with a tripod, a central feed and a striped pedestal.
    tube(p+Y*2*k,1.1*k,4*k,INK,n=10,top=.7*k)
    rot = turn(Z,-.7)
    for i in range(4):
        tube(p+Y*4*k+rot@Y*(i*.45*k),(.55+i)*k,.46*k, WHITE if i!=1 else GUN,
             n=20,top=(1.55+i)*k,rot=rot)
    tip = p+Y*4*k+rot@Y*(4.5*k)
    for j in range(3):
        beam(p+Y*4*k+rot@(Y*1.85+turn(Y,j*tau/3)@X*4.4)*k,tip,.105*k,INK)
    tube(tip,.34*k,.94*k,ORANGE,n=8,rot=rot)


def clad(slug,p,size,rot,kind):
    w,h,d = size
    if slug == 'overcharge':
        if h>24 and w<=12 and d<=18:
            for side in BOTH:
                for u in BOTH:
                    box(p+V((side*(w*.5-.33),0,u*(d*.5+.04))),(.26,h,.16),GUN)
            for offset,c in [(1,INK),(2,BRASS),(4,'60cbfc'),(5,INK)]:
                box(p+Y*(h*.5-offset),(w+.23,.36,d+.23),c,'Light' if offset==4 else 'Enamel')
            for j in range(0,int(h-8),8):
                box(p+Y*(j-h*.5+2),(w+.15,.23,d+.15),ALLOY)
    if kind in ('Glass','Neon'):
        c = 'dba367' if kind=='Glass' else INK
        for s in BOTH:
            for q in BOTH:
                box(p+rot@V((s*(w*.5-.74),0,q*(d*.5+.3))),(1.6,h,.92),c,rot=rot)
            box(p+rot@Y*(s*(h*.5-2)),(w+1,1.7,d+1),c,rot=rot)
    if kind=='Container' and abs(p.x)<60:
        for s in BOTH:
            box(p+Y*(s*3.74),(22.4,.45,36.4),GUN)
            for u in BOTH:
                box(p+V((s*10.8,0,u*18)),(.5,8,.6),INK)
                box(p+V((s*6,0,u*18.08)),(.23,7.6,.24),ALLOY)
                box(p+V((s*7.5,1.4,u*18.1)),(2.1,1.8,.14),WHITE)
    if slug=='orbit' and w==7:
        for s in BOTH:
            box(p+rot@Z*(s*(d*.5+.08)),(5.7,h*.78,.3),INK,rot=rot)
            box(p+rot@Z*(s*(d*.5+.29)),(4.9,h*.69,.23),WHITE,rot=rot)
            box(p+rot@V((-2.8,0,s*(d*.5+.45))),(.57,h*.72,.4),LILAC,'Light',rot)
            box(p+rot@V((3.1,0,s*(d*.5+.35))),(.6,h*.18,.4),YELLOW,rot=rot)
        box(p-rot@X*3.56,(.3,h*.61,d*.23),LILAC,'Light',rot)
    if slug=='avalanche' and w==78 and h==7:
        for s in BOTH:
            for x in range(-33,37,6):
                box(p+V((x,6,s*21.52)),(4.6,2,.18),'ffd497','Light')
            for y in [-3,3,10,13]:
                box(p+Y*y,(78.7,.46,45.7),INK)
        truss(p-Z*22-Y*7,66,7,ORANGE)
        dish(p+V((2,16,0)),2)


def round_detail(slug,p,r,t,h,color):
    if slug == 'freefall' and color == 'd7bc94':
        for u in [.09,.22,.66,.83,.9]:
            radius=r+(t-r)*u
            tube(p+Y*h*(u-.5),radius*1.09,.32,rng.choice([BRASS,WHITE,ALLOY]),n=12)
        for i in range(8):
            v = turn(Y,i*tau/8)@Z
            beam(p-Y*h*.4+v*(r*.96), p+Y*h*.4+v*(t*1.01),.29,'fff6e9')
    if slug=='undertow' and color=='e74b23' and r>=4:
        for y in range(0,int(h),10):
            tube(p+Y*(y-h/2),r+.16,.89,INK)
        if p.y-h/2 < -10:
            tube(V((p.x,-10,p.z)),r+.25,.73,BLUE,'Light')
    if slug=='orbit' and h>60:
        for i in range(6):
            tube(p+Y*h*(i/6-.48),r+.2,1.2,'968ffb' if i%2 else INK,'Light' if i%2 else 'Enamel')


def overcharge():
    center = Y*24
    for s in BOTH:
        lane(V((0,12,111*s)),13,45,MINT,turn(Y,0 if s>0 else pi))
        lane(V((0,6.08,70*s)),13,36,MINT,turn(X,-s*.32175)@turn(Y,0 if s>0 else pi))
        lane(V((0,.01,30*s)),13,38,MINT,turn(Y,0 if s>0 else pi))
        for depth,r,w,c,kind in [(6.54,23,3.9,INK,'Enamel'),(6.74,23.16,3.38,WHITE,'Porcelain'),
                                  (6.88,24.58,.18,BRASS,'Enamel'),(6.86,21.56,.28,BLUE,'Light'),
                                  (4.06,20.3,.45,INK,'Enamel')]:
            rim(center+Z*depth*s,r,w,.27,c,kind,n=64,gap=.028)
        for i in range(16):
            rot=turn(Z,tau*i/16)
            p=center+rot@X*23+Z*s*7.04
            box(p,(3.86,.79,.49),GUN,rot=rot)
            for k in BOTH:
                box(p+rot@X*k*1.15+Z*.3*s,(.75,.33,.16),MINT,'Light',rot)
        truss(V((0,22.96,3.58*s)),119,1.45,BRASS,bays=54,w=.18)
        for q in BOTH:
            for x in (42,62,82):
                p = V((x*s,31.61,q*10.04))
                box(p,(18,.74,.55),INK)
                box(p+Z*q*.32,(17,.12,.2),MINT,'Light')
                for i in range(-7,8,2):
                    box(p+X*i-Y*6.8,(1.74,.32,.38),BRASS)
        dish(V((82*s,32.5,0)),1.3)
        for q in BOTH:
            for x in (42,62,82):
                planter(V((s*x,32.86,q*8.91)),13,.68)
        for i in range(8):
            q=V((s*19,1+i*4.6,s*34))
            box(q+Z*2.54*s,(4.6,3.88,.22),GUN)
            for j in range(4):
                box(q+V((0,j*.69-1.03,2.75*s)),(3.52,.18,.21),ALLOY)
        # Recessed service strips and ventilation grilles on the two Sector towers.
        for z in range(65,80,3):
            q=V((-17.9*s,19, z*s))
            box(q,(.32,31,2.3),GUN)
            for y in range(-12,13,2):
                box(q+V((s*.21,y,0)),(.27,.74,1.91),'7b99b5')
            box(q+V((s*.29,-4,0)),(.16,.42,2.04),AMBER,'Light')
        for y in [5,14,32]:
            box(V((-24*s,y,72*s)),(13,.61,18.49),BRASS)
        for i in range(3):
            q=V((s*(34+i*20),32.45,9*s))
            tube(q+Y*1.8,.09,3.6,INK,n=6)
            box(q+Y*3.02,(.97,1.26,.12),YELLOW)
        for i in range(-6,7):
            box(V((i*2,-1.12,s*4.94)),(.85,.15,.45),MINT,'Light')
    # Suspend a compact gyroscope above the walkable bridge.
    core = Y*32
    for i in range(3):
        rim(core,5.2+i*.8,.49,.57,[BRASS,WHITE,BLUE][i],'Light' if i==2 else 'Enamel',
            turn(X,.68+i*.6)@turn(Y,i*1.26),n=32)
    for s in BOTH:
        tube(core+Y*s*2.1,2.36 if s==1 else .06,4.2,'479cff','Arc',10,.06 if s==1 else 2.36)
    tube(Y*40,.53,7,BLUE,'Light')
    for side in BOTH:
        for i in range(6):
            x=side*(120+i*45)
            tube(V((x,-9,-825)),148,340+80*sin(i*4), '7191a1','Crag',9,112)
    for i in range(9):
        a=(i+1)*pi/10
        p=center+V((cos(a),sin(a),0))*24.64
        tube(p+Y*.4,.85,.95,'79964b','Grass',7,.54)
        for s in BOTH:
            tube(p+V((0,-.45,7.02*s)),.17,rng.uniform(1.3,3.6),'598240','Grass',6,.51)


def dress(slug,layout):
    if slug=='overcharge':
        overcharge()
    elif slug=='vertigo':
        vertigo()
    elif slug=='neon-district':
        neon()
    elif slug=='orbit':
        orbit()
    elif slug=='velocity':
        velocity()
    elif slug=='undertow':
        undertow()
    elif slug=='reactor':
        reactor()
    elif slug=='rift':
        rift()
    elif slug=='freefall':
        freefall(layout)
    elif slug=='avalanche':
        avalanche()
    if slug not in ('overcharge','velocity'):
        lane(V(layout['start'])-Y*.9,15,26,{'neon-district':PINK,'orbit':LILAC}.get(slug,AMBER))


def planter(p, w, k=1):
    box(p,(w,1.25*k,2.2*k),WHITE,'Marble')
    box(p+Y*.56*k,(w+.06,.17*k,2.3*k),BRASS)
    for j in range(int(w/k)):
        q = p+X*(j*k-w*.5+.5*k)+Y*.98*k
        tone = rng.choice(['436659','677e37','92ad30','325344'])
        tube(q,k*.82,k*rng.uniform(1,2.3),tone,'Grass',6,top=k*.54)
        if j%3==0:
            tube(q+Z*k-Y*rng.uniform(.54,1.7)*k,.12*k,k*rng.uniform(2,4),tone,'Grass',5,top=.48*k)


def vertigo():
    gold = 'e0a252'
    for side in BOTH:
        for p in [V((98*side,169,0)),V((94*side,169,154*side))]:
            for s in BOTH:
                for z in range(-37,38,12):
                    q = p+V((s*33.88,42,z))
                    for dx,w,c in [(0,1.1,gold),(-s*.67,.36,INK),(-s*.98,.21,'ffda76')]:
                        box(q+X*dx,(w,84,1.6),c,'Light' if w<.3 else 'Enamel')
                    box(q+Y*40,(3.1,4.6,3.6),gold)
                for z in [-32,0,32]:
                    planter(p+V((s*31,.9,z)),4,1.45)
                for x in (10,10.5,25):
                    box(p+X*x*s+Y*.055,(.23,.08,84),gold)
                for i in range(3):
                    q = p+Y*(20+i*15)+X*33*s
                    box(q,(1.75,.56,78),gold)
            for z in [-39,0,39]:
                q = p+Y*50+Z*z
                for radius,depth,c in [(33,1.4,BRASS),(32.1,.43,'fff1b1'),(31.2,.6,BRASS)]:
                    rim(q,radius,depth,1.45,c,'Light' if c=='fff1b1' else 'Enamel',n=48,steps=24)
            for s in BOTH:
                box(p+V((0,1.2,s*42)),(94,.31,.26),'ffde92','Light')
        for y in [72,145,321]:
            p = V((0,y,31*side))
            truss(p,112,3,gold,bays=22)
            for s in BOTH:
                box(p+V((0,.6,s*7.1)),(163,.37,.32),'ffeaae','Light')
    for z in range(-4,5):
        for s in BOTH:
            p = V((s*21,480,612+4*z))
            box(p+Y*6,(.73,12,.76),gold)
            box(p+Y*5,(1,6,1),'fff8c7','Light')
    for z in (592,612,632):
        rim(V((0,490,z)),21,1.1,.72,gold,n=40,steps=20)


def neon():
    for s in BOTH:
        for j in range(-2,3):
            p = V((48*s,0,70*j))
            hue = BLUE if j*s<0 else PINK
            for y in [12,55,84]:
                q = p+V((-23*s,y,0))
                box(q,(.45,1.25,54),INK)
                box(q-X*.27*s+Y*.37,(.25,.41,53),hue,'Light')
                for i in range(-24,25,6):
                    beam(q+Z*i-Y,q+V((8*s,-8,i)),.75,ALLOY)
                    box(q+V((1*s,1.23,i)),(.4,.45,1.1),AMBER,'Light')
                for k in [2,3]:
                    box(q+V((k*s,1.047,0)),(.18,.08,54),hue,'Light')
            for x in (32,33,34):
                box(V((s*x,46,70*j+25.25)),(.31,90,.51),GUN)
            # Edge-lit lightboxes with individual diagonal motifs and a barcode lip.
            q = p+V((-17.34*s,34,8))
            box(q,(.66,31,10),INK)
            box(q-X*.42*s,(.22,29,9),hue,'Light')
            for i in range(6):
                box(q+V((-s*.67,i*4.5-11,0)),(.11,1.65,9.2),INK,rot=turn(X,.48*s))
            for i in range(12):
                box(q+V((-s*.66,14,.67*i-4)),(.16,1.35,.29),WHITE)
            for offset in [0,13]:
                q = V((s*31,66+offset,70*j-17))
                box(q,(.87,9,11),GUN)
                for i in range(6):
                    box(q+V((-s*.59,i-2.5,0)),(.51,.34,10),LILAC if i%2 else hue,'Light')
        for y in (30,70):
            at=V((0,y,s*24))
            for z in BOTH:
                truss(at+Z*z*5.2,65,2.55,ALLOY,bays=20,w=.33)
                box(at+V((0,1.31,z*5.52)),(65,.4,.24),hue if y==30 else BLUE,'Light')
        for i in range(9):
            q=V((s*64,65+i*18,300-80*i))
            box(q,(1,15,21),INK)
            for k in range(5):
                box(q+V((-s*.63,k*2.7-5,0)),(.26,1.42,19),PINK if i%2 else BLUE,'Light')
        lane(V((0,12,s*100)),26,35,PINK if s==1 else BLUE,turn(Y,0 if s>0 else pi))


def orbit():
    for i in range(8):
        rot=turn(Y,i*pi/4)
        p = rot@Z*406
        lane(p,26,485,YELLOW,rot)
        for s in BOTH:
            for j in range(8):
                q = p+rot@V((20.8*s,-2,j*62-217))
                truss(q,61,3.3,ALLOY,rot@turn(Y,pi*.5),bays=8)
                box(q+rot@V((.46*s,1.1,0)),(1.1,.92,19),WHITE,rot=rot)
        if i%2:
            dish(rot@Z*656+Y*264,4)
            for s in BOTH:
                for j in range(-4,5):
                    box(rot@V((116*s+j*18,124,656)),(1.6,64,6.56),WHITE,rot=rot)
    for s in BOTH:
        p=V((s*54,86,0))
        dish(p,2.7)
        for y in [0,10,31,49,57,70]:
            tube(V((p.x,y,0)),16.32,1.62,LILAC if y==57 else GUN,'Light' if y==57 else 'Enamel',24)
    for radius in [300,590]:
        for r in (radius-21,radius+21):
            rim(-Y*.5,r,.88,1.2,AMBER,'Light',HORIZONTAL,n=96,gap=.27)


def crane(p, s, c=YELLOW):
    for z in BOTH:
        truss(p+V((-32*s,0,7.15*z)),152,5,c,bays=32,w=.74)
        box(p+V((-32*s,-2.85,7.18*z)),(152,.47,.4),INK)
        for i in range(10):
            box(p+V((s*(34-i*15),-3.19,7.24*z)),(4,.41,.68),AMBER,'Light')
    for x in [-85,-83]:
        for z in BOTH:
            beam(p+V((x*s,0,z*5)),p+V((x*s,-29,z*5)),.36,GUN)
    q = p+V((-84*s,-31,0))
    for i in range(-8,9,4):
        box(q+X*i,(1.2,3.25,12.1),INK,rot=turn(Z,.41))
    for z in BOTH:
        for x in [-22,-8,8,22]:
            beam(p+V((s*x,3,z*7)),p+V((s*16,19,z*7)),.24,INK)


def velocity():
    lane(V((0,0,0)),20,100,YELLOW)
    for side in BOTH:
        crane(V((112*side,86,-48*side)),side)
        crane(V((264*side,112,-252*side)),side,ORANGE)
        lane(V((0,12,100*side)),24,34,YELLOW, turn(Y,0 if side>0 else pi))
        lane(V((0,0,267*side)),20,285,YELLOW,turn(Y,0 if side>0 else pi))
    for p in [V((8,0,-242)),V((-5,0,254))]+[V((265*s,0,z)) for s in BOTH for z in [-186,154]]:
        for s in BOTH:
            for y in [4,9,22,27]:
                box(p+V((s*34.7,y,0)),(.69,.77,144),INK)
            for z in range(-72,73,24):
                for y in range(2,8,2):
                    box(p+V((31*s,y,z)),(.23,1.1,3.6),INK,rot=turn(X,.48))
                box(p+V((26*s,24,z)),(11,.72,.84),AMBER,'Light')
                beam(p+V((31*s,17,z)),p+V((22*s,29,z)),1.1,YELLOW)
                for x in (6,16):
                    box(p+V((s*x,28,z)),(6,.36,1.08),'ffedb4','Light')
        for s in BOTH:
            truss(p+V((0,24,s*73.75)),68,5,GUN,bays=23)
            box(p+V((0,21,s*73.9)),(68,.46,.26),YELLOW,'Light')


def undertow():
    for s in BOTH:
        crane(V((265*s,100,s*42)),s)
        crane(V((460*s,178,-420*s)),s,ORANGE)
        for x,y,z,w in [(216*s,24,0,142),(0,20,498*s,118),(460*s,54,-420*s,128),(420*s,34,360*s,96)]:
            p=V((x,y,z))
            for i in range(4):
                rot=turn(Y,i*pi/2)
                truss(p+rot@Z*(w*.5+.3)-Y*3,w,5.32,ALLOY,rot,20,.52)
                box(p+rot@Z*(w*.5+.6)-Y*.68,(w,.41,.43),AMBER,'Light',rot)
                for j in range(-4,5):
                    q=p+rot@V((j*w*.106,-5,w*.5+.7))
                    box(q,(3.6,.57,.75),AMBER,'Light',rot)
                    beam(q+Y*5,q+Y*6.65,.24,YELLOW)
                box(p+rot@Z*(w*.5)-Y*(-1.6),(w,.25,.25),YELLOW,rot=rot)
                for u in BOTH:
                    start=p+rot@V((0,-6,w*.38))
                    end=p+rot@V((u*w*.38,-y-11,w*.38))
                    beam(start,end,1.54,GUN)
                    q = p+rot@V((u*w*.38,-10,w*.38))
                    tube(q,7.57,1.04,ALLOY)
                for offset in (0,5,10):
                    box(p+rot@V((0,-6,w*.5-6-offset)),(w-12,1.31,1.33),ORANGE,rot=rot)
            for j in range(5):
                q=p+V(((j-2)*13,-5.7,0))
                box(q,(.63,1,w),GUN)
    # Tessellated sea, animated separately from static structures.
    n=184
    points=[V(((i-n/2)*45,-1690,(j-n/2)*45)) for j in range(n+1) for i in range(n+1)]
    faces=[(i,i+n+1,i+n+2,i+1) for j in range(n) for i in range(j*(n+1),j*(n+1)+n)]
    solid(points,faces,'124071','Sea')


def reactor():
    for tier in range(8):
        y=65+195*tier
        for radius,dy,width,depth,c in [(80,0,1,2,AMBER),(81,-3,2,1,GUN),(269,37,1.5,2.6,AMBER),
                                       (281,128,2,2,AMBER),(39,14,1.7,3,BLUE),(40,-14,2,3,BLUE)]:
            rim(Y*(y+dy),radius,width,depth,c,'Enamel' if c==GUN else 'Light',HORIZONTAL,n=48,gap=.09)
        for i in range(16):
            rot=turn(Y,tau*i/16)
            p=rot@Z*80+Y*y
            truss(p,31,6,BRASS,rot,6,.68)
            box(p+Y*6,(32,.61,.71),YELLOW,rot=rot)
            for dx in [-12,-4,4,12]:
                box(p+rot@X*dx+Y*4,(.45,4,.49),YELLOW,rot=rot)
            for s in BOTH:
                box(rot@V((0,y+s*10,39)),(6,12,2.4),GUN,rot=rot)
                box(rot@V((0,y+s*9,40.35)),(3,4,.72),AMBER,'Light',rot)
            if tier<3:
                truss(rot@Z*268+Y*(y+36),105,6,ALLOY,rot,14,.69)
                rot=turn(Y,tau*(i+.5)/16)
                q = rot@Z*345+Y*(y+85)
                rim(q,28,4,4,BRASS,'Light',rot,n=32)
                tube(q+rot@Z*3,27,1,INK,n=28,rot=rot@HORIZONTAL)
                tube(q,5,4,YELLOW,'Light',n=12,rot=rot@HORIZONTAL)
                for j in range(7):
                    r=rot@turn(Z,tau*j/7)
                    box(q+r@X*14,(21,8,2),WHITE,rot=r@turn(Z,.3))
                for s in BOTH:
                    tube(q+rot@X*(s*36),2.3,101,BRASS,n=10)
                    for y0 in [-41,-18,18,41]:
                        tube(q+rot@X*(s*36)+Y*y0,2.62,2,YELLOW,'Light',n=10)
    for i in range(12):
        theta=tau*i/12
        rot=turn(Y,theta)
        p=rot@Z*99
        for j in range(3):
            box(p+Y*.066+rot@Z*(j*3),(9,.13,.5),AMBER,'Light',rot)


def peaks(p,r,h,ice):
    # Irregular outcrops break up the long planar faces of the collision hull.
    for i in range(9):
        a = i*tau/9+.13
        q=p+V((sin(a),0,cos(a)))*r*rng.uniform(.58,.81)
        height=h*rng.uniform(.28,.69)
        radius=r*rng.uniform(.16,.34)
        cliff(q+Y*.48*height,radius*1.15,radius*(.05 if ice else .79),height,5,turn(Y,a),
              'dce6ff' if ice else 'bd6846','Alpine' if ice else 'Sandstone')


def avalanche():
    peaks(V((0,0,-882)),272,670,True)
    for s in BOTH:
        for i in range(9):
            z=i*181-724
            p=V((s*(402+59*sin(i*1.55+s)),0,z))
            peaks(p,235,429+212*sin(i*2.7+s),True)
        for i in range(7):
            p=V((67*s,12,132))+V((0,318,542))*(.46+.021*i)
            for j in range(3):
                box(p+V((-s*4.1,14+j*4,0)),(.43,2.21,6.8),INK,rot=turn(X,.61))
            beam(p+Y*40,p+V((-16*s,58,0)),3.24,ALLOY)
            box(p+V((-23*s,56,0)),(17,.86,2.23),AMBER,'Light')
        for j in range(29):
            q=V((s*(83+41*sin(j*1.2)),0,61-j*29))
            h=14+7*sin(j*1.89+s)
            for l in range(4):
                r=h*(.42-.066*l)
                tube(q+Y*h*(.4+l*.19),r,.43*h,'2d5160',n=8,top=.1)
                tube(q+Y*h*(.46+l*.19),.96*r,.42*h,'f4faff','Snow',8,.08)
    for a,b in [(V((87,12,132)),V((87,330,674))),(V((-75,0,64)),V((-75,176,-601)))]:
        for s in BOTH:
            shift = V((s*11,45,0))
            beam(a+shift,b+shift,.36,INK)
            for i in range(8):
                p=a.lerp(b,(i+.5)/8)+shift-Y*11
                for j in [-4,0,4]:
                    box(p+Z*j,(9.43,5,.29),ALLOY)
                box(p-Y*2,(9.28,.4,11.38),AMBER,'Light')
        for i in range(5):
            p=a.lerp(b,i/4)+Y*44
            truss(p,27,4,INK,w=.29)
    for p in [V((91,0,-178)),V((-82,0,-428)),V((-58,330,751))]:
        for s in BOTH:
            truss(p+Z*17.19*s+Y*6,66,10,ALLOY,bays=16,w=.64)
            for y in [8,13,28]:
                box(p+V((0,y,s*22.66)),(77,.39,.26),AMBER,'Light')
            for x in range(-36,37,6):
                beam(p+V((x,0,s*17)),p+V((x+2,11,s*21)),.72,ORANGE)
        beacon(p+V((-19,72,0)),ORANGE,2)


def rift():
    for s in BOTH:
        for i in range(15):
            z=105*i-735
            p=V((s*(610+53*sin(i*1.6)),0,z))
            peaks(p,151,320+164*sin(i*2.4+s),False)
        for z in [-59,-27]:
            truss(V((125*s,94,z)),164,6,'a34623',bays=24,w=.92)
            for i in range(12):
                box(V((s*(45+i*13),98,z)),(4,.8,3.4),YELLOW)
                box(V((s*(45+i*13),100,z)),(.46,5,.58),GUN)
            box(V((125*s,102,z)),(164,.41,.62),BRASS)
            for i in range(7):
                q=V((43*s,91,z+i*.27))
                beam(q,q+V((-s*rng.uniform(1,16),rng.uniform(-22,11),rng.uniform(-3,3))),.73,BRASS)
            for i in range(3):
                q=V((47*s,89,z+2*i))
                for k in range(8):
                    r=q+V((-s*(1.2-.13*k),-3,.3*sin(k)))
                    beam(q,r,.26,INK)
                    q=r
        for j in range(31):
            z=j*43-675
            x=s*32+116*sin(z/132) if abs(z)>166 else s*25
            beacon(V((x,0,z)),AMBER,2.82)
        for i in range(95):
            z=rng.uniform(-750,750)
            x=s*rng.uniform(70,130)+(116*sin(z/132) if abs(z)>166 else 0)
            tube(V((x,.84,z)),rng.uniform(1,5),rng.uniform(2,7),'d3805e','Sandstone',7,.75)
    for x,z,r in [(-90,-246,87),(103,-600,72),(405,282,79)]:
        for i in range(28):
            a=(i+.5)*pi/28
            q=V((x+r*cos(a),r*sin(a),z))
            box(q,(r*rng.uniform(.27,.41),r*.17,r*rng.uniform(.52,.66)),rng.choice(['cb7658','a35a47','d9855b']),
                'Sandstone',turn(Z,a))


def freefall(layout):
    def fall(p,w):
        h=p.y+1560
        for j in range(5):
            q=p+V(((j-2)*w*.39,0,rng.uniform(-2,2)))
            tube(q-Y*h*.5,w*.18,h,'34cdff','Waterfall',8,w*.31)
            tube(q,w*.36,w*.22,'dbfffa','Waterfall',8,w*.26)
    def chain(a,b):
        # Alternate the plane of adjacent links along the catenary.
        count = max(3,round((b-a).length/11))
        for i in range(count):
            t=(i+.5)/count
            tangent=b-a-Y*60*(1-2*t)
            p=a.lerp(b,t)-Y*60*t*(1-t)
            rot=tangent.to_track_quat('X','Y').to_matrix()@turn(X,(i%2)*1.57)
            rim(p,6,1.79,2.3,'5f4742','Iron',rot,n=10)
    box(V((0,610.01,659)),(19,.04,27),'d6cfaa','Marble')
    for s in BOTH:
        chain(V((105*s,-5,60*s)),V((182*s,36,94*s)))
        chain(V((182*s,36,94*s)),V((185*s,297,0)))
        chain(V((185*s,280,0)),V((300*s,85,132*s)))
    for i in [2,6,10,14]:
        fall(turn(Y,i*tau/16)@Z*124+Y*320,16)
    for i in range(16):
        if i in (0,8): continue
        rot=turn(Y,i*tau/16)
        for j in range(9):
            p=rot@V((j*8-32,320,122+rng.uniform(-3,3)))
            k=rng.uniform(4,9)
            h=rng.uniform(31,76)
            tube(p-Y*(h*.5+1),k*.49,h,'928986','Crag',7,k*1.43)
            tube(p,k*1.39,rng.uniform(1,5),'7c9c26','Grass',7,k*1.15)
            if j%2:
                tube(p-rot@Z*10-Y*8,.74,21,'498046','Grass',6,3.32)
        if i%4==3:
            chain(rot@Z*127+Y*317,turn(Y,(i+2)*tau/16)@Z*127+Y*317)
    for item in layout['shapes']:
        p=V(item['at'])
        if item['color']=='99eb92' and 'tube' in item:
            r=item['tube'][1]
            p.y+=r*.05
            fall(p+V((.73*r,0,-.61*r)),r*.16)
            # Hanging limestone, grass hummocks and separate stratified shelves.
            for i in range(18):
                if p.y>605 and abs(p.x)<1 and i==9: continue
                rot=turn(Y,i*tau/18)
                q=p+rot@Z*r*.875
                h=r*rng.uniform(.21,.59)
                tube(q-Y*(h*.5+.23),r*.047,h,'b2a397','Crag',6,r*.149)
                tube(q,r*.117,1.85,'8eac36','Grass',8,r*.087)
                if i%2:
                    tube(q+rot@Z*r*.12-Y*6,1.08,16,'577a38','Grass',6,3.1)
        if item['color']=='e99c3c' and 'box' in item and item['box'][0]>30:
            planter(p+Y*1.2,item['box'][0]*.69,1.51)
    for i in range(8):
        p=turn(Y,tau*i/8)@Z*1050+Y*(306+210*sin(i*4))
        tube(p-Y*85,30,170,'b1a995','Crag',9,107)
        tube(p,106,7,'96b541','Grass',10)
        rim(p+Y*5,52,12,18,'ffdfbd','Marble',turn(Y,i*tau/8),n=26,steps=13)
        fall(p-Z*84,18)
