"""Fit the Ink suits and the rest skeleton together in the source's cm space.

The base generator builds each piece at landmarks of a common 181 cm figure.
These sections resolve to absolute sizes only once, when multiplied by unit.
The head, the hand internals and the six hinged blades stay rigid.
"""
from math import cos, sin, exp, radians
from mathutils import Vector as V

# Change in crown height relative to the previous head, in pattern centimetres.
LIFT={'hacker':-4.6,'rogue':0.,'operator':7.}
# Ankle, knee, hip, waist, rib cage, shoulder, base of neck. The knees and
# pelvis do not travel in proportion to the head. Preserve boot sole height.
LEVELS={
    'hacker':  (9,52.6,95.1,103,119,140.5,143.4),
    'rogue':   (9,55.0,98.5,106,121,144.3,148),
    'operator':(9,51.0,94,102.5,120.5,150.9,155),
}
# Rib and abdominal sections: original height, breadth and depth factors,
# sagittal offset (+ towards the pack). Blend back to the existing collar.
TRUNK={
    'hacker':[(89,1,.97,0),(98,1.01,.98,.5),(109,.89,.9,.35),
              (116,.813,.84,.05),(124,.855,.893,-.15),(133,.943,1.015,-.6),
              (140,.935,.95,-.45),(146,.91,.945,0),(152,1,1,0)],
    'rogue':[(89,.925,.93,0),(103,.924,.945,.25),(113,.88,.895,0),
             (121,.94,.968,-.35),(130,1.052,1.02,-.7),(138,1.118,1.078,-.74),
             (145,1.096,1.03,-.24),(151,1,1,0)],
    'operator':[(89,1.22,1.18,.4),(99,1.19,1.21,.8),(109,1.156,1.183,.35),
                (120,1.207,1.213,-.05),(128,1.285,1.225,-.58),
                (139,1.315,1.25,-.88),(145,1.285,1.206,-.58),
                (150,1.16,1.115,-.08),(154,1,1,0)]
}
# Left and right leg centres and sagittal shaping. The same profile is applied
# to trousers, greaves and straps. Each row specifies z, half stance, width,
# depth, forward shift of both knees and opposite fore/aft foot placement.
LEG={
    'hacker':[(0,12.8,.886,.95,0,2.2),(15,12.8,.886,.95,0,2.2),
              (26,12.1,.83,.86,0,1.8),(34,11.8,.777,.831,-.23,1.6),
              (42,11.6,.806,.887,-.24,1.3),(52,11.3,.812,.876,-.7,1.1),
              (62,11.1,.82,.91,-.41,.65),(75,10.85,.874,.93,.04,.32),
              (85,10.4,.943,.96,.18,.08),(94,10.1,1,.98,.46,0)],
    'rogue':[(0,18.6,.95,1,0,4.6),(16,18.6,.95,1,0,4.6),
             (27,17.3,.83,.91,0,4.3),(37,16.5,.885,.972,.62,3.7),
             (43,16,.904,.969,.05,3.25),(53,15.1,.881,.915,-1.3,2.7),
             (60,14.25,.936,.953,-1.05,2.2),(71,12.6,.976,1.018,-.37,1.15),
             (82,11.1,.961,.977,-.24,.45),(94,9.4,.925,.937,0,0)],
    'operator':[(0,22.8,1.227,1.105,0,.95),(14,22.8,1.227,1.105,0,.95),
                (24,22.1,1.178,1.14,0,.85),(39,20.8,1.272,1.207,.53,.78),
                (53,19,1.19,1.13,-1.34,.66),(61,18.1,1.197,1.24,-.63,.48),
                (74,16.5,1.239,1.25,.05,.35),(86,14.25,1.23,1.19,.27,.1),
                (94,12.7,1.2,1.196,.39,0)]
}
# Shoulder travel, lengths and radial envelopes from deltoid to wrist.
ARM={
    'hacker':(-1.39,.985,.972,[(0,.85),(.35,.802),(.75,.847),(1,.875),(1.33,.82),(1.7,.867),(2,.93)]),
    'rogue': (1.94,1.055,1.044,[(0,1.09),(.33,1.04),(.66,.935),(1,.98),(1.3,1.04),(1.7,.94),(2,1.)]),
    'operator':(6.15,1.149,1.112,[(0,1.23),(.44,1.32),(.75,1.265),(1,1.156),(1.36,1.195),(1.69,1.17),(2,1.087)])
}


def smooth(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)


def sample(rows,z):
    # Monotone interpolation, with flat tangents at local extrema. Avoid
    # pinched rings at the knees and at the transition to the collar.
    if z<=rows[0][0]:return rows[0][1:]
    if z>=rows[-1][0]:return rows[-1][1:]
    for j,(a,b) in enumerate(zip(rows,rows[1:])):
        if z>b[0]:continue
        l=rows[max(j-1,0)]
        r=rows[min(j+2,len(rows)-1)]
        span=b[0]-a[0]
        t=(z-a[0])/span
        out=[]
        for i in range(1,len(a)):
            d=b[i]-a[i]
            left=0 if (a[i]-l[i])*d<=0 else (b[i]-l[i])*span/(b[0]-l[0])
            right=0 if (r[i]-b[i])*d<=0 else (r[i]-a[i])*span/(r[0]-a[0])
            out.append(a[i]+smooth(t)*d+t*(1-t)*((1-t)*left-t*right))
        return out


def fit(g):
    pilot=g['pilot']
    R,H,O=g['R'],g['H'],g['O']
    unit=g['unit']
    lift=LIFT[pilot]
    levels=list(zip([9,53,96,104,120,144.31,148],LEVELS[pilot]))
    # Interpolate the difference so that constant offsets preserve local lengths.
    heights=[(z,h-z) for z,h in levels]
    def height(z):
        return z+sample(heights,z)[0]

    def trunk(p):
        x,y,z=p
        w,d,shift=sample(TRUNK[pilot],z)
        # Sculpt the chest over the ribs with a subtle central break. The
        # breastplate and buckles keep their own flat contours.
        if not O and y<-6:
            bulge=exp(-((abs(x)-8.5)/6.8)**2-((z-134)/7.5)**2)
            shift-=(1.63 if H else .86)*bulge*smooth((-y-6)/7)
        return V((x*w,-2+(y+2)*d+shift,height(z)))

    def leg(p):
        x,y,z=p
        if z>=94:return trunk(p)
        s=1 if x>=0 else -1
        centre,w,d,a,b=sample(LEG[pilot],z)
        xc=17.0-(max(z,9)-9)*2.5/44 if z<53 else 14.5-(z-53)*4.5/43
        yc=-4+abs(max(9,z)-53)*.056
        lateral=(abs(x)-xc)*w
        depth=(y-yc)*d
        # Move the calf mass back and the outer quad forwards. The fronts
        # of the knee shells follow the same joint as the cloth behind them.
        ankle=exp(-((z-31)/6)**2)
        calf=exp(-((z-40)/7)**2)
        quad=exp(-((z-69)/10)**2)
        depth+=calf*smooth(depth/7)*(1.4 if R else .92)
        depth-=quad*smooth(-depth/8)*(.98+.42*lateral/10)
        lateral*=1-.044*ankle+.043*quad*smooth(lateral/6)
        # Toe-out pivots at the ankle, including the foot joint.
        angle=radians(11 if O else (6 if R else 3))*(1-smooth((z-10)/21))
        px=centre+lateral*cos(angle)-depth*sin(angle)
        py=yc+a+s*b+depth*cos(angle)+lateral*sin(angle)
        q=V((s*px,py,height(z)))
        # Close the inseam progressively. Vertices shared by both halves of
        # the pelvis stay on the midline rather than inheriting a foot offset.
        return q.lerp(trunk(p),smooth((z-81)/13)) if z>81 else q

    def coat(p):
        # The fitted upper panels fall away into separate, swept coat tails.
        x,y,z=p
        swing=smooth((100-z)/68)
        return V((x*(1+.118*swing),y+6.6*swing,height(z)-3.2*swing)).lerp(
            trunk(p),smooth((z-92)/17))

    bones=g['bones']
    original=bones.copy()
    shoulder_shift,up,low,radii=ARM[pilot]
    arms={}
    for sign,side in g['sidepairs']:
        root,elbow,_=original['upperarm'+side]
        wrist=original['forearm'+side][1]
        a=elbow-root
        b=wrist-elbow
        target=V((root.x+sign*shoulder_shift,root.y,height(root.z)))
        arms[side]=(root,elbow,wrist,a,b,target,target+up*a,target+up*a+low*b)

    def arm(p,side,hand=False):
        root,elbow,wrist,a,b,shoulder,bend,end=arms[side]
        # Work along the segment, using anatomical distance to the joint
        # instead of world height. Preserve each finger as a rigid chain.
        second=hand or (p-elbow).dot(a.normalized()+b.normalized())>0
        origin,axis,base,length=(elbow,b,bend,low) if second else (root,a,shoulder,up)
        t=(p-origin).dot(axis)/axis.length_squared
        if second and t>=1:return end+(p-wrist)
        r=sample(radii,t+int(second))[0]
        if second:r+=(1-r)*smooth((t-.82)/.18)
        radial=p-origin-axis*t
        return base+axis*(t*length)+radial*r

    # Keep all the pivots and blades together. The mounting block meets
    # the back of the ribs, while the tips keep their original lengths.
    pack_delta=V((0,2.6 if O else (-.45 if H else .15),height(142)-142))
    coin_shift=trunk(V((9,-17,111)))-V((9,-17,111))
    # Keep rigid details on their mount. A flexible deformation through the
    # thigh can otherwise put a band behind part of its own armour plate.
    shield_parts={'Thigh shield','Warning band','Hazard seam','Mount','Latch'}
    rack_parts={'Vial','Seal','Vial base','Vial lip','Vial sheen','Sample pocket','Pocket piping'}
    for ob,tag in g['parts']:
        if tag in ('Face','Hair'):continue
        side='.L' if ob.data.vertices[0].co.x>0 else '.R'
        coin=tag=='Belt' and 'coin' in ob.vertex_groups
        name=ob.name.split('.')[0]
        z0=ob.data.vertices[0].co.z/unit
        stud=name in ('Rivet','Recess')
        shield=O and tag=='Legs' and (name in shield_parts or (stud and 90<z0<94))
        rack=H and tag=='Belt' and (name in rack_parts or (stud and 96<z0<99))
        for v in ob.data.vertices:
            p=v.co/unit
            if tag=='Pack':q=p+pack_delta
            elif shield:
                q=leg(p)
                # All face details share the plate's pitched front plane.
                q.y=-20.15+.072*(q.z-73)+1.18*(p.y+15)+(.31 if p.x>0 else -.31)
            elif rack:q=p+V((-.8 if p.x>0 else .8,.4,-.94))
            elif tag=='Legs':q=leg(p)
            elif tag=='Coat tails':q=coat(p)
            elif tag in ('Sleeves','Gloves'):
                q=arm(p,side,tag=='Gloves')
                if O and tag=='Sleeves':q.z-=1.24*smooth((p.z-132)/18)
            elif coin:q=p+coin_shift
            elif tag in ('Torso','Belt'):q=trunk(p)
            else:raise ValueError(f'Unfitted garment {tag}')
            v.co=q*unit
        ob.data.update()

    for name,(start,end,parent) in original.items():
        side=name[-2:]
        key=name.split('.')[0]
        if key=='head':a,b=start+V((0,0,lift)),end+V((0,0,lift))
        elif key.startswith('wing'):a,b=start+pack_delta,end+pack_delta
        elif key=='coin':a,b=start+coin_shift,end+coin_shift
        elif key in ('thigh','shin','foot'):a,b=leg(start),leg(end)
        elif key=='coat':a,b=coat(start),coat(end)
        elif side in arms:
            _,_,wrist,_,_,root,elbow,hand=arms[side]
            if key=='clavicle':a,b=trunk(start),root
            elif key=='upperarm':a,b=root,elbow
            elif key=='forearm':a,b=elbow,hand
            else:a,b=hand+(start-wrist),hand+(end-wrist)
        else:a,b=trunk(start),trunk(end)
        bones[name]=(a,b,parent)
