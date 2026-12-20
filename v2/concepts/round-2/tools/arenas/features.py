"""Landmark equipment, architectural silhouettes and distant context."""
from mesh import *
from landmarks import BOTH, HORIZONTAL, crane, dish, truss, planter, cliff, lane, beacon


def column(p,h,r):
    tube(p+Y*h*.5,r,h,'e6ddc7','Marble',12,r*.78)
    for y in (1.1,h-1.1):
        box(p+Y*y,(r*2.8,2.2,r*2.8),'f3e6cd','Marble')
    for y in (3,h-3):
        tube(p+Y*y,r*1.14,1.28,BRASS,'Enamel',12)


def stone(s):
    ice=s.slug=='avalanche'
    island=s.slug=='freefall'
    mat='Alpine' if ice else ('Crag' if island else 'Sandstone')
    tone='8ba3c3' if ice else ('9e9285' if island else '934132')
    w,d,lo,hi=s.w,s.d,s.lo,s.hi
    base=lo-96 if island else -560
    r=min(w,d)*.44
    cliff(s.p+Y*((lo+base)*.5),r*(.27 if island else 1.38),r,lo-base,10,I,tone,mat)
    if ice: return
    # Offset strata leave the outer cliff paths accessible.
    for sign in BOTH:
        center=s.p+X*(w*.234)*sign
        radius=min(w*.19,d*.26)
        top=hi-9 if sign<0 else s.levels[-2]-6
        if s.name=='River arch': top=hi-28
        cliff(center+Y*((lo+top)*.5-4),radius,radius*.76,top-lo+8,9,I,tone,mat)
        for z in BOTH:
            p=s.at(sign*(w*.5-11),0,z*(d*.5-11))
            if island:
                column(p+Y*(lo-6),hi-lo+6,3.2)
            else:
                box(p+Y*((lo+hi)*.5-8),(6,hi-lo+16,6),'703f32','Iron')
                for j in range(lo,hi-24,30):
                    beam(p+Y*j,p+Y*(j+22)-X*sign*18,2.8,'85493c')
        for y in s.levels:
            if island:
                p=s.at(-w*.23,y,-sign*d*.41)
                for j in range(4):
                    column(p+X*(j*10),rng.uniform(9,23),1.68)
                planter(p+X*19+Y*.5,31,1)
            else:
                for j in range(3):
                    box(s.at(-w*.29+j*9,y+3.6,sign*d*.34),(8,7,10),rng.choice(['cf8557','d59773','ab603f']),'Sandstone')


def piers(s):
    for x in BOTH:
        for z in BOTH:
            c=s.at(x*s.w*.34,0,z*s.d*.32)
            tube(c+Y*(s.hi-269)*.5,8,s.hi+269,'84584c','Iron',16,5.3)
            for y in (-238,-232,*s.levels):
                tube(c+Y*(y-3),8.3,1.45,'37ebff' if y<-220 else YELLOW,'Light' if y<-220 else 'Iron')
            for low,high in zip(s.levels,s.levels[1:]):
                if high-low>34:
                    beam(c+Y*(low+2),c-X*(x*s.w*.68)+Y*(high-5),3.5,GUN,'Iron')
    if s.kind in ('tower','hangar','court'):
        s.wall_block(0,0,s.w*.46,s.d*.48,s.levels[-2],s.hi-3,'Iron','b7c5c9')


def hoop(s):
    c=s.p+Y*((s.hi+s.lo)*.5)
    r=s.w*.387
    for dr,w,z,depth,tint,style in [
        (0,13,0,14,GUN,'Iron'),(0,11.8,0,15,WHITE,'Porcelain'),
        (5.8,.72,0,16,BRASS,'Enamel'),(-6.5,1,0,16,s.light,'Light'),
        (-4.8,.44,0,15.5,INK,'Enamel')]:
        recess=dr==-6.5 and s.slug=='orbit'
        rim(c+Z*z,r+dr,w,depth,GUN if recess else tint,'Iron' if recess else style,n=72,gap=.02)
    for j in range(24):
        rot=turn(Z,j*pi/12)
        p=c+rot@X*r
        box(p,(13.8,2.2,17),ALLOY,'Iron',rot)
        box(p,(10,.7,17.3),YELLOW if j%3 else s.light,'Light',rot)
    if s.slug=='overcharge':
        core=c+Y*26
        for i in range(3):
            rim(core,14+i*3,1.1,1.9,WHITE if i==1 else BLUE,'Light',turn(Y,i*1.04),36)
        tube(core,8,15,BLUE,'Arc',16,3)
        beam(core+Y*8,c+Y*r,2.2,ALLOY)
    for sign in BOTH:
        beam(c+X*r*sign,s.at(sign*(s.w*.5-10),s.lo+15,0),4,ALLOY)
        beam(c+X*r*sign,s.at(sign*(s.w*.5-10),s.hi-10,0),4,ALLOY)


def beacon_mast(p,h):
    for i in range(4):
        tube(p+Y*(h*(i+.5)/4),1.9-i*.4,h/4,WHITE if i%2 else ORANGE,n=10)
    for s in BOTH:
        beam(p+Y*h*.72,p+X*s*h*.28,.38,GUN)
    beacon(p+Y*h,'ff455c',2)


def fan(c,r,rot=I):
    rim(c,r,1.6,2.1,ALLOY,'Iron',rot,n=28)
    tube(c,2.7,3.6,GUN,'Iron',10,rot=rot@turn(X,pi/2))
    for j in range(9):
        b=rot@turn(Z,j*tau/9)
        box(c+b@X*r*.54,(r*.82,r*.19,1.1),'7892a8','Iron',b@turn(X,.44))


def market(s,y):
    for side in BOTH:
        for j in range(-3,4):
            x=j*10
            c=s.at(x,y,side*(s.d*.5-16))
            tint=[PINK,'ff523e',BLUE,'ffc039'][j%4]
            box(c+Y*1.1,(8.4,2.2,3.1),GUN,'Iron')
            box(c+Y*2.3,(8.8,.18,3.4),WHITE)
            box(c-Y*.01+Y*5.6,(9,.55,6),tint,'Enamel',turn(X,side*.14))
            box(c+Y*5.1+Z*side*2.95,(8.6,.55,.26),tint,'Light')
            for k in BOTH:
                box(c+X*k*3.88+Y*2.8,(.31,5.6,.31),INK)
                tube(c+Y*4.1+X*k*2.9+Z*side*2,.6,1.2,'ff6947','Light',10)
            for k in range(-3,4):
                box(c+X*k+Y*2.64,(.75,.61,1.2),rng.choice(['ff5946','fe9f39','85a549']))


def city(s):
    w,d,y=s.w,s.d,s.hi
    p=s.p+Y*y
    if s.slug=='vertigo':
        if s.i in (2,4,7,8):
            for j in (-1,0,1):
                rim(p+Z*j*d*.26,w*.298,2.8,3.8,'e8ab56','Enamel',n=48,steps=24)
            for sign in BOTH:
                planter(p+X*sign*w*.305,17,2)
        if s.i==3:
            box(p+Y*.55,(w*.39,1.1,d*.5),BRASS)
            box(p+Y*1.1,(w*.36,.25,d*.47),'39aed9','Sea')
        if s.i==5: beacon_mast(p+X*w*.27,35)
    else:
        for k in BOTH:
            panel=s.at(k*w*.33,y-38,d*.315+1.5)
            box(panel,(12,65,2.4),INK)
            for j in range(7):
                u=panel+Z*1.4+Y*(j*8-24)
                box(u,(8,.65,.7),s.light,'Light')
                box(u+X*(j%3-1)*2,(.7,5,.7),s.light,'Light')
                box(u+Y*2,(5,.56,.74),WHITE,'Light')
        if s.i in (2,7,9): market(s,{2:62,7:-168,9:42}[s.i])
        if s.i in (2,3):
            y=62 if s.i==2 else 106
            # The cinema screen sits over a cyan-lit drive-through.
            for j in range(-4,5):
                c=s.at(0,y,j*d*.083)
                for k in BOTH:
                    box(c+X*k*26+Y*14,(2,28,2),GUN)
                    box(c+X*k*24.9+Y*14,(.52,28,1),s.light,'Light')
                box(c+Y*28,(54,2,2),ALLOY)
                box(c+Y*26.7,(50,.7,1),s.light,'Light')
            if s.i==3:
                for j in range(4):
                    c=s.at(0,y,s.d*.5-j*9)
                    for sign in BOTH:
                        box(c+X*24*sign+Y*11,(1.2,22,1.3),BLUE,'Light')
                    box(c+Y*22,(49,1.1,1.4),BLUE,'Light')
                box(s.at(0,y-1,0),(49,2,d*.7),s.floor,s.paving)
                lane(s.at(0,y,0),27,d-5,s.light)
                box(s.at(0,y+42,22),(76,26,5),INK)
                for j in range(12):
                    box(s.at(-32+j*6,y+42,25),(4.8,9+11*sin(j*.72)**2,.45),PINK,'Light')
        if s.i==4: beacon_mast(p,66)
        if s.i==5:
            for k in BOTH: fan(p+X*k*w*.24+Y*1.8,14,HORIZONTAL)
        if s.i==8:
            for k in BOTH: planter(p+X*w*.29*k,18,1.7)
    if s.name in ('Rail station','Tram interchange','Funicular terminus'):
        for k in BOTH:
            for j in range(-3,4):
                q=p+X*w*.27*k+Z*j*(d*.084)
                box(q+Y*3.2,(8,6.4,d*.079),WHITE)
                box(q+Y*4,(8.25,2.6,d*.073),INK)
                box(q+Y*2.1,(8.36,.7,d*.076),s.light,'Light')


def cascade(p, rot, span):
    # The edge of the aqueduct feeds a sheet that separates into rivulets.
    # Keep the lip flush with the deck where a path crosses the sluice.
    width=span*.5
    box(p-rot@Z*7.9+Y*.066,(span,.084,17.6),'32adb5','Waterfall',rot)
    for k in BOTH:
        q=p+rot@X*k*(width+.93)
        box(q-rot@Z*7.6,(2.3,1.42,22.4),'f1dbbd','Marble',rot)
        box(q+Y*.84-rot@Z*7.6,(1.86,.27,22.1),'c39850','Enamel',rot)
        tube(q,2.4,3.2,'f3dab5','Marble',10)
        tube(q+Y*1.71,2.27,.4,'53bcad','Waterfall',10)
    rng_local=Random(round(p.x*5+p.z))
    for i in range(17):
        x=span*((i+.5)/17-.5)
        spread=rng_local.uniform(-5,5)
        arc=rng_local.uniform(4,10)
        drop=p.y+494+rng_local.uniform(-24,26)
        pts=[]
        faces=[]
        for j in range(38):
            f=(j/37)**2
            y=-drop*f
            depth=arc*(1.-1./(1.+f*34))
            radius=span/17*(1.12-.51*f)*(.66+.13*cos(23*f+i))
            drift=x+f*spread+sin(24*f+i)*min(f*5,1.3)
            c=p+rot@V((drift,y+.09,depth+sin(i*1.37+f*61)*min(f*28,.89)))
            for sx,sz in ((-1,1),(1,1),(1,-1),(-1,-1)):
                pts.append(c+rot@V((sx*radius,0,sz*(.76+1.3*f))))
            if j:
                for k in range(4):
                    a=4*j-4+k
                    b=4*j-4+(k+1)%4
                    faces.append((a,a+4,b+4,b))
        solid(pts,faces,'5fcef4','Waterfall')
        if i%3==1:
            tube(p+rot@X*x+Y*.26,2.74,.56,'e7f5fa','Waterfall',10)


def equip(s):
    p=s.p+Y*s.hi
    i=s.i
    if s.slug in ('neon-district','vertigo'):
        city(s)
    if s.kind=='ring' and not s.circular: hoop(s)
    if s.slug=='freefall':
        if i==4:
            for j in range(15):
                if j in (0,6,10): continue
                rot=turn(Y,j*tau/15)
                q=p+rot@Z*(s.r-9)
                column(q,22 if j%3 else 11,3.3)
                if j in (1,4,7,11,13):
                    beam(q+Y*21,p+turn(Y,(j+1)*tau/15)@Z*(s.r-9)+Y*21,4.7,s.wall,'Marble')
                planter(q+rot@Z*6,9,1.8)
        if i in (1,2,3,5):
            cascade(p+V((s.w*.5,0,19)),turn(Y,pi*.5),33.)
            cascade(p-Z*s.d*.5,turn(Y,pi),40.)
        if i==5:
            c=s.p+Z*s.d*.48-Y*114
            for k in BOTH: rim(c+Z*k*6,34,3,2,BRASS,'Iron',n=32)
            for j in range(16):
                rot=turn(Z,j*tau/16)
                box(c+rot@X*34,(5,1,15),BRASS,'Iron',rot)
                beam(c,c+rot@X*34,1.6,GUN)
        if i==8:
            for sign in BOTH: column(p+X*sign*14,28,2.5)
            box(p+Y*28,(38,3,17),BRASS)
            tube(p+Y*21,6,13,BRASS,n=16,top=3)
    if s.slug=='overcharge':
        if i==1:
            # A connected transfer floor continues the brake line under the runway.
            # The roof above and both walls already belong to the launch hangar.
            floor=s.p+Y*28
            box(floor-Y*1.42,(52,2.84,s.d-18),s.floor,'Road')
            lane(floor,27,s.d-15,MINT)
            for z in range(-48,49,12):
                q=floor+Z*z
                for k in BOTH:
                    beam(q+X*k*23,q+X*k*23+Y*19,2.4,ALLOY)
                    beam(q+X*k*23+Y*19,q+X*k*16+Y*30,2.52,WHITE)
                    beam(q+X*k*21+Y*20,q+X*k*15+Y*29,1.1,MINT,'Light')
                box(q+Y*34,(40,7,3.3),GUN,'Iron')
                box(q+Y*30,(21,1,2),AMBER,'Light')
        if i in (1,3,7):
            lane(p,32,s.d-4,MINT)
            for k in BOTH:
                box(p+X*k*s.w*.34+Y*3,(13,6,s.d*.65),GUN,'Iron')
        if i in (4,6): dish(p,4.6)
        if i==5:
            for k in BOTH: fan(s.at(k*s.w*.244,52,s.d*.32+2),18)
        if i==8: dish(p-X*26,2.2)
    if s.slug in ('rift','velocity','undertow','reactor') and 'crane' in s.name.lower():
        q=p+X*26+Y*27
        box(q-Y*14,(9,28,11),GUN)
        crane(q,1)
    if s.slug=='velocity':
        if i in (1,4,5,8):
            for x in (-.28,.28):
                for j in range(-2,3):
                    for k in range(rng.randint(1,4)):
                        q=p+V((x*s.w,3.3+6.6*k,j*14))
                        box(q,(29,6.6,12.3),rng.choice([WHITE,'ffae26','43659b','ba3c2a']),'Container')
        if i in (2,7):
            for j in range(-2,3):
                q=p+X*j*s.w*.188
                for k in BOTH: box(q+Z*k*s.d*.31+Y*11,(3,22,3),YELLOW)
                truss(q+Y*22,s.d*.66,3,YELLOW,turn(Y,pi/2))
    if s.slug=='orbit':
        if i in (3,4,5): dish(p+X*s.w*.27,4)
        if i==6:
            for k in BOTH:
                root=p+X*k*s.w*.39
                beam(root,root+Y*86,2.4,ALLOY)
                for m in range(6):
                    for n in range(8):
                        box(root+Y*(m*12+12)+Z*(n-3.5)*22,(2,11.3,21.4),'334997','Glass')
    if s.slug=='avalanche':
        if i in (3,4,5,8):
            dish(p-X*s.w*.32,6 if i==4 else 2)
            beacon_mast(p+X*s.w*.25,25)
        if i==4:
            tube(p+Y*8,43,16,ORANGE,n=12,top=47)
            tube(p+Y*18,47,7,'437099','Glass',12)
            tube(p+Y*22,48,2,WHITE,'Snow',12)
        if i==6:
            for j in range(-4,5):
                c=p+X*j*29
                for k in BOTH: beam(c+Z*k*31,c+Z*k*19+Y*28,4,ALLOY)
                box(c+Y*28,(27.6,5,46),WHITE,'Snow')
    if s.slug=='undertow':
        if i==3:
            for k in BOTH:
                for j in BOTH: beam(p+X*k*28+Z*j*28,p+X*k*5+Z*j*5+Y*68,3,GUN)
            for j in range(7):
                r=28-j*3
                for k in BOTH:
                    box(p+X*k*r+Y*j*9,(2,2,2*r),ORANGE)
                    box(p+Z*k*r+Y*j*9,(2*r,2,2),ORANGE)
        if i==4:
            rim(p+Y*.2,29,1.3,.28,WHITE,'Enamel',HORIZONTAL)
            for k in BOTH: box(p+X*k*8+Y*.18,(3,.4,26),WHITE)
            box(p+Y*.18,(16,.4,3),WHITE)
    if s.slug=='reactor':
        if i==6:
            for y in s.levels:
                for j in range(24):
                    r=turn(Y,j*pi/12)
                    q=s.p+Y*y+r@Z*(s.r-1)
                    box(q+Y*1.4,(.33,2.9,.33),YELLOW,'Iron')
                    box(q+Y*2.9,(11.5,.43,.43),AMBER,'Light',r)

            tube(s.p,10,840,BLUE,'Arc',32)
            for y in s.levels:
                for k in BOTH:
                    rim(s.p+Y*(y+k*6),22,6,3,BLUE,'Light',HORIZONTAL,32)
        if i in (1,2,5,7):
            for k in BOTH:
                c=p+X*k*s.w*.246
                tube(c+Y*5,16,10,ALLOY,'Iron')
                fan(c+Y*11,14,HORIZONTAL)
    if s.slug=='rift':
        if i==7:
            for k in BOTH:
                tube(p+X*24*k+Y*23,9,48,'b03d24','Iron',12,5)
                tube(p+X*24*k+Y*46,6,1.7,AMBER,'Light')
        if i==5:
            rim(s.p-Y*115,98,18,45,s.wall,'Sandstone',n=42,steps=21)

def surroundings(slug,sites):
    if slug in ('neon-district','vertigo','velocity','overcharge'):
        city=slug in ('neon-district','vertigo')
        for j in range(55 if city else 24):
            rot=turn(Y,j*2.4)
            r=rng.uniform(680,1290)
            h=rng.uniform(180,790 if city else 410)
            c=rot@Z*r+Y*(h*.5-405)
            w=rng.uniform(42,115)
            box(c,(w,h,w),'454577' if slug=='neon-district' else '91acdc','Neon' if slug=='neon-district' else 'Glass')
            if city:
                for k in range(3):
                    box(c+Y*(h*.5-6*k-8),(w+3,2,w+3),rng.choice([PINK,BLUE,AMBER]) if slug=='neon-district' else BRASS,'Light')
    if slug in ('rift','overcharge','freefall'):
        for j in range(21):
            p=turn(Y,j*tau/21)@Z*rng.uniform(780,1320)
            if slug=='freefall': p=p*1.6-Y*228
            h=rng.uniform(720,970)
            r=rng.uniform(102,270)
            mat='Sandstone' if slug=='rift' else 'Crag'
            tone=('bf6337' if slug=='rift' else 'c9bdad')
            cliff(p+Y*(h*.5-645),r,r*.53,h,9,I,tone,mat)
    if slug=='undertow':
        # The high setting displaces this sea using a subdivided local patch.
        box(-Y*265,(10000,2,10000),'123e5f','Sea')
    if slug=='reactor':
        rim(-Y*20,448,18,900,GUN,'Iron',HORIZONTAL,n=60)
        for y in range(-360,361,120):
            rim(Y*y,434,13,4,ALLOY,'Iron',HORIZONTAL,n=60)
            rim(Y*(y+2),426,1,1,AMBER,'Light',HORIZONTAL,n=60)
    if slug in ('velocity','rift','avalanche','freefall'):
        commit('Surroundings')
        crossing_details(slug,sites)


def crossing_details(slug,sites):
    if slug=='velocity':
        for s in sites:
            for k in BOTH:
                dock=s.at(0,s.hi-42,k*(s.d*.32+3))
                box(dock-Y*1.5,(74,3,19),GUN,'Iron')
                box(dock-Y*1.8+Z*k*9.56,(74,1.6,.42),YELLOW)
                for j in (-29,-17,17,29):
                    c=dock+X*j
                    beam(c+Z*k*8-Y*2,c-Z*k*7-Y*14,1.6,ALLOY)
        for n,x in enumerate((-289,-123,100,274)):
            c=X*x+Y*(174 if n==3 else 118)
            for k in BOTH:
                truss(c+X*k*6,245,6,YELLOW,turn(Y,pi/2),22,1.1)
                leg=c+Z*k*110
                box(leg-Y*54,(7,112,8),YELLOW)
                # Tie the crane foot back into its loading house at the roof edge.
                face=min((s for s in sites if s.p.z*k>0),key=lambda s:abs(s.p.x-x))
                seat=face.p+V((max(-face.w*.36,min(face.w*.36,x-face.p.x)),face.hi-4,-k*face.d*.37))
                beam(leg-Y*108,seat,5.2,GUN,'Iron')
                beam(leg-Y*97,seat-Y*8,2.7,YELLOW)
            for sign in BOTH:
                for z in BOTH: beam(c+X*sign*6+Z*z*15,c+X*sign*6+Z*z*15-Y*22,.5,GUN)
            box(c-Y*26,(15,9,34),YELLOW,'Container')
    if slug=='avalanche':
        # Transfer line to the meteorological station. Keep the crest and
        # gondola cabins clear of the steep dive between the two platforms.
        a=sites[2].at(42,382,71)
        b=sites[3].at(-74,294,68)
        for p in (a,b):
            beam(p,p-Y*34,2.8,GUN)
            beam(p-X*5,p+Z*12-X*5,1.71,YELLOW)
            for k in BOTH: beam(p,p+Z*k*9,1.46,ALLOY)
        for k in BOTH:
            beam(a+Z*7*k,b+Z*7*k,.47,GUN)
            for j in range(4):
                q=a.lerp(b,(j+.5+k*.18)/4)+Z*k*7
                beam(q,q-Y*7,.69,ALLOY)
                box(q-Y*11,(12,9,7),ORANGE)
                box(q-Y*10,(12.25,4.8,7.28),'284879','Glass')
                box(q-Y*6.56,(12.65,.93,7.41),WHITE,'Snow')
                box(q-Y*14,(12.46,.48,7.43),AMBER,'Light')
        for k in BOTH:
            a=sites[0].p+V((-56+k*6,-14,0))
            b=sites[2].p+V((-48+k*6,365,0))
            beam(a,b,.72,GUN)
            for j in range(1,9):
                c=a.lerp(b,j/9)
                box(c-Y*4,(.55,8,.55),GUN)
                box(c-Y*10,(6,5,7),ORANGE)
                box(c-Y*9,(6.2,2,7.2),'527aac','Glass')
    if slug=='freefall':
        a=sites[0].p+Y*182
        b=sites[5].p-Y*46
        for i in range(54):
            c=a.lerp(b,i/53)-Y*(82*sin(pi*i/53))
            rim(c,6.4,1.35,1.7,GUN,'Iron',turn(Y,pi/2)@turn(Z,i*pi/2),10)
    if slug=='rift':
        # Sandstone saddle above the bend, held by the two quarry faces.
        for j in range(29):
            t=j*pi/28
            q=V((236*cos(t),-112+174*sin(t),36+19*cos(2*t)))
            tilt=turn(Z,-.78*cos(t))
            for z in (-13,1,14):
                cliff(q+Z*z,24,21,38,8,tilt,'ba6642','Sandstone')
        for i,sign in ((1,1),(2,-1)):
            p=sites[i].p+X*sign*126+Y*82
            box(p,(164,6,32),GUN,'Iron')
            for k in BOTH: truss(p+Z*k*14-Y*10,164,18,'894234',bays=12,w=2.2)
            for j in range(6):
                tip=p+X*sign*82+Z*(j*5-12)
                beam(tip,tip+X*rng.uniform(4,29)*sign-Y*rng.uniform(1,27),1.5,'763e30')


def view(slug,sites):
    # Landmark, local camera and local look target, in Godot metres.
    i,eye,target={
        'overcharge':(2,(-42,65,167),(12,24,-48)),
        'vertigo':(2,(42,258,111),(-20,223,-109)),
        'freefall':(4,(58,227,-163),(-35,67,70)),
        'velocity':(1,(-54,77,123),(310,71,94)),
        'rift':(2,(274,-52,-105),(236,40,236)),
        'reactor':(6,(111,110,138),(-17,27,-16)),
        'undertow':(3,(-62,-247,499),(114,-148,34)),
        'avalanche':(4,(-140,319,228),(12,263,-17)),
        'orbit':(1,(44,22,223),(-26,29,-115)),
        'neon-district':(3,(-47,119,175),(10,115,50))
    }[slug]
    return [list(sites[i-1].p+V(v)) for v in (eye,target)]
