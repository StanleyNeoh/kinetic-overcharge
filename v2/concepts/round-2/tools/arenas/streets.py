"""Local cover and foundations. Keep the approach side of every entrance clear."""
from mesh import *
from landmarks import BOTH, cliff, planter, truss


def service(s):
    # Each counter is built against the wall, leaving a clear lane at the lip.
    old=s.slug in ('rift','freefall')
    for i,y in enumerate(s.levels):
        if s.circular or s.kind=='ring': continue
        for sign in BOTH:
            p=s.at(sign*(s.w*.5-10),y,-s.d*.196)
            if s.slug=='vertigo':
                planter(p,10,1.8)
            elif old:
                for step in range(3):
                    box(p+Y*(.68+step*1.38),(9-step*1.3,1.38,13-step*1.6),s.wall,s.surface)
            else:
                # Exchange cabinets with louvers, a bright service code and cap.
                box(p+Y*1.8,(5,3.6,8.4),s.frame,'Iron')
                for z in (-2.2,2.2):
                    front=p+Z*z+X*sign*2.56
                    box(front+Y*1.8,(.18,3,3.75),GUN,'Iron')
                    for k in range(6):
                        box(front+Y*(.7+k*.35)+X*sign*.15,(.3,.16,3.35),ALLOY)
                box(p+Y*3.73,(5.6,.35,9.2),s.wall)
                box(p+Y*3.3+Z*4.24,(4,.26,.18),s.light,'Light')
            if y==s.hi: continue
            # View-breaking screen at the far corner. No wall along the jump lip.
            q=s.at(sign*s.w*.34,y,-s.d*.5+7.5)
            if old:
                box(q+Y*2,(10,4,4),s.frame,s.surface)
            elif s.slug in ('neon-district','vertigo'):
                box(q+Y*3.2,(14,6.4,2.5),s.frame)
                box(q+Y*3.2+Z*1.33,(12.6,5.4,.3),s.wall,s.surface)
                box(q+Y*5.4+Z*1.53,(11.7,.44,.18),s.light,'Light')
            else:
                box(q+Y*1.55,(9,3.1,4.2),s.frame,'Container')
                for k in range(3):
                    box(q+X*(k-1)*3+Y*2.55+Z*2.18,(2.4,.47,.21),s.light,'Light')
        if old: continue
        # Exposed structural web immediately below the access side.
        if i==0 or y-s.levels[i-1]>13:
            for z in BOTH:
                truss(s.at(0,y-5.1,z*(s.d*.5-2)),s.w-4,4,s.frame,bays=max(4,round(s.w/13)),w=.52)
    if s.slug in ('neon-district','vertigo','velocity','overcharge'):
        base=-490
        if s.kind=='ring': return
        # The open hangar continues through the lower building.
        for sign in BOTH:
            x=s.w*.27*sign
            style='Neon' if s.slug=='neon-district' else 'Glass'
            s.wall_block(x,0,s.w*.244,s.d*.69,base,s.lo-2,style,'414370' if style=='Neon' else '587797')
            for k in BOTH:
                c=s.at(x,(s.lo+base)*.5,s.d*.346*k)
                box(c,(s.w*.19,s.lo-base,2),s.frame)
                for j in range(base+18,s.lo-8,28):
                    box(s.at(x,j,s.d*.347*k),(s.w*.21,1.2,3),s.light,'Light')
    if s.slug in ('orbit','reactor','undertow'):
        for side in BOTH:
            for j in range(3):
                p=s.at(side*(s.w*.5-15-j*3.7),(s.lo+s.hi)*.5, -s.d*.315)
                tube(p,1.6,s.hi-s.lo,ALLOY if j!=1 else s.frame,'Iron',10)
                for y in s.levels:
                    tube(p+Y*(y-p.y-4),2,.9,YELLOW,'Iron',10)
    if s.slug in ('freefall','rift'):
        for k in BOTH:
            for sign in BOTH:
                # Buttresses grow out of the lower stone under each colonnade.
                a=s.at(k*s.w*.21,s.lo-52,sign*s.d*.15)
                b=s.at(k*(s.w*.5-13),s.lo-2,sign*(s.d*.5-13))
                beam(a,b,13,s.wall,s.surface)
    if s.slug=='freefall' and not s.circular:
        for q in s.levels:
            for j in range(9):
                p=s.at(-s.w*.5+1,q,s.d*rng.uniform(-.39,.39))
                tube(p+Y*.16,1.4,.43,'659538','Grass',6)
                length=rng.uniform(6,20)
                tube(p-X*1.3-Y*(length*.5-.21),.17,length,'527223','Grass',7,.51)


def slopes(slug):
    # Layered ridges close the horizon without a walkable base plane.
    ice=slug=='avalanche'
    city=slug in ('velocity','neon-district','vertigo','overcharge')
    if city:
        for ix in range(-9,10):
            for iz in range(-9,10):
                if max(abs(ix),abs(iz))<5 and ix*ix+iz*iz>6: continue
                p=V((ix*110+rng.uniform(-9,9),0,iz*110+rng.uniform(-9,9)))
                height=rng.uniform(-610,-395) if max(abs(ix),abs(iz))<5 else rng.uniform(-360,90)
                if slug=='overcharge': height-=174
                style='Neon' if slug=='neon-district' else 'Glass'
                w=rng.uniform(50,99)
                box(p+Y*((height-940)/2),(w,940+height,w),'3c4167' if style=='Neon' else '57769d',style)
                box(p+Y*height,(w+2,4,w+2),GUN)
                box(p+Y*(height+4),(w*.5,10,w*.38),ALLOY)
    if ice: return
    if slug not in ('rift','overcharge'): return
    for side in BOTH:
        for j in range(-6,7):
            top=rng.uniform(42,315)
            if slug=='overcharge': top*=.3
            h=top+731
            p=V((side*rng.uniform(630,772),top-h*.5,j*132))
            m='Sandstone' if slug=='rift' else 'Crag'
            c='914426' if slug=='rift' else 'a0a092'
            cliff(p,231,108,h,10,I,c,m)

# Collision survey lines, X east, Y elevation, Z south. The view follows the
# next gate. These short, repeatable traversals exercise the signature voids.
LINES = {
    'overcharge':[[-235,42,345],[-207,43,156],[-144,18,-26],[-100,83,-253],[54,126,-94],[174,148,67]],
    'vertigo':[[-144,293,-30],[-24,255,-45],[-30,210,-45],[33,151,-25],[53,40,85],[92,-20,213],[132,140,149]],
    'freefall':[[234,221,-138],[86,200,-60],[-27,173,-9],[-27,-60,-9],[-27,-76,110],[123,90,124]],
    'velocity':[[-405,41,-28],[-134,30,-19],[120,29,-23],[362,22,1],[382,-80,38],[98,-132,43],[-119,-129,31]],
    'rift':[[-151,129,-88],[-6,104,-102],[-1,-7,-50],[9,-15,36],[2,-46,174],[10,-94,279]],
    'reactor':[[-82,145,-108],[29,86,-144],[67,20,-64],[65,-47,45],[-11,-93,88],[-79,-124,5],[-67,-177,-65]],
    'undertow':[[-69,-218,304],[-43,-207,91],[-14,-199,-58],[94,-83,-89],[130,56,-90]],
    'avalanche':[[-249,393,-240],[-82,358,-241],[5,242,-132],[33,142,-15],[62,59,104],[61,65,267],[-115,43,310]],
    'orbit':[[-8,23,346],[-8,24,211],[-9,25,0],[-9,15,-179],[-9,33,-320],[-150,114,-329]],
    'neon-district':[[-157,127,117],[5,113,51],[131,120,20],[131,120,-55],[131,120,-160]]
}
