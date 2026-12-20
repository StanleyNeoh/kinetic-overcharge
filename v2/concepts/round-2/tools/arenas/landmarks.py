"""Architectural details in arena coordinates. Decorative lighting is excluded from collision."""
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


def stripe(p,width,length,hue,rot):
    # One face per arm, sharing a clean mitre at the point.
    for k in BOTH:
        points=[p+rot@V((x*k,.014,z)) for x,z in ((0,0),(width,length),(width,length+.52),(0,.52))]
        solid(points, [(3,2,1,0) if k==1 else (0,1,2,3)],hue,'Enamel')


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
    for i in range(0,int(length)-3,7):
        stripe(p+rot@Z*(i-length*.5+2),2.32,1.08,hue,rot)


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


def planter(p, w, k=1):
    box(p,(w,1.25*k,2.2*k),WHITE,'Marble')
    box(p+Y*.56*k,(w+.06,.17*k,2.3*k),BRASS)
    for j in range(int(w/k)):
        q = p+X*(j*k-w*.5+.5*k)+Y*.98*k
        tone = rng.choice(['436659','677e37','92ad30','325344'])
        tube(q,k*.82,k*rng.uniform(1,2.3),tone,'Grass',6,top=k*.54)
        if j%3==0:
            tube(q+Z*k-Y*rng.uniform(.54,1.7)*k,.12*k,k*rng.uniform(2,4),tone,'Grass',5,top=.48*k)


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
