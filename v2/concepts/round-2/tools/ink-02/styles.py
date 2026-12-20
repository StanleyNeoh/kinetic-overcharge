"""Profile-specific hair sweeps and Hacker's optics. Coordinates follow each turnaround."""
import portraits as p
from math import sin,cos,pi,sqrt
from portraits import patch,pos,paint,interp

def strip(label,rows,m,flip=False):
    patch('Hair | '+label,[[(pos(x,d,y),(u,v)) for x,d,y,u,v in row] for row in rows],m,flip=flip)

def swept(rows,center=354,back=False,scale=1,offset=0,cut=False):
    sections=[]
    for y,l,r,d in rows:
        section=[]
        for i in range(33):
            t=i/32
            u=l+(r-l)*t
            x=(u-center)*scale
            depth=d+(1 if not back else -1)*(min(24,(r-l)*.39)*sin(pi*t)-.0033*x*x)
            section.append((x,depth,y+offset,u,y))
        sections.append(section)
    strip('flow',sections,p.locks if cut else p.face,back)

def roundel(center,radii,material):
    rows=[]
    for j in range(13):
        a=(j/12-.5)*pi
        row=[]
        for k in range(25):
            b=k*pi/12
            x,d,y=center
            w,t,h=radii
            row.append((x+w*cos(a)*sin(b),d+t*cos(a)*cos(b),y+h*sin(a),0,0))
        rows.append(row)
    strip('hardware',rows,material)

def crown(g,shape):
    H=g['H']
    center=1819 if H else 1812
    back=[]
    for y,w,rear in [(114,24,983),(139,106,930),(190,133,857),(250,147,839),
              (335,175,839),(408,151,851),(467,144,866),(509,133,893),
              (549,115,912),(580,94,919),(610,35,939),(620,2,950)]:
        row=[]
        for j in range(-24,25):
            a=pi*j/50
            x=w*sin(a)*(1-.25*min(1,max(0,(y-330)/95)))
            t=max(0,min(1,(y-430)/180))
            row.append((x,rear+47*t+(1080-rear)*(1-cos(a))*(1-.56*t),y-64*t*(1-cos(a)),center+x*(.49 if y>404 else .61),
                        min(602,261+y*.51) if H else 50+.75*y))
        back.append(row)
    if H:strip('back',back,p.face,True)
    if not H:return operator(g)
    # Volume from the combed temples to the wrapped hair tie.
    for s in [-1,1]:
        sections=[]
        for y,l,r,w in [(99,1068,1103,39),(102,1006,1162,85),(113,954,1217,139),(128,881,1250,164),(158,832,1264,185),
                (190,806,1262,208),(245,789,1244,215),(287,782,1216,198),
                (310,852,1180,186),(344,821,1136,170),(367,815,1070,160),
                (404,822,1027,158),(444,833,1002,152),(465,849,996,143),(484,883,986,125),(518,924,971,96),(554,955,957,58)]:
            row=[]
            for j in range(29):
                t=j/28
                u=l+(r-l)*t
                x=w*(.25+.73*sin(pi*t)**.71)+t*26
                row.append((s*x,u+26,y+5-22*sin(pi*t)*max(0,1-(y-83)/110)+31*(1-t)**3*max(0,1-(y-120)/209)+t*t*19*min(1,max(0,(y-350)/110)),u+max(0,974-l)*(1-t)**1.71 if y<267 else l+(min(r,976)-l)*t if y>361 else u,y+min(1,max(0,(246-y)/28))*min(1,max(0,(y-101)/44))*56*(1-t)**4))
            sections.append(row)
        strip('temple',sections,p.face,s==1)
    swept([(102,328,374,1045),(105,279,415,1149),(116,225,440,1246),(140,159,486,1314),
           (185,120,538,1332),(221,94,544,1327),(238,158,362,1320)])
    swept([(126,375,398,1179),(136,377,490,1276),(166,405,519,1312),
           (224,411,568,1322),(266,461,565,1326),(304,497,568,1315),
           (352,521,563,1298),(374,540,547,1277)],offset=-13)
    swept([(125,351,384,1180),(128,301,414,1289),(134,256,442,1342),(176,204,443,1362),
        (220,131,430,1361),(244,74,355,1360),(304,53,313,1352),
        (340,50,262,1335),(367,47,229,1321),(401,46,211,1308),(414,86,167,1295)],
        offset=-17,cut=True)
    swept([(148,376,395,1330),(202,281,378,1350),(262,246,339,1353),
        (342,202,265,1342),(395,165,225,1298),(432,151,190,1291),
        (475,134,162,1312),(515,130,145,1285),(551,135,145,1272),
        (576,150,154,1268),(589,166,167,1251)],offset=-18)
    swept([(186,354,392,1356),(236,324,361,1369),(286,324,344,1362),
        (355,327,335,1346),(394,319,324,1344),(426,305,306,1338)],offset=-16)
    swept([(169,382,458,1326),(204,398,477,1341),(223,420,481,1346),
           (241,447,481,1341),(258,466,477,1334),(285,478,479,1326)],offset=-15)
    # Fan across the part with a jagged hairline following the front drawing.
    part=[]
    for f in (0,.26,.6,.91,1):
        tier=[]
        for j in range(49):
            t=j/48
            u=302+165*t
            end=interp([(302,291),(349,247),(379,245),(404,240),(430,253),
                        (440,251),(459,265),(481,311),(512,323)],u)[0]
            y=152+f*(end-152)+2.7*f**6*sin(43*t)
            x=u-354
            tier.append((x,1374-.0032*x*x-16*t+7*sin(f*pi),y-9,u,y-6))
        part.append(tier)
    strip('parting',part,p.face)
    # Short overlapping points at the part and one longer temple wisp.
    for a,b,v in [(337,347,254),(351,358,259),(364,373,258),(381,395,254),
                  (393,408,259),(406,423,263),(416,430,269),(421,448,270),
                  (432,456,272),(442,464,286),(454,477,296)]:
        fan=[]
        for t in (0,.4,.7,.9,1):
            u=a+(b-a)*t+4*sin(t*pi)
            y=203+(v-203)*t
            fan.append([(u-354+11*(1-t)*(j/3-1),1350-.0048*(u-354)**2+4*sin(j*pi/6),
                        y-16,u+8*(1-t)*(j/3-1),202+34*t) for j in range(7)])
        strip('wisps',fan,p.face)
    swept([(218,434,465,1353),(244,450,472,1365),(269,467,482,1374),
           (297,475,487,1379),(320,474,481,1384),(347,469,473,1384),(360,462,463,1380)],offset=-14)
    swept([(293,469,512,1291),(339,489,528,1290),(378,516,546,1270),
        (424,544,569,1250),(457,565,577,1237),(498,568,573,1200),(526,558,559,1176)],offset=-15)
    # Loose strands follow the illustrated curve down past the ears.
    for s in (-1,1):
        rows=[]
        for y,u,v,x in [(293,1178,1207,154),(359,1148,1182,160),(411,1116,1151,166),(433,1102,1136,174),
                (452,1093,1125,178),(471,1084,1115,182),(491,1078,1106,186),(509,1073,1099,189),(531,1070,1093,190),(550,1069,1088,191),(574,1071,1087,188),(590,1075,1086,183),
                (623,1086,1093,164),(654,1111,1112,135)]:
            rows.append([(s*(x+min(8,(v-u)*.46)*sin(pi*j/6)),u+(v-u)*j/6+48,y-11-(24+s*17)*max(0,(y-478)/176),u+(v-u)*j/6,y) for j in range(7)])
        strip('tendril',rows,p.face,s>0)
    # Cover the turn behind the ear with the sweep of the lower knot.
    for s in (-1,1):
        for curl in [0,1]:
            tiers=[]
            rows=([(190,840,873,95),(253,812,928,151),(289,789,982,165),
                   (341,799,998,182),(379,818,990,173),(409,837,966,158),
                   (438,874,931,149),(451,920,921,135)] if curl else
                  [(219,834,843,81),(273,814,866,133),(302,779,910,149),(371,768,946,154),
                   (396,778,966,161),(434,804,966,155),(475,841,954,136),
                   (491,865,943,114),(505,911,942,92),(515,943,945,68)])
            for y,l,r,w in rows:
                tier=[]
                for j in range(21):
                    t=j/20
                    u=l+(r-l)*t
                    x=w-(1-sin(t*pi))*min(55,(r-l)*.44)
                    tier.append((s*x,u+27-38*(1-t),y+6,u,y))
                tiers.append(tier)
            strip('chignon',tiers,p.face,s>0)
    for s in (-1,1):
        # A continuous lock curves over the join behind the lobe.
        row=[]
        for y,l,r,w in [(322,868,921,149),(357,859,1010,174),(399,844,998,181),
                        (431,848,992,166),(455,861,980,154),(486,895,969,134),
                        (501,910,947,103),(514,933,934,72)]:
            row.append([(s*(w-26+26*sin(j*pi/16)),l+(r-l)*j/16+9,y,l+(r-l)*j/16,y)
                        for j in range(17)])
        strip('lower sweep',row,p.face,s>0)
    # The ponytail wraps up from the cuff then turns over in asymmetric curls.
    # There is a single brass clasp at the base. Keep painted metal out of the UVs.
    rows=[]
    for y,w,d in [(24,71,818),(42,99,797),(74,141,772),(103,178,768),
                  (133,214,766),(182,273,756),(218,277,752),(245,284,744),
                  (298,282,759),(337,280,777),(373,254,799),(406,178,808),(430,165,822),(456,149,840),(478,132,865),(516,106,897),(558,73,923),(594,32,959),(615,2,979)]:
        row=[]
        for j in range(-36,37):
            t=j/36
            x=w*t
            v=y
            u=1818+x
            if y<220 and abs(x)>190:v+=.28*(abs(x)-190)
            if y<133 and t>.1:u=1818+x*.80
            # The outer arcs sweep around the sides of the cuff.
            depth=d+(114 if y>290 else 137-64*max(0,1-abs(y-196)/109))*t*t-44*sin(pi*t)**2+min(1,max(0,(y-122)/43))*min(1,max(0,(250-y)/48))*19*(1-t*t)
            z=y+min(1,max(0,(y-286)/145))*50*(1-abs(t))
            if y>=373:
                u=1818+x*max(.62,1-(y-372)*.007)
                v=min(570,383+(y-383)*.80)
            if y>=337:
                z=y+min(28,(y-337)*.23)*(1-abs(t))*min(1,(615-y)/165)
                depth=d+min(102,615-y)*t*t
                z+=min(1,max(0,(y-474)/90))*(11*sin(t*13)**2-24*abs(t))
            if y<103:
                depth-=128*t*t*(103-y)/79
                z+=24*t*t*(103-y)/79
            # Gather hair against both rims so the band sits flush on the knot.
            depth-=max(0,1-abs(y-172)/107)*max(0,1-abs(t)*3)*22
            row.append((x*.86,depth,z,u,v))
        rows.append(row)
    strip('swept ponytail',rows,p.locks,True)
    gold=paint('Buckle',pigment=(.99,.47,.045),glow=.21)
    dark=paint('Optics frame',pigment=(.018,.011,.034))
    for s in (-1,1):
        roundel((s*158,1076,462),(13,12,13),dark)
        roundel((s*161,1078,460),(12,13,12),gold)
    # Combine the top loop and the root sweep along the combed hair.
    for s in (-1,1):
        tiers=[]
        for y,l,r,w in [(37,839,854,18),(45,812,895,46),(68,786,929,67),
                        (96,773,947,86),(123,755,948,99),(143,746,913,114),
                        (195,756,864,118),(230,772,857,99),(253,801,859,72),
                        (272,842,851,49)]:
            tier=[]
            for j in range(21):
                t=j/20
                u=l+(r-l)*t
                x=w*(.16+.90*sin(t*pi)**.78)
                tier.append((s*x,u-12,y,u,y))
            tiers.append(tier)
        strip('crest',tiers,p.locks,s>0)
        tiers=[]
        for y,l,r,w in [(101,1092,1148,18),(110,1041,1184,54),(123,1002,1211,75),
                        (146,978,1213,85),(185,961,1182,114),(230,957,1114,107),(281,961,1005,77)]:
            tiers.append([(s*(w*sin(pi*j/20)+4),l+(r-l)*j/20-99+77*j/20,y,l+(r-l)*j/20,y) for j in range(21)])
        strip('bridge',tiers,p.face,s>0)
    # A continuous section inside the keeper, with dark hair turning over each lip.
    bundle=[]
    for y,w,d,h,v in [(57,22,790,14,69),(77,54,782,53,95),(112,78,786,76,117),
                     (137,83,792,64,128),(172,76,799,58,132),(208,79,791,65,241),
                     (232,92,787,79,267),(253,108,795,83,298),(283,123,826,70,322),
                     (311,89,856,51,346),(345,45,889,22,369)]:
        ring=[]
        for j in range(49):
            a=pi*j/24
            ring.append((w*sin(a),d-h*cos(a),y,1818+79*sin(a),v))
        bundle.append(ring)
    strip('root',bundle,p.face,True)
    # Staggered loops arc behind the tie. Each carries a continuous painted lock
    # across an elliptical section, tapered to a point beyond the knot.
    for s in (-1,1):
        for layer,curve in enumerate([
                [(48,777,125,16,857,145),(88,730,104,24,843,136),
                 (111,678,90,39,824,127),(141,620,93,40,801,121),
                 (163,583,114,27,774,121),(178,566,144,19,752,124),
                 (186,564,176,12,736,132),(194,574,202,6,725,145),
                 (198,586,215,.5,719,157)],
                [(45,782,234,14,854,207),(99,724,247,28,839,218),
                 (118,653,270,43,802,251),(136,615,310,41,768,298),
                 (157,613,363,23,746,344),(169,634,397,15,747,371),
                 (178,669,410,8,755,381),(191,691,399,4,768,387),
                 (199,696,380,.5,782,380)],
                [(99,802,163,9,862,182),(111,744,176,22,844,185),
                 (136,671,182,34,817,190),(155,611,205,33,792,207),
                 (173,582,245,23,765,235),(181,568,288,12,747,262),
                 (194,582,318,5,740,283),(213,613,329,.2,742,302)]]):
            from anatomy import value
            knots=[(i,*pt) for i,pt in enumerate(curve)]
            curve=[value(knots,i/3) for i in range(3*(len(knots)-1)+1)]
            rows=[]
            for i,(x,d,y,w,u,v) in enumerate(curve):
                a,b=curve[max(0,i-1)],curve[min(len(curve)-1,i+1)]
                dd,dy=b[1]-a[1],b[2]-a[2]
                length=sqrt(dd*dd+dy*dy)
                row=[]
                for k in range(25):
                    angle=pi*k/12
                    t=i/(len(curve)-1)
                    r=w*cos(angle)
                    broad=(s>0)==(layer==1)
                    depth=763+(d-763)*(.84 if broad else .61)-r*dy/length
                    height=y+r*dd/length+(18 if broad else -12)*sin(pi*t*.8)
                    if layer==2:height+=31*(1-t)
                    drift=(9 if broad else -17)*sin(pi*t)
                    if layer==1:
                        # Trace a long painted lock down the rear fan.
                        tx=1818+s*(96+103*sin(t*2.55)+r*.86)
                        ty=207+162*t-r*.24
                        height-=25*t*t if s<0 else 0
                    else:
                        tx=max(733,u-r*dy/length)
                        ty=min(329,v+r*dd/length)
                        if layer==0:height-=46*t if s>0 else -9*t
                    row.append((s*(x+drift+w*.82*sin(angle)),depth,height,tx,ty))
                rows.append(row)
            strip('curl',rows,p.face,s<0)
    bronze=paint('Aged brass',pigment=(.45,.17,.014),glow=.14)
    # A single curved keeper wraps around the root of the topknot.
    for width,r,ma in [(86,726,dark),(79,721,bronze),(69,718,gold)]:
        path=[]
        for t in [-.5,-.45,0,.45,.5]:
            row=[]
            for j in range(-25,26):
                a=j*pi/48
                row.append(((84-7*t)*sin(a),r+85*(1-cos(a))-14*t,
                            182+width*t-14*cos(a),0,0))
            path.append(row)
        strip('keeper',path,ma,True)
    for s in (-1,1):
        roundel((s*48,731,171),(15,13,15),bronze)
        roundel((s*48,726,170),(12,11,12),gold)
    for w,z,material in [(17,712,dark),(14,710,gold)]:
        strip('catch',[[(-w,z,y,0,0),(w,z,y,0,0)] for y in (121,214)],material,True)
    optics(g,dark,gold)

def optics(g,dark,gold):
    def pt(t,j):
        x=194*sin(1.43*t)
        d=1140+222*cos(1.43*t)
        hi=314+13*t*t
        lo=436-38*max(0,1-abs(t)*6)-29*abs(t)**3
        return (x,d,hi+j*(lo-hi),0,0)
    for k in range(-8,8):
        t=k/8
        tint=paint('Optic %d'%k,pigment=(.024+.57*max(0,t+.2),.08+.69*max(0,.32-t),1),glow=.53)
        tint.surface_render_method='BLENDED'
        tint.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value=.33
        strip('lens',[[pt(t+i/32,j) for i in range(5)] for j in [0,1]],tint)
    for j in (0,1):
        strip('rim',[[pt(i/32,j+q) for i in range(-32,33)] for q in (0,.056 if not j else .021)],dark)
    glint=paint('Dichroic glint',pigment=(.71,.94,1),glow=.88)
    for s in (-1,1):
        for t0,width,length in [(.43,.019,.30),(.50,.007,.21),(.29,.007,.097)]:
            rows=[]
            for i in range(7):
                j=i*length/6
                row=[]
                for f in [-1,1]:
                    t=s*(t0+j*.30+width*f*(1-i/6))
                    x,d,y,u,v=pt(t,j+.06)
                    row.append((x,d+1,y,u,v))
                rows.append(row)
            strip('coating',rows,glint,s<0)
        roundel((s*193,1155,357),(15,68,31),dark)
        roundel((s*207,1147,357),(11,29,19),gold)

def operator(g):
    # A tapered undercut, grizzled temples and three broad, swept silver ridges.
    for s in (-1,1):
        strips=[]
        for y,lo,hi,w in [(61,923,1040,36),(82,873,1123,93),(108,850,1168,138),(138,789,1220,177),
                (170,747,1175,192),(208,730,1117,197),(238,731,1141,195),
                (270,735,1109,189),(305,741,1098,175),(322,753,966,131),(340,761,951,134),
                (386,770,951,126),(427,790,940,122),(485,820,942,108),(530,843,895,76),(548,855,860,57)]:
            row=[]
            for j in range(37):
                t=j/36
                u=lo+(hi-lo)*t
                x=w+29-90*(max(0,.6-t)/.6)**1.6-39*t**5
                if y>290:x-=max(0,1-abs(y-346)/50)*44*t**2
                row.append((s*x,u+59+max(0,(161-y)*.83)*(1-t),y+4,min(u,907) if y>427 else u,min(449,y)))
            strips.append(row)
        strip('temples',strips,p.locks,s>0)
        sections=[]
        for y,l,r,x in [(216,989,1109,194),(239,987,1132,190),(267,1009,1103,183),
                        (295,1011,1091,175),(323,1023,1093,165),(361,1074,1096,172),(392,1095,1098,166)]:
            sections.append([(s*(x+9*sin(j*pi/12)),l+(r-l)*j/12+56,y+6,l+(r-l)*j/12,y) for j in range(13)])
        strip('sideburn',sections,p.face,s>0)
        for delta in [0,25]:
            tuft=[]
            for y,l,r,x in [(393,859,938,133),(424,869,969,139),(451,876,954,129),
                            (477,873,941,118),(510,864,916,96),(543,849,851,70)]:
                tuft.append([(s*(x+9*sin(j*pi/10)-delta*.34),l+(r-l)*j/10+49+delta,y+delta*.37,l+(r-l)*j/10,min(438,y)) for j in range(11)])
            strip('undercut',tuft,p.face,s>0)
    # Use one continuous curl from the top to the bottom of the undercut.
    back_rows=[]
    for y,w,d in [(31,32,1014),(39,93,979),(51,149,941),(66,181,913),(82,234,896),(105,274,869),(139,303,844),(176,314,828),
                  (240,328,784),(291,298,774),(331,252,777),(349,232,795),(368,183,805),
                  (402,157,818),(438,144,837),(474,147,851),(503,142,867),
                  (532,106,883),(557,61,893),(577,27,901),(590,2,907)]:
        row=[]
        for i in range(-36,37):
            t=i/36
            u=1816+w*t*(1-.34*min(1,max(0,(y-420)/72)))
            x=w*.95*t
            edge=interp([(16,1077),(89,975),(135,986),(260,989),(331,917),(440,937),(603,944)],y)[0]
            depth=d+(edge-d)*(.77*t*t+.18*t**4)*(1-.9*min(1,max(0,(y-483)/94)))
            # Fan the ends of the main ridges out in the direction of each lock.
            tip=interp([(20,0),(72,26),(95,10),(139,52),(181,8),(240,48),
                        (275,22),(331,48),(374,0)],y)[0]
            depth-=abs(t)**3*tip
            row.append((x,depth,y+4-5*max(0,(y-500)/110),u,min(551,y)))
        back_rows.append(row)
    strip('nape',back_rows,p.locks,True)
    # Roll the edge into the collar side of the neck. Close the underside as
    # the V converges, so there is no daylight between the scalp and the skin.
    for side in (0,-1):
        closure=[]
        for section in back_rows[-6:]:
            x,d,y,u,v=section[side]
            # Taper the return into the neck and sample down the lock.
            # A constant UV across this strip drew bars in profile.
            length=interp([(470,78),(535,54),(579,28),(590,12)],y)[0]
            closure.append([(x*(1-.58*t),d+length*t,y-19*t,1816+(u-1816)*(1-.58*t),v-19*t)
                            for t in (0,.25,.5,.75,1)])
        strip('nape underside',closure,p.face,side==0)
    # Finish the V with fine points, each lying on the back of the neck.
    for s in (-1,1):
        for h in (1,2):
            tiers=[]
            for f in (0,.26,.54,.83,1):
                row=[]
                for j in range(9):
                    t=j/8
                    x=s*(76+26*h-47*f+(t-.5)*30*(1-f))
                    y=509-21*h+73*f
                    d=847+38*f+30*h+22*f*f+9*(t-.5)**2
                    row.append((x,d,y,1818+x*.74,min(510,y)))
                tiers.append(row)
            strip('nape point',tiers,p.face,True)
    sheets=[]
    for y,w,d in [(28,45,1137),(45,128,1188),(69,183,1250),(86,293,1287),(125,318,1339),
                  (159,320,1344),(181,315,1340),(216,275,1327)]:
        row=[]
        for j in range(-36,37):
            x=j*w/36
            u=390+x-30*min(1,abs(x)/210)
            v=y
            if y>181:
                v=interp([(0,217),(32,195),(60,184),(98,191),(140,184),(190,202),(275,245)],abs(x))[0]
            depth=1092+((d-1092)*(1-.95*(abs(x)/w)**1.74))
            if y>181:depth+=13- max(0,abs(x)-135)*.45
            row.append((x*.94,depth,v+3,u,v))
        sheets.append(row)
    strip('silver sweep',sheets,p.locks)
    swept([(164,429,458,1331),(189,436,459,1336),(213,452,462,1347),
        (237,450,456,1343),(253,444,445,1332)],389,offset=3)
    # The central scalp is visible beneath the arch when viewed in profile.
    # Stay inside the existing silhouette, using the shaded underside of a lock.
    for s in (-1,1):
        shadow=[]
        for y,l,r,x in [(52,987,1016,26),(66,948,1089,56),(89,906,1134,75),
                        (116,887,1138,86),(148,878,1105,97),(182,882,1062,72),
                        (221,914,1037,38)]:
            row=[]
            for j in range(25):
                t=j/24
                u=l+(r-l)*t
                row.append((s*x*sin(t*pi)**.53,u,y,910+128*t,116+(y-88)*.34))
            shadow.append(row)
        strip('crown shadow',shadow,p.face,s>0)
    # Solid swept ridge with a closing bevel. Follow the painted silver
    # silhouette, narrowing both sides to one point at the rear tip.
    for s in [-1,1]:
        crown=[]
        for y,l,r,w in [(26,1030,1031,1),(32,1054,1100,23),
                (45,1087,1151,69),(61,1117,1192,104),(80,1139,1219,120),
                (105,1162,1246,126),(137,1199,1268,119),(160,1230,1280,94),
                (180,1250,1288,62),(201,1284,1294,24),(211,1294,1295,4)]:
            row=[]
            for j in range(31):
                t=j/30
                u=l+(r-l)*t
                x=.81*w*sin(pi*t)**.63
                row.append((s*x,u+8-37*max(0,(72-y)/46),y+6+6*sin(pi*t),u,y))
            crown.append(row)
        strip('quiff',crown,p.face,s>0)

        # Blend the crest into the undercut, with no open seam under the tip.
        base=[]
        for y,l,r,w in [(38,999,1005,4),(47,981,1065,51),(60,951,1118,79),
                        (78,925,1173,108),(99,910,1205,135),(121,912,1224,146),
                        (138,945,1211,132),(161,1022,1198,84)]:
            row=[]
            for j in range(37):
                t=j/36
                u=l+(r-l)*t
                v=90+.62*(y-38)
                x=w*sin(pi*t)**.71
                row.append((s*x,u,y,u+27,v))
            base.append(row)
        strip('sweep base',base,p.face,s>0)
