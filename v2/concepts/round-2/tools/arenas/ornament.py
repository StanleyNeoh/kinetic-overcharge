"""Optional architectural trim, ground detail and district skylines.
Everything in these collections is visual. Do not add playable cover here.
"""
from mesh import *
from landmarks import BOTH, HORIZONTAL, beacon, cliff, truss, planter, dish, stripe
from math import atan2, sqrt
from mathutils import noise

LABELS = {
    'overcharge': ['LAUNCH','ARC','RECOVERY','CONTROL','WIND','CALIBRATE','RESCUE','OPTICS'],
    'vertigo':['TERMINUS','SKY LOBBY','SOL HOTEL','GARDEN','EXCHANGE','TRANSIT','OPERA','TRADE'],
    'velocity':['INBOUND','CUSTOMS','DISPATCH','SORT','SERVICE','POWER','WEIGH','CHARGE'],
    'neon-district':['TRANSIT','MARKET','CINEMA','ON AIR','CHILL','UPTOWN','ICE','SCHOOL','RAMEN'],
    'orbit':['ARRIVAL','TRANSFER','DRY DOCK','CARGO','HOTEL','SOLAR','AIRLOCK'],
    'reactor':['TURBINE','EXHAUST','FUEL','LOCK','COOLANT','CORE','HEAT'],
    'undertow':['WHARF','SUPPLY','DRILL','REFUGE','POWER','DIVE','PORT','SLIP'],
    'avalanche':['LIFT','GLACIER','SUMMIT','WEATHER','RESCUE','SHELTER','DEPOT','PATROL']
}
glyph_cache={}


def stencil(p,text,size,tint,rot=I,style='Enamel'):
    # Triangulate Blender's bundled vector font once per label.
    if not text.strip(): return
    if text not in glyph_cache:
        curve=bpy.data.curves.new('stencil','FONT')
        curve.body=text
        curve.align_x='CENTER'
        curve.align_y='CENTER'
        curve.space_character=1.14
        curve.resolution_u=3
        curve.offset=.012
        obj=bpy.data.objects.new('source',curve)
        bpy.context.scene.collection.objects.link(obj)
        deps=bpy.context.evaluated_depsgraph_get()
        source=obj.evaluated_get(deps)
        mesh=source.to_mesh()
        glyph_cache[text]=([v.co.copy() for v in mesh.vertices],[tuple(f.vertices) for f in mesh.polygons])
        source.to_mesh_clear()
        bpy.data.objects.remove(obj,do_unlink=True)
        bpy.data.curves.remove(curve)
    verts,faces=glyph_cache[text]
    solid([p+rot@v*size for v in verts],faces,tint,style)


def cable(a,b,droop,diameter,tint=INK,steps=12):
    start=a
    for j in range(1,steps+1):
        f=j/steps
        end=a.lerp(b,f)-Y*droop*(4*f*(1-f))
        beam(start,end,diameter,tint,'Iron')
        start=end


def crown(p,r,h,c,mat='Grass'):
    # Faceted asymmetric stone, snow and tree crowns.
    n=8
    pts=[p-Y*h*.38]
    for k in range(2):
        for j in range(n):
            a=(j+.3*k)*tau/n
            pts.append(p+V((cos(a)*r*rng.uniform(.67,1.22),h*(.3*k+rng.uniform(-.16,.1)),sin(a)*r*rng.uniform(.65,1.16))))
    pts.append(p+Y*h*.66)
    fs=[]
    for j in range(n):
        a,b=1+j,1+(j+1)%n
        fs.extend(((0,a,b),(a,a+n,b+n),(a,b+n,b),(a+n,2*n+1,b+n)))
    solid(pts,fs,c,mat)


def tree(p,h,fall=False):
    top=p+Y*h*.74
    beam(p,top,h*.068,'51403a','Iron')
    for k in range(7):
        q=top+turn(Y,k*2.4)@X*(h*.27*rng.uniform(.47,1.1))+Y*(h*(k/16-.17))
        beam(top-Y*h*.28,q,h*.034,'51403a')
        c=rng.choice(['b85831','d98430','edac36'] if fall else ['2a6252','427032','62893b','82a53c'])
        crown(q,h*.265,h*.44,c)
        crown(q+Y*h*.102,h*.205,h*.28,'edac49' if fall else '94b947')


def garden(p,w,scale,fall=False):
    box(p+Y*.6,(w,1.2,5),'ded5be','Marble')
    box(p+Y*1.25,(w-.5,.33,4.6),'345439','Grass')
    for j in range(round(w*.45)):
        x=(j+.45)/(round(w*.45))-.5
        loc=p+X*x*w+Y*1.9
        crown(loc,1.87,1.56,rng.choice(['396443','627432','7f9c32']))
        if j%6==1: tree(loc,scale*rng.uniform(7,12),fall)


def fixture(p,colour,scale=1.):
    # Low protected runway lamp with split cap and heat sink.
    for y,r,h,c,mat in ((.18,.57,.36,INK,'Iron'),(.48,.46,.26,ALLOY,'Iron'),(.91,.38,.77,colour,'Light'),(1.34,.46,.15,INK,'Iron'),(1.47,.32,.1,colour,'Light')):
        tube(p+Y*y*scale,r*scale,h*scale,c,mat,8)
    for k in BOTH:
        box(p+X*k*.37*scale+Y*.9*scale,(.1*scale,.88*scale,.13*scale),GUN)


def band(p,rot,length,depth,accent,warning=False):
    # Raised edge and inset shoulder markings. Keep the player side flush.
    for z,w,c,mat in [(0,1.6,INK,'Iron'),(.1,.28,accent,'Light'),(-1.35,.18,WHITE,'Enamel')]:
        box(p+rot@V((0,.027 if w>1 else .064,z)),(length,.043,w),c,mat,rot)
    for j in range(int(length/4)):
        q=p+rot@X*(j*4-length*.5+2)
        box(q+rot@V((0,.012,-2.3)),(2.75,.017,.52),accent,'Enamel',rot)
        if warning and j%5==1 and abs(abs(j*4-length*.5+2)-length*.19)>22:
            for i in range(3):
                box(q+rot@V((i*.97-1,.014,-depth)),(.54,.015,.86),YELLOW,'Enamel',rot@turn(Y,-.46))
    for k in range(1,int(length/14)):
        fixture(p+rot@X*(k*14-length*.5),accent,.75)


def terminal(s):
    industrial=s.slug in ('velocity','overcharge','reactor','undertow','avalanche','orbit')
    accent=s.light
    # Balustrades, recessed doors and the two sides of the window band.
    for side in BOTH:
        rot=turn(Y,0 if side==1 else pi)
        for i,y in enumerate(s.levels):
            p=s.at(0,y,side*(s.d*.5-.9))
            if i in (0,len(s.levels)-1) or (s.hill and s.hill[1]==y):
                band(p,rot,s.w-4,3.7,accent,industrial)
            for j in range(-2,3):
                q=p+rot@X*j*s.w*.187
                if s.slug in ('neon-district','vertigo'):
                    box(q-Y*2.62,(s.w*.163,.61,1.79),BRASS if s.slug=='vertigo' else INK,'Enamel',rot)
                    box(q+rot@Z*.94-Y*2.49,(s.w*.135,.14,.32),accent,'Light',rot)
                else:
                    box(q-Y*2.8,(s.w*.14,.73,1.9),GUN,'Iron',rot)
                    box(q+rot@Z*1.21-Y*2.53,(3.8,.56,.82),accent,'Light',rot)
            if y==s.hi or s.kind=='ring': continue
            q=p-rot@X*side*s.w*.24-rot@Z*(min(21,s.d*.19,s.w*.19)-6.75)
            for sign in BOTH:
                box(q+rot@V((sign*5.6,3,0)),(.6,6,.93),s.frame,'Iron',rot)
                box(q+rot@V((sign*5.6,3.9,.53)),(.24,2.3,.12),accent,'Light',rot)
            if s.slug not in ('freefall','rift'):
                plate=q+Y*7.84+rot@Z*.24
                box(plate,(13,2,.55),INK,'Iron',rot)
                stencil(plate+rot@Z*.31,LABELS[s.slug][s.i-1],1.39,accent,rot,'Light')
    if s.kind=='ring': return
    # A numbered service spine on each district's outer wall.
    for side in BOTH:
        z=side*s.d*.32
        rot=turn(Y,0 if side==1 else pi)
        x=s.w*(.25 if s.kind in ('hangar','split','court') else .13)
        pitch=min(62.,(s.hi-s.lo)*.28)
        p=s.at(x,s.hi-pitch*.68,z+side*2)
        width=min(s.w*.164,27)
        box(p,(width,pitch,.91),s.frame,'Iron',rot)
        for k in BOTH:
            q=p+rot@X*k*(width*.5-.64)
            box(q+rot@Z*.73,(.92,pitch,1.15),ALLOY,'Iron',rot)
            box(q+rot@Z*1.36,(.34,pitch*.69,.24),accent,'Light',rot)
        stencil(p+rot@Z*.52+Y*pitch*.17,f'{s.i:02}',width*.55,WHITE,rot)
        for j in range(5):
            box(p+rot@Z*.61-Y*(pitch*(.115+j*.065)),(width*.63,.75,.27),INK,'Iron',rot)
        for j in range(2):
            a=p+rot@V(((j-.5)*width*.62,-pitch*.5,0))
            b=s.at(x+width*.65,s.hi-pitch*.95,side*(s.d*.35))
            cable(a,b,8+j*4,.45)


def threshold(s):
    # Put readable directional marks on the existing approach street at every height.
    for y in s.levels:
        p=s.door+Y*y
        if s.circular: continue
        if s.slug in ('rift','freefall'):
            for k in BOTH:
                for i in range(-3,5):
                    q=p+X*(i*4)+Z*(k*3.15)
                    box(q+Y*.033,(3.7,.055,.37),BRASS,'Marble')
                    if i%2==0:
                        box(q+Y*.074,(.81,.06,.81),s.light,'Enamel',turn(Y,pi*.25))
            for k in BOTH:
                q=p+X*k*9+Z*4.4
                box(q+Y*.5,(1.45,1,1.45),'77664a','Marble')
                fixture(q+Y,AMBER,1)
        else:
            if s.slug in ('velocity','overcharge','orbit') and not (s.slug=='orbit' and s.i==4):
                for i in range(1,4):
                    stripe(p-X*(i*5.25),1.76,1.,s.light,turn(Y,pi*.5))
            elif s.slug in ('reactor','undertow','avalanche'):
                for k in BOTH:
                    for i in range(-3,4):
                        box(p+X*(i*4)+Z*k*2.87+Y*.012,(2.2,.018,.18),WHITE if s.slug!='avalanche' else ORANGE)
            if s.hill and y==s.hill[1]:
                for k in BOTH: fixture(p+X*k*12+Z*4.22,s.light,.98)
                stencil(p-X*8+Y*.031,'%02d'%s.i,2.9,ORANGE if s.slug=='avalanche' else WHITE,turn(X,-pi*.5))


def collar(s):
    p=s.p+Y*((s.hi+s.lo)*.5)
    r=s.w*.387
    orbit=s.slug=='orbit'
    for side in BOTH:
        for j in range(16):
            rot=turn(Z,j*tau/16)
            q=p+rot@X*r+Z*side*8.64
            panel=WHITE if j%4 else YELLOW
            box(q,(10,10,1.8),panel,'Porcelain',rot)
            box(q+Z*side*1.1,(7,6,.6),GUN,'Iron',rot)
            for k in BOTH:
                box(q+rot@Y*k*1.8+Z*1.51*side,(4,.62,.37),s.light,'Light',rot)
                box(q+rot@X*k*4.5+Z*1.28*side,(.75,7,.94),ALLOY,'Iron',rot)
            if j%4==0:
                box(q+Z*2*side,(8,10,3),GUN,'Iron',rot)
                box(q+Z*3.7*side,(4,6,1),s.light,'Light',rot)
        rim(p+Z*side*8.5,r+7.05,.96,1.2,BRASS,'Enamel',n=80)
        rim(p+Z*side*9,r-6.65,.65,1.3,s.light,'Light',n=80,gap=.12)
        if orbit:
            # Paired plasma rails with ceramic insulation between segments.
            for j in range(48):
                rot=turn(Z,j*tau/48)
                q=p+rot@X*(r-7.58)
                box(q,(1.22,7.8,17.8),INK,'Iron',rot)
                for dz in (-5,0,5):
                    box(q-rot@X*.82+Z*dz,(.78,5.91,3.41),'9936ff','Light',rot)
                if j%4==0:
                    box(q+rot@V((1.7,0,side*9)),(5,4,4),YELLOW,'Iron',rot)
                    box(q+rot@V((1.7,0,side*11)),(2,3.2,1.2),'ac5bff','Light',rot)
        for k in BOTH:
            c=s.at(k*(s.w*.5-9),(s.hi+s.lo)*.5,side*s.d*.26)
            for n in range(-3,4):
                if orbit:
                    hub=c+Y*n*26
                    rot=turn(Y,pi*.5*k)
                    tube(hub,9,17,WHITE,'Porcelain',10,rot=HORIZONTAL)
                    tube(hub+Z*side*9,7.9,4,GUN,'Iron',10,rot=HORIZONTAL)
                    tube(hub+Z*side*11,5.72,2,'9149ff','Light',10,rot=HORIZONTAL)
                    tube(hub+Z*side*12,4.17,1,GUN,'Iron',10,rot=HORIZONTAL)
                    beam(hub,hub+X*k*42,2.41,ALLOY)
                    for j in (0,1,2):
                        q=hub+X*k*(14+j*11)
                        box(q,(10.38,20,1.9),'37418c','Glass')
                        box(q+Y*9.9,(10.78,.61,2.36),AMBER)
                        box(q-Y*9.9,(10.78,.61,2.36),WHITE)
                    continue
                if n in (-2,0,2):
                    q=c+Y*n*26
                    box(q,(16,24,9),GUN,'Iron')
                    for i in (-1,0,1):
                        d=q+V((i*3,0,side*5))
                        tube(d,1.2,27,BRASS if i==0 else ALLOY,'Iron',10)
                        for y in BOTH: tube(d+Y*y*8,1.54,2.24,YELLOW,'Iron',10)
                    for v in BOTH:
                        beam(q+Y*10*v+Z*side*7,q-X*k*13+Z*side*7,2.51,ALLOY)
                        box(q+X*7*k+Y*6*v+Z*side*6,(2.2,7,2.2),BLUE,'Light')
                    continue
                box(c+Y*n*26,(17,21,9),'bfccda','Porcelain')
                for j in range(-3,4):
                    box(c+Z*side*4.74+Y*(26*n+j*2.2),(11,.88,.77),GUN,'Iron')
            for dy in (-42,42):
                beam(c+Y*dy,p+X*k*r+Z*side*7,3.2,ALLOY)
    if not orbit:
        core=p+Y*26
        for side in BOTH:
            tip=core+Z*side*8
            rim(tip,5.7,1.51,1.31,'baffff','Light',n=32)
            tube(tip,4.4,4.,'e6ffff','Light',16,rot=HORIZONTAL)
        for k in BOTH:
            for sign in BOTH:
                a=core+V((k*10,9,sign*5))
                anchor=p+V((k*47,48,sign*5))
                beam(a,anchor,1.3,GUN)
                beam(a+Y*1.3,anchor+Y*1.3,.52,BLUE,'Light')
                cable(a,anchor,5,.51)
        for a in (-.4,.4):
            rim(core,19,1,.95,'78faff','Light',turn(X,a),40,gap=.18)
    else:
        for k in BOTH:
            start=s.at(k*(s.w*.5-10),s.hi-9,0)
            dish(start,2.6)
            for j in range(5):
                q=start-Y*(32+j*17)
                beam(q,q+X*k*22,1.8,ALLOY)
                box(q+X*k*21,(20,12,26),WHITE,'Porcelain')
                box(q+X*k*30,(2,7,23),'304579','Glass')


def station(s):
    p=s.p+Y*s.hi
    if s.kind=='ring':
        collar(s)
        return
    if s.slug=='orbit':
        for k in BOTH:
            r=turn(Y,pi*.5*k)
            c=p+X*k*s.w*.304
            for j in (-1,0,1):
                q=c+Z*j*s.d*.192
                # Offset pressure hulls with crimson docking stripes.
                for z,rad,length,tint in [(0,11,22,WHITE),(8,11.2,2,'e45639'),(-9,11.5,1.8,ALLOY),(11,8,.82,GUN)]:
                    tube(q+Z*z+Y*9,rad,length,tint,'Porcelain',12,rot=HORIZONTAL)
                rim(q+Z*11.6+Y*9,6,.85,.55,s.light,'Light',n=16)
                for u in BOTH:
                    box(q+X*u*5+Y*19,(1,2,20),BRASS)
            for j in range(4):
                q=c+Y*(16+j*9)-Z*s.d*.3
                box(q,(16,1,11),ALLOY)
                beam(q,q+Y*9,.78,GUN)
    elif s.slug=='overcharge':
        for side in BOTH:
            c=p+X*side*s.w*.338
            for j in range(-2,3):
                box(c+Z*j*12+Y*6,(14,12,9.1),WHITE,'Porcelain')
                box(c+Z*j*12+Y*10,(16,1.6,9.5),BLUE,'Glass')
            if s.i in (1,3,7):
                for j in range(-3,4):
                    q=p+Z*j*11+X*side*22
                    box(q+Y*.04,(2,.06,7.8),WHITE)
                    fixture(q+X*side*2,s.light,1.45)
        if s.i==4:
            tube(p+Y*12,35,20,ALLOY,'Enamel',12,44)
            tube(p+Y*25,44,12,'619acd','Glass',12,47)
            tube(p+Y*32,48,3,WHITE,n=12)
            dish(p+Y*34,4)
    elif s.slug=='velocity':
        for side in BOTH:
            rot=turn(Y,0 if side==1 else pi)
            for n in range(-1,2):
                c=p+rot@V((n*24,-26,s.d*.32))
                box(c,(22,32,4),GUN,'Iron',rot)
                box(c+rot@Z*2.25,(19,26,.56),INK,'Iron',rot)
                open_bay=(n==0 or (s.i%2 and n==1))
                if open_bay:
                    for v in BOTH:
                        box(c+rot@V((8.2*v,0,3)),(.67,21,.61),'ffd479','Light',rot)
                        box(c+rot@V((8.4*v,-9,7)),(.83,7,8),GUN,'Iron',rot)
                    box(c+rot@V((0,5.6,6.1)),(19,1.27,9),YELLOW,'Enamel',rot)
                    box(c+rot@V((0,4.84,7.2)),(16,.53,3.26),'ffd984','Light',rot)
                    crate=c+rot@V((-1,-10.51,7.13))
                    box(crate,(11.6,6.23,8.2),ORANGE,'Container',rot)
                    stencil(crate+rot@Z*4.12,'AIR  08',1.94,WHITE,rot)
                    for v in BOTH:
                        box(crate+rot@X*v*5.9,(1,6.57,8.42),YELLOW,'Iron',rot)
                        beam(crate+rot@X*v*5,crate+rot@X*v*5+Y*15,.26,INK)
                for j in range(7 if open_bay else 0,8):
                    box(c+rot@Z*2.68+Y*(j*2.6-11),(16.5,2.34,.36),'687482','Iron',rot)
                for k in BOTH:
                    box(c+rot@V((k*10.3,-1,3)),(1,29,1.8),YELLOW,'Enamel',rot)
                box(c+rot@V((0,11,3)),(10,.66,.4),AMBER,'Light',rot)
                box(c+rot@V((0,6,10.6)),(9,4.8,.6),INK,'Iron',rot)
                stencil(c+rot@V((0,6,10.95)),f'{s.i}{n+2}',4.8,WHITE,rot,'Light')
        for n in range(3):
            q=p+X*(n-1)*24-Z*s.d*.28
            box(q+Y*5,(21,10,11),rng.choice(['d55324','245785',YELLOW]),'Container')
            stencil(q+Y*5+Z*5.6,f'KO   {s.i}{n}',3.4,WHITE)
    elif s.slug=='avalanche':
        for sign in BOTH:
            rot=turn(Y,pi if sign<0 else 0)
            q=p+rot@V((-s.w*.18,-22,s.d*.34))
            box(q,(46,26,9),ORANGE,'Enamel',rot)
            box(q+rot@Z*4.6,(37,19,.65),GUN,'Iron',rot)
            box(q+rot@Z*5,(35,17,.55),'29485b','Glass',rot)
            box(q+rot@V((0,14,3)),(49,3,18),WHITE,'Snow',rot)
            box(q+rot@V((0,10,9)),(31,.61,.64),AMBER,'Light',rot)
            stencil(q+rot@V((0,0,5.4)),LABELS[s.slug][s.i-1],5,WHITE,rot)
            for j in range(8):
                q=p+V((rng.uniform(-.4,-.2)*s.w,.23,sign*(s.d*.5-12)))
                crown(q,rng.uniform(1.3,3),rng.uniform(.6,1.4),WHITE,'Snow')
        if s.i==4:
            for n in range(12):
                rot=turn(Y,n*tau/12)
                q=p+rot@Z*44
                box(q+Y*11,(1.5,23,3.6),GUN,rot=rot)
                box(q+Y*17+rot@Z*2.5,(.62,6,.62),AMBER,'Light',rot)
            stencil(p+Z*46+Y*9,'METEO   04',5.7,WHITE)
            dish(p+Y*24+X*19,4.6)


def metro(s):
    p=s.p+Y*s.hi
    night=s.slug=='neon-district'
    if night:
        for k in BOTH:
            rot=turn(Y,0 if k==1 else pi)
            for j in range(3):
                q=s.p+rot@V(((-1)**j*s.w*.29,s.hi-30-j*64,s.d*.369))
                color=[PINK,'36d6fc','ff6936'][j]
                box(q,(14,46,2),INK,'Iron',rot)
                for side in BOTH:
                    box(q+rot@V((side*6.53,0,1.3)),(.55,45,.5),color,'Light',rot)
                name=LABELS[s.slug][s.i-1][:6]
                if s.i==3: name=['VIP','TIX','BAR'][j]
                for i,c in enumerate(name):
                    stencil(q+rot@V((0,16-i*6.3,1.18)),c,7.1,color,rot,'Light')
                cable(q+Y*21,q+rot@V((s.w*.26,27,-4)),7,.22)
        if s.i==3:
            q=s.at(0,137,s.d*.486)
            box(q,(67,12,3),INK)
            stencil(q+Z*1.62,'C I N E M A',8.9,PINK,I,'Light')
            for side in BOTH:
                c=q+X*side*32-Y*17
                for j in range(4):
                    box(c+X*side*j*1.32,(.46,37,.52),BLUE,'Light')
        if s.i in (2,7,9):
            y={2:62,7:-168,9:42}[s.i]
            for sign in BOTH:
                a=s.at(-s.w*.41,y+8,sign*(s.d*.5-9))
                b=a+X*s.w*.82
                cable(a,b,2,.075)
                for j in range(19):
                    f=j/18
                    loc=a.lerp(b,f)-Y*(.9+8*f*(1-f))
                    tube(loc,.49,1.1,'ff5239' if j%3 else 'ffd88e','Light',10)
                    tube(loc+Y*.61,.32,.24,GUN,n=10)
                    tube(loc-Y*.61,.32,.18,GUN,n=10)
                q=s.at(s.w*.29,y+3.4,sign*(s.d*.5-13))
                box(q,(17,5,1.4),INK)
                for k in BOTH:
                    stencil(q+Z*k*.75,'NIGHT  09',2.1,'ffad53',turn(Y,0 if k>0 else pi),'Light')
    else:
        if s.i in (2,4,7,8):
            r=s.w*.298
            for j in range(1,12):
                rot=turn(Z,j*pi/12)
                q=p+rot@X*r
                box(q,(.94,.84,s.d*.52),BRASS,'Enamel',rot)
                for sign in BOTH:
                    box(q+Z*sign*s.d*.261,(2.38,1.2,4),WHITE,'Marble',rot)
            for sign in BOTH:
                rim(p+Z*sign*s.d*.26,r-2.5,.55,2.1,'ffcc78','Light',n=48,steps=24)
                garden(p+X*sign*s.w*.3+Z*(s.d*.38),s.w*.19,1.2,s.i==4)
        for side in BOTH:
            for j in range(-3,4):
                c=s.at(j*s.w*.07,(s.hi+s.lo)*.5,side*(s.d*.32+.5))
                box(c,(.56,s.hi-s.lo,.76),'b37c45')
                box(c+Z*side*.47,(.22,s.hi-s.lo,.24),'ffd283','Light')
        for y in s.levels:
            garden(s.at(-s.w*.23,y,s.d*.5-23),s.w*.26,1)
            garden(s.at(s.w*.22,y,-s.d*.5+8),s.w*.26,1,s.i==3)


def fossil(s):
    rift=s.slug=='rift'
    for side in BOTH:
        if s.circular: continue
        # Terraced rock buttresses hold up the courts. Bands follow tilt and erosion.
        x=side*s.w*.235
        r=min(s.w*.193,s.d*.267)
        for k in range(20):
            f=k/20
            c=s.at(x,s.lo+(s.hi-s.lo)*f,0)
            h=(s.hi-s.lo)*.054
            radius=r*(1.24-.28*f)*rng.uniform(.88,1.12)
            if rift:
                colors=['b45b39','c67542','934633','e4884d','96482f']
                cliff(c,radius,radius*.95,h,9,turn(Y,.13),rng.choice(colors),'Sandstone')
            else:
                if k%3==0:
                    cliff(c,radius,radius*.9,h,9,I,'baa984','Crag')
        if rift:
            for y in s.levels:
                for k in range(9):
                    q=s.at(x+rng.uniform(-r,r),y+.46,side*(s.d*.5-15))
                    crown(q,rng.uniform(.62,3),rng.uniform(1.2,3),rng.choice(['bc6544','933829','bc714c']),'Sandstone')
    if rift:
        if s.i in (2,3):
            k=1 if s.i==2 else -1
            tip=s.at(k*205,79,0)
            for i in range(6):
                a=tip+Z*rng.uniform(-14,14)
                b=a-X*k*rng.uniform(5,37)-Y*rng.uniform(24,74)
                cable(a,b,rng.uniform(1,7),rng.uniform(.26,.83))
                beam(a,a+X*k*12+Z*rng.uniform(-5,5)-Y*rng.uniform(13,27),.95,'a4542b','Iron')
            for i in range(9):
                p=tip-X*k*i*14
                for sign in BOTH:
                    box(p+Z*sign*13.6+Y*7,(10,1.2,1.7),'d87d48','Iron')
                    beam(p+Z*sign*13.6,p+Y*7+Z*sign*13.6,1.1,GUN)
                    if i%3==0: fixture(p+Z*sign*13.6+Y*8,AMBER)
        return
    if s.circular:
        for j in range(56):
            angle=j*tau/56
            q=s.p+turn(Y,angle)@Z*(s.r-1)+Y*s.hi
            crown(q,rng.uniform(2,5),rng.uniform(1,6),'cebfa7','Crag')
            if j%4:
                crown(q+Y*2,3.8,2.45,rng.choice(['89a836','5a7c2a','91b544']))
            if j%7==1: tree(q+Y*2,rng.uniform(8,13))
            if j%3:
                for i in range(3):
                    loc=q+turn(Y,angle)@Z*1.3+X*i*.56
                    h=rng.uniform(9.,32.)
                    tube(loc-Y*(h*.5-1),.17,h,'467431','Grass',6,.66)
        return
    for j in range(2):
        for k in BOTH:
            q=s.at(k*s.w*.26,s.hi,(-1)**j*s.d*.33)
            garden(q,min(32,s.w*.24),rng.uniform(.86,1.4))
    for y in s.levels:
        for sign in BOTH:
            for n in range(13):
                q=s.at(rng.uniform(-.46,.46)*s.w,y,sign*s.d*.5)
                crown(q,2.4,2.8,'aabb55')
                length=rng.uniform(5,17)
                tube(q+Z*sign*1.06-Y*(length*.5-.45),.13,length,'668a34','Grass',6,.67)


def marine(s):
    # Plumbing, pressure collars and caged lights on each wet service leg.
    for x in BOTH:
        for z in BOTH:
            axis=s.at(x*s.w*.34,0,z*s.d*.32)
            for j in range(3):
                loc=axis+X*(x*(8.5+j*1.75))
                tube(loc+Y*(s.hi-256)*.5,.85,s.hi+256,[BRASS,GUN,'975033'][j],'Iron',10)
                for y in s.levels:
                    tube(loc+Y*(y-8),1.1,1.7,ALLOY,'Iron',10)
            for y in (-251,-216,-207,*s.levels):
                tube(axis+Y*(y-6),8.35,1.45,ALLOY,'Iron',14)
                tube(axis+Y*(y-4.6),8.52,1.23,s.light if y<-185 else AMBER,'Light',14)
            # Irregular spray skirt around each waterline.
            for i in range(17):
                q=axis+turn(Y,i*tau/17)@Z*rng.uniform(7,12)-Y*263
                crown(q,2.76,rng.uniform(1.63,4.8),'357792','Sea')
    for i,y in enumerate(s.levels):
        c=s.at(0,y-6,s.d*.454)
        for x in range(-2,3):
            q=c+X*x*s.w*.15
            box(q,(7,2,4),GUN,'Iron')
            box(q-Y*1.3,(6,1.1,3),AMBER,'Light')
        for k in BOTH:
            tube(c+Z*k*2.4-Y*3,1.66,s.w*.87,'915841','Iron',12,rot=turn(Z,pi/2))
            for j in range(-3,4):
                tube(c+Z*k*2.4-Y*3+X*j*s.w*.121,1.89,1.6,YELLOW,'Iron',12,rot=turn(Z,pi/2))


def thermal(s):
    if s.i==6:
        for y in s.levels:
            for side in BOTH:
                for radius,z,c in ((26,13,ALLOY),(22,16,'326bce'),(18,18,'88f4ff')):
                    rim(s.p+Y*(y+z*side),radius,4.2,3.8,c,'Light' if radius==18 else 'Iron',HORIZONTAL,n=32,gap=.08)
            for i in range(20):
                rot=turn(Y,i*tau/20)
                q=s.p+Y*y+rot@Z*27
                box(q,(6,24,4),GUN,'Iron',rot)
                for m in (-1,1):
                    box(q+rot@Z*2.37+Y*m*6,(4,.94,.51),AMBER,'Light',rot)
                if i%4==0:
                    tube(q,3,29,YELLOW,'Iron',10)
                    cable(q+Y*11,q+rot@Z*12-Y*2,9,.81)
            for i in range(48):
                rot=turn(Y,i*tau/48)
                q=s.p+Y*y+rot@Z*(s.r-8)
                box(q-Y*3,(4.2,2.5,15),ALLOY,'Iron',rot)
                if i%3==0: fixture(q+rot@Z*6,AMBER,1.45)
        return
    for k in BOTH:
        for n in range(4):
            q=s.at(k*(s.w*.32+n*3.45),(s.lo+s.hi)*.5,s.d*.33)
            tube(q,1.66,s.hi-s.lo,BRASS if n==2 else ALLOY,'Iron',12)
            for y in s.levels:
                tube(q+Y*(y-q.y-4),2.14,1.75,YELLOW,'Iron',12)
        for y in s.levels:
            q=s.at(0,y-4,k*s.d*.5)
            cable(q-X*s.w*.38,q+X*s.w*.36,13,1)
            cable(q-X*s.w*.38,q+X*s.w*.36,19,.56,BRASS)


def surround(sites,flight):
    slug=sites[0].slug
    if slug in ('neon-district','velocity','vertigo','overcharge'):
        # A second band of occupied roofs, set well below the actual side streets.
        night=slug=='neon-district'
        for ix in range(-7,8):
            for iz in range(-7,8):
                step=max(abs(ix),abs(iz))
                h=rng.uniform(-610,-418)
                if step>=6: h=rng.uniform(-190,218 if night else 102)
                q=V((ix*96,h,iz*96))
                w=rng.uniform(41,78)
                style='Neon' if night else 'Glass'
                box(q+Y*(-850-h)*.5,(w,h+850,w*.87),'272450' if night else '7894b0',style)
                box(q,(w+4,3,w*.87+4),GUN)
                box(q+Y*6,(w*.54,12,w*.49),ALLOY)
                if night:
                    for k in range(4):
                        box(q-Y*k*36,(w+2,1.1,w*.88+1),rng.choice([BLUE,PINK,'b549ef']),'Light')
                    if step>=6:
                        box(q+Y*26,(1,54,1),INK)
                        beacon(q+Y*53,PINK,2)
    if slug=='reactor':
        # A sealed containment vault with staggered ribs, cable drops and inspection lights.
        for i in range(42):
            rot=turn(Y,i*tau/42)
            q=rot@Z*427
            box(q,(20,838,13),ALLOY,'Iron',rot)
            for k in BOTH:
                tube(q+rot@X*k*17,5,790,BRASS if i%3 else INK,'Iron',10)
            for j in range(-3,4):
                c=q+Y*j*120
                box(c-rot@Z*11,(36,6,16),GUN,'Iron',rot)
                box(c-rot@Z*20,(28,2,1.8),AMBER,'Light',rot)
        for y in (-439,448):
            tube(Y*y,464,10,GUN,'Iron',64)
            for r in range(38,421,44):
                rim(Y*(y+(-7 if y>0 else 7)),r,3,3,BLUE if r<132 else ALLOY,'Light' if r<132 else 'Iron',HORIZONTAL,64)
    if slug in ('rift','overcharge','avalanche','freefall'):
        terrain(slug)
    if slug=='orbit':
        for i in range(5):
            p=turn(Y,i*1.3)@Z*(1100+i*84)+Y*(i-3)*164
            tube(p,19,158,ALLOY,'Iron',14)
            for j in BOTH:
                beam(p,p+X*j*168,4,WHITE)
                for k in range(8):
                    box(p+X*j*(36+k*15),(14,73,3),'4069ac','Glass')
            for j in range(4): tube(p+Y*(j*18-26),25,8,WHITE,n=14)
    if slug=='undertow':
        for i in range(9):
            p=turn(Y,i*.69)@Z*(750+i*51)
            for j in BOTH:
                tube(p+X*j*67-Y*218,8,140,'7e5349','Iron',10)
                box(p+X*j*67-Y*182,(19,2,20),BLUE,'Light')
            box(p-Y*146,(170,11,78),ALLOY,'Iron')
            box(p-Y*129,(68,21,42),GUN)
            box(p-Y*123,(70,4,44),AMBER,'Light')
            beam(p-Y*80,p-Y*148,2,GUN)
    commit('Detail skyline')
    for a,b,width,label in flight['bridges']:
        v=V(b)-V(a)
        if v.length<22: continue
        rot=turn(Y,atan2(v.x,v.z))
        for k in BOTH:
            edge=V(a).lerp(V(b),.5)+rot@X*k*(width*.5-.9)
            if slug in ('rift','freefall'):
                for j in range(1,int(v.length/16)):
                    fixture(edge+rot@Z*(j*16-v.length*.5),AMBER)
            elif slug in ('reactor','undertow'):
                box(edge+Y*1.2,(.23,.31,v.length),YELLOW,'Enamel',rot)
                for j in range(1,int(v.length/5)):
                    box(edge+Y*.65+rot@Z*(j*5-v.length*.5),(.19,1.3,.19),YELLOW,'Enamel',rot)
            else:
                for j in range(1,int(v.length/8)):
                    box(edge+Y*.09+rot@Z*(j*8-v.length*.5),(.68,.08,3.85),sites[0].light,'Light',rot)


def snowfield():
    # One continuous, open-centred glacial valley. Sample a periodic ridgeline
    # and erode it at three scales, with a low pass down the lift corridor.
    count,rows=370,65
    points=[]
    for i in range(count):
        a=tau*i/count
        out=turn(Y,a)@Z
        pass_depth=.35+.61*abs(out.x)
        skew=1.+.28*abs(out.z)+.08*cos(4*a)
        summit=.73+.21*sin(4*a)+.08*sin(7*a)+.26*abs(cos(3*a))
        for j in range(rows):
            f=j/(rows-1)
            dist=(347+1550*f)*skew
            p=out*dist
            cut=abs(noise.noise(p*.0028))
            spur=abs(noise.noise(p*.006))
            scree=noise.noise(p*.021)
            y=-482+min(f*3.8,1)*548
            y+=pass_depth*summit*(448*min(f*2.7,1)+360*f)
            y-=min(1,f*4)*(295*cut+114*spur-37*scree)
            points.append(p+Y*y)
    faces=[]
    for i in range(count):
        for j in range(rows-1):
            a=i*rows+j
            b=(i+1)%count*rows+j
            faces.extend([(a,a+1,b),(b,a+1,b+1)])
    solid(points,faces,'dfedff','Alpine')


def lost_gardens():
    # An interrupted aqueduct and its source islands in the far distance.
    # Separate tapered bases hang above the cloud bed.
    for i in range(24):
        rot=turn(Y,i*tau/24)
        p=rot@Z*rng.uniform(660,926)+Y*rng.uniform(-125,237)
        radius=rng.uniform(62,127)
        for j in range(4):
            q=p+rot@V((radius*.32*sin(2.4*j),-62-j*55,radius*.23*cos(j*1.67)))
            cliff(q,radius*(.81-.16*j),radius*(1.-.16*j),123,9,rot,'b0a286','Crag')
        for j in range(6):
            q=p+turn(Y,1.047*j)@Z*radius*.51
            cliff(q-Y*6,radius*.56,radius*.52,21,7,rot,'a59977','Crag')
            tube(q+Y*5,radius*.47,6,rng.choice(['5f8a3d','7eaf51','a7b55d']),'Grass',10)
            for k in range(3):
                c=q+V((rng.uniform(-22,23),9,rng.uniform(-19,20)))
                crown(c,12,rng.uniform(11,24),rng.choice(['566931','58944d','839c39']))
        if i%3==1:
            # A stream pours over the broken lip in staggered strands.
            for j in range(-3,4):
                drop=p.y+502+11*cos(j*1.87)
                c=p+rot@V((j*7,6-drop*.5,-radius*.99+abs(j)*1.07))
                box(c,(7.37,drop,7+rng.random()*4),'64cff4','Waterfall',rot)
            continue
        root=p+Y*6
        for j in range(-2,3):
            q=root+rot@X*j*27
            tube(q+Y*22,4.6,44,'e8ddbc','Marble',10,3.9)
            box(q+Y*44,(11,4,13),'ccb588','Marble',rot)
            if j<2:
                rim(q+rot@X*13.5+Y*43,13.5,4.65,9,'f6e2bc','Marble',rot,n=16,steps=8)
                box(q+rot@X*13.5+Y*59,(27.4,5,14),'ede4c5','Marble',rot)
                crown(q+rot@X*17+Y*62,9,10,'7a9a45')


def terrain(slug):
    # Interleaved crags, changing profile with angle rather than identical cones.
    if slug=='avalanche':
        snowfield()
        return
    if slug=='freefall':
        lost_gardens()
        return
    red=slug=='rift'
    material='Sandstone' if red else 'Crag'
    for j in range(38):
        a=j*tau/38
        radius=rng.uniform(725,960)
        p=turn(Y,a)@Z*radius
        h=rng.uniform(140,480)
        if red and abs(p.x)<300: h-=310
        terracotta=rng.choice(['9e472d','c96139','c1724b'])
        colour=terracotta if red else '847970'
        r=rng.uniform(104,198)
        cliff(p+Y*(h-730)*.5,r*1.4,r*.82,730+h,10,I,colour,material)
        if red:
            for k in range(13):
                q=p+Y*(h-34*k)+V((k*cos(a*5),0,-k*sin(a*4)))
                span=r*(.91+.04*k)*rng.uniform(.95,1.09)
                cliff(q,span,span*.96,rng.uniform(12,34),8,turn(Y,a),rng.choice(['aa442a','d47d49','a0563b','914830']),material)
        else:
            for k in range(5):
                q=p+V((rng.uniform(-60,60),h-79*k,rng.uniform(-60,60)))
                cliff(q,r*.87,r*.78,24,10,I,'925e43' if k>2 else '756c59','Crag')
                tube(q+Y*12,r*.79,6,'668332','Grass',12,r*.75)
    if red:
        for j in range(39):
            t=pi*j/38
            q=V((236*cos(t),-112+174*sin(t),36+19*cos(2*t)))
            for z in BOTH:
                for k in range(3):
                    pos=q+V((rng.uniform(-6,6),22-k*16,32*z))
                    cliff(pos,16,18,rng.uniform(13,21),7,turn(Z,-.75*cos(t)),rng.choice(['954227','d38346','b86033']),'Sandstone')
            crown(q+Y*19,14,11,'b45637','Sandstone')
        # The large weathered back arch frames the river at the far bend.
        for j in range(31):
            t=pi*j/30
            q=V((302*cos(t),-115+288*sin(t),-488))
            crown(q,49,115,rng.choice(['a65334','cb6a39','85412e']),'Sandstone')
            for k in range(3):
                crown(q+Y*(j%3*4-15)+Z*k*13,25,46,'d47447','Sandstone')


def cladding(s):
    # Mount equipment to exact wall extents, including recessed hangar walls.
    if s.slug in ('neon-district','vertigo'): return
    space=s.slug=='orbit'
    factory=s.slug in ('reactor','undertow')
    signal=AMBER if factory else s.light
    accent=ORANGE if s.slug in ('avalanche','undertow') else YELLOW
    for center,w,d,low,high in s.facades:
        if high-low<21: continue
        for i in range(4):
            rot=turn(Y,i*pi*.5)
            offset,length=(w,d) if i%2 else (d,w)
            if length<14: continue
            face=center+rot@Z*(offset*.5)
            col=round(length/22) or 1
            span=length/col
            for k in range(col):
                pos=face+rot@X*((k+.5)*span-length*.5)
                if (k+s.i)%3==0:
                    # Cable riser with red lead, metal clamps and height marks.
                    box(pos,(5,high-low,1.75),INK,'Iron',rot)
                    for v in (-1,0,1):
                        tube(pos+rot@V((v*1.24,0,1.21)),.57,high-low,BRASS if v==1 else ALLOY,'Iron',8)
                    for y in range(int(low)+7,int(high),17):
                        q=pos+Y*(y-pos.y)+rot@Z*1.33
                        box(q,(5.2,1.1,1.69),GUN,'Iron',rot)
                        box(q+rot@Z*.87,(2.85,.71,.21),accent,'Enamel',rot)
                    continue
                for j,y in enumerate(range(int(low)+15,int(high)-5,21)):
                    q=pos+Y*(y-pos.y)
                    rim_c=GUN if not factory else ALLOY
                    if s.slug=='avalanche' and (k+j)%2:
                        box(q,(span*.98,9,1.5),ORANGE,'Enamel',rot)
                        box(q+rot@Z*.8,(span*.93,7,1.5),'2c4e7c','Glass',rot)
                        box(q+rot@Z*1.2+Y*5,(span*1.02,1.32,5),WHITE,'Snow',rot)
                        box(q+rot@Z*2-Y*3,(span*.61,.5,.73),AMBER,'Light',rot)
                    elif space and (k+j)%3!=0:
                        box(q,(span*.9,12,2.2),WHITE,'Porcelain',rot)
                        box(q+rot@Z*1.35,(span*.52,8,1),GUN,'Iron',rot)
                        for v in (-1,0,1):
                            box(q+rot@Z*2+Y*v*2.5,(span*.45,1.22,.67),s.light if v==0 else ALLOY,'Light' if v==0 else 'Iron',rot)
                        for v in BOTH:
                            box(q+rot@V((span*.35*v,0,1.25)),(1.06,5,1.1),'dd4032','Enamel',rot)
                    elif (k+j)%3==0:
                        # Intake recess, angled slats, two service lamps.
                        box(q,(span*.81,12,1.6),rim_c,'Iron',rot)
                        box(q+rot@Z*.87,(span*.72,10,.52),INK,'Iron',rot)
                        for v in range(-3,4):
                            box(q+rot@Z*1.31+Y*v*1.22,(span*.68,.57,.78),ALLOY,'Iron',rot@turn(X,.42))
                        for v in BOTH:
                            box(q+rot@V((v*span*.32,5,1.26)),(1.62,.5,.8),signal,'Light',rot)
                    elif (k+j)%3==1:
                        # Angled inspection window, sun visor and sliding hatch.
                        box(q,(span*.89,11,1.38),s.wall if not factory else '926441','Enamel',rot)
                        box(q+rot@Z*.89+Y*1.4,(span*.8,5,.54),INK,'Iron',rot)
                        box(q+rot@Z*1.23+Y*1.65,(span*.72,3.66,.32),'557795','Neon' if space else 'Glass',rot)
                        box(q+rot@Z*1.62+Y*4.4,(span*.92,1,3.9),s.frame,'Iron',rot@turn(X,.13))
                        box(q+rot@Z*2.9+Y*3.49,(span*.6,.48,.46),signal,'Light',rot)
                        for v in BOTH:
                            box(q+rot@V((v*span*.31,-3.5,.8)),(span*.17,1.06,.33),accent,'Enamel',rot)
                    else:
                        box(q,(span*.72,10,.83),ALLOY if factory else WHITE,'Iron' if factory else 'Porcelain',rot)
                        box(q+rot@Z*.47,(span*.54,8,.91),s.frame,'Iron',rot)
                        for v in (-1,0,1):
                            box(q+rot@V((v*span*.134,0,1)),(span*.075,5,.21),accent,'Enamel',rot@turn(Z,-.33))
    if s.kind=='ring': return
    for y in s.levels:
        for side in BOTH:
            # Bridge hangers sit below the overhang, clear of the transfer lane.
            r=turn(Y,0 if side==1 else pi)
            for j in range(-3,4):
                p=s.at(j*s.w*.126,y-5.25,side*(s.d*.5-1))
                box(p,(s.w*.114,3.7,4.6),GUN,'Iron',r)
                q=p+r@Z*2.47
                box(q,(s.w*.096,2.32,.8),INK,'Iron',r)
                box(q+r@Z*.46,(s.w*.067,.96,.52),signal if j%2 else ALLOY,'Light' if j%2 else 'Enamel',r)
                for k in BOTH:
                    beam(p+r@X*k*s.w*.053,p-r@Z*11-Y*10+r@X*k*s.w*.053,1.48,s.frame,'Iron')


def gantry(s):
    if s.slug=='velocity':
        if s.i<=4:
            n=s.i-1
            hoist=V(([-289,-123,100,274][n],174 if n==3 else 118,0))
            box(hoist+Y*2,(18,4,30),YELLOW)
            box(hoist-Y*4,(16,6,29),GUN,'Iron')
            for k in BOTH:
                box(hoist+X*k*8.37-Y*3.6,(1.5,3,18),AMBER,'Light')
                box(hoist+X*k*6-Y*21,(3,2.2,36),ORANGE)
                for z in BOTH:
                    tube(hoist+V((k*7,2,z*10)),3.8,3.1,INK,'Iron',12,rot=turn(Z,pi*.5))
                    beam(hoist+V((k*4,-3,z*8)),hoist+V((k*6,-22,z*13)),.33,ALLOY)
                    box(hoist+V((k*6,-21,z*16)),(4,3,3),GUN,'Iron')
        # Underslung hoist and return belt service runs on the channel face.
        side=1 if s.p.z<0 else -1
        r=turn(Y,0 if side>0 else pi)
        for y in s.levels[1:]:
            p=s.at(0,y-12,side*(s.d*.5-.7))
            for j in range(-3,4):
                q=p+X*j*s.w*.115
                box(q,(s.w*.11,1.4,2),YELLOW)
                box(q-Y*1.1,(s.w*.074,.6,1.58),AMBER,'Light')
                for k in BOTH:
                    beam(q+Y*6+X*k*5,q+X*k*4,.48,YELLOW)
            if s.i%2:
                q=p-X*s.w*.245
                for k in BOTH:
                    beam(q+X*k*7,q+X*k*7-Y*18,.42,INK)
                box(q-Y*15,(21,6,5),ORANGE,'Container')
                box(q-Y*11.5,(23,1.5,6),YELLOW)
                stencil(q-Y*14+r@Z*2.57,'HAUL  %02d'%s.i,2.4,WHITE,r)
    if s.slug=='overcharge' and s.i in (1,3,7):
        p=s.p+Y*s.hi
        # Launch lane with cantilevered work lights, numbered gate and guard fences.
        for k in BOTH:
            for z in range(-3,4):
                q=p+X*k*28+Z*z*13
                beam(q,q+Y*9-X*k*3,1.1,WHITE)
                box(q+Y*9-X*k*4,(5,.7,.92),GUN)
                box(q+Y*8.5-X*k*4,(4,.35,.74),s.light,'Light')
                for y in (1.5,3.2):
                    box(q+Y*y,(.35,.22,13.1),YELLOW)
            q=p+X*k*27-Z*36
            beam(q,q-X*k*6+Y*23,3.1,ALLOY)
            beam(q-X*k*6+Y*23,q-X*k*27+Y*23,3.5,WHITE)
            beam(q-X*k*6+Y*21,q-X*k*19+Y*21,.63,s.light,'Light')
        q=p+Y*23-Z*36
        box(q,(22,6,4),INK,'Iron')
        stencil(q+Z*2.12,'RUNWAY   %02d'%s.i,2.7,WHITE)
    if s.slug=='orbit' and s.kind=='ring':
        p=s.p+Y*((s.hi+s.lo)*.5)
        for side in BOTH:
            q=p+Z*side*10
            for i in range(32):
                r=turn(Z,i*tau/32)
                c=q+r@X*(s.w*.387+3)
                box(c,(6.8,8,3),WHITE if i%4 else ALLOY,'Porcelain',r)
                box(c+Z*side*1.84,(5,2,1),GUN,'Iron',r)
                box(c+Z*side*2.42,(3.6,.64,.27),s.light,'Light',r)
                if i%4==0:
                    for k in BOTH: box(c+r@V((7,k*2,0)),(9,1.6,7),YELLOW,'Enamel',r)


def pipe_bend(p,r,width,rot,colour):
    for j in range(9):
        mat=rot@turn(Z,(j+.5)*pi/18)
        tube(p+mat@X*r,width,r*.19,colour,'Iron',12,rot=mat)
    for j in (0,9):
        mat=rot@turn(Z,j*pi/18)
        tube(p+mat@X*r,width*1.26,1.1,YELLOW,'Iron',12,rot=mat)


def utilities(s):
    if s.slug=='undertow':
        for k in BOTH:
            for sign in BOTH:
                axis=s.at(k*s.w*.34,0,sign*s.d*.32)
                r=turn(Y,k*pi*.5)
                for j in range(2):
                    x=k*(12+j*6)
                    q=axis+X*x+Y*(s.levels[1]-29+12*j)
                    pipe_bend(q,8,2.7,I if k==1 else turn(Y,pi),'a96237')
                    h=q.y+261
                    tube(q+X*k*8-Y*h*.5,2.7,h,'b9603a','Iron',12)
                    tube(q+Y*8-X*k*7,2.7,14,'9f5837','Iron',12,rot=turn(Z,pi*.5))
                    for m in range(-238,int(q.y),21):
                        p=q+X*k*8+Y*(m-q.y)
                        tube(p,3.28,1.81,ALLOY,'Iron',12)
                        box(p-X*k*10,(20,1.55,2.25),GUN,'Iron')
                for y in (-242,-188,*s.levels):
                    p=axis+Y*(y-10)
                    rim(p,10,4,1.42,GUN,'Iron',HORIZONTAL,n=18)
                    rim(p+Y*3,11.45,.55,.55,YELLOW,'Enamel',HORIZONTAL,n=18)
                    for j in range(9):
                        q=p+turn(Y,j*tau/9)@Z*11.45
                        beam(q,q+Y*3,.42,YELLOW)
                        if j%3==0: box(q-Y,(1.87,.97,1.87),AMBER,'Light')
    if s.slug=='reactor' and s.i==6:
        for y in s.levels:
            p=s.p+Y*y
            for sign in BOTH:
                for j in range(32):
                    r=turn(Y,j*tau/32)
                    q=p+r@Z*29+Y*sign*13
                    box(q,(4.8,4.4,5.4),ALLOY,'Iron',r)
                    box(q+r@Z*2.94,(4.15,3.82,.74),GUN,'Iron',r)
                    for v in (-1,0,1): box(q+r@Z*3.51+Y*v,(3.48,.46,.39),AMBER,'Light',r)
                    if j%4==0:
                        tube(q-r@Z*6+Y*sign*6,2.27,12,BRASS,'Iron',12)
                        beam(q-r@Z*6+Y*sign*12,q-r@Z*14+Y*sign*17,2,ALLOY)
            for j in range(48):
                r=turn(Y,j*tau/48)
                q=p+r@Z*(s.r-2)-Y*4
                box(q,(5.4,3,7),YELLOW if j%3 else INK,'Iron',r)
                box(q+r@Z*3.74,(3.76,1.25,.58),AMBER,'Light',r)
        for j in range(4):
            r=turn(Y,j*tau/4)
            for h in range(-370,360,8):
                a=p+Y*(h-p.y)+r@Z*rng.uniform(10,14)
                b=p+Y*(h+8-p.y)+r@Z*rng.uniform(10,14)
                beam(a,b,.72,'a8ffff','Light')


def heritage(s):
    if s.slug=='vertigo' and s.i in (2,4,7,8):
        # Spandrels alternate bronze framing with open strips of sky.
        p=s.p+Y*s.hi
        radius=s.w*.298
        for j in range(24):
            r=turn(Z,(j+.5)*tau/48)
            q=p+r@X*radius
            if abs(j-11.5)>6:
                box(q,(.6,radius*tau/48,s.d*.52),'b797a8','Glass',r)
            box(p+turn(Z,j*tau/48)@X*radius,(.9,.8,s.d*.54),BRASS,'Enamel',turn(Z,j*tau/48))
            for side in BOTH:
                box(q+r@X*2.1+Z*side*s.d*.26,(1.6,radius*tau/48*.89,5),WHITE,'Marble',r)
    if s.slug=='freefall':
        if s.circular:
            for j in range(15):
                if j in (0,6,10): continue
                r=turn(Y,j*tau/15)
                p=s.p+r@Z*(s.r-9)+Y*s.hi
                for i in range(8):
                    v=turn(Y,i*tau/8)
                    tube(p+v@Z*3+Y*5,.36,9.8,'f3ddc0','Marble',8)
                for y in (1.7,8.9):
                    tube(p+Y*y,3.77,.69,'bb8040','Enamel',12)
            return
        for y in s.levels:
            # Broken masonry, sage and small blossoms rooted in cracked coping.
            for sign in BOTH:
                for j in range(22):
                    q=s.at(rng.uniform(-.48,.46)*s.w,y,sign*(s.d*.5-1.4))
                    crown(q,rng.uniform(.9,2.6),1.15,'8ea63c')
                    for k in range(rng.randint(0,4)):
                        stem=q+X*rng.uniform(-1,1)+Z*rng.uniform(-1,1)
                        height=rng.uniform(.64,2.)
                        tube(stem+Y*height*.5,.15,height,'618541','Grass',5,.02)
                        crown(stem+Y*height,.23,.32,rng.choice(['faf3d6','ffc04c','d4c75d']),'Enamel')
    if s.slug=='rift':
        for sign in BOTH:
            for i in range(3):
                start=s.at(sign*(s.w*.5-11),s.hi-26-i*7,-s.d*.5+11)
                end=start+Z*(s.d-22)
                cable(start,end,18+i*7,.66,'402939')
            for y in s.levels:
                for j in range(-3,4):
                    q=s.at(j*s.w*.125,y-6,sign*(s.d*.5-2))
                    cliff(q,12,13,10,7,I,rng.choice(['994d39','be6b4a','9a4629']),'Sandstone')
                    box(q+Z*sign*11,(6,1,4),GUN,'Iron')
                    box(q+Z*sign*13,(4,.5,1),AMBER,'Light')


def promenade(s):
    if s.slug=='vertigo':
        # Concierge entrance set into the brass-framed south arcade.
        for y in s.levels:
            if y==s.hi: continue
            q=s.at(-.265*s.w,y,s.d*.5-24)
            box(q+Y*6,(27,12,3),'6a3243','Iron')
            for j in range(-2,3):
                c=q+X*j*4.9
                box(c+Y*4.7+Z*1.65,(4.48,8.46,.68),'713149','Glass')
                box(c+Y*4.9+Z*2.06,(3.82,7.94,.19),'f9b760','Glass')
                box(c+Y*4.9+X*2.19+Z*2.18,(.42,9.2,.51),BRASS)
                for k in BOTH:
                    box(c+Y*5.3+X*k*1.92+Z*2.24,(.1,6.82,.24),'ffc56d','Light')
                box(c+Y*6.78+Z*2.32,(4.61,.24,.26),BRASS)
                box(c+Y*4.89+Z*2.73,(.15,8.5,.24),BRASS)
            box(q+Y*10+Z*4,(31,.66,8.2),BRASS)
            box(q+Y*9.66+Z*8,(27,.31,.61),'ffe294','Light')
            box(q+Y*11.38+Z*6.4,(24,2.4,2),'5a3343')
            stencil(q+Y*11.34+Z*7.44,LABELS[s.slug][s.i-1],2.15,'ffdfa4',I,'Light')
            for k in BOTH:
                pot=q+X*13*k+Z*3.8
                tube(pot+Y*1.03,1.41,2.1,BRASS,n=10,top=1.84)
                tree(pot+Y*2,7.,True)
                for j in range(4):
                    tube(q+X*10*k+Z*6.7+Y*(8.39+.34*j),.7-j*.07,.31,'fff0c2','Light',10)
        for k in BOTH:
            for j in range(3):
                q=s.at(k*(s.w*.5-4),s.hi,-s.d*.25+j*13)
                garden(q,6,1.1,s.i%2==0)
    if s.slug=='neon-district':
        if s.i in (2,7,9):
            y={2:62,7:-168,9:42}[s.i]
            for j in range(-3,4):
                q=s.at(j*10,y,s.d*.5-16)
                style=['CHILLI','RICE','FRESH','RAMEN','BBQ','TEA','BUNS'][j+3]
                box(q+V((0,6.49,2)),(8.1,1.64,.78),INK)
                stencil(q+V((0,6.49,2.44)),style,1.39,'ffbd54' if j%2 else 'fffeb6',I,'Light')
                for i in range(7):
                    c=q+X*(i-3)*1.02+Y*2.32+Z*1.18
                    if j%3:
                        tube(c+Y*.17,.23,.35,WHITE,n=8,top=.38)
                        for k in range(3):
                            tube(c+X*(k-1)*.14+Y*.43,.11,.19,rng.choice(['f39137','87b841','ffaa33','fd463a']),n=7)
                    else:
                        tube(c+Y*.43,.22,.86,'ab562d' if i%2 else 'b5d691',n=8)
                        tube(c+Y*.87,.11,.24,WHITE,n=8)
                        tube(c+Y*.39,.23,.36,'f6ce6a',n=8)
        if s.i==3:
            for k in BOTH:
                for j in range(6):
                    q=s.at(k*26,106,j*12-32)
                    box(q-X*k*1.91+Y*1.51,(1.76,3.1,2.74),INK,'Iron')
                    for n in range(3):
                        box(q-X*k*2.88+Y*(.76+n*.79),(.26,.36,2.42),PINK,'Light')
        if s.i==2:
            for j in range(2):
                q=s.at(-64+j*82,s.hi,s.d*.45)
                for k in BOTH: beam(q+X*k*17,q+X*k*17+Y*14,1.3,INK)
                box(q+Y*14,(46,10,2),INK)
                stencil(q+Y*14+Z*1.07,'NIGHT' if j==0 else 'MARKET',7.3,PINK if j==0 else BLUE,I,'Light')


def rooftop(s):
    if s.slug=='avalanche':
        for k in BOTH:
            # Ridge field gear and a line of wind indicators along the roof.
            for i in range(-3,4):
                p=s.at(k*(s.w*.5-3.8),s.hi,i*s.d*.126)
                tube(p+Y*2.63,.22,5.31,ORANGE,n=8)
                for j in range(3): tube(p+Y*(2+j*1.03),.24,.52,WHITE,n=8)
                tube(p+Y*5.42,.31,.36,AMBER,'Light',8)
                crown(p,2.5,2,'eaf3ff','Snow')
            if s.i in (3,4,6): continue
            q=s.at(-s.w*.3,s.hi,-k*s.d*.24)
            box(q+Y*5,(22,10,17),ORANGE)
            box(q+Y*7,(22.6,3,18),'344258','Glass')
            box(q+Y*9.4,(24,.72,19),INK,'Iron')
            box(q+Y*10.3,(25,1.39,21),WHITE,'Snow')
            box(q+Y*5+Z*9.03,(14,.41,.72),AMBER,'Light')
            for j in range(4):
                c=q+X*(j*5.1-7)+Y*14
                box(c,(2,9,2),GUN,'Iron')
                box(c+Y*5,(3.7,1,3.7),WHITE,'Snow')
        if s.i in (4,5):
            for y in s.levels:
                q=s.at(-s.w*.23,y,s.d*.5-15)
                box(q+Y*8,(19,4,4),ORANGE)
                stencil(q+Y*8+Z*2.15,'RESCUE' if s.i==5 else 'FORECAST',2.6,WHITE)
                for k in BOTH:
                    beam(q+X*k*8,q+X*k*8+Y*9,.91,GUN)
                    tube(q+Y*10+X*k*8,.57,1,AMBER,'Light')
    if s.slug=='orbit' and s.kind!='ring':
        for side in BOTH:
            q=s.at(-s.w*.18,s.hi,s.d*.33*side)
            for j in range(2):
                c=q+X*j*21
                beam(c,c+Y*19,1.64,ALLOY)
                for i in range(3):
                    box(c+Y*(8.3+i*4.7),(20,4.25,1.8),'284698','Glass',turn(X,-.37))
                beam(c+Y*19,c+Y*23,.48,ALLOY)
                beacon(c+Y*23,'ff5046',2.6)
        if s.i==4:
            q=s.at(-s.w*.08,106,s.d*.5-7)
            for k in BOTH:
                box(q+Z*k*6+Y*6,(3,12,1.1),WHITE)
                box(q+Z*k*5.3+Y*6,(2,10,.37),LILAC,'Light')
            box(q+Y*12,(3,4,14),GUN)
            stencil(q+Y*12+X*1.6,'PORT  04',2.27,'f6d8ff',turn(Y,pi*.5),'Light')
    if s.slug=='reactor' and not s.circular:
        for y in s.levels:
            q=s.at(0,y-10,s.d*.5-2)
            for side in BOTH:
                p=q+X*side*s.w*.265
                pipe_bend(p,7,1.7,turn(Z,-pi*.5),BRASS)
                for n in range(4):
                    c=p+X*(n*3.85-6)
                    box(c,(2.75,7,6),GUN,'Iron')
                    box(c+Z*3.16,(1.6,5.8,.56),'ff8233','Light')
                    for m in range(-2,3):
                        box(c+Z*3.65+Y*m,(2.4,.48,.45),ALLOY,'Iron')
    if s.slug=='undertow':
        for k in BOTH:
            for y in s.levels:
                for j in (-1,0,1):
                    q=s.at(j*s.w*.24,y-9,k*(s.d*.5-5))
                    for i in BOTH:
                        beam(q+X*i*6,q+X*i*8+Y*7,.98,ALLOY)
                    box(q,(14,1.8,7),YELLOW)
                    box(q-Y*1.1,(12,1.1,6),'ffb649','Light')
        q=s.at(-s.w*.21,s.hi,-s.d*.34)
        for j in range(3):
            c=q+X*j*12
            tube(c+Y*13,5,26,ALLOY,'Iron',14)
            for y in (2,19,25):
                tube(c+Y*y,5.31,1.4,ORANGE,n=14)
            tube(c+Y*26.7,4.88,.92,YELLOW,n=14,top=1.3)
            tube(c+Y*31,1.19,8,BRASS,'Iron',10)


def arcade(s):
    if s.slug=='vertigo':
        for y in s.levels:
            if y==s.hi: continue
            rot=turn(Y,pi*.5)
            q=s.at(-.045*s.w,y,s.d*.5-13)
            # Hotel marquee across the south walk. Four ribbed gold piers
            # leave a clear centre line to the concierge counter.
            for j in (0,1):
                p=q-X*14*j
                for k in BOTH:
                    c=p+Z*7.7*k
                    tube(c+Y*5.21,.89,10.45,BRASS,'Enamel',12)
                    for i in range(4):
                        tube(c+Y*(.62+i*.41),1.19,.27,WHITE,'Marble',12)
                    box(c+X*.91+Y*5.46,(.43,6.1,.47),'ffb338','Light')
                    tube(c+Y*10.21,1.44,1.32,BRASS,n=12)
                rim(p+Y*8.7,7.72,1.,1.37,BRASS,'Enamel',rot,n=32,steps=16)
                rim(p+Y*8.7,7.02,.42,.91,'ffc372','Light',rot,n=32,steps=16)
            box(q-X*7+Y*16.61,(17,1.13,19.8),'996043')
            box(q-X*7+Y*15.84,(16.6,.5,17.6),'ffca96','Light')
            box(q-X*7+Y*13.15,(.09,6.88,.09),BRASS)
            for i in range(4):
                tube(q-X*7+Y*(10.74+i*.37),.5+.24*i,.47,'ffe490','Light',10)
            box(q+Y*17.31+X*1,(1.31,3.9,19.1),'672e3e')
            stencil(q+Y*17.35+X*1.68,'SKY  LOBBY' if s.i==2 else LABELS[s.slug][s.i-1],2.62,'ffc86a',rot,'Light')
            for k in BOTH:
                garden(q+V((7*k,0,-10)),10,.67,True)
                for j in range(3):
                    box(q+V((k*21,10+j*3,-14)),(19,1.07,6),WHITE,'Marble')
                    box(q+V((k*21,10.5+j*3,-11)),(16,.29,.77),BRASS)
                    for n in range(7):
                        c=q+V((k*21+(n-3)*2.51,11.24+j*3,-12.44))
                        crown(c,1.5,1.81,rng.choice(['748943','458659','b9502f','be932e']))
                        if n%3==2: crown(c+Y*.76,1.15,1.38,'edbc57')
        if s.i in (2,4,7,8):
            p=s.p+Y*s.hi
            for side in BOTH:
                c=p+Z*side*s.d*.413
                for k in BOTH:
                    garden(c+X*k*s.w*.333,s.w*.192,.9,True)
                    for y in (1.,1.91): box(c+X*k*s.w*.348+Y*y+Z*side*4.7,(s.w*.23,.17,.29),BRASS)
                for j in range(-6,7):
                    tube(c+X*j*6+Z*side*5+Y*.82,.16,1.65,BRASS,n=8)
    if s.slug=='freefall':
        if not s.circular:
            for y in s.levels:
                for sign in BOTH:
                    # Chipped curb stones, patchy creeping ground cover.
                    for j in range(-14,15):
                        q=s.at(j*s.w*.032,y+.1,sign*(s.d*.5-rng.uniform(1.3,2.9)))
                        if rng.random()<.53:
                            box(q,(rng.uniform(1.41,3.4),rng.uniform(.31,1.8),2.2),rng.choice(['dbbe87','ceb786','f7eac9']),'Marble',turn(Y,rng.uniform(-.31,.31)))
                        if j%5==1:
                            for k in range(6):
                                c=q+X*rng.uniform(-3,3)+Z*rng.uniform(-2,2)
                                crown(c,rng.uniform(.32,2.06),rng.uniform(.61,2.54),rng.choice(['7a8132','9db93d','517322','649c46']))
                    if s.i==3 and sign==1:
                        for j in range(3):
                            c=s.at(-44+j*16,y+.13,s.d*.5-17)
                            for t in BOTH:
                                tube(c+X*t*6.5+Y*6,1.26,12,'ede2c0','Marble',12,.98)
                                tube(c+X*t*6.5+Y*10,1.43,1.1,BRASS,'Enamel',12)
                            rim(c+Y*11,6.61,2.2,3.12,'e5d1af','Marble',n=22,steps=11)
                            crown(c+Y*18,3,2.51,'75a435')
        else:
            for j in range(36):
                r=turn(Y,j*tau/36)
                c=s.p+Y*s.hi+r@Z*(s.r-4)
                box(c-Y*3,(16,5.43,9),rng.choice(['cfb283','e3ddc9','bfa47b']),'Marble',r)
                box(c-Y*5.6,(15,.76,10.4),BRASS,'Enamel',r)
                for v in range(3):
                    q=c+X*rng.uniform(-4,4)+r@Z*4
                    crown(q,rng.uniform(1.3,3.35),rng.uniform(1.5,4.4),'7c9b41')
                    if v==0 and j%5 in (1,2,4):
                        length=rng.uniform(4,14)
                        cliff(q-Y*(length*.5+1),rng.uniform(1.,3.6),5.,length,7,r,'c8bb9f','Crag')


def ore_lift(s):
    if s.slug!='rift' or s.i!=2: return
    # The crusher's rail guide cantilevers over the east cliff path.
    # Leave the marked lip free for landing and the main shaft unobstructed.
    q=s.at(s.w*.5-9,136,64)
    for k in BOTH:
        a=q+X*k*7
        box(a+Y*7,(1.34,14,1.44),'633635','Iron')
        box(a+Y*2.33,(2.34,4.7,2.53),'c47438','Iron')
        for j in range(4):
            box(a+Y*(1+j*.96)+Z*1.31,(2.36,.41,.21),YELLOW,'Iron')
        for j in range(3):
            tube(a+Y*(5+j*2.9),1.23,.67,BRASS,'Iron',10)
        beam(a+Y*9,q+Y*13+X*k*3,1.1,GUN,'Iron')
        fixture(a+Y*14,AMBER,1.43)
    box(q+Y*14,(20,3,2.72),GUN,'Iron')
    box(q+Y*12.4,(13,.32,2),AMBER,'Light')
    stencil(q+Y*14+Z*1.41,'ORE   LIFT   02',1.89,'ffcb72',I,'Light')
    for j in range(3):
        p=q+Y*15+X*(j*3-3)
        end=s.at(s.w*.5-12,174+j*3,-s.d*.5+11)
        cable(p,end,14+j*3,.36,INK)
    for k in range(8):
        a=q+Z*(7+k*3)
        for i in BOTH:
            box(a+X*i*4.3+Y*.06,(.27,.11,3.17),BRASS,'Iron')
        box(a+Y*.041,(9.21,.06,.52),'783f2b','Iron')


def service_wall(s):
    if s.slug=='reactor' and s.i==6:
        from features import fan
        for j in range(16):
            r=turn(Y,j*tau/16)
            for y in (-184,57,278):
                p=r@Z*409+Y*y
                box(p,(101,103,13),INK,'Iron',r)
                fan(p-r@Z*11,43,r)
                rim(p-r@Z*14,45,2,3,AMBER,'Light',r,n=48,gap=.3)
                for k in BOTH:
                    box(p+r@X*47*k-r@Z*9,(3,94,6),ORANGE,'Iron',r)
                    box(p+r@X*45*k-r@Z*13,(1.86,68,3.2),AMBER,'Light',r)
        for y in s.levels:
            for j in range(48):
                r=turn(Y,j*tau/48)
                p=s.p+r@Z*(s.r-1.86)+Y*y
                beam(p,p+Y*1.74,.26,YELLOW)
                box(p+Y*1.73,(7,.21,.24),YELLOW,'Enamel',r)
                beam(p+Y*1.6,p+r@Z*.86+Y*2.99,.32,YELLOW)
                if j%2==1:
                    box(p+r@Z*.76+Y*2.88,(2.13,.76,.94),GUN,'Iron',r)
                    box(p+r@Z*.16+Y*2.75,(1.9,.53,.34),AMBER,'Light',r)
                if j%4==0:
                    box(p+Y*.72,(3.64,1.24,.52),GUN,'Iron',r)
                    box(p+Y*.77-r@Z*.31,(3,.57,.26),'ff8b25','Light',r)
    if s.slug=='avalanche':
        for y in s.levels:
            for k in BOTH:
                for j in range(14):
                    q=s.at(k*(s.w*.5-12),y,j*s.d*.054-.37*s.d)
                    crown(q,rng.uniform(1.54,4),rng.uniform(1.13,4.22),'f0f7ff','Snow')
            if s.i==6:
                for j in range(-4,5):
                    p=s.at(j*29,y+24,0)
                    box(p,(15,.87,4.96),INK)
                    box(p-Y*.74,(13,.72,3.53),'ffa036','Light')
        if s.i==4:
            for k in BOTH:
                q=s.at(k*58,s.hi,0)
                box(q,(14,4,72),ORANGE)
                for j in range(10):
                    crown(q+Z*(j*6-26)+Y*2,5.,rng.uniform(2.,5.7),'ecf7ff','Snow')
                for j in (-1,0,1):
                    c=q+Z*j*24+Y*4
                    tube(c,1.31,9,GUN,'Iron',10)
                    tube(c+Y*5,1.18,3.42,AMBER,'Light',10)


def build(sites,flight):
    old=set(bpy.context.scene.objects)
    slug=sites[0].slug
    rng.seed('Finishes '+slug)
    for s in sites:
        threshold(s)
        if slug in ('freefall','rift'):
            fossil(s)
        else:
            if not s.circular: terminal(s)
            if slug in ('neon-district','vertigo'): metro(s)
            elif slug=='reactor': thermal(s)
            elif slug=='undertow': marine(s)
            else: station(s)
        cladding(s)
        gantry(s)
        utilities(s)
        heritage(s)
        promenade(s)
        rooftop(s)
        arcade(s)
        service_wall(s)
        ore_lift(s)
        commit(f'Detail {s.i:02} {s.name}')
    surround(sites,flight)
    commit('Detail bridge fittings')
    bpy.context.view_layer.update()
    for ob in bpy.context.scene.objects:
        ob.select_set(ob not in old)
