"""Sculpted anime face in local landmark space. No face image or projected eye marks."""
from math import sin, cos, pi, exp, sqrt
import bpy
import facial_rig
from mathutils import Vector
from bisect import bisect_right


def value(points,y):
    i=min(len(points)-2,max(0,bisect_right([p[0] for p in points],y)-1))
    a,b=points[i:i+2]
    t=max(0,min(1,(y-a[0])/(b[0]-a[0])))
    result=[]
    for k in range(1,len(a)):
        l=points[max(0,i-1)]
        r=points[min(len(points)-1,i+2)]
        d=(b[k]-l[k])/(b[0]-l[0])*(b[0]-a[0])
        e=(r[k]-a[k])/(r[0]-a[0])*(b[0]-a[0])
        result.append(a[k]+(b[k]-a[k])*t*t*(3-2*t)+t*(1-t)*(d*(1-t)-e*t))
    return result


def make(g,patch,pos,paint,profile):
    # Positive d is anterior. y increases from the crown toward the chin.
    R,H,O=g['R'],g['H'],g['O']
    eye_x=81 if R else 77 if H else 78
    pivot=1227 if R else 1226
    # Set the optical axis slightly temple-ward, wrapping the outside of the
    # almond around the lateral orbit. Preserve the projected iris landmark.
    axis_x=70 if R else (68 if O else eye_x)
    radius=57 if R else (56 if O else 52)
    facial_rig.controls(g['rig'],pos,axis_x,pivot)
    def color(name,code,glow=.18):
        return paint('Portrait | '+name,pigment=g['rgb'](code)[:3],glow=glow)
    skin=color('warm skin','ffc28f' if R else ('ffd0a0' if H else 'e9a46d'),.235)
    shade=color('warm occlusion','c97652' if R else ('ca805a' if H else '915045'))
    fold=color('warm fold','874134' if R else ('a04632' if H else '69382e'))
    liner=color('lash','1c1017')
    brow=color('brow','30161a' if R else ('211625' if H else '2e2228'))
    mouth=color('mouth','441d22')
    tooth=color('sclera','fff6de',.32)
    white=color('catchlight','fffdec',.75)
    iris=color('iris','df7516' if R else ('00b69d' if H else '994627'),.28)
    glint=color('iris light','ffc440' if R else ('75fce5' if H else 'de8a52'),.52)
    iris_top=color('iris shadow','913415' if R else ('0a706f' if H else '61272a'))
    under=color('lid shadow','ceb9b3')
    def shell(label,rows,mat,reverse=False):
        ob=patch('Portrait | '+label,[[(pos(x,d,y),(0,0)) for x,d,y in row] for row in rows],mat,flip=reverse)
        facial_rig.deform(ob,label,rows)
        if mat==skin:
            # Animate the broad planes of the cheek independently of small changes
            # in topology at the eye sockets. Keep the relief around nose and lips.
            normals=[]
            for row in rows:
                for x,d,y in row:
                    q=x/max(1,value(profile,y)[0])
                    temple=max(0,abs(q)-.78)*2
                    chin=max(0,(y-545)/72)
                    bridge=exp(-((y-448)/44)**2-(x/16)**2)
                    nx=q*(.59+temple)+x*.068*bridge
                    nz=(394-y)*.0011-.62*chin*chin+.43*bridge*(451-y)/19
                    if R or H:
                        malar=exp(-((abs(x)-104)/41)**2-((y-425)/37)**2)
                        nz+=.15*malar*(425-y)/26
                    else:
                        malar=exp(-((abs(x)-104)/38)**2-((y-422)/29)**2)
                        nz+=.24*malar*(420-y)/21
                    nz+=.13*exp(-((y-341)/19)**2)
                    normal=Vector((nx,-1+.42*temple,nz)).normalized()
                    normals.append(normal)
            ob.data.normals_split_custom_set_from_vertices(normals)
        return ob
    # Mesh grid shares orbital rims with the curved eye opening.
    eye_y=375
    # Column, upper rim, lower rim and line weights in the front drawing.
    # The inner bevel, straight brow-side edge and rising outside corner are
    # shared between the skin aperture, eye white and both ribbons of ink.
    rogue_rim=[
        (39,384,384,.42,.06), (52,373,386,3.05,.38),
        (64,369,387,3.47,.61), (90,365,389.2,3.62,.85),
        (101,363.7,388,3.48,1.06), (109,363,384,3.36,1.47),
        (116,363.3,377,3.15,2.12), (125,365,365,2.07,2.1)]
    # Operator has a low, nearly level upper lid and a clipped outer bevel.
    # Hacker has a longer diagonal from the tear duct to the upper lash line.
    operator_rim=[
        (36,382,382,.29,.08),(46,374,386,2.95,.53),
        (60,369,387.6,3.46,.74),(83,366,388.2,3.54,.91),
        (99,365.7,388.8,3.33,1.15),(106,366,384,3.24,1.71),
        (113,366.7,375,3.09,2.4),(118,367.5,367.5,2.67,2.51)]
    hacker_rim=[
        (34,385,385,.29,.03),(45,375,387,2.87,.21),
        (64,367,389.4,4.71,.57),(86,361,390.4,5.65,1.07),
        (100,359.8,388.8,5.93,1.98),(110,360.2,381.4,5.96,2.41),
        (117,360.9,371.3,5.53,2.87),(122,361.6,361.6,4.43,3.4)]
    outline=rogue_rim if R else hacker_rim if H else operator_rim
    inner,outer=outline[0][0],outline[-1][0]
    def rim(x):
        x=max(inner,min(outer,abs(x)))
        for a,b in zip(outline,outline[1:]):
            if x<=b[0]:
                t=(x-a[0])/(b[0]-a[0])
                return tuple(u+(v-u)*t for u,v in zip(a[1:],b[1:]))
    def lids(x):
        return rim(x)[:2]

    def ball(x,y):
        return pivot+sqrt(max(1,radius**2-(abs(x)-axis_x)**2-(y-eye_y)**2))
    def point(x,y):
        w,base,front,nose,_,_,_=value(profile,y)
        q=min(1.,abs(x)/w)
        d=base+(front-base)*max(0,1-q*q)**(.254+.246*min(1,max(0,(319-y)/105)))
        # Narrow nose bridge, alar wings, a rounded cheek and a recessed socket.
        d+=nose*exp(-(x/(15+5*exp(-((y-453)/24)**2)))**2)
        d+=10*exp(-((abs(x)-17)/9)**2-((y-471)/8)**2)
        if R:
            # Spread the high cheek over a longer arc into the jaw. Keep the
            # hollow shallow enough that the far cheek stays convex in a turn.
            d+=8*exp(-((abs(x)-103)/34)**2-((y-425)/34)**2)
            d-=5*exp(-((abs(x)-95)/34)**2-((y-475)/39)**2)
            d-=17*exp(-((abs(x)-94)/47)**2-((y-510)/51)**2)
        elif H:
            # Carry the narrowing jaw into the plane just beneath the visor.
            d+=5*exp(-((abs(x)-98)/35)**2-((y-425)/34)**2)
            d-=4*exp(-((abs(x)-95)/34)**2-((y-475)/40)**2)
            d-=10*exp(-((abs(x)-80)/35)**2-((y-510)/39)**2)
        else:
            d+=8*exp(-((abs(x)-103)/29)**2-((y-421)/25)**2)
            d-=3*exp(-((abs(x)-95)/29)**2-((y-475)/36)**2)
            d-=12*exp(-((abs(x)-80)/29)**2-((y-510)/32)**2)
        d-=14*exp(-((abs(x)-68)/50)**2-((y-eye_y)/26)**2)
        d+=8*exp(-((abs(x)-65)/59)**2-((y-338)/14)**2)
        d-=4*exp(-((abs(x)-61)/22)**2-((y-513)/14)**2)
        # Forehead, temples and zygoma flow into the orbital rim. The mouth
        # sits on a curved muzzle with an inset crease and a separate chin pad.
        d-=9*exp(-((abs(x)-140)/17)**2-((y-339)/60)**2)
        if O:
            d-=8*exp(-((abs(x)-127)/16)**2-((y-298)/26)**2)
            d-=4*exp(-((abs(x)-128)/12)**2-((y-366)/13)**2)
        d+=5*exp(-(x/33)**2-((y-365)/28)**2)
        d+=4*exp(-(x/40)**2-((y-526)/9)**2)
        d-=3*exp(-(x/42)**2-((y-541)/13)**2)
        d+=(2 if O else 6)*exp(-(x/43)**2-((y-578)/22)**2)
        if not R and q>.99999:return base
        return d
    def surf(x,y):
        a,b=lids(x)
        dy=max(a-y,y-b,0)
        dx=max(inner-abs(x),abs(x)-outer,0)
        t=min(1,sqrt((dx/(20 if R else 13))**2+(dy/19)**2))
        l=t*t*(3-2*t)
        depth=(1-l)*(ball(x,y)+1.6)+l*point(x,y)
        if R and 48<abs(x)<115 and abs(y-eye_y)<43:
            # The straight lid sits lower over the iris. Give the moving cap
            # room under the skin at both extremes of the side glance.
            edge=min(1,(abs(x)-48)/10,(115-abs(x))/9,(43-abs(y-eye_y))/12)
            depth+=edge*edge*(3-2*edge)*max(0,ball(x,y)+2.8-depth)
        if O and 30<abs(x)<123 and abs(y-eye_y)<50:
            # Preserve clearance over the entire rotating iris inside the socket.
            clearance=ball(x,y)+3.35
            depth=max(depth,clearance)
        return depth
    left=[i*inner/10 for i in range(10)]
    mid=[inner+(outer-inner)*j/32 for j in range(33)]
    right=[outer+(154-outer)*sin(pi*j/24) for j in range(1,13)]
    # Bands converge at each canthus. The cheek and upper lid leave a real aperture.
    half=left+mid+right
    xs=[-x for x in half[:0:-1]]+half
    for upper in [True,False]:
        rows=[]
        for v in ([104,106,108,112,117,121,130,137,145,158,169,181,195,210,222,230,244,260,280,300,315,326,335,345,354,361,367,370,373,375] if upper else
                  [375,377,381,388,397,407,418,428,436,444,451,457,463,469,474,479,485,492,499,
                   505,509,513,517,521,525,529,534,538,546,556,567,578,587,596,602,607,611,613]):
            row=[]
            for x0 in xs:
                top,bottom=lids(x0)
                dy=(top if upper else bottom)-eye_y
                y=v+dy*max(0,1-abs(v-eye_y)/42)
                x=x0*value(profile,y)[0]/154
                row.append((x,surf(x,y),y))
            rows.append(row)
        face=shell('brow to chin' if upper else 'cheeks and jaw',rows,skin)
        if O and not upper:
            # Bevel the chin with a shaded lower plane. The upper boundary
            # follows a row of the same skin mesh, even in the jaw pose.
            face.data.materials.append(color('chin bevel','965334'))
            start=next(i for i,row in enumerate(rows) if row[0][2]>=596)
            for poly in face.data.polygons:
                if poly.index//(len(xs)-1)>=start:poly.material_index=1
    # Build a ribbon on a surface. Width and direction are authored along the stroke.
    def stroke(name,points,mat,distance=1.1,fn=surf):
        rows=[]
        for side in (-1.,-.5,0,.5,1.):
            row=[]
            for i,(x,y,r) in enumerate(points):
                a,b=points[max(0,i-1)],points[min(len(points)-1,i+1)]
                vx,vy=b[0]-a[0],b[1]-a[1]
                h=max(.0001,sqrt(vx*vx+vy*vy))
                u,v=x-side*r*vy/h,y+side*r*vx/h
                row.append((u,fn(u,v)+distance,v))
            rows.append(row)
        shell(name,rows,mat)
    def line(name,points,mat,s=1,dist=1.25):
        path=[]
        for a,b in zip(points,points[1:]):
            steps=max(1,int(abs(b[0]-a[0])*.35+abs(b[1]-a[1])*.35))
            for i in range(steps):
                x,y,r=[v+(w-v)*i/steps for v,w in zip(a,b)]
                path.append((s*x,y,r))
        x,y,r=points[-1]
        path.append((s*x,y,r))
        stroke(name,path,mat,dist)
    for s in [-1,1]:
        def eye_patch(name,xc,cy,rx,ry,ma,lift):
            # Full iris caps rotate behind the lid aperture on a shared sphere.
            if R:
                cy-=.91
                rx*=1.015
                ry*=.94
            if O:
                rx*=.92
                ry*=.93
                cy+=.69
            if H:
                # Keep a sliver of sclera beneath the iris in a neutral gaze.
                rx*=1.14
                ry*=1.08
                cy-=2.8
            cols=[]
            for j in range(41):
                a=(j/40-.5)*pi*.999
                x=xc+rx*sin(a)
                lo=cy-ry*cos(a)
                hi=cy+ry*cos(a)
                if hi<=lo:continue
                cols.append([(s*x,ball(x,y)+lift,y) for y in
                             [lo+(hi-lo)*i/8 for i in range(9)]])
            if cols:shell(name,list(zip(*cols)),ma,s<0)
        white_rows=[]
        for i in range(13):
            row=[]
            for x in mid:
                a,b=lids(x)
                y=a+(b-a)*i/12
                row.append((s*x,ball(x,y),y))
            white_rows.append(row)
        shell('sclera',white_rows,tooth,s<0)
        shell('lash shadow',[[(x,d+.31,y) for x,d,y in row] for row in white_rows[:4]],under,s<0)
        ix=eye_x
        eye_patch('limbus',ix,371.7,16.44,17.42,liner,.48)
        eye_patch('amber',ix,371.9,14.45,15.38,iris,.76)
        eye_patch('iris crown',ix,367.5,13,9,iris_top,1)
        eye_patch('pupil',ix,371.7,5.1 if R else 6.12,6.6 if R else 8.32,liner,1.2)
        eye_patch('iris crescent',ix,382,7.46,2.22,glint,1.3)
        eye_patch('spark',ix-s*7.5,373.1 if R else 370,3.13,3.01,white,1.58)
        eye_patch('fleck',ix+s*9,378,1.26,1.26,white,1.58)
        contour=[(s*x,*rim(x)) for x in mid]
        stroke('upper eyelid',[(x,a-(1.3 if H else .55),u) for x,a,b,u,l in contour],liner,2.24)
        stroke('lower eyelid',[(x,b+.32,l) for x,a,b,u,l in contour],liner,2.25)
        if R:
            line('inner orbit',[(23,377,.06),(31,371,1.1),(33,367,.24)],fold,s,2.3)
            line('nasal fold',[(19,383,.01),(24,389,1.2),(25,393,.16)],shade,s,1.9)
        if O:
            line('outer lash',[(101,365.1,2.04),(116,366,3.42),(123,366,2.27),(132,363,.03)],liner,s,3.17)
        elif R:
            # Span the last column of the eye and first of the temple.
            # Sampling the sphere beyond the eye would sink the ink into skin.
            def outer_edge(x,y):
                t=max(0,min(1,(abs(x)-outer)/(right[0]-outer)))
                return max(surf(x,y),(1-t)*surf(outer,y)+t*surf(right[0],y)) if 0<t<1 else surf(x,y)
            tail=[(103,362,2.15),(115,362.4,2.9),(119,363,3.16),(123,364,3.15),
                  (125,364,3.06),(127,364,2.4),(129,363.6,1.85),(136,362,.04)]
            stroke('outer lash',[(s*x,y,r) for x,y,r in tail],liner,3.3,outer_edge)
            line('upper flick',[(97,361,.05),(111,360,1.4),(123,358,.03)],liner,s,2.55)
        else:line('outer lash',[(107,359,3.4),(122,360,3.75),(131,357,.06)],liner,s,3.5)
        line('brow ridge',[(20,367,.09),(38,354,3),(73,341,4),(92,337,3),(120,340,0)],shade,s,1.78)
        if H:
            line('eyebrow',[(22,364,.3),(35,356,4.8),(57,348,7.2),(91,333,5.4),(108,332,3.7),(127,335,.01)],brow,s,3.8)
            for i in range(3):
                line('eyelashes',[(95+7*i,360,2.9),(115+8*i,357-i*3,.1)],liner,s,3.3)
            line('liner',[(80,359,.01),(110,358,4.56),(122,357,4.42),(138,351,.02)],liner,s,3.45)
            for i in range(5):
                x=90+5*i
                y=lids(x)[1]
                line('lash tip',[(x,y+.86,1.38),(x+3.3+i*.63,y+7.7-i*.32,.05)],liner,s,3.97)
        elif O:
            line('eyebrow',[(9,373,.5),(23,369,11.31),(42,356,12.12),(95,328,10.87),(123,324,7.81),(139,329,.1)],liner,s,6.4)
            line('taper',[(74,333,5),(97,307,.5)],liner,s,6.2)
            line('taper',[(94,323,7),(119,316,.12)],liner,s,5.6)
            line('orbit shade',[(25,370,1.21),(43,361,6.05),(80,346,7.62),(113,339,4.84),(131,341,.02)],fold,s,3.11)
            line('glabella',[(9,368,.02),(17,364,2.61),(34,372,.01)],shade,s,3.26)
            line('frown',[(10,366,.04),(17,346,2.22),(14,330,1.69),(4,309,.3)],fold,s,2.1)
            line('furrow',[(24,328,.5),(41,296,2),(77,272,.13)],fold,s,3)
            line('temple hollow',[(133,260,.02),(130,283,.8),(127,296,1.21),(128,310,.04)],fold,s,2.8)
            line('temple plane',[(130,273,.01),(125,294,1.9),(125,309,.02)],shade,s,2.35)
            line('brow crease',[(55,325,.01),(71,304,.61),(98,284,.04)],fold,s,2.4)
            line('brow crease',[(35,321,.01),(49,294,1.03),(58,283,.04)],shade,s,2.3)
            line('temple crease',[(116,368,.05),(124,359,1.14),(138,353,.13)],fold,s,2.9)
            line('temple crease',[(119,376,.01),(131,372,.91),(139,377,.03)],fold,s,2.65)
            line('crows feet',[(108,375,.14),(126,377,1.05),(136,382,.1)],fold,s,2.1)
            line('tear trough',[(41,385,.01),(63,402,1.21),(85,403,.15)],fold,s,2.61)
            line('eye bag',[(56,402,.01),(92,406,2.1),(124,391,.01)],shade,s,2.11)
            line('cheek cut',[(138,419,.1),(109,456,1.22),(98,495,.35)],fold,s,2.12)
            line('sneer',[(61,478,.05),(84,495,1.3),(89,528,.01)],shade,s,2.46)
        else:line('eyebrow',[(18,373,.2),(32,365,9.1),(56,353,11.65),(96,337,7.84),(112,335,4.8),(135,340,.18)],brow,s,3.65)

        if R:
            line('waterline',[(46,389,.04),(60,390.5,.7),(73,391,.04)],fold,s,1.7)
        elif O:line('waterline',[(44,390,.02),(63,392,.68),(94,393,.31),(102,392,.01)],shade,s,1.59)
        line('crease',[(44,367,0),(71,356,.96),(96,352,1.09),(119,351,.03)],fold,s,2.26)
        for i in range(3):
            if R:
                line('outer lid hatch',[(105+5*i,390-3*i,.78),(108+5*i,389-3*i,.15)],fold,s,1.95)
            else:line('cheek mark',[(82+6*i,397-2*i,.64),(87+6*i,399-2*i,.06)],shade,s,1.1)
        line('nostril',[(10,477,.11),(17,471,2.21 if O else 1.67),(23,472,.06)],mouth,s,6.1 if O else 1.93)
        line('cheek plane',[(104,416,.04),(109,422,.71),(114,425,.1)],shade,s,2)
        line('orbital hatch',[(33,387,.03),(42,393,1.01),(52,397,.1)],fold,s,1.92)
        if R:line('brow tail',[(24,373,.24),(42,362,3.01),(105,339,.01)],liner,s,3.72)
        # A projecting helix, recessed concha and a rolled lobe. The outer ear sits
        # behind the jaw in profile and has its own lit planes from the front.
        pinna=[(1095,381),(1081,364),(1066,354),(1040,347),(1020,348),
               (1007,360),(1000,379),(1000,402),(1005,419),(1016,435),
               (1031,448),(1058,469),(1073,474),(1085,468),(1090,452),(1088,436),
               (1096,419),(1104,402),(1095,381)]
        def ear_ring(r,h):
            row=[]
            for d,y in pinna:
                d=1056+(d-1056)*r
                y=404+(y-404)*r
                x=154+(1064-d)*.36-(y-398)*.16+h
                row.append((s*x,d,y+(16 if O else 0)))
            return row
        ear_rows=[]
        for r,h in [(.002,-24),(.88,-15),(1,3),(.91,11),(.78,13),(.7,11),(.43,7),(.25,8),(.001,9)]:
            row=[]
            for x,d,y in ear_ring(r,h):
                cx,cy=(1051,401) if R else ((1050,428) if H else (1010,375))
                u=cx+(d-1054)*(.89 if R else .79 if O else .72)
                v=cy+(y-(422 if O else 406))*(.94 if R else .86 if O else .79)
                # Keep the lobe above the painted stud. Hacker already has
                # a separate earring and her tapered jaw exposes this area.
                if H and v>450:v=450+(v-450)*.34
                row.append((pos(x,d,y),(u,v)))
            ear_rows.append(row)
        ear=patch('Portrait | helix',ear_rows,bpy.data.materials['Ink | expression'],flip=s>0)
        if O:
            ear.data.materials.append(skin)
            ear.data.materials.append(shade)
            for face in ear.data.polygons:
                band=face.index//(len(pinna)-1)
                if band<2:face.material_index=1
                elif band==2:face.material_index=2
    line('bridge',[(-4,400,.09),(-6,423,1.4),(-4,450,2.2),(0,459,.17)],shade,1,2.1)
    line('nose side',[(-6,427,.06),(-11,452,1.1),(-9,457,.2)],fold,1,2.44)
    line('nose cut',[(-17,472,.1),(-9,476,.7),(0,484,.19)],fold,1,1.8)
    line('nose light',[(1,418,.2),(2,441,1),(2,448,.1)],white,1,2.2)
    if H:
        lip=color('rouge','e98c7b')
        line('lower lip',[(-33,516,.05),(-17,523,6.4),(0,524,8.21),(21,521,4.2),(33,516,.06)],lip,1,2.58)
        line('upper lip',[(-36,516,.1),(-13,511,4.42),(0,513,3.65),(12,511,4.81),(36,516,.02)],fold,1,2.31)
        line('lip line',[(-39,517,.01),(-13,516,1.35),(0,517,2),(13,516,1.32),(39,517,.02)],mouth,1,3.56)
        line('gloss',[(-15,523,.02),(-3,524,1.46),(8,524,.02)],white,1,3.4)
        line('lip shadow',[(-15,539,.08),(-3,542,2.33),(18,538,.04)],shade,1,1.84)
        return
    if O:
        ochre=color('nose plane','b36c45')
        line('nose plane',[(-7,398,.02),(-10,431,4.7),(-13,450,6.6),(-19,465,8.1),(-14,472,.11)],ochre,1,1.67)
        line('nose underside',[(-31,464,.12),(-24,465,4.1),(-14,468,7.7),(0,473,10.5),(14,467,6.4),(24,465,3.1),(31,464,.08)],color('nose return','945839'),1,2.5)
        for s in [-1,1]:
            line('alar crease',[(7,472,.2),(14,465,2.3),(22,464,1.5),(27,462,.04)],liner,s,5.31)
            line('alar rim',[(17,455,.14),(25,459,1.2),(31,464,.16)],shade,s,3.92)
        line('nose base',[(-19,475,.07),(0,482,1.02),(19,474,.12)],mouth,1,4.03)
        line('underlip',[(-34,529,.05),(-19,528,4.1),(0,526,4.24),(15,527,3.9),(35,532,.06)],mouth,1,3.17)
        scar=color('scar','9c4633')
        for path in [[(-151,392,.46),(-138,410,4.63),(-133,414,3.21),(-120,437,6.7),(-114,449,5.8),(-103,463,3.6),(-96,476,2.11),(-87,501,.01)],
                     [(-145,518,.01),(-140,485,2.88),(-131,472,3.26),(-117,451,5.7),(-110,447,3.63),(-92,429,2.21),(-76,422,.01)]]:
            line('scar line',path,scar,1,4.2)
            line('healed edge',[(x+2,y-1,z*.27) for x,y,z in path],mouth,1,5.48)
        line('scar nick',[(-136,441,.1),(-118,452,2.67),(-101,455,.02)],scar,1,5.28)
        line('scar stitch',[(-122,465,.1),(-114,449,2.7),(-109,427,.02)],scar,1,5.6)
        line('mouth',[(-72,517,.04),(-68,511,2.81),(-47,502,1.64),(0,499,1.16),(47,501,1.87),
            (68,511,3.05),(72,516,.05)],mouth,1,3.6)
        line('lip shadow',[(-39,531,.07),(-25,528,4.64),(0,527,5.76),(26,528,4.49),(41,532,.03)],fold,1,2.37)
        line('chin',[(-23,576,.02),(-13,570,.78),(3,571,.06)],shade,1,1.56)
        return
    line('smile shadow',[(-49,511,0),(-41,515,2),(2,516,1),(32,514,1.14),(64,505,.83),(71,499,0)],shade,1,1.15)
    line('smile',[(-70,501,.19),(-68,506,1.77),(-63,510,1.07),(-51,513,.89),(-11,514,.48),(8,513,.67),(32,513,.91),
        (53,510,1.02),(69,502,2.18),(76,494,.1)],mouth,1,2.48)
    line('dimple',[(69,494,.02),(76,494,1.45),(79,498,.15)],fold,1,1.95)
    line('lip',[(-21,533,.1),(-7,536,3.34),(6,535,3.81),(18,533,.07)],shade,1,1.65)
    line('lip light',[(-10,526,.05),(2,525,.86),(10,525,.02)],white,1,1.5)
