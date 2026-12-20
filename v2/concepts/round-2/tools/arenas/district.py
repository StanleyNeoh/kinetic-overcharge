"""Selected districts. Coordinates stay in Godot space until mesh.commit()."""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from math import atan2
from mesh import *
from landmarks import truss, lane, beacon, HORIZONTAL, BOTH, cliff, planter
import mesh
import json
import features
import streets

SOURCE = Path(__file__).resolve().parents[4]/'docs/round-2/studies/arena-plans/plans.js'
# Wall paint, floor paint, frame, guide lights, primary material, floor material.
PAINT = {
    'overcharge':(WHITE,'525e73',GUN,MINT,'Porcelain','Road'),
    'vertigo':('b8b4ec','fff3ea','c88d54','ffe4a4','Glass','Marble'),
    'freefall':('e7d6b8','e1d6b0','ab814f','bcfffa','Marble','Marble'),
    'velocity':('bccbdc','474d63','eda927',AMBER,'Porcelain','Road'),
    'rift':('ad5036','cc8a5e','713d32','ffc177','Sandstone','Sandstone'),
    'reactor':('323d51','737e91','434e60',AMBER,'Iron','Iron'),
    'undertow':('797f8d','546276','d8743b','5ff5ff','Iron','Iron'),
    'avalanche':('cbdbe5','e5ebfa','f27722','ffd15d','Enamel','Snow'),
    'orbit':('eeeadd','919bb2','53607e','ca86ff','Porcelain','Iron'),
    'neon-district':('473f70','5a5079','262339',PINK,'Neon','Wet')
}

def coords(v):
    return [round(n,3) for n in v]


class Site:
    def __init__(self, plan, i):
        self.slug = plan['id']
        self.i = i
        self.name,x,z,self.w,self.d,self.lo,self.hi,self.kind,_ = plan['sites'][i-1]
        self.p = V((x-plan['size'][0]*.5,0,z-plan['size'][1]*.5))
        self.wall,self.floor,self.frame,self.light,self.surface,self.paving = PAINT[self.slug]
        if self.slug=='neon-district' and i in (1,3,5,6,8):
            self.light='39e4ff'
        self.natural = self.slug in ('freefall','rift','avalanche')
        self.circular = self.kind=='ring' and self.slug not in ('orbit','overcharge')
        self.r = min(self.w,self.d)*.49
        self.levels = {self.lo,self.hi}
        self.hill = None
        self.facades = []
        if i in plan['course']:
            self.hill = plan['detail']['stops'][plan['course'].index(i)]
            self.levels.add(self.hill[1])
        for a,b,y,_ in plan['links']:
            if i in (a,b):
                self.levels.add(y)
        self.levels = sorted(self.levels)
        self.door = self.p + (Z*(self.r-8) if self.circular else Z*(self.d*.5-6.5)+X*(self.w*.19))

    def at(self,x,y,z):
        return self.p + V((x,y,z))

    def edge(self, direction):
        if self.circular:
            return self.r
        return min(self.w/max(.001,abs(direction.x)),self.d/max(.001,abs(direction.z)))*.5

    def wall_block(self,x,z,w,d,low,high,kind=None,tint=None):
        # Multiple setback volumes make the silhouette legible from above and below.
        height = high-low
        if height<1: return
        center = self.at(x,(high+low)*.5,z)
        style=kind or self.surface
        if high>=self.lo: self.facades.append((center,w,d,low,high))
        box(center,(w,height,d),tint or self.wall,style)
        if style in ('Glass','Neon','Porcelain','Enamel','Iron'):
            for sx in BOTH:
                for sz in BOTH:
                    box(center+V((sx*(w*.5-.55),0,sz*d*.5)),(1.5,height,1.6),self.frame)
            for y in range(int(low)+6,int(high)-2,15 if style in ('Glass','Neon') else 21):
                c=self.at(x,y,z)
                box(c,(w+.68,1.45,d+.68),self.frame)
                if style not in ('Glass','Neon'):
                    box(c+Y*2.1,(w+.35,2.8,d+.35),'5d87aa','Glass')
                elif rng.random()<.44:
                    box(c-Y*.95,(w+.43,.28,d+.43),self.light,'Light')
            for y in (low+1.25,high-1.25):
                box(self.at(x,y,z),(w+2.4,2.5,d+2.4),self.frame)
        else:
            for y in range(int(low)+5,int(high)-1,13):
                box(self.at(x,y,z),(w+2,1.5,d+2),self.frame,style)

    def verticals(self):
        w,d,lo,hi = self.w,self.d,self.lo,self.hi
        if self.circular:
            count = 6 if self.slug!='reactor' else 4
            for j in range(count):
                c = self.p+turn(Y,(j+.5)*tau/count)@Z*(self.r-9)
                if self.slug=='freefall':
                    features.column(c+Y*(lo-22),hi-lo+22,4.5)
                else:
                    tube(c+Y*((lo+hi)*.5),3.7,hi-lo,self.frame,'Iron',12)
            return
        if self.kind=='ring':
            for sign in BOTH:
                self.wall_block(sign*(w*.5-10),0,13,d*.5,lo-14,hi-3,'Iron',ALLOY)
            return
        if self.natural:
            features.stone(self)
        if self.slug in ('freefall','rift'):
            return
        if self.slug=='undertow':
            features.piers(self)
            return
        if self.kind=='tower':
            cut=lo+(hi-lo)*.58
            self.wall_block(0,0,w*.62,d*.62,lo-16,cut)
            self.wall_block(-w*.05,-d*.04,w*.49,d*.48,cut,hi-3)
            self.wall_block(w*.26,-d*.15,w*.13,d*.33,cut,hi-24,'Iron',self.frame)
        elif self.kind=='court':
            for s in BOTH:
                self.wall_block(s*w*.28,0,w*.16,d*.64,lo-10,hi-(3 if s<0 else 13))
            self.wall_block(0,-d*.245,w*.41,d*.16,lo+12,hi-12)
        else:
            # Open hangar mouths and streets between separate buildings.
            for s in BOTH:
                street=self.kind=='split'
                width=w*(.248 if street else .163)
                x=s*w*(.245 if street else .294)
                base=lo-8
                if self.slug=='avalanche':
                    base=lo+6
                self.wall_block(x,0,width,d*.63,base,hi-(3 if s>0 else 12))
                if not street:
                    for z in (-.31,-.155,0,.155,.31):
                        c=self.at(x,hi-3,z*d)
                        beam(c,c-X*x*.73-Y*9,2.4,self.frame)
        # Transfer supports carry the offset roof corners and the open street below.
        for sx in BOTH:
            for sz in BOTH:
                p=self.at(sx*(w*.5-12),0,sz*(d*.5-12))
                box(p+Y*((lo+hi)*.5-4),(4.3,hi-lo+8,4.3),self.frame,'Iron')
                for y in self.levels[1:]:
                    beam(p+Y*(y-13),p+Y*(y-4)-X*(sx*12),1.65,self.frame)

    def concourse(self,y):
        w,d = self.w,self.d
        c=self.p+Y*y
        roof=y==self.hi
        stone = self.slug in ('freefall','rift')
        if self.circular:
            for r,thick,depth,dy,tint,mat in [
                    (self.r-8,16,3,-1.5,self.floor,self.paving),
                    (self.r-3,4,2,-4,self.frame,self.surface),
                    (self.r-15,.64,.35,.04,self.light,'Light')]:
                rim(c+Y*dy,r,thick,depth,tint,mat,HORIZONTAL,n=40,gap=.003)
            return
        band=min(21,d*.19,w*.19)
        # A through-court always stays hollow. Hangar roofs close over the open bay.
        if roof and self.kind in ('tower','hangar') and self.slug not in ('rift','freefall'):
            box(c-Y*1.65,(w,3.3,d),self.floor,self.paving)
        else:
            for sign in BOTH:
                box(c+Z*sign*(d-band)*.5-Y*1.5,(w,3,band),self.floor,self.paving)
                box(c+X*sign*(w-band)*.5-Y*1.5,(band,3,d-2*band),self.floor,self.paving)
        for s in BOTH:
            for axis,length,depth in [(X,d,w),(Z,w,d)]:
                lip=c+axis*s*(depth*.5-.62)
                box(lip-Y*2.3,(1.6,2.4,length) if axis==X else (length,2.4,1.6),self.frame,self.surface if stone else 'Enamel')
                if not stone:
                    box(lip-Y*.7,(1.7,.42,length) if axis==X else (length,.42,1.7),self.light,'Light')
                elif self.slug=='freefall':
                    for j in range(-int(length*.4),int(length*.43),13):
                        pos=lip+(Z if axis==X else X)*j
                        box(pos-Y*1.5,(5,rng.uniform(2,3.6),4),'91ac4c','Grass')
            # A sheltered door and a lit overhang at each transfer elevation.
            p=c+V((-w*.24,0,s*(d*.5-band+1.2)))
            if not stone and not roof and self.kind!='ring':
                box(p+Y*3,(10,6,3),INK,'Iron')
                box(p+Y*3.1+Z*s*1.57,(6,5.3,.2),'426486','Glass')
                box(p+Y*6.25+Z*s*2,(13,.56,7),self.frame)
                box(p+Y*5.81+Z*s*5.25,(12,.32,.48),self.light,'Light')
            if self.slug=='vertigo':
                planter(c+V((-w*.27,.5,s*(d*.5-4))),w*.19,1.1)
            if not stone:
                for x in (-.44,.42):
                    beacon(c+V((w*x,.08,s*(d*.5-1.2))),self.light,1.28)

    def create(self, flight):
        self.verticals()
        levels=[]
        for y in self.levels:
            self.concourse(y)
            levels.append(len(flight['decks']))
            flight['decks'].append(dict(at=coords(self.door+Y*y),sector=self.i-1))
        main=self.hill[1] if self.hill else self.levels[len(self.levels)//2]
        flight['sectors'].append(dict(at=coords(self.door+Y*main),center=coords(self.p),
            name=self.name,size=[self.w,self.d],levels=levels,kind=self.kind))
        if self.hill:
            flight['stops'].append(dict(name=self.hill[0],sector=self.i-1,at=coords(self.door+Y*main)))
        features.equip(self)
        streets.service(self)
        commit(f'{self.i:02} {self.name}')


def crossing(a,b,y,label):
    direction=(b.p-a.p).normalized()
    start=a.p+direction*(a.edge(direction)-3)+Y*y
    end=b.p-direction*(b.edge(direction)-3)+Y*y
    mid=(start+end)*.5
    length=(start-end).length
    rot=turn(Y,atan2(direction.x,direction.z))
    wide=any(word in label.lower() for word in ('road','street','rail','access','viaduct','concourse','return'))
    width=19 if wide else 12
    box(mid-Y*1.5,(width,3,length),a.floor,a.paving,rot)
    for sign in BOTH:
        side=mid+rot@X*sign*(width*.5-.38)
        box(side-Y*1.5,(.92,3.3,length),a.frame,'Enamel',rot)
        if length>36:
            truss(side-Y*5.1,length,4.3,a.frame,rot@turn(Y,pi/2),max(3,int(length/9)),.62)
        if a.slug=='freefall':
            for j in range(1,int(length),9):
                box(side+direction*(j-length*.5)+Y*.72,(1.12,1.55,2.2),a.wall,'Marble',rot)
        elif a.slug=='reactor' or 'pipe' in label.lower() or 'main' in label.lower():
            tube(side-Y*3.6,1.45,length,ALLOY,'Iron',12,rot=rot@turn(X,pi/2))
        else:
            box(side+Y*.18,(.36,.19,length),a.light,'Light',rot)
    if a.slug in ('overcharge','orbit','velocity','neon-district') and length>10:
        lane(mid,width-4.4,length,a.light,rot)
    return [coords(start),coords(end),width,label]


def assemble(plan, dest, export):
    slug=plan['id']
    reset('District03/'+slug)
    mesh.CELL=2000
    sites=[Site(plan,i+1) for i in range(len(plan['sites']))]
    flight=dict(name=plan['name'],size=plan['size'],sectors=[],decks=[],stops=[],routes=[],bridges=[])
    for site in sites:
        site.create(flight)
    for i,(a,b,y,label) in enumerate(plan['links']):
        flight['routes'].append([a-1,b-1])
        flight['bridges'].append(crossing(sites[a-1],sites[b-1],y,label))
        commit(f'Link {i+1:02} {label}')
    features.surroundings(slug,sites)
    if slug in ('velocity','rift','avalanche','freefall'):
        commit('Crossing structures')
    streets.slopes(slug)
    if mesh.parts: commit('Surroundings')
    flight['stops'].sort(key=lambda s:plan['course'].index(s['sector']+1))
    flight['view']=features.view(slug,sites)
    flight['route']=streets.LINES[slug]
    export(dest, sites, flight)
    (dest/'flight.json').write_text(json.dumps(flight,indent=2,ensure_ascii=False)+'\n',encoding='utf8',newline='\n')


def read_plans():
    source=SOURCE.read_text(encoding='utf8')
    return json.loads(source.split('const plans = ',1)[1].strip().removesuffix(';'))
