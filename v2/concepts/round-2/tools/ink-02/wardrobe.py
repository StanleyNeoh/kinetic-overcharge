"""Costume tailoring and linework for the three pilots, before skinning and joining."""
from math import pi, sin, cos, atan2, exp
from mathutils import Vector as V
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[2]/'characters'
atlases = root/'trio'/'ink-materials'

def clamp(x):
    return max(0., min(1., x))

def surface(title, path, normal=None, strength=.15, metallic=.0, glow=.09, rough=.70):
    m=bpy.data.materials.new(title)
    nodes=m.node_tree.nodes
    connect=m.node_tree.links.new
    bs=nodes['Principled BSDF']
    bs.inputs['Metallic'].default_value=metallic
    bs.inputs['Roughness'].default_value=rough
    bs.inputs['Specular IOR Level'].default_value=.2
    def image(file,x,y):
        tex=nodes.new('ShaderNodeTexImage')
        im=bpy.data.images.load(str(file), check_existing=True)
        if not im.packed_file:im.pack()
        tex.image=im
        tex.location=(x,y)
        return tex
    tex=image(path,-550,370)
    connect(tex.outputs[0],bs.inputs['Base Color'])
    connect(tex.outputs[0],bs.inputs['Emission Color'])
    bs.inputs['Emission Strength'].default_value=glow
    if normal:
        texture=image(normal,-810,-70)
        texture.image.colorspace_settings.name='Non-Color'
        norm=nodes.new('ShaderNodeNormalMap')
        norm.inputs['Strength'].default_value=strength
        norm.location=(-430,-80)
        connect(texture.outputs[0],norm.inputs['Color'])
        connect(norm.outputs[0],bs.inputs['Normal'])
    return m

def materials(g):
    g['woven']=surface('Brushwork | cloth',atlases/'cloth.png',root.parents[1]/'round-1'/'characters'/'rogue'/'materials'/'denim_fabric_04_nor_gl_1k.jpg',.14)
    g['plates']=surface('Brushwork | ceramic and steel',atlases/'gear.png',atlases/'metal_plate_02_nor_gl_1k.jpg',.18,.23,.10,.46)
    g['hide']=surface('Brushwork | leather',atlases/'gear.png',atlases/'fabric_leather_01_nor_gl_1k.jpg',.22,rough=.63)
    if g['R']:
        g['scarlet']=surface('Brushwork | vermilion',root/'rogue'/'ink-02'/'twill.png',glow=.10)
        g['scarlet'].node_tree.nodes['Image Texture'].interpolation='Linear'
    for key,c,metal,rough in [('steel','c4aa91',.6,.39),('gold','ffb233',.5,.39),('graph','302834',.22,.67),
            ('strap','312131',.05,.76),('leather','653927',0,.67),('black','181320',.04,.73),
            ('skin','f7b67c' if g['R'] else ('d68960' if g['O'] else 'ffd5ac'),0,.84)]:
        g[key]=g['material']('Ink | '+key,c,metal,rough)
    g['edge']=g['material']('Lining | oxblood','561e25',0,.8)
    g['pale']=g['material']('Thread | wheat','ffe5b5',.11,.68)
    g['dark']=g['material']('Ink | folded shadow','160f1a',0,.92)

def tailor(g):
    R,H,O=g['R'],g['H'],g['O']
    unit=g['unit']
    if O:warning=g['material']('Satin warning paint','ffb612',.02,.76)
    old=list(g['parts'])
    g['parts'].clear()
    omit={'Flight collar','Collar seam','Piping','Collar tip','Seat belt','Strap clip','Webbing',
          'Diagonal harness','Harness welt','Harness slide','Tongue','Ident','Inset','Lanyard',
          'Shirt seam','Shirt collar','Button','Stitch','Lapel','Shoulder yoke'}
    if O:
        for sign,side in g['sidepairs']:
            origin=g['bones']['wrist'+side][0]
            for key,(a,b,parent) in list(g['bones'].items()):
                if key.endswith(side) and key.startswith(('metacarpal','wrist','finger')):
                    g['bones'][key]=(origin+(a-origin)*1.35,origin+(b-origin)*1.35,parent)
    for ob,tag in old:
        name=ob.name.split('.')[0]
        md=ob.data
        if O and name=='Diagonal stripe':md.materials[0]=warning
        if O and name=='Warning field':md.materials[0]=g['material']('Satin charcoal','322b36',.02,.86)
        center=sum((v.co for v in md.vertices),V())/(len(md.vertices)*unit)
        s=1 if center.x>0 else -1
        if ((tag in ('Face','Hair') and name!='Face and neck') or name in ('Laces','Lace ring','Eyelet','Knuckle') or
            (H and (tag=='Coat tails' or name in ('Seat pocket','Fold'))) or
            (H and tag=='Torso' and name in ('Collar tip','Lapel','Shoulder yoke','Seat belt','Placket','Strap clip','Webbing')) or
            (R and tag=='Torso' and name in omit.union({'Placket'})) or
            (R and tag=='Sleeves' and name in ('Squadron badge','Cuff seam','Bicep strap','Rank','Bars','Fastener')) or
            (R and tag=='Legs' and ((s==1 and name in ('Patella guard','Notch','Ridge','Knee wrap','Pad liner'))
             or (s==1 and 46<center.z<58 and name in ('Recess','Rivet')) or
             (s==1 and name in ('Thigh pocket','Thigh flap','Stowage','Gusset','Pocket trim')) or
             (s==1 and 68<center.z<76 and name in ('Recess','Rivet'))))):
            bpy.data.objects.remove(ob,do_unlink=True)
            continue
        g['parts'].append((ob,tag))
        if O and name in ('Actuator','Decal'):
            for v in md.vertices:
                v.co.x+=unit*s*(2.35 if name=='Decal' else 1.91)
        if O and name in ('Pack','Flap','Latch','Lock') and tag=='Belt':
            for v in md.vertices:
                v.co+=unit*V((s*1.22,-2.76,0))
                v.co.z+=(v.co.z-center.z*unit)*.18
        if O and name=='Abdominal pad':
            md.materials[0]=g['graph']
            for v in md.vertices:
                v.co.z+=unit*(abs(v.co.x/unit)-9)*.107
        if O and name=='Vambrace':
            for v in md.vertices:
                x,y,z=v.co/unit
                v.co.y+=min(1.2,max(0,-y-11)*.38)*unit
        if name=='Sole lug':
            for v in md.vertices:
                x,y,z=v.co/unit
                v.co.x+=unit*(abs(x)-18)*s*(-.10)
                v.co.z+=unit*max(0,-y-14)**2*.036
                v.co.y+=unit*max(0,-y-12)*.10
        if name=='Outsole':
            md.materials[0]=g['graph']
            for v in md.vertices:
                v.co.z=unit*(2.11+(v.co.z/unit-1)*.85)
                v.co.x*=.989
                v.co.z+=unit*max(0,-v.co.y/unit-13)**2*.018
        if name=='Bumper tread':
            for v in md.vertices:
                v.co.y-=unit*.52
                v.co.z-=unit*1.1
        if name in ('Heel brace','Tongue','Welt','Boot','Toe bumper','Bumper tread','Sole lug','Outsole') and not O:
            for v in md.vertices:
                x,y,z=v.co/unit
                t=max(0,-y-4)
                v.co.x+=s*unit*t*.155
                v.co.y+=unit*(abs(x)-18)*.128
        if name=='Flight trousers':
            for v in md.vertices:
                x,y,z=v.co/unit
                k=1 if x>0 else -1
                xc=14.5-(z-53)*(.103 if z>=53 else .05682)
                yc=-4+abs(z-53)*.056
                theta=atan2(abs(x)-xc,yc-y)
                free=(1-clamp((z-67)/9))*clamp((z-24)/6)
                t=z+.9*sin(theta*3+k)
                bunch=free*(.12+.08*cos(2.7*theta+z*.88)+.065*sin(4*theta-z*.45))
                if R:
                    bunch+=.088*exp(-((z-73+3.1*sin(theta+k))/2.6)**2)
                    bunch-=.070*exp(-((z-76+3.2*sin(theta+k))/1.5)**2)
                if H:bunch*=.58
                if O:bunch*=.38
                if k==-1 or not R:bunch*=1-.81*exp(-((z-53)/7)**2)
                if R and k==1:bunch+=.09*exp(-((z-69)/6)**2)
                if R and k<0:bunch+=.07*exp(-((z-71)/4.5)**2)
                v.co=V((x+(x-k*xc)*bunch,y+(y-yc)*bunch,z+free*1.9*sin(2*theta+.63*t+k)))*unit
        if R and name=='Thigh strap':
            for v in md.vertices:
                x,y,z=v.co/unit
                v.co.z+=unit*(abs(x)-14)*(.085 if z>82 else -.12)*s
        if name in ('Inseam','Fly','Pocket welt'):
            for v in md.vertices:v.co.y-=unit*.25
        if name=='Thigh strap' and R:
            for v in md.vertices:
                v.co.z+=(v.co.z-center.z*unit)*.23
        if name in ('Thigh strap','Waist belt','Knee wrap'):
            for v in md.vertices:
                v.co.y*=1.022
        if tag=='Pack':
            for v in md.vertices:
                a=ob.vertex_groups[v.groups[0].group].name
                if a.startswith('wing'):
                    p0=g['bones'][a][0]
                    dv=v.co/unit-p0
                    v.co+=V((dv.x*.09,0,dv.z*(.23 if R else .13)))*unit
        if H and name in ('Vial','Seal'):
            for v in md.vertices:
                v.co.y-=unit*(3.3 if abs(center.x)<19 else 2.1)
                v.co.z+=unit*1.8
            if name=='Seal' and 103<center.z<105:md.materials[0]=g['yellow']
        if H and name=='Vial':
            md.materials[0]=g['material']('Reagent','119fae' if abs(center.x)<19 else 'c1433a',.06,.27)
            lens=md.materials[0].node_tree.nodes['Principled BSDF']
            lens.inputs['Emission Color'].default_value=lens.inputs['Base Color'].default_value
            lens.inputs['Emission Strength'].default_value=.18
        if H and name in ('Folded sleeve','Turned lining','Upper sleeve'):
            for v in md.vertices:
                x,y,z=v.co/unit
                xc=18.2+(144.31-z)*.36
                v.co.x-=unit*(x-s*xc)*.08
                v.co.y-=unit*y*.08
        if H and name in ('Boot','Toe bumper','Bumper tread','Welt','Outsole','Sole lug','Heel brace','Boot upper','Boot rim','Hinge','Socket') and center.z<31:
            for v in md.vertices:v.co.x-=(v.co.x-s*unit*17)*.11
        if H and (name in ('Thigh flap','Stowage','Gusset','Thigh pocket','Pocket trim') or (tag=='Legs' and name in ('Rivet','Recess') and 68<center.z<77)):
            for v in md.vertices:
                x,y,z=v.co/unit
                v.co.x-=unit*s*4.9
        if name=='Bolero':
            for v in md.vertices:
                x,y,z=v.co/unit
                if y<0 and z>146:
                    v.co.x+=s*unit*max(0,8.9-abs(x))*clamp((z-146)/3)
        if name=='Underlayer' and R:
            for v in md.vertices:
                x,y,z=v.co/unit
                if z>144:
                    v.co.z-=unit*(max(0,1-abs(x)*.09)*clamp((z-144)/5)*4.3*clamp(-y*.15))
        if name=='Turned lining':
            for v in md.vertices:
                x,y,z=v.co/unit
                tilt=sin(atan2(x-s*30,-y)*3+s)*1.14
                v.co.z+=unit*(tilt+.14*(x-s*30))
        if name in ('Folded sleeve','Turned lining','Upper sleeve') and not O:
            for v in md.vertices:
                x,y,z=v.co/unit
                t=clamp((142-z)/20)
                q=atan2(abs(x)-(20+(144-z)*.35),-y-1)
                d=1.17*sin(3*q+.68*z)*t
                v.co+=V((s*d*sin(q),-d*cos(q),1.14*t*cos(2*q+.42*z)))*unit
        if name=='Glove and fingers':
            if O:
                elbow,wrist,_=g['bones']['forearm'+('.L' if s>0 else '.R')]
                axis=(wrist-elbow).normalized()
                for v in md.vertices:
                    delta=v.co/unit-wrist
                    factor=clamp((delta.dot(axis)+4.4)/5.83)
                    v.co+=unit*.35*factor*delta
            # Plump the fingertip pads around their own segment axes.
            for vertex in md.vertices:
                key=ob.vertex_groups[max(vertex.groups,key=lambda group:group.weight).group].name
                if key.startswith('finger') and '-3' in key:
                    start,stop,_=g['bones'][key]
                    delta=vertex.co/unit-start
                    axis=(stop-start).normalized()
                    t=delta.dot(axis)/(stop-start).length
                    vertex.co+=unit*(.075-.22*clamp(t-.45))*(delta-axis*delta.dot(axis))
            elbow=g['bones']['forearm'+('.L' if s>0 else '.R')][0]
            wrist=g['bones']['forearm'+('.L' if s>0 else '.R')][1]
            axis=wrist-elbow
            for v in md.vertices:
                p=v.co/unit
                t=(p-elbow).dot(axis)/axis.length_squared
                if 0<t<.87:
                    radial=p-elbow-axis*t
                    v.co+=unit*radial*(.29*exp(-((t-.37)/.22)**2)-.043*exp(-((t-.77)/.16)**2))
        if name in ('Ridge','Patella guard','Greave'):
            for v in md.vertices:
                x,y,z=v.co/unit
                v.co.y-=unit*.77*exp(-((abs(x)-14.5)/5.4)**2)
        if R and name=='Toe bumper':
            for v in md.vertices:
                v.co.z=unit*(5.37+1.11*(v.co.z/unit-5.5))
                v.co.y+=unit*.59
        md.update()

def details(g):
    tube,link,box,plate,disk=[g[k] for k in ['tube','link','box','plate','disk']]
    R,H,O=g['R'],g['H'],g['O']
    dark,thread,brass,steel,strap,leather=[g[m] for m in ['dark','pale','gold','steel','strap','leather']]
    def bind(tag,bone):
        g.update(category=tag,bind=bone)
    def band(title,points,width,ma=strap,thick=.16):
        tube(title,points,width*.5,ma,8,thick,0,(0,-1,0))
    if R:
        bind('Torso','chest')
        # Open throat and a curved, double-sided standing collar.
        for s,_ in g['sidepairs']:
            panel=[]
            for j,t in enumerate([0,.115,.42,.77,.975,1]):
                row=[]
                for i in range(26):
                    a=(.64+.36*t)+(pi+.017-(.64+.36*t))*i/25
                    flare=t**1.3
                    x=s*(10+6.4*flare)*sin(a)
                    y=-2.8-(10.7+2.3*flare)*cos(a)
                    z=147+13.26*t+.85*cos(a)+1.14*cos(a*3)*t
                    row.append((x,y,z))
                panel.append(row)
            g['rings']('Storm collar',[r+[(x*.927,y*.95,z) for x,y,z in reversed(r)] for r in panel],g['shell'],True,0)
            tube('Collar piping',panel[-1],.21,dark)
            tube('Scarlet welt',[(x*1.012,y*1.013,z-.74) for x,y,z in panel[-1]],.13,thread)
            plate('Open lapel',[(s*4,-13.1,147),(s*10,-11.6,154),(s*14.5,-12.6,150),
                    (s*8.6,-17.62,135.8)],(0,1.1,.12),g['edge'],.15)
            tube('Lapel edge',[(s*10,-11.9,154),(s*14.5,-12.85,150),(s*8.6,-17.78,135.8)],.23,thread)
            disk('Snap',(s*10.62,-15.33,144.9),.54,.58,brass)
            band('Shirt binding',[(s*7.65,-12.01,150),(s*5.31,-14.63,147.06),(s*2.85,-15.92,145.12),(0,-16.2,144.38)],1.58,dark,.56)
            tube('Neckline stitch',[(s*7.65,-12.41,150),(s*5.31,-15,146.86),(s*2.85,-16.42,144.92),(0,-16.65,144.1)],.17,thread)
            # Padded webbing follows the shoulder back to the rig.
            path=[(s*x,y,z) for x,y,z in [(11.4,10,146),(13,4,151.85),(13,-3,152.7),(14,-10,149.5),
                 (14.3,-14,144),(14,-15.1,139.62),(13,-15.71,133),(12,-14.11,124),(11,-13.52,118.4),(10,-14.2,113)]]
            band('Shoulder belt',path,3.93)
            for i in (-1,1):
                tube('Binding',[(x+i*1.77,y-.18,z) for x,y,z in path[3:]],.127,dark)
            box('Shoulder slide',(s*14.02,-15.21,141.8),(5,1.69,5.87),steel,.32,(0,s*6,0))
            box('Weave',(s*14.02,-16.14,141.8),(3.72,.38,4.27),strap,.11,(0,s*6,0))
            box('Lever',(s*14.02,-16.51,141.8),(4.43,.56,.65),brass,.12,(0,s*6,0))
            for z in (125.4,122.4):
                disk('Rivet',(s*(11.91+.17*(z-124)),-14.93,z),.31,.28,brass)
            link('Zipper teeth',(s*7.35,-14.82,119),(s*8.48,-16.98,134),.32,.34,brass,.05)
            link('Zipper backing',(s*7.65,-14.55,119),(s*8.83,-16.77,134),.59,.51,dark,.08)
        # Asymmetric cross-body closure and the pilot's brass coin.
        band('Chest strap',[(-14,-16.4,144),(-9,-18,139),(0,-18.12,131),(7,-17.3,124),(12,-14.94,115)],4.48)
        for t in (-1,1):
            tube('Saddle stitch',[(-13+t*1.2,-16.72,143+t*1.2),(-9+t*1.2,-18.37,139+t*1.2),
                 (0+t*1.2,-18.48,131+t*1.2),(7+t*1.2,-17.68,124+t*1.2),(12+t*1.2,-15.16,115+t*1.2)],.09,thread)
        box('Clasp',(.24,-18.61,131),(6.04,1.15,5.32),steel,.23,(0,45,0))
        box('Lock',(.24,-19.3,131),(4.32,.58,3.82),dark,.12,(0,45,0))
        disk('Key',(.24,-19.68,131),1.29,.54,g['shell'],n=8)
        disk('Token',(.24,-20,131),.68,.31,brass,n=6)
        link('Cross buckle',(-10.72,-17.49,120.5),(9,-16.83,125.5),2.32,1,strap)
        box('Slide',(-4,-17.91,122.1),(3.45,.9,3.64),brass,.27,(0,-14,0))
        box('Slide inner',(-4,-18.46,122.1),(2.52,.43,2.43),strap,.12,(0,-14,0))
        for s,_ in g['sidepairs']:
            tube('Necklace',[(s*6.3,-10,148.2),(s*5,-13.1,147.4),(s*4.15,-15.88,145.46),(s*3.2,-16.91,144.5),(1,-16.98,139)],.109,brass)
        disk('Coin',(1,-17.12,139),1.5,.63,brass,n=24)
        disk('Medallion',(1,-17.48,139),1.04,.23,dark)
        disk('Medallion insert',(1,-17.65,139),.62,.24,brass,n=6)
        # The Ricochet Coin parks on the belt and moves to its own pose key.
        origin=V((9,-17,111))
        g['bone']('coin',origin,origin+V((0,0,4)),'pelvis')
        bind('Belt','coin')
        disk('Milled rim',origin,2.59,.51,brass,n=48)
        for sign in (-1,1):
            disk('Coin recess',origin+V((0,sign*.266,0)),2.19,.087,g['edge'],n=48)
            disk('Face stamp',origin+V((0,sign*.336,0)),2.03,.12,brass,n=48)
            disk('Flight mark',origin+V((0,sign*.419,0)),1.53,.12,dark,n=6)
            for k in [-1,1]:
                link('Wing stamp',origin+V((0,sign*.52,.64)),origin+V((k*.92,sign*.52,-.38)),.36,.23,brass,.04)
        for j in range(24):
            a=j*pi/12
            tube('Reed',[origin+V((2.56*cos(a),t,2.56*sin(a))) for t in [-.2,.2]],.054,g['edge'],5)
        bind('Legs','thigh.L')
        box('Utility holster',(21.4,-9.58,77),(9,8,20),strap,.84,(0,-11,18))
        box('Hip flap',(21,-13.4,81),(9,1.42,9),leather,.52,(0,-11,18))
        box('Tab',(21,-14.3,78),(2.16,.74,8),g['edge'],.21,(0,-11,18))
        disk('Press stud',(21,-15,77),.7,.45,brass)
        bind('Legs','shin.L')
        g['loft']('Calf web',[(15.1,-3.56,z,w,w*1.1) for z,w in [(38,10.4),(39,11.52),(42,11.7),(43,10.7)]],strap,.86,36,.015,1)
        box('Calf clasp',(19,-14.54,40.87),(4,2,4),steel,.51,(0,5,31))
    if O:
        bind('Torso','chest')
        g['loft']('Throat guard',[(0,-2.1,z,w,w*.95) for z,w in [(146,14),(149,12.42),(152,11),(155,9.9),(157,9.85)]],g['graph'],.78,36,0,1)
        box('Neck lock',(0,-12.41,153.25),(9.2,2.43,6.55),dark,.64)
        box('Release bar',(0,-13.72,154.1),(8.71,.77,1.96),g['yellow'],.27)
        box('Release catch',(0,-13.66,152.4),(3.21,.84,2.1),steel,.27)
        for s,side in g['sidepairs']:
            bind('Torso','chest')
            tube('Shoulder rail',[(s*12,-11,150),(s*16,-13,147),(s*19.81,-14,139),(s*19,-14,134)],1.23,strap,8)
            box('Rail clip',(s*18.73,-15.45,141),(3.82,1.43,4.15),steel,.39,(0,-s*13,0))
            box('Rail latch',(s*18.8,-16.25,141),(2.26,.59,2.93),dark,.21,(0,-s*13,0))
            bind('Sleeves','upperarm'+side)
            plate('Clavicle shield',[(s*x,y,z) for x,y,z in [(16,-12,151),(25,-13,156),(31,-11,154),
                (32,-11,151),(23,-14,148),(18,-14,146)]],(0,2.31,.06),g['ceramic'],.42)
            link('Segment seam',(s*19,-14.1,146.45),(s*30,-12.76,151),.64,.82,dark,.21)
            disk('Cap bolt',(s*25,-13.31,152.71),.61,.9,steel)
            bind('Sleeves','forearm'+side)
            start,end,_=g['bones']['forearm'+side]
            axis=(end-start).normalized()
            for t,rad in ((.32,10.14),(.60,8.71)):
                tube('Elbow shell',[start.lerp(end,t)+axis*z for z in (-3.91,-2.24,1.55,3.72)],
                        [rad*.95,rad,rad*.975,rad*.89],g['ceramic'],8,.98)
                tube('Elbow channel',[start.lerp(end,t)+axis*z for z in (1.36,2.24)],rad*.987,dark,8,.98)
            bind('Legs','thigh'+side)
            for z in [69,72]:
                link('Hazard seam',(s*8.27,-15.95,z),(s*18.51,-15.47,z+4.61),.54,.63,g['graph'])
            bind('Legs','shin'+side)
            for z in [22,39]:
                box('Retainer',(s*16,-11.2,z),(10.45,1.08,1.2),g['graph'],.26,(0,s*6,0))
    if H:
        bind('Torso','chest')
        g['loft']('Throat guard',[(0,-2.1,z,w,w*.97) for z,w in [(147,10.44),(149.5,10.12),(152,8.65),(154,8.4)]],strap,.87,32,0,1)
        box('Collar tab',(0,-10.31,153.85),(3.75,1.2,5.28),brass,.28)
        box('Collar lock',(0,-11,154.3),(1.91,.4,2.66),dark,.13)
        disk('Calibration diode',(0,-11.3,154.7),.44,.29,g['teal'])
        for s,side in g['sidepairs']:
            points=[(s*x,y,z) for x,y,z in [(12,6,147),(12,-2,151.8),(13,-9,150),(14,-13,144),(13.7,-14.9,132),(11.6,-14.3,124),(10.5,-15.3,113)]]
            band('Shoulder belt',points,3.59,strap,.37)
            for j in [-1,1]:
                tube('Gold stitch',[(x+j*1.48,y-.48,z) for x,y,z in points[2:]],.084,brass)
            box('Shoulder slide',(s*13.74,-15.71,135),(4.8,1.45,4.75),steel,.32,(0,s*6,0))
            box('Weave',(s*13.74,-16.47,135),(3.41,.44,3.29),dark,.11,(0,s*6,0))
            box('Lever',(s*13.74,-16.78,135),(3.91,.46,.66),brass,.16,(0,s*6,0))
            pts=[(s*3.45,-12.82,148),(s*7,-10.61,155),(s*15.42,-7.41,158.5),
                 (s*11,-13.5,148.6),(s*13.5,-15,146.23),(s*6.35,-17.58,132.3)]
            plate('Lab lapel',pts,(0,1.13,.12),g['shell'],.18)
            tube('Lapel outline',[(x,y-.14,z) for x,y,z in pts+[pts[0]]],.165,dark)
            disk('Enamel pin',(s*8.3,-15.89,144),.61,.73,brass)
            tube('Button seam',[(s*6.36,-16.03,134),(s*6.21,-15.13,125),(s*6.9,-14.4,114)],.192,dark)
            for j in range(3):
                disk('Button',(s*7.49,-16.2+j*.32,131-j*5.15),.46,.4,brass)
        bind('Belt','waist')
        band('Sample strap',[(-17,-11,108),(-11,-16,105),(1,-17.8,102),(11,-15.9,101),(17,-13,101)],3.95,strap,.3)
        for x in (-6,1,8):
            z=102-.19*(x-1)
            box('Clasp frame',(x,-18,z),(3.8,1.08,4.87),steel,.33,(0,10,0))
            box('Clasp inset',(x,-18.62,z),(2.78,.46,3.51),dark,.18,(0,10,0))
        for s,side in g['sidepairs']:
            bind('Coat tails','coat'+side)
            panels=[]
            for h in (0,.04,.19,.39,.62,.82,.96,.997,1):
                edge=[]
                for j in range(33):
                    q=j/32
                    a=.66+(pi-.711)*q
                    r=21.3+14*h+2.85*sin(pi*h)+2.07*sin(a*7+.9*h)*h
                    hem=36+9*cos(q*pi)+3.41*sin(q*4*pi)+s*2
                    x=s*r*sin(a)
                    y=-2-(17.6+4*h)*cos(a)+h*h*(11.4+3*s)-h*1.73*cos(7*a+1.5*h)
                    edge.append((x,y,109+(hem-109)*h))
                panels.append(edge)
            g['rings']('Split tails',[r+[(x*.977,y*.986,z+.07) for x,y,z in reversed(r)] for r in panels],g['shell'],True,1)
            for j in (0,29,32):
                tube('Face binding',[row[j] for row in panels[:-1]],.32,dark,8,1,1)
            tube('Coat facing',[(row[1][0]*1.01,row[1][1]-.42,row[1][2]) for row in panels],.59,g['yellow'],8,1,1)
            bind('Belt','waist')
            for j in range(2):
                x,y=s*(17.8+j*3.29),-12.3+j*1.2
                tube('Vial base',[(x,y,99.3),(x,y,101.55)],1.71,dark,16)
                tube('Vial lip',[(x,y,109.76),(x,y,110.36)],1.82,dark,16)
                tube('Vial sheen',[(x-.48,y-1.56,106),(x-.48,y-1.56,109)],.093,thread,6)
    crease=g['material']('Crease','b06347')
    for s,side in g['sidepairs']:
        if not O:
            bind('Legs','shin'+side)
            for i in range(5):
                z=11.36+i*2.95
                for k in (-1,1):
                    tube('Boot cord',[(s*17+k*4,-11.34,z),(s*17,-11.8,z+1.53),
                        (s*17-k*4,-11.34,z+2.95)],.284,g['shell'] if R else brass,6)
                for k in (-1,1):
                    disk('Eyelet ring',(s*17+k*4,-11.07,z),.58,.53,steel)
            for k in (-1,1):
                band('Ankle brace',[(s*17+k*6,-7,24),(s*17+k*6.3,-8.2,16),(s*17+k*5.5,-13,8.32)],1.08,leather)
        bind('Gloves','wrist'+side)
        origin=g['bones']['wrist'+side][0]
        axis=(g['bones']['finger3-1'+side][0]-origin).normalized()
        tube('Wrist gusset',[origin-axis*1.8,origin+axis,origin+axis*3.3],[3.32,3.49,3.27],strap,18,.84,1)
        tube('Glove welt',[origin+axis*1.82,origin+axis*2.46],3.63,brass if H else leather,16,.82,0)
        if O:
            from mathutils import Matrix
            across=(g['bones']['finger5-1'+side][0]-g['bones']['finger2-1'+side][0]).normalized()
            palm=across.cross(axis).normalized()
            if palm.x*s>0:palm=-palm
            cross=axis.cross(palm).normalized()
            mat=Matrix((cross,axis,palm)).transposed()
            for a,l,w,h in [(-2.76,8.3,3.22,5.57),(1.61,8.56,4.29,5.21),(-.43,11.66,7.44,1.7)]:
                center=origin+cross*a+axis*l+palm*3.14
                box('Palm cushion',center,(w,h,1.04),g['graph'],.47,matrix=mat)
                box('Grip',center+palm*.57,(w*.77,h*.68,.46),steel,.16,matrix=mat)
            box('Backplate',origin+axis*8.65-palm*2.22,(8.14,6.29,1.69),g['ceramic'],.83,matrix=mat)
            for d in (-1,1):
                box('Backplate seam',origin+axis*8.74-palm*3.1+cross*d*1.35,(1.28,5.2,.5),dark,.19,matrix=mat)
            tube('Glove seal',[origin+axis*2,origin+axis*3.5,origin+axis*5.3],[4.47,4.96,4.18],g['graph'],14,.88,1)
            tube('Pressure seal',[origin+axis*3.31,origin+axis*4],5.04,g['yellow'],14,.86)
        for digit in range(1,6):
            for segment in (1,2):
                key='finger%d-%d%s'%(digit,segment,side)
                _,tip,_=g['bones'][key]
                a,b,_=g['bones'][key]
                bind('Gloves',key)
                if segment==1:
                    if digit==1 and R:
                        # Flared leather thumb opening covers the web into the palm.
                        tube('Thumb gusset',[a.lerp(b,t) for t in [.21,.46,.74,.91,1]],
                            [1.59,1.64,1.42,1.29,1.21],strap,16,.92,1)
                        tube('Thumb seam',[a.lerp(b,t) for t in [.84,.92]],1.33,leather,16,.94)
                    if digit>=2:
                        # Articulated knuckle covers share the proximal finger's axis.
                        width=(1.32 if O else 1)*(1.22-(digit-2)*.061)
                        tube('Knuckle',[a.lerp(b,t) for t in [-.15,.02,.28,.45]],
                             [width*.78,width*1.1,width,width*.81],g['ceramic'] if O else (brass if H else leather),10,.96,1)
                    tube('Glove binding',[a.lerp(tip,.77),a.lerp(tip,.86)],1.00 if digit<3 else .86,
                        dark if R else brass,12)
                if O and segment==1 and digit>1:
                    width=1.72-(digit-2)*.063
                    tube('Guard cap',[a.lerp(b,t) for t in [.24,.39,.8,.97]],
                         [width*.9,width,width*.98,width*.81],g['ceramic'],8,.96,0)
                    tube('Actuator seal',[a.lerp(b,t) for t in [.73,.81]],width*1.036,g['yellow'],10)
                if O and segment==2:
                    gauge=1.7-(digit-1)*.061
                    tube('Phalanx plate',[a.lerp(b,t) for t in [.02,.16,.70,.83]],
                        [gauge*.89,gauge,gauge*.96,gauge*.82],g['ceramic'],8,1,0)
                    tube('Grip pad',[a.lerp(b,t) for t in [.73,.96]],gauge*.99,dark,8)
                    key='finger%d-3%s'%(digit,side)
                    c,d,_=g['bones'][key]
                    bind('Gloves',key)
                    tube('Contact',[c.lerp(d,t) for t in [.08,.23,.55,.61]],
                         [gauge*.78,gauge*.92,gauge*.91,gauge*.79],g['yellow'],10,.94)
                if R and segment==2 and digit==1:
                    tube('Thumb guard',[a.lerp(b,t) for t in [-.48,-.18,.12,.35,.48]],
                         [1.92,1.98,1.88,1.68,1.52],strap,16,1,1)
                    tube('Rolled hem',[a.lerp(b,t) for t in [.33,.41,.46]],1.71,leather,18,1,1)
                if R and segment==2 and digit!=1:
                    tube('Finger crease',[a.lerp(tip,.76),a.lerp(tip,.79)],.84 if digit<3 else .72,
                        crease,10)

def project(g):
    R,H,O=g['R'],g['H'],g['O']
    unit=g['unit']
    # All boxes and panels receive planar UVs in their own tangent frame.
    # Garments use cylindrical coordinates with the cut on the inner seam.
    for ob,tag in g['parts']:
        name=ob.name.split('.')[0]
        md=ob.data
        if not md.materials:continue
        if name=='Glove and fingers':
            for j,m in enumerate(md.materials):
                if m.name=='Complexion':md.materials[j]=g['skin']
                elif m.name=='Webbing':md.materials[j]=g['strap']
            grip=1 if ob.vertex_groups[0].name.endswith('.L') else -1
            side='.L' if grip==1 else '.R'
            wrist=g['bones']['wrist'+side][0]
            center=g['bones']['finger3-1'+side][0]
            transverse=(g['bones']['finger5-1'+side][0]-g['bones']['finger2-1'+side][0]).normalized()
            along=(center-wrist).normalized()
            layer=md.uv_layers.active or md.uv_layers.new()
            md.materials.append(g['hide'])
            for f in md.polygons:
                if md.materials[f.material_index]!=g['strap'] or O:continue
                f.material_index=len(md.materials)-1
                for j in f.loop_indices:
                    offset=md.vertices[md.loops[j].vertex_index].co/unit-wrist
                    u=.5+.096*offset.dot(transverse)
                    v=(offset.dot(along)-1)/10
                    layer.data[j].uv=(.62+.23*clamp(u),.209+.1*clamp(v))
            continue
        m=md.materials[0]
        if m.name in ('Fasteners','Gunmetal','Ink','Gasket','Distressed leather','Webbing','Brass','Complexion'):
            m=g[{'Fasteners':'steel','Gunmetal':'graph','Ink':'dark','Gasket':'black',
                 'Distressed leather':'leather','Webbing':'strap','Brass':'gold','Complexion':'skin'}[m.name]]
            md.materials[0]=m
        kind=None
        if m==g['suit']:kind='cocoa' if R else 'violet'
        if m==g['sand']:kind='oat'
        if m==g['shell']:kind='red' if R else ('white' if H else 'violet')
        if m in (g['ceramic'],g['light']):kind='ivory'
        if m==g['graph']:kind='metal'
        if m==g['strap']:kind='tape'
        if m==g['leather']:kind='hide'
        if name in ('Seat pocket','Thigh pocket','Stowage','Gusset','Hip flap','Pack','Boot upper','Boot'):
            kind='hide' if not H else 'metal'
        if H and name=='Lab lapel':kind='white'
        if name=='Turned lining':kind='red' if R else 'white'
        if name in ('Laces','Boot cord','Flash','Snap','Hinge','Bumper tread','Inset','Zip pull','Shirt binding'): continue
        if not kind:continue
        pts=[v.co/unit for v in md.vertices]
        lo=V(tuple(min(p[i] for p in pts) for i in range(3)))
        hi=V(tuple(max(p[i] for p in pts) for i in range(3)))
        dims=hi-lo
        ctr=(lo+hi)*.5
        if max(dims)<3.41:continue
        uv=md.uv_layers.active
        if not uv:uv=md.uv_layers.new()
        if kind in ('metal','ivory'):md.materials[0]=g['plates']
        elif kind in ('tape','hide'):md.materials[0]=g['hide']
        elif kind=='red':md.materials[0]=g['scarlet']
        else:md.materials[0]=g['woven']
        def ratio(val,idx):return (val-lo[idx])/max(.001,dims[idx])
        def atlas(u,v):
            x=clamp(u)*.976+.012
            y=clamp(v)*.976+.012
            if kind=='red':
                return .5+.499*x,y
            if kind=='tape':return .5+x*.5,.168+.163*y
            return (.5 if kind in ('violet','metal','white') else 0)+.5*x, (.5 if kind in ('ivory','metal','cocoa','violet') else 0)+.5*y
        for f in md.polygons:
            c=f.center/unit
            normal=f.normal
            k=max(range(3),key=lambda j:abs(normal[j]))
            ia,ib=[(1,2),(0,2),(0,1)][k]
            for i in f.loop_indices:
                p=pts[md.loops[i].vertex_index]
                x,y,z=p
                u,v=ratio(p[ia],ia),ratio(p[ib],ib)
                if name=='Flight trousers':
                    xc=14.5-(z-53)*(.103 if z>=53 else .05682)
                    a=atan2(abs(x)-xc,-4+abs(z-53)*.056-y)
                    u=.5+.495*sin(a)
                    if y>-3:u=1-u
                    # Continuous warp from ankle to hip. Each leg gets its own fold placement.
                    v=(z-18)/97
                    if c.x<0:
                        v=.94-.78*v+.065*sin(2*a)
                        u=.12+.86*u
                    else:
                        u=.02+.86*u
                        v+=.043*cos(a+z*.08)
                    if R:
                        v=.03+.94*clamp(.61+1.2*(v-.61))
                        calf=clamp((50-z)/11)
                        u=(1-calf)*u+calf*(.25+.48*u+.08*sin(1.4*a+z*.6))
                        v=(1-calf)*v+calf*(.46+(z-40)/57+.041*sin(3*a))
                elif name=='Split tails':
                    u=.13+.65*ratio(abs(x),0) if x>0 else .15+.69*ratio(x,0)
                    v=.17+.71*ratio(z,2)
                elif name in ('Underlayer','Bolero','Lab coat','Storm collar','Shoulder yoke','Split tails'):
                    u=ratio(x,0)
                    if name in ('Bolero','Lab coat'):u=clamp((abs(x)-5)/18)
                    v=ratio(z,2)
                elif name=='Turned lining' and R:
                    uv.data[i].uv=(.015+u*.47,.035+v*.18)
                    continue
                elif name in ('Upper sleeve','Folded sleeve'):
                    dx=abs(x)-20.12
                    h=144.31-z
                    a=atan2(.94*dx-.338*h,-y-1)-.62
                    a0=atan2(.94*(abs(c.x)-20.12)-.338*(144.31-c.z),-c.y-1)-.62
                    a=a0+(a-a0+pi)%(2*pi)-pi
                    along=(.94*h+.338*dx+6)/33
                    if R:
                        if c.z>134.2:
                            uv.data[i].uv=(.007+.48*clamp(.50+.51*a),.014+.97*clamp(1.03-along*1.62))
                        else:
                            uv.data[i].uv=(.022+.448*clamp(a/3+.5),max(.01,.405-(along-.47)*.63))
                        continue
                    u=.5+.48*sin(a)
                    v=ratio(z,2)
                elif name in ('Thigh strap','Waist belt','Knee wrap','Ankle','Rear webbing','Boot upper','Calf web','Boot rim'):
                    u,v=ratio(x,0),ratio(z,2)
                elif kind=='tape' and dims.z>dims.x*1.3:
                    u,v=v,u
                if name in ('Shoulder belt','Chest strap'):
                    u=ratio(z,2)
                    v=.5+.5*cos(2*pi*(md.loops[i].vertex_index%8)/8)
                if name=='Shoulder belt':u=.11+u*.42
                if name=='Ceramic shield':
                    key=ob.vertex_groups[0].name
                    b=g['bones'][key][0]
                    sign=1 if b.x>0 else -1
                    slot=int(key[4])
                    angle=([17,24,31] if R else ([9,11,15] if H else [5,9,16]))[slot]*pi/180
                    along=(p.x-b.x)*sign
                    u=.5+(along*cos(angle)+(p.z-b.z)*sin(angle))/(17 if O else 11 if R else 8)
                    v=(p.z-lo.z)/dims.z
                uv.data[i].uv=atlas(u,v)
        md.update()

def dress(g):
    materials(g)
    tailor(g)
    details(g)
    project(g)
    import physique
    physique.fit(g)

def portrait(g,rotate,point):
    from mathutils import Matrix
    from math import radians
    bones=g['bones']
    rot=g['rot']
    if g['H']:
        rotate('chest',rot((1,-3,5)))
        rotate('head',rot((-5,1,11)))
        rotate('foot.R',rot((0,0,-18)))
        rotate('foot.L',rot((0,0,9)))
        upper=point('upperarm.L',(7,-20,-9))
        lower=point('forearm.L',(-8,8,25))
        rotate('upperarm.L',upper)
        rotate('forearm.L',upper.inverted()@lower)
        along=(bones['finger3-1.L'][0]-bones['wrist.L'][0]).normalized()
        aim=along.rotation_difference(lower.inverted()@V((-.46,.28,.86))).to_matrix()
        rotate('wrist.L',aim@Matrix.Rotation(radians(31),3,along))
        rotate('finger1-1.L',Matrix.Rotation(radians(21),3,along))
        across=(bones['finger5-1.L'][0]-bones['finger2-1.L'][0]).normalized()
        curl=across if across.cross(along).x<0 else -across
        for digit in (3,4,5):
            for j,angle in enumerate([23,48,28]):
                rotate('finger%d-%d.L'%(digit,j+1),Matrix.Rotation(radians(angle*(digit-1)*.31),3,curl))
        return
    if g['O']:
        rotate('chest',rot((-3,-2,8)))
        rotate('head',rot((-8,1,16)))
        rotate('foot.R',rot((0,0,-18)))
        rotate('foot.L',rot((0,0,12)))
        for s,side in g['sidepairs']:
            # Bring both elbows in until the right knuckles meet the left cuff.
            a=point('upperarm'+side,(4.88 if s<0 else 6.62,-18,-16))
            b=point('forearm'+side,(25,-7,9) if s<0 else (-11,-10,23))
            rotate('upperarm'+side,a)
            rotate('forearm'+side,a.inverted()@b)
            along=(bones['finger3-1'+side][0]-bones['wrist'+side][0]).normalized()
            across=(bones['finger5-1'+side][0]-bones['finger2-1'+side][0]).normalized()
            curl=across if across.cross(along).x*s<0 else -across
            axis=V((.37,-.09,.94)) if s>0 else V((.77,-.41,.40))
            aim=along.rotation_difference(b.inverted()@axis).to_matrix()
            rotate('wrist'+side,aim@Matrix.Rotation(radians((63 if s>0 else 33)*s),3,along))
            rotate('finger1-1'+side,Matrix.Rotation(radians(-22 if s>0 else 73),3,along))
            if s<0:
                for j in (2,3):rotate('finger1-%d'%j+side,Matrix.Rotation(radians(41),3,along.cross(across).normalized()))
            for digit in range(2,6):
                amount=([.24,.29,.36,.45] if s==1 else [1.10,1.13,1.13,1.06])[digit-2]
                for j,angle in enumerate([59,76,48]):
                    rotate('finger%d-%d%s'%(digit,j+1,side),Matrix.Rotation(radians(angle*amount*(.34 if j==0 and s>0 else 1)),3,curl) @ Matrix.Rotation(radians((digit-3.4)*8 if j==0 and s>0 else 0),3,along.cross(across)))
        return
    coin=bpy.data.objects['Rogue'].pose.bones['coin']
    coin.location=coin.bone.matrix_local.to_3x3().inverted()@V((24,-9,64))*g['unit']
    rotate('coin',rot((44,18,26)))
    for frame in (0,24):coin.keyframe_insert(data_path='location',frame=frame)
    rotate('chest',rot((-4,-3,7)))
    rotate('head',rot((-5,2,25)))
    rotate('thigh.R',rot((3,4,0)))
    rotate('shin.R',rot((-4,0,0)))
    rotate('foot.R',rot((1,-4,-16)))
    rotate('foot.L',rot((0,0,12)))
    for s,side in g['sidepairs']:
        up=point('upperarm'+side,(s*13,-4,-23) if s<0 else (16,-5,-22))
        low=point('forearm'+side,(s*5,-8,-23) if s<0 else (7,-22,17))
        rotate('upperarm'+side,up)
        rotate('forearm'+side,up.inverted()@low)
        along=(bones['finger3-1'+side][0]-bones['wrist'+side][0]).normalized()
        across=(bones['finger5-1'+side][0]-bones['finger2-1'+side][0]).normalized()
        curl=across if across.cross(along).x*s<0 else -across
        if s<0:rotate('wrist'+side,Matrix.Rotation(radians(-20),3,along))
        else:
            aim=along.rotation_difference(low.inverted()@V((-.17,.01,.99))).to_matrix()
            rotate('wrist'+side,aim@Matrix.Rotation(radians(-7),3,along))
        if s>0:
            rotate('finger1-1'+side,Matrix.Rotation(radians(1),3,along))
        for digit in range(2,6):
            factor=([.11,.70,.82,.98] if s>0 else [.20,.26,.36,.46])[digit-2]
            for j,angle in enumerate([51,79,52]):
                rotate('finger%d-%d%s'%(digit,j+1,side),Matrix.Rotation(radians(angle*factor),3,curl) @ Matrix.Rotation(radians((digit-3.4)*5 if j==0 else 0),3,along.cross(across)))
