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


def marksman():
    # An open aperture keeps the pilot's peripheral view clear while tracking.
    root = held((1,0,-12),(-32,0,-5.6),(-72,0,0))
    with part('Receiver',O,root):
        grip(-.35,-5.85)
        plate(-12,0,38,7.6,6.1,ink,cut=1.7)
        plate(-12,2.2,37,3.1,6.46,ivory,cut=1.1)
        plate(-15,-3.4,11,4.4,6.4,iron,cut=.9)
        plate(14,1.4,21,3.6,4.6,iron)
        plate(18,3.4,14,1.85,4.96,rubber)
        plate(24,-2.1,4,13,5.8,ivory,cut=1.4)
        plate(26,-2.1,1.6,12.6,5.4,rubber)
        plate(-32,-3,17,5.1,5.7,rubber,cut=1.35)
        tube(-46,36,1.41,iron)
        tube(-38,23,3.42,ocean,n=12)
        tube(-66,12,2.38,ink,n=16,hole=.95)
        for x in (-71,-62,-56,-51):
            tube(x,.84,2.48,teal if x==-62 else steel,hole=1.41)
        for x in range(-69,-62,2):
            tube(x,.72,2.53,iron,hole=1.81)
        for x in range(-47,-30,2):
            tube(x,.9,3.69,rubber,n=12)
        for s in (-1,1):
            profile([(3,-2),(6,-2),(24,-7),(24,-9),(21,-9)],1.1,ivory,1.7*s)
            plate(14,1.4,15,.58,.3,teal,2.38*s)
            profile([(-49,1.85),(-24,1.85),(-21,-.6),(-25,-2.8),
                     (-35,-2.8),(-38,-1.6),(-49,-1.6)],.72,ivory,3.39*s)
            for i in range(5):
                with turn(Y,.36,(-46+2.3*i,3.8*s,0)):
                    plate(0,0,1.35,2.1,.25,ink)
                    plate(0,0,.65,1.4,.29,ocean)
            plate(-6,-1.35,16,.55,.28,ocean,3.13*s)
            for x in (-29,-20,3,23):
                bolt((x,3.35*s,1.8),Y,.62)
            ring((-4,3.21*s,-.75),Y,.39,1.93,rubber)
            ring((-4,3.48*s,-.75),Y,.25,1.55,teal,hole=1.21)
            ring((-4,3.6*s,-.75),Y,.3,.48,teal)
        for i in range(12):
            plate(-24+2*i,4.15,1.38,1.05,4.6,rubber)
        plate(-8,5.3,10,2.2,6,iron)
        tube(-8,5.4,4.34,ink,10,n=12,hole=3.52)
        for x in (-10.6,-5.4):
            tube(x,.56,4.42,teal,10,n=12,hole=3.66)
        for s in (-1,1):
            plate(-7.8,9.94,5.81,.58,1.2,shine,s*3.71)
        plate(-48,5.2,1.4,4.2,1.42,ink)
        plate(-48,7.6,1.37,1.15,1.22,teal)
    with part('Magazine',(-15,0,-9),root):
        plate(-15,-9,8.7,9,5.52,ocean,cut=1)
        plate(-15,-13,9.4,1.83,6.04,rubber)
        for x in (-17.4,-15,-12.6):
            plate(x,-9.1,.92,5.5,5.72,teal if x==-15 else ink)
    with part('Bolt',(-15,0,1.75),root):
        plate(-14,1.75,11,2.6,6.84,iron)
        plate(-14,1.75,9,.76,7,teal)
        ring((-10,3.9,1.75),Y,2.8,.85,rubber)


def autocannon():
    # A split shield shroud surrounds a single reciprocating heavy barrel.
    root = held((1,0,-12),(-37,0,-8.4),(-63,0,0))
    with part('Frame',O,root):
        grip(-.35,-5.85)
        plate(11,0,24,7.4,8,iron,cut=1.52)
        plate(21,-2,6,15,8.9,rubber,cut=1.6)
        plate(-12,0,41,12,11,ink,cut=2.5)
        plate(-11,4.6,40,5,12,ivory,cut=1.55)
        plate(-13,7.4,26,2.2,7,iron)
        plate(-36,-6.4,13,5,8.7,rubber,cut=1.28)
        for x in range(-41,-31,2):
            plate(x,-7.5,1.1,3.52,9.26,iron)
        tube(-39,23,5.48,iron,n=16)
        for x in range(-48,-31,3):
            tube(x,1.5,5.89,ink,n=16)
        for s in (-1,1):
            profile([(-50,4),(-47,7.2),(-29,7.2),(-21,1.1),(-27,-4.7),
                     (-41,-4.7),(-50,-1.7)],1.72,red,s*5.88)
            profile([(-49,4),(-47,6.1),(-31,6.1),(-28,3.8)],.29,gold,s*6.81)
            for i in range(5):
                with turn(Y,.54,(-44+i*3,6.87*s,.3)):
                    plate(0,0,1.8,4.76,.4,rubber)
                    plate(0,0,.91,3.48,.52,brass)
            plate(-8,-.63,21,7.2,1.3,iron,5.66*s,cut=1.3)
            plate(-9,-.8,13,3.58,.52,rubber,6.34*s)
            for i in range(4):
                plate(-13+i*2.5,-.8,1.5,2,.41,yellow,6.65*s)
            for x in (-28,-18,1):
                bolt((x,s*6,4.7),Y,.86)
            bolt((20,s*4.44,2.6),Y,.86)
            plate(-5,10,4.6,5.3,1.7,rubber,s*4)
            plate(-5,12.6,4.9,1.37,1.91,gold,s*4)
            plate(-38,8.1,3.1,4.8,1.6,ink,s*3.35)
            plate(-38,10.5,3.4,1.1,1.72,yellow,s*3.35)
        for i in range(5):
            plate(-23+2.8*i,8.6,1.68,1.33,6.4,rubber)
    with part('Bolt',(-55,0,0),root):
        tube(-54,12,4,steel,hole=2.8)
        tube(-58,10,5.4,rubber,n=16,hole=3)
        for x in (-62,-60,-55):
            tube(x,1,5.7,gold if x==-55 else iron,n=16,hole=4)
        tube(-62.65,.86,4.1,brass,hole=3)
    with part('Magazine',(-16,0,-11),root):
        plate(-16,-11,17,13.5,12.7,iron,cut=2.3)
        plate(-16,-16.5,17.6,3.44,13.7,rubber,cut=1.5)
        plate(-16,-14.7,17.3,1,13.28,yellow)
        for s in (-1,1):
            for x in range(-22,-8,3):
                ring((x,6.42*s,-9.8),Z,7.2,1.23,brass,n=12)
                ring((x,6.42*s,-12.5),Z,1.1,1.33,gold,n=12)


def demolisher():
    # Open muzzle, a suspended orange drum and ladder sight.
    root = held((1,0,-12),(-39,0,-7),(-53,0,0))
    with part('Breech',O,root):
        grip(-.35,-5.85)
        plate(4,-.5,18,10,8,iron,cut=1.5)
        plate(6,2,19,6.5,8.6,ivory,cut=1.3)
        plate(19,2,16,4,6,rubber)
        plate(27,-2,5,14,7,rubber,cut=1.3)
        for s in (-1,1):
            profile([(8,-2),(12,-2),(27,-7),(27,-10)],2,ivory,s*2)
            for x in (1,10,26):
                bolt((x,4.3*s,2),Y,.72)
        tube(-41,23,6.4,iron,hole=5.5,n=24)
        tube(-51,4,7.2,rubber,hole=5.43,n=24)
        tube(-52,1.25,7.32,yellow,hole=5.5,n=24)
        tube(-42,11,6.94,ivory,hole=6,n=24)
        for i in range(5):
            tube(-45+1.7*i,.82,7.21,ink,hole=6.4,n=24)
        plate(-17,6,32,3,6,ink)
        plate(-17,7.4,27,2.6,7,ivory)
        for x in range(-29,-5,2):
            plate(x,9,1.4,1.2,4,rubber)
        for s in (-1,1):
            plate(-31,0,5,14,2,iron,8*s)
            plate(-4,0,5,14,2,iron,8*s)
            for x in (-31,-4):
                bolt((x,s*9,-3),Y,1.1)
            plate(-8,11,1.4,6,1.2,ink,s*3)
            plate(-8,13.6,1.55,1.2,1.23,yellow,s*3)
        plate(-50,8,2,3,1.35,yellow)
        plate(-41,-7,12,3,6,ink)
    with part('Drum',(-17,-4,0),root):
        tube(-17,22,10,iron,-4,n=32)
        for x in (-27,-7):
            tube(x,3.5,11,ink,-4,n=32)
            tube(x,1.6,11.2,yellow,-4,n=32)
        for i in range(8):
            with turn(X,i*tau/8,(-17,0,-4)):
                tube(0,16.8,3.65,red,7,n=16)
                tube(-3,1.4,3.77,gold,7,n=16)
                plate(1,10.5,10,.5,1.8,rubber)
                plate(3,10.8,4,.25,.75,yellow)
                bolt((11.5,0,7),X,1.35)


def whip():
    # GripR stays at the wrist. The live ribbon replaces Lash at the ferrule.
    root = held(O,None,(-22,0,0))
    plasma = 'ff39bc'
    with part('Handle',O,root):
        tube(0,20,1.66,rubber,n=12)
        for i in range(-4,5):
            with turn(Y,.34,(2*i,0,0)):
                tube(0,.81,1.81,red,n=12)
        for s in (-1,1):
            tube(9.5*s,1.65,2.14,ink,n=12)
            tube(9.5*s,.88,2.21,gold,n=12)
        tube(11,2,2.25,brass,n=10,end=1.4)
        tube(12,1,1.42,plasma,n=10)
        tube(13,1.1,1.63,ink,n=10,end=.83)
        tube(-13,5.5,2.2,iron,n=12)
        tube(-15,6,1.91,plasma,n=12)
        for i in range(6):
            with turn(X,i*pi/3):
                plate(-13.5,2.1,5,1.1,1.35,ink)
                plate(-13,2.7,2.6,.28,.84,gold)
        tube(-17,1.6,2.65,gold,n=12)
        tube(-19,2.7,1.56,ink,n=12,end=2.42)
        tube(-20.5,1,1.65,brass,n=12)
        tube(-21.5,1.1,1.41,plasma,n=12)
    with part('Lash',O,root):
        # In the display pose the cord hangs from the ferrule, then coils on the floor.
        rows = []
        path = []
        for i in range(97):
            if i<=60:
                t = i/60
                x = -21.9-12*(1-(1-t)**8)-4*t
                z = -49*t*t*(3-2*t)
                path.append(V((x-6*t**10,0,z)))
            else:
                a = (i-60)*pi/23
                path.append(V((-43.9-14*sin(a),12*(1-cos(a)),-49)))
        for i,center in enumerate(path):
            t = i/96
            tangent = (path[min(96,i+1)]-path[max(i-1,0)]).normalized()
            up = Z if i>60 else Y.cross(tangent).normalized()
            side = up.cross(tangent).normalized()
            r = 1.32*(1-.97*t*t)
            rows.append([center+r*(side*cos(j*pi/6)+up*sin(j*pi/6)) for j in range(12)])
        loft(rows,plasma,facets=[shine,plasma,plasma,'9b1e73',plasma,shine]*2)


def mirage():
    # Twin cyan sight rails and offset chevrons echo Hacker's two bodies.
    root = held((1,0,-11),(-25,0,-5),(-42,0,0))
    with part('Receiver',O,root):
        grip(-.6,-3.7)
        # Open triangular folding stock and ribbed recoil pad.
        plate(5,-.5,5,6,4.7,iron)
        for s in (-1,1):
            y = s*1.74
            profile([(5,1.4),(22,1.4),(23,-.4),(6,-1)],1.2,iron,y)
            profile([(5,-1.4),(22,-8),(22,-10.5),(5,-3.5)],1.1,rubber,y)
            plate(12.4,.27,10.8,.5,.24,teal,2.42*s)
            bolt((6,2.48*s,-1),Y,.76)
        plate(22,-4.6,3.3,13,5.6,ivory,cut=1.3)
        plate(23.9,-4.6,1.1,12,5,rubber)
        for i in range(5):
            plate(24.48,-1-i*1.7,.2,.6,4.2,iron)
        # Short shroud with a recessed bore and exposed heat fins.
        tube(-34,12,2.1,iron)
        tube(-39,6,2.7,rubber,hole=1.22,n=12)
        tube(-41,.5,2.77,teal,hole=1.22,n=12)
        for i in range(4):
            tube(-34+i, .47,2.69,steel,n=12)
        plate(-13,0,36,7,6.1,ink,cut=1.4)
        plate(-13,2.4,35,3,6.45,ivory,cut=.85)
        plate(-23,-2,14,4.7,6.6,iron,cut=.9)
        plate(-25,-4,8.6,3,5.5,rubber)
        for i in range(6):
            plate(-28+i*1.2,-4.6,.61,2.5,5.86,iron)
        plate(-13,-4.1,8.6,3.4,5.9,shade)
        for s in (-1,1):
            y = 3.24*s
            profile([(-31,.9),(-16,.9),(-12,-2),(-14,-4),(-19,-4),
                     (-21,-2),(-29,-2)],.48,ivory,y)
            for i in range(4):
                with turn(Y,.38,(-28+i*2,3.55*s,.2)):
                    plate(0,0,1.12,2.5,.3,ink)
                    plate(0,.1,.48,1.54,.36,ocean)
            plate(-5,-.96,15,3.4,.41,iron,y)
            plate(-4,.99,14,.49,.51,teal,y)
            for x in [-4,-1.8]:
                profile([(x,-1),(x+1.35,.29),(x+.1,.29),(x-1.3,-1),
                         (x+.1,-2.25),(x+1.35,-2.25)],.18,teal,s*3.54)
            plate(-9,-1,4.7,2,.34,rubber,s*3.45)
            for i in range(5):
                plate(-10.6+i*.8,-1,.48,1.12,.21,yellow if i==4 else teal,s*3.7)
            for x in (-29,-17,2.6):
                bolt((x,3.52*s,2.7),Y,.5)
        for i in range(11):
            plate(-26+i*1.9,4.13,1.35,.61,3.1,iron)
        sights(-1,4.4)
        plate(-28,5,1.6,2,.86,teal)
        # Rear status window is readable in the first-person pose.
        plate(4.72,1,.5,3.7,5.3,rubber)
        for s in (-1,1):
            plate(5.04,1.85,.26,1.28,1.05,teal,1.56*s)
    with part('Bolt',(-9,0,2.43),root):
        plate(-9,2.43,7.1,1.9,6.88,rubber)
        plate(-9.9,2.43,4.8,1.36,7.13,steel)
        plate(-7,2.43,1.5,1.6,7.34,gold)
    with part('Magazine',(-13,0,-5),root):
        with turn(Y,.21,(-13,0,-5)):
            plate(0,-7,5.65,15.2,4.75,rubber,cut=.9)
            plate(0,-14,6.54,2.26,5.52,gold)
            for s in (-1,1):
                plate(0,-7,4.64,11.6,.34,iron,2.42*s)
                for i in range(5):
                    plate(-.85,-3.7-i*1.56,1.32,.82,.35,teal,2.65*s)
                plate(.91,-7,1,9.15,.35,ink,2.65*s)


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
    """Flashpoint. Its asset key is shared with older saved loadouts."""
    root = held((1,0,-10),None,(-24.8,0,0))
    slate, rim = '35405b','a8b7cd'
    with part('Frame',O,root):
        grip(.3,-3.1)
        profile([(-23,-1),(-22,-3.6),(-10,-3.6),(-7,-4.4),(2,-4.4),(4,-2),(3,-1)],4.3,slate)
        tube(-15,19,1.18,iron,hole=.74)
        tube(-24.4,.68,1.35,steel,hole=.76)
        tube(-24.5,.54,.75,ink)
        for s in (-1,1):
            bolt((-.2,s*2.22,-2.8))
            plate(-4,-3.15,3,.51,.35,gold,2.26*s)
            plate(-15,-2.9,10,.34,.32,ink,2.25*s)
        # Underbarrel capacitor with a deep-set lens array.
        plate(-16.4,-5.36,11.5,4.2,4.74,ink,cut=.88)
        plate(-16.1,-5.6,9.6,3.6,5.1,ivory,cut=.89)
        for s in (-1,1):
            plate(-16.1,-5.54,6.5,1.85,.2,ocean,2.6*s)
            for n in range(5):
                plate(-18.4+n*1.1,-5.54,.69,1.15,.23,teal,2.67*s)
            bolt((-12.42,2.57*s,-5.56),Y,.39)
        tube(-22,1.2,2.19,iron,z=-5.18,n=8)
        tube(-22.64,.27,2.05,gold,z=-5.18,n=8,hole=1.65)
        tube(-22.7,.14,1.64,teal,z=-5.18,n=16)
        tube(-22.79,.09,1.21,shine,z=-5.18,n=16)
    with part('Bolt',O,root):
        plate(-10,.55,27.4,4.15,4.64,slate,cut=.94)
        plate(-10,1.96,26.5,1.6,4.23,rim,cut=.51)
        for s in (-1,1):
            profile([(-23.65,1.55),(-22,2.46),(-5,2.46),(-8,-.38),(-23.65,-.38)],.31,ivory,2.37*s)
            plate(-15,.85,9.64,.81,.24,ink,2.56*s)
            plate(-15,.85,7.8,.36,.26,teal,2.58*s)
            for i in range(6):
                with turn(Y,.24,(-4.5+i*1.13,2.4*s,.57)):
                    plate(0,0,.49,2.96,.3,iron)
            bolt((-7.5,2.48*s,1.32),Y,.41)
        sights(1.48,3.0)
        plate(-21.8,3.24,1.25,1.09,.6,teal)
        for i in range(3):
            plate(-19+i*1.4,2.76,.79,.14,2.28,ink)
    with part('Magazine',(2,0,-14),root):
        with turn(Y,-.24,(.3,0,-3.1)):
            plate(0,-8,4,12,3.12,slate)
            plate(0,-13.9,6.3,1.1,4.6,ink)
            plate(0,-14.57,5.96,.31,4.1,teal)


def grenade(web=False):
    root = node('Mount',O,None)
    band = teal if web else gold
    with part('Cartridge',O,root):
        tube(0,34,13,iron,n=12)
        tube(0,22,13.6,ocean if web else 'a43c32',n=12)
        for side in (-1,1):
            tube(15*side,6,14.6,ink,n=12)
            tube(14*side,3,15,band,n=12)
            tube(18.9*side,2.4,12.8,steel,n=12)
            tube(20.6*side,2.4,10.7,rubber,n=12)
            tube(22*side,1.2,7,band,n=12)
            tube(22.7*side,.6,4,shine if web else iron,n=12)
        for i in range(6):
            with turn(X,tau*i/6):
                plate(0,13.6,18,1.5,6.5,ink,cut=.61)
                plate(0,14.5,13,.6,3.4,band)
                if web:
                    plate(0,16,9,3.6,6.2,ivory,cut=1.5)
                    ring((0,0,18),Z,.6,2.6,teal,n=8)


def wings():
    with part('Wings',O,node('Mount',O,None)):
        for s in (-1,1):
            p = [(0,0),(12,12),(80,31),(47,2),(13,-6)]
            profile([(s*x,z) for x,z in p],5,iron)
            for i in range(4):
                a=10+14*i
                profile([(s*x,z) for x,z in [(a,9+i*4),(a+13,13+4*i),(a+4,-14+i*5),(a-5,-15+i*5)]],6,ivory)
            rod((s*4,0,11),(s*77,0,32),2,teal)
        plate(0,0,19,29,13,rubber)
        plate(0,1,9,15,14,gold)


def winch():
    with part('Winch',O,node('Mount',O,None)):
        plate(0,0,30,22,7,ink,cut=4)
        for s in (-1,1):
            for r,w,c in [(10,9,steel),(9,10,iron),(7,11,ink),(5,12,teal),(3.5,13,rubber)]:
                ring((s*10,0,1),Y,w,r,c,n=16)
            bolt((s*10,6.5,1),Y,2)
            rod((s*17,0,5),(s*23,0,15),2,iron)
            rod((s*23,0,15),(s*26,0,20),2.4,gold)


def frontier():
    """Rogue's old six-shooter. Keep the hand and animation axes of the revolver."""
    root = held((1,0,-10),None,(-33,0,0))
    blue, edge = '414153', '767589'
    with part('Frame',O,root):
        # Long exposed tapered barrel, half-moon sight and offset ejector.
        tube(-22,21.9,1.39,blue,end=1.78,hole=.96,n=32)
        tube(-32.93,.21,1.41,edge,hole=.96,n=32)
        tube(-32.81,.22,.97,ink)
        for x in [-31.97,-31.62,-16.2,-15.85]:
            tube(x,.14,1.46 if x < -30 else 1.75,gold,n=32)
        profile([(-31.46,1.33),(-30.78,2.19),(-29.86,2.53),(-28.85,2.53),
                 (-27.94,2.12),(-27.55,1.39)],.54,edge)
        plate(-28.14,1.95,.32,.61,.58,gold)
        tube(-20.55,13.5,.87,blue,-1.75,1.09,hole=.57)
        tube(-27.52,.61,.9,edge,-1.75,1.09)
        tube(-26,.34,1.13,blue,-2.37,1.5)
        tube(-14,.87,1.81,edge)
        # Arched recoil shield and narrow top strap.
        plate(-7,2.33,13.3,1.6,3.18,blue,cut=.74)
        plate(-7,3.11,11,.14,.65,ink)
        for s in [-1,1]:
            plate(-7,3.11,11,.09,.15,edge,1.38*s)
        plate(-12.42,-1.25,2.46,7.48,4.25,blue,cut=1.12)
        plate(-6.84,-5.1,13.86,1.78,3.74,blue,cut=.8)
        for x,w,r,r2 in [(-1.76,1.35,4.25,4.12),(-.71,.78,4.12,3.76),
                         (.26,1.18,3.76,2.56),(1.09,.5,2.56,1.33)]:
            tube(x,w,r,blue,-1.22,end=r2,n=32)
        profile([(-2,2.85),(.42,2.64),(2,.69),(2.6,-2.4),(3.5,-4.1),
                 (2.72,-6.21),(-1.5,-7.15),(-2.93,-5.46)],4.08,blue)
        # Flared single-action grip with dark walnut scales and an inlaid coin.
        butt = [(-2.21,-5.27),(3.34,-3.74),(3.18,-5.51),(3.7,-8.69),
                (4.94,-12.29),(6.25,-14.06),(8.28,-15.84),(8.11,-16.91),
                (1.05,-17.74),(.17,-17.32),(-.11,-12.66),(-.85,-9.34),(-2.73,-7.45)]
        profile(butt,3.69,blue)
        for s in [-1,1]:
            detail.panel(butt,1.85,s,.44,hide,.075)
            with turn(Y,-.31,(2.58,2.39*s,-11.74)):
                ring((0,0,0),Y,.16,1.26,ink,32)
                ring((0,.1*s,0),Y,.15,1.13,brass,32)
                ring((0,.19*s,0),Y,.1,.95,gold,32)
                star = [(cos(i*pi/5+pi/2)*r,sin(i*pi/5+pi/2)*r)
                        for i,r in enumerate([.83,.36]*5)]
                profile(star,.12,ink,.26*s)
                for z in [-2.7,2.7]:
                    bolt((0,0,z),Y,.29)
            for x,z in [(-12.51,-2.85),(-1.32,-4.42),(.95,-4.12)]:
                bolt((x,2.15*s,z),Y,.36)
            plate(-7,-5.4,7.41,.12,.13,brass,1.9*s)
            plate(-7,2.71,8.3,.09,.12,gold,1.61*s)
            for x in [-9.4,-7,-4.6]:
                profile([(x-.91,2.05),(x,2.33),(x+.91,2.05),(x,1.77)],.1,edge,s*1.61)
        # Rounded trigger bow, swept trigger, and the cylinder pin.
        ring((-5.45,0,-7.27),Y,1.39,3.07,blue,32,hole=2.62)
        plate(-2.57,-7.02,1.01,2.08,1.5,blue)
        profile([(-4.54,-5.53),(-4.02,-6.77),(-4.29,-7.86),(-5.8,-8.91),
                 (-5.01,-7.67),(-4.95,-6.8),(-5.64,-5.53)],.83,edge)
        tube(-13.93,2.2,.51,edge,-3.13)
        tube(-15.15,.58,.73,blue,-3.13)
    with part('Cylinder',(-7,0,-1.22),root):
        # Six scalloped flutes cut into the silhouette of the blued drum.
        def section(x, depth):
            return [(x,r*cos(a),-1.22+r*sin(a)) for i in range(72)
                    for a in [i*tau/72] for r in [3.68-depth*max(0,cos(6*a))]]
        loft([section(x,d) for x,d in [(-11.32,.58),(-6,.58),(-5.51,.41),
                                        (-5.17,.18),(-5.02,0),(-2.39,0)]],blue,
             facets=[ink if i%12 in (0,11) else edge if i%12==3 else blue for i in range(72)])
        for x in [-3.83,-3.53]:
            tube(x,.11,3.7,gold,-1.22,n=48)
        for i in range(6):
            with turn(X,(i+.5)*tau/6,(0,0,-1.22)):
                tube(-11.34,.09,.96,ink,2.37,n=16)
                tube(-2.33,.13,.87,brass,2.37,n=16)
                plate(-4.22,3.67,.5,.1,.92,ink)
    with part('Hammer',(1,0,0),root):
        profile([(-.71,-1.74),(1.52,-1.05),(1.99,1.43),(3.33,2.65),(5.71,3.21),
                 (5.83,4.06),(4.06,3.96),(2.28,3.36),(.82,2.36),(-.41,2.23)],1.31,edge)
        plate(4.76,3.74,2.41,.7,2.15,blue)
        for i in range(7):
            plate(3.81+i*.31,4.12,.15,.15,2.08,edge)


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


assets = {'grenade':grenade,'web':lambda: grenade(True),'wings':wings,'winch':winch,'grapple':grapple,'launcher':launcher,'demolisher':demolisher,'whip':whip,
          'marksman':marksman,'autocannon':autocannon,
          'minigun':minigun,'sentry':sentry,
          'shotgun':shotgun,'mirage':mirage,'sniper':sniper,'revolver':revolver,'frontier':frontier,
          'katana':katana,'coin':coin,'beacon':beacon,'hammer':hammer}
