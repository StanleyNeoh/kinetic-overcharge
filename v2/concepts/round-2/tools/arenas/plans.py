"""First draw the major sites and links, then resolve their terraces in metres."""
from pathlib import Path
from math import atan2, cos, sin, pi, hypot, ceil, dist
import json

MAPS = Path(__file__).resolve().parents[2] / 'maps'
EVIDENCE = MAPS.parents[2] / 'docs/round-2/studies/arenas'
# Each plan has a perimeter flight circuit (first twelve sites, clockwise) and
# four inner junctions. Positive z is south. The third coordinate is the height
# of the site's main concourse. Successive roof heights are relative to it.
SITES = {
    'overcharge': ('Runway relays', 'Cross the hub on either axis. Drop through the runway slots and climb outside the ring.',
        [(-1590,-1600,260),(-600,-2040,530),(590,-2040,770),(1640,-1590,420),
         (2070,-560,170),(2070,550,-120),(1630,1610,-350),(590,2090,-110),
         (-590,2090,150),(-1660,1590,440),(-2080,560,750),(-2080,-550,510),
         (0,-1100,180),(1120,0,490),(0,1100,750),(-1120,0,320)]),
    'vertigo': ('Twin skylines', 'Switch between the two staggered tower rows. Use the high crossovers to reverse a dive down the avenue.',
        [(-920,-2260,800),(170,-2050,580),(1140,-2240,350),(1630,-1460,50),
         (1270,-550,-240),(1720,400,40),(1450,1390,300),(940,2220,620),
         (-290,2130,930),(-1330,1930,590),(-1670,660,250),(-1470,-780,550),
         (-600,-1330,700),(480,-1070,400),(530,1190,190),(-610,980,540)]),
    'freefall': ('Broken spiral', 'Spiral from the high eastern crown to the low western islands. Keep the hollow centre clear for vertical drops.',
        [(-1370,-1450,330),(-430,-2110,570),(740,-1850,790),(1580,-1430,940),
         (2120,-580,680),(1830,500,400),(1440,1470,180),(410,1870,-30),
         (-700,2150,-290),(-1440,1450,-450),(-1970,410,-210),(-2120,-680,60),
         (-650,-810,-140),(920,-420,180),(530,910,450),(-970,500,720)]),
    'velocity': ('Freight switchyard', 'Run the long parallel cargo lanes, cross at a loading bridge, then dive into the return lane below.',
        [(-2390,-850,70),(-1370,-1040,360),(-500,-1330,620),(550,-1210,420),
         (1460,-980,210),(2390,-670,-30),(2300,650,-310),(1310,1110,-60),
         (470,1360,230),(-510,1220,520),(-1470,1020,760),(-2380,590,440),
         (-1490,-80,130),(-710,280,-150),(700,-300,130),(1480,70,440)]),
    'rift': ('Split escarpments', 'Follow the S bend between mesas. Cut through a fracture and turn back along the far wall.',
        [(-800,-2310,570),(280,-2160,850),(1170,-2070,520),(1740,-1240,220),
         (1480,-230,-20),(1900,620,-260),(1470,1590,20),(590,2200,310),
         (-500,2120,610),(-1460,1740,390),(-1840,700,200),(-1530,-830,350),
         (-750,-1200,270),(570,-1030,-30),(770,1130,90),(-490,1310,400)]),
    'reactor': ('Containment cells', 'Use the four open shaft walls to change cells. Circle the outer heat exchangers at alternating heights.',
        [(-1490,-1480,720),(-500,-1650,510),(490,-1650,220),(1470,-1470,30),
         (1650,-510,-210),(1650,510,10),(1490,1490,270),(500,1650,490),
         (-500,1650,760),(-1490,1480,490),(-1650,500,240),(-1650,-500,490),
         (0,-830,570),(820,0,280),(0,840,20),(-810,0,310)]),
    'undertow': ('Offshore line', 'Weave below the pier heads between the storm towers. Use the diagonal rig chain to regain height.',
        [(-1960,-1660,550),(-980,-1440,290),(-90,-2050,-20),(1000,-1780,-280),
         (1830,-1250,-90),(2180,-310,140),(1890,790,450),(1220,1680,780),
         (110,1920,490),(-990,1570,180),(-1900,1120,-20),(-2130,-250,260),
         (-780,-830,110),(690,-770,390),(930,530,620),(-430,960,320)]),
    'avalanche': ('Hanging valleys', 'Descend the centre of the pass, traverse the lift stations and bank under the hanging snow shelves.',
        [(-1350,-2100,880),(-360,-2340,620),(890,-2220,370),(1470,-1520,170),
         (1770,-610,-150),(1520,390,-350),(1650,1360,-40),(740,2180,210),
         (-410,2260,420),(-1440,1620,720),(-1650,420,460),(-1580,-850,610),
         (-610,-1190,550),(560,-1230,270),(630,1160,10),(-460,1230,240)]),
    'orbit': ('Inclined orbit', 'Transfer between a tilted outer ring and the inner spoke stations. Fly beneath the central hub on the return.',
        [(-1070,-1870,80),(0,-2160,360),(1080,-1870,620),(1870,-1080,830),
         (2160,0,630),(1870,1080,410),(1080,1870,140),(0,2160,-130),
         (-1080,1870,-370),(-1870,1080,-610),(-2160,0,-390),(-1870,-1080,-130),
         (-760,-760,540),(760,-760,280),(760,760,30),(-760,760,300)]),
    'neon-district': ('Stacked streets', 'Cross from the lower market roofs to the high neon boulevards. Dive past a bridge and land on the street underneath.',
        [(-1610,-1520,-220),(-770,-1990,10),(260,-1800,250),(1430,-1680,490),
         (1880,-670,800),(1840,370,530),(1510,1400,240),(740,2070,20),
         (-320,1830,-240),(-1400,1780,10),(-1970,700,310),(-1840,-510,40),
         (-890,-670,450),(750,-860,120),(910,700,-90),(-700,840,180)])
}

# Offsets from the main concourse. Six relative tiers on either side allow
# trimming to the envelope without synchronising all the districts.
PROFILES = {
    # vertical pitch, deck width, depth, lateral reach, angle per terrace
    'overcharge': (246,135,94,263,90), 'vertigo': (211,146,104,196,180),
    'freefall': (285,161,115,259,137), 'velocity': (222,194,78,265,180),
    'rift': (254,171,98,223,115), 'reactor': (216,127,84,218,45),
    'undertow': (274,148,118,276,90), 'avalanche': (264,176,112,254,120),
    'orbit': (279,141,91,271,60), 'neon-district': (186,149,102,220,90)
}


def breaks(slug, item):
    w,h,d = item.get('box',(0,0,0))
    if slug=='overcharge':
        return w>740 and d>=12
    if slug=='reactor':
        x,_,z = item['at']
        return (w>=800 or 'tube' in item and item['tube'][0]>350 or
                h>=1600 and d==14 and min(abs(x),abs(z))<88)
    return w>=850 and d>=850


def design(slug):
    title, intent, sites = SITES[slug]
    layout=json.loads((MAPS/slug/'layout.json').read_text())
    pitch,w,d,reach,delta=PROFILES[slug]
    drop=[i for i,s in enumerate(layout['shapes']) if breaks(slug,s)]
    pads,links,blocks=[],[],[]
    def pad(x,y,z,width,depth,sector,kind='roof',thickness=10):
        pads.append(dict(at=[round(x,2),round(y,2),round(z,2)],size=[width,thickness,depth],sector=sector,kind=kind))
        return len(pads)-1
    def block(x,y,z,dx,dy,dz,kind):
        blocks.append(dict(at=[round(x,2),round(y,2),round(z,2)],size=[dx,dy,dz],kind=kind))
    def join(a,b,width):
        links.append([a,b,width])
    # Old floor becomes a perforated neighbourhood. Retain the original race
    # landings and pier tops. Voids between streets lead to the lower city.
    if slug=='overcharge':
        for side in (-1,1):
            pad(0,0,side*70,258,128,-1,'street',8)
            pad(side*83,0,0,94,12,-1,'street',6)
            for x in (-460,460):
                pad(x,0,460*side,97,98,-1,'street')
            for x,z in [(192,0),(0,192)]:
                pad(x*side,0,z*side,84,84,-1,'street')
    elif slug not in ('orbit','freefall','undertow'):
        pad(0,0,0,96,256,-1,'street')
        for s in (-1,1):
            if slug=='velocity':
                pad(0,0,s*257,152,258,-1,'street')
                for x in (-238,238):
                    pad(x,0,s*180,166,196,-1,'street')
            if slug=='avalanche':
                pad(0,0,-310*s,196,210,-1,'street')
                pad(s*91,0,-178 if s>0 else -428,106,92,-1,'street')
            if slug=='rift':
                for j in range(2,8):
                    pad(116*sin(s*j*100/132),0,s*j*100,96,73,-1,'street')
            if slug=='reactor':
                pad(s*110,0,0,128,91,-1,'street')
            if slug in ('vertigo','neon-district'):
                pad(s*82,0,0,64,146,-1,'street')
    # Where a building used to stop on a flat plane, turn its foot into a shelf.
    for i,item in enumerate(layout['shapes']):
        if i in drop: continue
        x,y,z=item['at']
        dx,dy,dz=item.get('box',[0,0,0])
        if dy>=30 and abs(y-dy*.5)<.1 and dx>5 and dz>5 and max(dx,dz)<150:
            if slug in ('vertigo','neon-district','overcharge','velocity'):
                drop_height=142+abs(round(x+z*2))%347
                block(x,-drop_height*.5,z,dx,drop_height,dz,'base')
                pad(x+(dx/2+10)*(1 if x<0 else -1),-drop_height,z,32,dz+12,-1,'islet')
    # Undercroft and high shortcuts close to the landmark. Leave the V1
    # course corridor alone and let flyers dive through the middle.
    for i in range(8):
        a=(i+.25)*pi/4
        for j,y in enumerate([-1090,-765,-452,-198,232,535,814,1107,1390,1690]):
            radius=245+(i*71+j*113)%430
            if slug=='reactor' and y>0: radius+=260
            if 0<y<1300:
                # Preserve the silhouette and avoid more densely built city blocks.
                if slug in ('vertigo','neon-district','overcharge','avalanche','rift','freefall') and y<700: continue
                if abs(cos(a)*radius)<175: continue
            pad(cos(a)*radius,y+61*sin(i*3+j),sin(a)*radius,95+(i%3)*18,76,-1,'islet',16)

    routes=[[i,(i+1)%12] for i in range(12)]
    # Transfer paths through the inner sites, independent of the long outer lap.
    transfers={
        'overcharge':[(12,14),(13,15)], 'vertigo':[(12,15),(13,14),(12,13),(14,15)],
        'freefall':[(12,13),(13,14),(14,15)], 'velocity':[(12,13),(13,14),(14,15)],
        'rift':[(13,12),(12,14),(14,15)], 'reactor':[(12,13),(13,14),(14,15),(15,12)],
        'undertow':[(12,13),(13,14),(14,15),(12,15),(12,14)],
        'avalanche':[(12,15),(12,13),(13,14),(15,14)], 'orbit':[(12,14),(13,15)],
        'neon-district':[(12,13),(13,14),(14,15),(15,12),(12,14),(13,15)]
    }
    routes.extend(transfers[slug])
    for i in range(12):
        x,z,_=sites[i]
        nearest=min(range(12,16),key=lambda k:hypot(x-sites[k][0],z-sites[k][1]))
        routes.append([i,nearest])
    sectors=[]
    for i,(x,z,main) in enumerate(sites):
        levels=[]
        for tier in range(-12,15):
            y=round(main+tier*pitch+sin(tier*(1.7+i*.07))*26)
            if y < -1240 or y > 1810: continue
            angle=(tier*delta+i*90)*pi/180
            if slug=='velocity': angle=(tier+i)*pi+pi/2
            if slug=='vertigo': angle=tier*pi+(.48 if i%2 else -.48)
            if slug=='orbit': angle+=atan2(z,x)
            # Primary slab, a lower balcony across the void and a sloped link.
            k=1.16 if not tier else [.87,.96,1.04][(i+tier)%3]
            p=pad(x,y,z,round(w*k),round(d*k),i,'concourse' if not tier else 'roof',15)
            levels.append(p)
            vx,vz=cos(angle),sin(angle)
            distance=reach+33*sin(i+tier)
            q=pad(x+vx*distance,y+(-1)**tier*(18+6*(i%4)),z+vz*distance,
                  round(w*.61),round(d*.75),i,'balcony',9)
            join(p,q,18 if tier else 27)
            # Solid flanking cover with a clear centre and two ways off each deck.
            for side in (-1,1):
                h=4 if side==1 else 10
                block(x+w*k*.31*side,y+h*.5,z+d*k*.28*side,19,h,7,'cover')
            if tier%3==0:
                pad(x-vx*reach*.9,y-86,z-vz*reach*.9,87,64,i,'islet',12)
        # Two rear piers avoid a solid curtain through the middle of a tower.
        bottom,top=[pads[k]['at'][1] for k in [levels[0],levels[-1]]]
        for side in (-1,1):
            block(x+w*.32*side,(top+bottom)*.5-8,z-d*.32,15,top-bottom,14,'spine')
        sectors.append(dict(at=[x,main,z],levels=levels))
    # Each crossing has a main flight line and offset high/low recovery ledges.
    for i,(a,b) in enumerate(routes):
        x,z,y=sites[a]
        u,v,h=sites[b]
        if i>=12 and hypot(u-x,v-z)>1800: continue
        steps=ceil(hypot(u-x,v-z)/414)
        for j in range(1,steps):
            t=j/steps
            for off in (-920,-480,0,480,920):
                level=y+(h-y)*t+off
                if -1240<=level<=1810:
                    shift=sin(i*5+j+off)*.073
                    pad(x+(u-x)*t+(z-v)*shift,level,z+(v-z)*t+(u-x)*shift,
                        74 if off else 113,62 if off else 89,-1,'islet',12)
    # Reject optional drop pads inside the old city, cliff masses and tower feet.
    bounds=[]
    for i,b in enumerate(layout['shapes']+blocks):
        if i in drop: continue
        if 'tube' in b:
            r,t,h,_=b['tube']
            w1=d1=max(r,t)*2
        else:
            w1,h,d1=b.get('size',b.get('box'))
        bounds.append((*b['at'],w1/2+9,h/2+8,d1/2+9))
    # Keep recovery ledges out of landings, other roofs and the trial dive.
    priority=[j for j,p in enumerate(pads) if p['kind']!='islet']
    kept=set(priority)
    for j,p in enumerate(pads):
        if j in kept: continue
        x,y,z=p['at']
        w1,_,d1=p['size']
        if any(abs(y-h)<dy and abs(x-u)<dx and abs(z-v)<dz for u,h,v,dx,dy,dz in bounds): continue
        if any(abs(x-u)<w1/2+55 and abs(z-v)<d1/2+55 and abs(y-h)<80
               for u,h,v in [layout['start']]+layout['route']): continue
        for other in priority:
            u,h,v=pads[other]['at']
            w2,_,d2=pads[other]['size']
            if abs(x-u)<(w1+w2)/2+18 and abs(z-v)<(d1+d2)/2+18 and abs(y-h)<60: break
        else:
            kept.add(j)
            priority.append(j)
    mapping={old:new for new,old in enumerate(sorted(kept))}
    for s in sectors: s['levels']=[mapping[k] for k in s['levels']]
    bridges=[]
    for a,b,width in links:
        p,q=pads[a],pads[b]
        x,y,z=p['at']
        u,h,v=q['at']
        length=hypot(u-x,v-z)
        dx,dz=(u-x)/length,(v-z)/length
        def end(point,sign):
            w1,_,d1=point['size']
            along=min(w1/max(.0001,abs(dx)),d1/max(.0001,abs(dz)))/2-2
            return [round(point['at'][0]+dx*along*sign,2),point['at'][1],round(point['at'][2]+dz*along*sign,2)]
        bridges.append([end(p,1),end(q,-1),width])
    decks=[pads[k] for k in sorted(kept)]
    # Compare one relatively compact three-stop rotation per arena. The bridge's
    # other end belongs to the same roof and is authored immediately after it.
    candidates=[]
    for i,s in enumerate(sectors):
        floor=next(j for j,k in enumerate(s['levels']) if decks[k]['kind']=='concourse')
        a=s['levels'][floor]
        for offset in [1,-1]:
            ids=[a,a+1,s['levels'][floor+offset]+1]
            points=[decks[k]['at'] for k in ids]
            lengths=[round(dist(points[k],points[(k+1)%3])) for k in range(3)]
            candidates.append((max(lengths),i,ids,lengths))
    _,sector,stops,lengths=min(candidates)
    return dict(name=title,intent=intent,omit=drop,sectors=sectors,routes=routes,
                decks=decks,bridges=bridges,blocks=blocks,
                rotation=dict(sector=sector,stops=stops,metres=lengths))


def draw_plan(slug,plan):
    """Dimensioned plan and elevation, both drawn directly from the deck data."""
    nodes=plan['sectors']
    pads=plan['decks']
    colors=['#716cef','#42d5ff','#a4ed9a','#ffcf55']
    def hue(y): return colors[int(y>=-500)+int(y>=300)+int(y>=1050)]
    def top(p): return (round(383+p[0]*.125),round(447+p[2]*.125))
    def side(p): return (round(1107+p[0]*.123),round(464-p[1]*.123))
    lines=['<svg xmlns="http://www.w3.org/2000/svg" width="1480" height="860" viewBox="0 0 1480 860">',
           '<rect width="1480" height="860" fill="#101723"/>',
           '<g font-family="Segoe UI, sans-serif" fill="#edf3ff">']
    def label(x,y,s,size=17,col='#c6d6ea',weight=500):
        lines.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{col}" font-weight="{weight}">{s}</text>')
    def line(x,y,u,v,color='#273448',w=1,dash=''):
        lines.append(f'<path d="M{x} {y}L{u} {v}" stroke="{color}" stroke-width="{w}" {dash}/>')
    label(48,52,slug.replace('-',' ').upper()+'   /   '+plan['name'],33,'#ffffff',800)
    label(48,85,plan['intent'],19)
    label(48,127,'PLAN     /     NORTH ↑',16,'#ffcf55',750)
    label(774,127,'ELEVATION     /     LOOKING NORTH',16,'#ffcf55',750)
    for i in range(-5,6):
        a=round(383+62.5*i)
        b=round(447+62.5*i)
        line(a,140,a,761)
        line(70,b,696,b)
        line(round(1107+61.5*i),213,round(1107+61.5*i),638)
    for i in [-1000,-500,0,500,1000,1500]:
        y=round(464-i*.123)
        line(796,y,1416,y)
        label(729,y+6,f'{i:+}',14)
    for project in (top,side):
        for j,(a,b) in enumerate(plan['routes']):
            line(*project(nodes[a]['at']),*project(nodes[b]['at']),
                 '#839ec8' if j<12 else '#4b5c79',2 if j<12 else 1,'stroke-dasharray="6 5"')
        if project==side:
            for s in nodes:
                lo,hi=[pads[k]['at'] for k in (s['levels'][0],s['levels'][-1])]
                line(*side(lo),*side(hi),'#4e617f',6)
        for a,b,_ in plan['bridges']:
            line(*project(a),*project(b),'#748aa0',1)
        for color in colors:
            path=[]
            for deck in pads:
                x,y=project(deck['at'])
                if hue(deck['at'][1])!=color: continue
                w,h,d=deck['size']
                dx,dy=round(w/16),round(d/16) if project==top else 1
                path.append(f'M{x-dx} {y-dy}h{2*dx}v{2*dy}h{-2*dx}z')
            lines.append(f'<path d="{"".join(path)}" fill="{color}" opacity=".72"/>')
        if project==top:
            lines.append('<circle cx="383" cy="447" r="35" fill="#122035" stroke="#fff" stroke-dasharray="4 4"/>')
            label(361,452,'CORE',15,'white',800)
        for i,s in enumerate(nodes):
            x,y=project(s['at'])
            color=hue(s['at'][1])
            lines.append(f'<circle cx="{x}" cy="{y}" r="15" fill="#0b121e" stroke="{color}" stroke-width="2"/>')
            label(x-9,y+5,f'{i+1:02}',15,'white',750)
        if project==top:
            # The dotted halo is an area reference, not a gameplay boundary.
            x,y=project(nodes[plan['rotation']['sector']]['at'])
            lines.append(f'<circle cx="{x}" cy="{y}" r="41" fill="none" stroke="#ff875e" stroke-width="2.8" stroke-dasharray="6 3"/>')
    for j,t in enumerate(['Below −500 m','−500 to 300 m','300 to 1,050 m','Above 1,050 m']):
        label(752+j*174,688,t,17,colors[j],700)
    label(754,737,f"{len(nodes)} districts     /     {len(pads)} landings     /     {len(plan['bridges'])} bridges",23,'white',700)
    label(754,776,'Numbers mark main concourses. Dashed lines suggest flight routes.')
    identifier=plan['rotation']['sector']+1
    lengths=' / '.join(str(d) for d in plan['rotation']['metres'])
    label(754,806,f'Hill study · District {identifier:02} · A → B → C → A   {lengths} m',17,'#ff9362')
    line(70,802,195,802,'white',4)
    label(212,808,'1 km    ·    Grid squares are 500 m wide')
    lines.append('</g></svg>')
    (EVIDENCE/'plans'/(slug+'.svg')).write_text('\n'.join(lines),encoding='utf8')


if __name__=='__main__':
    (EVIDENCE/'plans').mkdir(exist_ok=True)
    for slug in SITES:
        plan=design(slug)
        draw_plan(slug,plan)
        decks=plan['decks']
        print(slug,len(decks),len(plan['bridges']),len(plan['blocks']),len(plan['omit']))
        (MAPS/slug/'flight.json').write_text(json.dumps(plan,separators=(',',':')).replace('},{','},\n{')+'\n')
