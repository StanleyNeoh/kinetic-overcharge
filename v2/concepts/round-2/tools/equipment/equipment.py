"""Ink equipment studies. Pivot positions are in centimetres."""
from ink import *
import detail


def held(right,left,tip):
    root = node('Mount',O,None)
    node('GripR',right,root)
    if left is not None:
        node('GripL',left,root)
    node('Tip',tip,root)
    return root


def grapple():
    root = held((1,0,-11),(-12,0,-5),(-52,0,0))
    with part('Winch',O,root):
        grip(0,-4)
        plate(-5,-4,18,3,8,iron)
        for s in (-1,1):
            y = 4.6*s
            profile([(-17,-3),(-14,2),(-8,5),(0,5),(3,2),(3,-4),(-13,-5)],1.5,ivory,y)
            plate(-12,0,6,1.2,.24,ink,y*1.18)
            plate(-12,.1,4,.7,.3,yellow,y*1.2)
            for x in (-14,1):
                bolt((x,5.4*s,-2))
            for r,c,h in [(4.5,rubber,.55),(3.9,shade,.75),(3.5,ivory,.86),(2.5,iron,1),(1.6,gold,1.2)]:
                ring((-4,y*1.21,0),Y,h,r,c)
            bolt((-4,6.26*s,0))
        tube(3,2,5.7,ivory)
        tube(4,.7,4.64,iron)
        plate(4.5,2,1,1.7,3.2,yellow)
        for i in range(6):
            a = tau*i/6
            bolt((4,5*cos(a),5*sin(a)),X)
        tube(-14,7,3.3,rubber)
        tube(-16,2,3.8,shade)
        tube(-22,10,1.78,ocean)
        for i in range(10):
            tube(-17.5-i,.78,1.97,teal)
        tube(-26,1.6,2.38,iron)
    with part('Reel',(-4,0,0),root):
        ring((-4,0,0),Y,8,4.73,ocean)
        for i in range(10):
            ring((-4,i*.77-3.46,0),Y,.67,4.95,teal,32)
    with part('Anchor',(-29,0,0),root):
        tube(-28.6,4.1,2.74,gold,n=12)
        tube(-29,1,2.88,yellow)
        tube(-33,5,1.32,steel)
        tube(-43,18,.04,shine,end=2.12,n=6)
        tube(-34,1,2.16,iron,n=6)
        for i in range(3):
            with turn(X,pi+tau*i/3):
                profile([(-31,1),(-30,5),(-27,8),(-23,9.6),(-18,10),(-23,7),(-26,5),(-27,1)],2.3,iron)
                profile([(-30.9,2),(-29,6),(-26,9),(-22,10),(-18,10),(-23,8.6),(-28,5)],2.44,shine)
                profile([(-35,10.8),(-31,7),(-28,6),(-26,6.4),(-24,8.6),(-19,10),(-26,9.5),(-31,9.6)],2.15,steel)
                bolt((-28,1.22,7))
                bolt((-28,-1.22,7))


def launcher():
    root = held((1,0,-16),(-36,0,-8),(-55,0,0))
    with part('Shoulder tube',O,root):
        tube(8,123,8.8,iron,hole=7.6,n=40)
        for x,w,r,c in [(-52,6,10.4,ink),(-51,3.2,10.57,yellow),(-48,3,9.4,ink),
                        (-42,8,9.3,rubber),(-27,21,9.17,ivory),(-15,1.6,9.44,steel),
                        (-10,8,9.24,ivory),(-2,7,9.55,ink),(5,6,9.27,ivory),
                        (9,1.7,9.5,gold),(39,4,9.7,rubber),(50,17,9.22,ivory),
                        (63,8,9.55,iron),(66,2,9.74,yellow),(70,5,10.6,rubber)]:
            tube(x,w,r,c,hole=8,n=40)
        hazard(9.7,27.5,9.36)
        tube(-2,5.5,9.8,hide,n=32,hole=9)
        for s in (-1,1):
            plate(-2,-1,6,7,1,rubber,s*9.9)
            plate(-2,-1,4.5,5,1.1,hide,s*10)
            plate(-2,-1,6,.85,1.5,steel,s*10)
        grip(0,-10)
        plate(-6,-9,23,2.7,6,iron)
        plate(31,-9.4,28,3.3,11,rubber,cut=1.3)
        plate(-8,9.4,35,3.4,7,rubber)
        for s in (-1,1):
            profile([(-20,10),(-16,17),(-13,17),(-17,10)],1.7,iron,s*3.8)
            profile([(-6,17),(-3,17),(1,10),(-2,10)],1.7,iron,s*3.8)
            plate(-2,-4,4.6,13,.54,hide,s*10)
        plate(-9.5,17,14,2,9.2,rubber)
        plate(-2.4,17,.65,1.23,4.3,yellow)
        plate(-51,11,1.7,3,1.5,yellow)
        for i in range(12):
            a = tau*i/12
            bolt((-55,9.2*sin(a),9.2*cos(a)),X,.48)
        detail.launcher_trim()


def rotary(root, deployed):
    with part('Motor',O,root):
        tube(-7,39,10.4,rubber,n=12)
        tube(-21,11,11.1,ivory,n=12)
        tube(-26,3,11.6,steel)
        tube(8,6,11.3,ivory,n=12)
        hazard(-15.5,20.5,10.97)
        tube(12,2,10.1,ivory,n=12)
        tube(13.1,.7,8.6,rubber,n=12)
        with turn(Z,pi/2,(13.5,0,0)):
            for i in (-6,0,6):
                profile([(i-3,-4),(i,-4),(i+3,4),(i,4)],.26,yellow)
        plate(12,8.2,4,3.1,7.2,iron)
        plate(14.1,8.2,.55,1.8,5.1,yellow)
        for i in range(10):
            a = tau*i/10
            bolt((13,9.3*sin(a),9.3*cos(a)),X,.57)
        for s in (-1,1):
            plate(-17,-2,13,7,4,ink,10*s,1)
            plate(-6,-8,13,6,3,ivory,7*s,1)
            plate(-6,-8,10,4,3.4,iron,7*s,1)
        detail.feed_belt(deployed)
        if deployed:
            plate(-6,10.7,7,2.2,6,ivory)
            plate(-6,12,5,1.2,4,yellow)
        else:
            # Single transverse handle above the housing, rear grip below it.
            for s in (-1,1):
                plate(-10,9,5,4,4,ivory,8*s)
                rod((-10,s*8,9),(-10,s*8,17),1.35,iron)
                rod((-10,s*8,17),(-10,s*6,19),1.35,iron)
            ring((-10,0,19),Y,13.5,1.55,rubber)
            grip(16,-5)
            plate(15,-4,9,4,6,iron)
        detail.motor_trim(deployed)
    with part('Rotor',(-27,0,0),root):
        tube(-54,55,2.6,iron)
        for i in range(6):
            with turn(X,tau*i/6):
                tube(-56,60,2.65,iron,6,n=16,hole=2)
                tube(-84,5,2.94,steel,6,n=16,hole=2)
                tube(-86,.8,2.98,gold,6,n=16,hole=2)
        detail.rotor_trim()


def minigun():
    rotary(held((17,0,-12),(-10,0,19),(-86.5,0,0)),False)


def sentry():
    with part('Tripod',(0,0,0)) as base:
        for z,h,r,c in [(20,8,16,iron),(25,4,16.5,ivory),(27.5,2,12,gold)]:
            ring((0,0,z),Z,h,r,c,32)
        for i in range(3):
            with turn(Z,tau*i/3+.5):
                plate(37,1.4,15,2.8,14,rubber)
                plate(37,3.5,13,3,13,ivory)
                plate(43.5,3.7,1,1.7,9,yellow)
                rod((9,0,15),(34,0,6),2.2,gold)
                with turn(Y,.61,(25,0,14)):
                    plate(0,0,31,9,9,iron,cut=2)
                    plate(0,3,26,6,10,ivory,cut=2)
                    plate(0,6.1,14,.4,7,rubber)
                    for j in (-4,2):
                        with turn(Z,-.32,(j,0,6.4)):
                            plate(0,0,3,.22,7,yellow)
                for x,z in [(15,20),(36,6)]:
                    ring((x,0,z),Y,12,4.5,rubber)
                    ring((x,0,z),Y,13,3.7,steel)
                    ring((x,0,z),Y,14,2.3,gold,8)
    with part('Swivel',(0,0,28),base) as yaw:
        ring((0,0,34),Z,12,8,iron)
        ring((0,0,39),Z,2,9,gold)
        plate(0,42,32,6,16,ivory,cut=2.4)
        for s in (-1,1):
            plate(0,48,15,17,2.8,iron,s*11,2)
            ring((0,12*s,53),Y,3,5.6,ivory)
            ring((0,12*s,53),Y,4,3.5,gold,12)
    pitch = node('Elevation',(0,0,53),yaw)
    gun = node('Dock',O,pitch)
    gun.location = (.18,0,0)
    rotary(gun,True)


def stock(rifle=False):
    grip(0,-4)
    detail.action(rifle)


def shotgun():
    root = held((1,0,-11),(-38,0,-4),(-64,0,0))
    with part('Receiver',O,root):
        stock()
        for z in (0,-3.6):
            tube(-44,40,1.66,iron,z,hole=1.2)
            for x in (-63,-56):
                tube(x,1.5,1.82,gold,z,hole=1.2)
        plate(-39,1.8,33,2.8,5.7,ivory)
        detail.shotgun_trim()
        sights(-3,4.8)
        plate(-54,5,1.4,2.7,.7,gold)
    with part('Pump',(-38,0,-3.6),root):
        tube(-38,19,3.4,rubber,-3.6,n=16)
        for i in range(9):
            tube(-46+i*2,1.52,3.72,rubber,-3.6,n=16)
            tube(-46.7+i*2,.22,3.77,iron,-3.6,n=16)
        tube(-48,1.8,3.84,gold,-3.6)
        tube(-48.87,.52,3.95,iron,-3.6)
        tube(-29,1.8,3.84,iron,-3.6)
        for s in (-1,1):
            bolt((-48,s*3.88,-3.6),Y,.62)
            plate(-38,-2.41,17,.51,.41,steel,3.41*s)


def sniper():
    root = held((1,0,-11),(-40,0,-3),(-91,0,0))
    with part('Rifle',O,root):
        stock(True)
        tube(-57,62,1.54,iron)
        for x,w,r,c in [(-86,10,2.35,rubber),(-89,1,2.45,shade),(-81,1,2.42,gold),
                        (-71,1,1.8,steel),(-59,6,2.1,ivory),(-43,26,3,iron)]:
            tube(x,w,r,c,hole=1.15)
        plate(-34,0,18,6.6,6.2,ivory)
        for x in (-89,-87,-85,-71,-69,-64):
            tube(x,.66,2.42 if x<-80 else 1.8,iron if x<-80 else shade,hole=1.3)
        plate(-17,-9,9,10,5.7,iron)
        plate(-17,-13,10,2,6.6,rubber)
        for i in range(3):
            plate(-20+i*3,-9,1,5.4,6,gold if i==1 else steel)
        for i in range(8):
            with turn(Y,.22*sin(i*2),(-54+2.65*i,0,0)):
                tube(0,3.3,4.7+.28*cos(i*4),'bc8051' if i%2 else 'd39863',n=16)
                tube(-1.41,.28,4.75+.28*cos(i*4),hide,n=16)
        detail.rifle_trim()
    with part('Optic',(-11,0,10.4),root):
        for x in (-25,-4):
            plate(x,6,4,5,5,iron)
            tube(x,3.3,3.96,rubber,10.4)
            for s in (-1,1):
                bolt((x,2.5*s,6.5),Y,.66)
        for x,w,r,c in [(-13,41,2.95,iron),(-34,9,4.35,ivory),(-30,2,4.4,ink),
                        (-38,2.7,4.72,rubber),(5,11,4.2,ivory),(7,1,4.38,gold),
                        (11,4,4.55,rubber),(13.1,.5,3.7,brass),(13.5,.4,3.22,gold)]:
            tube(x,w,r,c,10.4)
        detail.scope_trim()
        ring((-15,0,14),Z,3,2.4,rubber)
        ring((-15,0,15),Z,.32,2.47,gold)
        ring((-15,0,10.4),Y,9,2.23,rubber)
        ring((-15,0,10.4),Y,9.2,1.71,steel)


def revolver():
    root = held((1,0,-10),None,(-28,0,0))
    with part('Frame',O,root):
        detail.revolver_frame()
        sights(-4,3)
    with part('Cylinder',(-7,0,-1.22),root):
        detail.drum()
    with part('Hammer',(1,0,0),root):
        profile([(0,-1),(2,-1),(3,1.4),(6,2.64),(6,3.45),(3,3.25),(.5,2.5)],1.6,gold)
        plate(4.6,3.23,3.4,.6,2.6,brass)
        for i in range(5):
            plate(3.4+.6*i,3.63,.31,.35,2.4,gold)


def katana():
    root = held((6,0,0),(21,0,0),(-78,0,0))
    with part('Blade',O,root):
        # One blade with a dark spine, bright ground edge down and gold fuller.
        sections = []
        for i in range(33):
            t = i/32
            x = -78*t
            z = 2.2*t*t - 3.9*t
            w = 1-.25*t
            bottom = -2*w + max(0,(t-.9)*10)**2*2.46
            sections.append([(x,y*w,z+h) for y,h in
                [(-.3,1.7),(-.53,.45),(-.47,bottom+.65),(-.025,bottom),
                 (.025,bottom),(.47,bottom+.65),(.53,.45),(.3,1.7)]])
        # Taper the point into the spine.
        sections[-1] = [(-78,y*.04,.04*(abs(3.5-j)-2)) for j,(_,y,_) in enumerate(sections[-1])]
        loft(sections,steel,facets=[iron,steel,shine,shine,shine,steel,iron,shine])
        for s in (-1,1):
            rows = []
            for i in range(30):
                t = i/32
                x,z = -78*t,2.2*t*t-3.9*t
                y = s*.52*(1-.25*t)
                rows.append([(x,y*s1,z+h) for s1,h in ((.8,.24),(1.05,.24),(1.05,.53),(.8,.53))])
            loft(rows,gold)
        tube(-1.8,3.2,2.22,gold,n=8)
    with part('Hilt',O,root):
        tube(14,28,1.75,ink,n=16)
        for i in range(9):
            x = 2.8+i*2.68
            for j in range(4):
                with turn(X,pi*j/2,(x,0,0)):
                    profile([(-1.16,0),(0,.75),(1.16,0),(0,-.75)],.32,red,-1.65)
        for x in (1,26.6,28):
            tube(x,1,1.94,gold)
        tube(0,.93,5.7,gold,n=48,hole=5.14)
        for i in range(8):
            with turn(X,tau*i/8):
                rod((0,0,1.12),(0,2.7,4.47),.18,gold)
                rod((0,0,1.12),(0,-2.7,4.47),.18,gold)
                tube(0,1.15,.46,gold,5.08,n=12)


def coin():
    with part('Ricochet Coin',O):
        ring(O,Y,.51,2.59,gold,96)
        for i in range(64):
            with turn(Y,tau*i/64):
                ring((0,0,2.57),Y,.45,.047,brass,6)
        for s in (-1,1):
            with turn(Z,0 if s==1 else pi):
                ring((0,-.26,0),Y,.075,2.29,rubber,64)
                ring((0,-.31,0),Y,.064,2.07,gold,64,hole=2)
                for i in range(20):
                    a = tau*i/20
                    ring((2.147*sin(a),-.32,2.147*cos(a)),Y,.072,.072,gold,8)
                for k in (-1,1):
                    profile([(0,-1.87),(1.75*k,-.29),(1.37*k,-.28),(0,-1.21)],.13,gold,-.345)
                    profile([(.78*k,-1.38),(1.17*k,-1.28),(1.5*k,-.8)],.13,gold,-.345)
                for i in range(4):
                    with turn(Y,i*pi/2,(0,-.39,.82)):
                        profile([(-.24,0),(0,.89),(.24,0),(0,-.2)],.12,gold)
                def orbit(a):
                    return (1.45*cos(a),-.344,.74+.47*sin(a)+.27*cos(a))
                for i in range(40):
                    rod(orbit(tau*i/40),orbit(tau*(i+1)/40),.058,gold,8)
                for a in (.4,pi+.4):
                    ring(orbit(a),Y,.16,.13,yellow,10)


def beacon():
    with part('Sensor',O) as base:
        for z,h,r,c in [(1,2,12,iron),(2.25,.55,12.2,gold),(3.5,2,12.1,rubber),
                        (4.7,1,9,steel),(5.3,.6,8,ink),(6,1.1,5.9,gold),(6.6,.4,5.6,yellow)]:
            ring((0,0,z),Z,h,r,c,48)
        for i in range(12):
            with turn(Z,tau*i/12):
                c = ivory if i%3==0 else iron
                plate(10.7,3,4.7,5.6,3.7 if i%3==0 else 1.6,c,cut=.74)
                plate(13.1,2.9,.28,2.9,1.1,ink)
                plate(13.26,2.9,.15,2.25,.62,yellow)
                bolt((10,0,5.84),Z,.36)
        for i in range(9):
            a,b = pi*i/18,pi*(i+1)/18
            h = 4.7*(sin(b)-sin(a))
            ring((0,0,6.7+4.7*sin(a)+.5*h),Z,h,5.49*cos(a),'22325a' if i<5 else '4368a9',
                 32,end=max(.11,5.49*cos(b)))
        ring((-2,-3,10),V((-.4,-.6,.8)),.6,.87,'a9dfff')
    with part('Sweep',O,base):
        plate(0,5.75,1.2,.6,3,yellow,-7)


def hammer():
    with part('Power hammer',O) as root:
        plate(0,0,48,21,18,rubber,cut=3)
        for s in (-1,1):
            for x,w,h,d,c in [(22,8,24,23,iron),(27,3,25,24,'ff801d'),
                              (27,.88,25.4,24.5,yellow),(30,3,24,23,steel)]:
                plate(s*x,0,w,h,d,c,cut=1.25)
            plate(0,0,21,21,2.6,ivory,10*s,4)
            plate(0,0,17,17,3,ink,10*s,3)
            profile([(-1,7),(5,7),(1,2),(6,2),(-4,-7),(-1,-1),(-5,-1)],.7,yellow,s*11.7)
            for k in (-1,1):
                for z in (-6,6):
                    plate(15*k,z,11,3.2,2,ivory,s*10)
                    bolt((18*k,s*11,z),Y,.68)
                    bolt((7*k,s*11.35,z),Y,.54)
                for x in (14,16.5):
                    ring((k*x,10*s,0),Z,9,1,gold,10)
        ring((0,0,-45),Z,78,3,ink)
        for i in range(18):
            with turn(Y,-.28,(0,0,-24-i*3)):
                ring(O,Z,2.84,3.33,rubber,20)
        for z,h,r,c in [(-10,5,7,iron),(-12,2,7.2,gold),(-15,4.5,6,ivory),
                        (-18,2,5,gold),(-21,5,3.9,iron),(-78,4,4,iron),
                        (-81,3,5,ivory),(-84,4,4.5,gold),(-86,1,3,iron)]:
            ring((0,0,z),Z,h,r,c,16)
        for z in (-24,-37,-50,-63,-76):
            ring((0,0,z),Z,1.6,3.68,gold,16)
    node('GripR',(0,0,-65),root)
    node('GripL',(0,0,-38),root)


assets = {'grapple':grapple,'launcher':launcher,
          'minigun':minigun,'sentry':sentry,
          'shotgun':shotgun,'sniper':sniper,'revolver':revolver,
          'katana':katana,'coin':coin,'beacon':beacon,'hammer':hammer}
