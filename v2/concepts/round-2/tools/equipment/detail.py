"""Surface relief, fittings and trim for the Ink weapon studies (centimetres)."""
from ink import *


def panel(points, y, sign, thickness=.24, color=ivory, bevel=.12):
    """Raised side panel with an ink gasket and a narrow, light-catching bevel."""
    cx, cz = (sum(p[i] for p in points)/len(points) for i in (0, 1))
    def row(depth, inset):
        return [(x+(cx-x)*inset, sign*(y+depth), z+(cz-z)*inset) for x,z in points]
    loft([row(-.18,0), row(0,0), row(.06,bevel), row(thickness,bevel),
          row(thickness+.08,bevel*1.65)], color, [ink,ink,shade,shine])


def slot(x, z, w, h, y, c=steel):
    plate(x,z,w,h,.19,ink,y,h*.36)
    plate(x,z-.21*h,w*.83,h*.19,.22,c,y)


def shell(x, width, radius, sectors, color=ivory):
    """Individual curved armour tiles. Recessed joints follow the cylinder."""
    for i in range(sectors):
        with turn(X, tau*i/sectors):
            def row(dx, r, angle):
                return [(x+dx, t*sin(j*angle/4), t*cos(j*angle/4))
                        for t, steps in [(r,range(-4,5)),(radius-.22,range(4,-5,-1))]
                        for j in steps]
            a = pi/sectors
            b = width/2
            loft([row(-b,radius,a-.008),
                  row(.32-b,radius+.19,a-.026),row(b-.32,radius+.19,a-.026),
                  row(b,radius,a-.008)],iron,[shade,color,shine])
            for dx in (.84-b,b-.84):
                bolt((x+dx,0,radius+.19),Z,.36)


def launcher_trim():
    # The shoulder tube ends inside its broad nose collar.
    for x,w,r,c in [(-54.5,.8,10.56,iron),(-53.14,.24,10.63,brass),
                    (-49.34,.35,10.6,steel),(-47.1,.47,9.79,steel),
                    (-44.5,1.26,9.69,ivory),(-38.36,.6,9.58,steel),
                    (-14,.4,9.5,ink),(8.06,.36,9.55,iron),
                    (38,.5,9.84,steel),(40.7,.5,9.85,steel),(59,.74,9.65,gold),
                    (68.42,.48,10.72,iron),(71.73,.27,10.76,steel)]:
        tube(x,w,r,c,n=40,hole=r-.65)
    for x,w,r in [(-27,20.6,9.3),(-10,7.7,9.35),(50,16.7,9.36)]:
        shell(x,w,r,8)
    for i in range(12):
        with turn(X,i*tau/12):
            bolt((-51,0,10.57),Z,.48)
            plate(-41.4,9.33,4.8,.42,1.62,iron)
            plate(-41.4,9.56,3.6,.08,.64,ink)
    for s in (-1,1):
        # Offset steel buckle framing the saddle strap, with punched stitch rows.
        y = 10.52*s
        plate(-2,1,5.9,3.3,.48,ink,y,.42)
        plate(-2,1,5.48,2.95,.54,steel,y,.4)
        plate(-2,1,4.72,2.18,.61,ink,y)
        plate(-2,1,4.24,1.95,.68,hide,y)
        rod((-4.87,y*1.037,1),(.87,y*1.037,1),.34,steel)
        plate(-2,.46,.5,1.7,.75,gold,y)
        for x in (-3.91,-.09):
            for j in range(11):
                plate(x,-.92-.78*j,.12,.4,.12,'d39863',s*10.32)
        for j in range(4):
            ring((-2,10.32*s,-2-j*1.8),Y,.14,.24,ink,10)
        for x in (-27,50):
            slot(x,0,9,2,9.54*s,gold)
            plate(x-3,0,1.44,1.52,.38,gold,9.59*s)
            for j in range(4):
                plate(x+1.25*j-1.63,1.92,.42,1.13,.36,iron,9.25*s)
        panel([(-23,8.5),(-21,11.4),(-13,11.4),(-11,9.1)],3.54,s)
        panel([(-17,16),(-15,18.35),(-4.3,18.35),(-2.4,16)],4.59,s,.18,ivory)
        slot(-9.7,17.08,6,.85,s*4.95,gold)
        for x in (-16,-4):
            bolt((x,s*4.72,16.4),Y,.54)
        for x in (-17.38,-1.64):
            plate(x,11.62,3.78,2.31,.48,steel,4.61*s)
            bolt((x,s*4.98,11.62),Y,.58)
        for x in (-20,-12,4):
            plate(x,9.62,4.84,2.52,.56,iron,3.59*s)
            bolt((x,3.97*s,9.64),Y,.54)
        for x in (-14.84,-4.23):
            bolt((x,2.99*s,18.04),Z,.53)
        plate(-9.53,18.09,9.63,.28,.51,steel,s*3.14)
        for x in (19,24,29,34,39,44):
            plate(x,-9.58,3.6,3,1,iron,5.27*s)
    plate(-30,9.59,14,.71,3.8,ink)
    for j in range(6):
        plate(-35+2*j,10,1.2,.65,3.82,steel)
    plate(-2.37,16.9,.81,1.47,5.8,iron)
    plate(-1.94,16.9,.12,.77,3.32,yellow)
    plate(-1.83,17,.15,.33,2.53,shine)
    for x in (-39,-17,41):
        tube(x,.48,9.65,ink,hole=9,n=32)
        for i in range(8):
            with turn(X,tau*i/8):
                plate(x,9.61,1.92,.48,1.57,iron)
                bolt((x,0,9.95),Z,.5)


def motor_trim(deployed):
    for x,w,r,c in [(-27.6,.68,11.72,ink),(-25.56,.62,11.7,gold),
                    (-15.39,.78,11.35,iron),(-14.79,.3,11.36,steel),
                    (4.6,.48,11.38,gold),(5.2,.55,11.46,ink),
                    (10.4,1.2,11.48,iron),(11.1,.27,11.52,steel)]:
        tube(x,w,r,c,n=24,hole=r-.84)
    for i in range(12):
        with turn(X,tau*i/12):
            plate(-23,11,4.67,.88,3.18,iron)
            plate(-22.82,11.43,3.81,.21,2.32,ink)
            for x in (-23.88,-22.82,-21.76):
                plate(x,11.58,.35,.22,2.23,steel)
            bolt((-26.55,0,11.62),Z,.47)
            plate(7.92,11,3.8,.95,3.78,ivory)
            bolt((7.92,0,11.5),Z,.47)
    for s in (-1,1):
        panel([(-22,1),(-22,6),(-20,8.1),(-14,8.1),(-12,6),(-12,1)],10.71,s)
        for j in range(3):
            slot(-17.2,2.64+j*1.61,6.67,.96,s*11.1)
        panel([(-13,-10.84),(-13,-6),(-10,-4.78),(-1,-4.78),
               (1,-7),(1,-10.84)],8.55,s)
        plate(-6,-8.87,9.94,4.1,.4,ink,8.87*s)
        for j in range(6):
            x = -10.32+j*1.43
            profile([(x,-10.26),(x+.68,-10.26),(x+1.32,-7.39),(x+.64,-7.39)],.24,iron,s*9.13)
        for x in (-11.54,-.45):
            bolt((x,8.92*s,-6.61),Y,.46)
        for j in range(3):
            slot(8,-2.46+j*1.4,3.56,.79,s*11.58)
        if not deployed:
            ring((-10,7.93*s,17),Y,1.94,1.61,iron,12)
            bolt((-10,8.95*s,17),Y,.76)
            ring((-10,9.61*s,10.12),Y,1.24,2.4,ink)
            ring((-10,10.2*s,10.12),Y,.53,1.95,steel)
            bolt((-10,10.59*s,10.12),Y,1.05)
            ring((-10,6.03*s,19),Y,1.02,1.93,gold)
            ring((-10,5.39*s,19),Y,.31,1.91,steel)
    if not deployed:
        for i in range(-5,6):
            ring((-10,i*.88,19),Y,.69,1.68,rubber,16)
        for s in (-1,1):
            panel([(12,-2.12),(18.57,-2.12),(20.18,-4.07),(20.18,-6.02),
                   (13.48,-6.02)],3,s,.24)
            bolt((17.82,s*3.36,-4.06),Y,.66)
            profile([(18,-4),(24,-4),(25,-6),(27,-14),(26,-17),
                     (18,-18),(18,-16),(25,-15),(23,-6)],1.14,iron,1.64*s)
            plate(22,-5.04,3.1,.74,1.33,gold,1.64*s)
            bolt((24.78,s*2.28,-15.96),Y,.49)
    panel([(-23,-5.36),(-23,.94),(-11,.94),(-11,-4.19),(-12,-5.36)],12.08,1)
    for j in range(3):
        slot(-17,-.38-j*1.67,8.64,.89,12.46)
    tube(13.55,.32,8.43,steel,hole=7.8,n=32)
    tube(13.84,.44,7.91,ink,hole=7.3,n=32)
    plate(14.29,8.28,.42,1.99,5.42,ink)
    plate(14.55,8.28,.24,1.17,4.32,gold)
    plate(14.7,8.46,.12,.41,3.67,shine)


def feed_belt(deployed):
    # Stand the belt clear of the tripod's elevation hinge.
    offset = 4.55 if deployed else 0
    if deployed:
        plate(-17,.75,12,3.1,6.4,iron,-13.59)
    for x in (-22.73,-11.43):
        plate(x,-2.3,1.51,9.94,4.1+offset,iron,-11.31-offset*.5)
        bolt((x,-13.42-offset,.41),Y,.57)
    for i in range(10):
        y,z = -12.4-2.2*sin(i*.39)-offset,.7-2.06*i
        tube(-17,8,.99,gold,z,y,n=12)
        tube(-21.6,1.6,.53,brass,z,y,end=.98,n=12)
        for x in (-20,-14.3):
            tube(x,.42,1.04,iron,z,y,n=12)
        tube(-12.9,.32,.71,brass,z,y,n=12)
        tube(-17.76,.78,1.08,brass,z,y,n=12)
        tube(-13.44,.24,1.08,steel,z,y,n=12)
        if i:
            plate(-15.61,z+1,2,1.4,1.1,rubber,y)


def rotor_trim():
    for i in range(6):
        with turn(X,tau*i/6):
            for x,w,r,c in [(-86.39,.36,2.85,ink),(-85.1,.38,3.01,brass),
                            (-78.6,.53,2.76,steel),(-35,.88,2.84,gold),(-31,6.8,2.93,rubber)]:
                tube(x,w,r,c,6,n=16,hole=2)
            for j in range(4):
                tube(-29-j*1.24,.52,3.06,iron,6,n=16,hole=2.61)
    for x in (-81,-64,-44,-34):
        tube(x,3.98,9.53,ink,hole=8.26)
        for side in (-1,1):
            tube(x+1.77*side,.35,9.69,steel,hole=9.18)
        for i in range(8):
            with turn(X,tau*i/8):
                plate(x,9.29,2.93,1.12,6.98,ivory)
                bolt((x,0,9.89),Z,.86)
                plate(x-.93,9.87,.22,.13,4.88,shade)


def buttstock(rifle):
    # Two distinct silhouettes. Hacker's long rifle has an open triangular stock.
    if rifle:
        profile([(4,2),(8,3),(26,2),(31,4),(33,1),(33,-1),(8,-1),(4,-3)],4.8,iron)
        profile([(11,0),(16,0),(30,-8),(33,-8),(33,-11),(28,-11),(11,-2)],4,ivory)
        plate(30,-4.2,4.2,12,5.5,rubber)
        plate(22,2.94,15,2.24,5.62,ivory,cut=.9)
    else:
        profile([(3,2),(9,4),(31,1.4),(33,-10),(25,-10),(11,-4),(3,-4)],6,ivory)
        plate(28.45,2.19,6,2.89,6.16,ivory)
    plate(33,-4.4,3.4,13.2,7,iron,cut=1.3)
    plate(34.4,-4.4,1.55,13.13,7.07,rubber,cut=.71)
    for i in range(8):
        plate(35.18, .75-i*1.48,.29,.73,6.35,iron)
    for s in (-1,1):
        if rifle:
            panel([(26,1),(28,4.35),(32,4.35),(33,2),(33,-10.11),(27,-10.11),
                   (26,-7.15),(29,-7.15),(29,.33)],2.85,s)
            panel([(11,1.89),(16,1.89),(16,-3.19),(13,-3.19),(11,-1.62)],2.49,s)
            for x,z in [(14,-.72),(30,2.2),(30,-8.67)]:
                bolt((x,3.16*s,z),Y,.73)
            slot(21,2.92,10,.81,2.84*s)
        else:
            panel([(11,.32),(16,1.22),(30,1.22),(30,-8.81),(24,-8.81),(11,-3.19)],3,s,.18,iron)
            profile([(15,-.12),(28,-.12),(28,-7.58),(24,-7.58),(15,-3)],.24,rubber,s*3.29)
            for i in range(5):
                x = 16+2.08*i
                profile([(x,-.75),(x+.84,-.75),(x+2.74,-3.8),(x+1.88,-3.8)],.31,steel,s*3.36)
            profile([(9,2.81),(23,2.19),(25,3.78),(31,3.78),(31,1.1),(9,.98)],.42,ink,s*3)
            profile([(11,2.28),(23,1.9),(25.56,3.36),(29,3.36),(29,1.45),(11,1.45)],.53,yellow,s*3)
            for z in (.44,-7.6):
                bolt((30.74,3.14*s,z),Y,.51)
        for z in (0,-8):
            bolt((33,3.57*s,z),Y,.51)


def action(rifle):
    buttstock(rifle)
    plate(-11,-1,34,10,6.5,rubber,cut=1.6)
    plate(-13,3.6,33,1.8,4,rubber)
    for i in range(12):
        plate(-27.5+i*2.41,4.52,1.68,.73,4.23,iron)
    for s in (-1,1):
        panel([(-30,1),(-27,3.71),(-4,3.71),(3,2.92),(6,1),(5,-2.42),
               (-4,-2.42),(-7,-5.87),(-24,-5.87),(-30,-2.61)],3.32,s,.28)
        panel([(4,3),(8,4.11),(11,2.1),(10,-2.22),(7,-3.81),(3,-3.81),(1,0)],3.29,s,.22)
        profile([(-26,-1.25),(-22,-1.25),(-19,-3.67),(-10,-3.67),(-11,-4.46),
                 (-20,-4.46),(-22.74,-1.83),(-26,-1.83)],.18,shade,s*3.66)
        plate(-14,.64,15.93,2.99,.3,ink,s*3.72)
        plate(-14,.64,14.94,2.27,.36,steel,s*3.78)
        plate(-17,.64,8.5,1.97,.4,iron,s*3.81)
        slot(-12,.5,8,.94,s*4.04,gold)
        for j in range(3):
            x = -5.34+1.52*j
            profile([(x,.78),(x+.7,.78),(x+1.67,2.31),(x+.97,2.31)],.24,rubber,s*3.67)
        for x,z in [(-25,1.4),(-22,-3.51),(-8,-2.88),(6.51,-.31)]:
            bolt((x,s*3.72,z),Y,.61 if x<0 else .91)
        plate(-10,-5.44,3.91,1.62,.4,iron,s*3.42)
        plate(-10,-5.43,2.6,.71,.56,gold,s*3.42)
    if rifle:
        rod((-7,-3.83,1.21),(-4.15,-6.62,.44),.53,steel)
        ring((-4,-6.39,.34),Y,2.8,1.13,iron,12)
        ring((-4,-7.84,.34),Y,.24,1.14,gold,12)
        bolt((-4,-8.01,.34),Y,.64)
    else:
        plate(-17,.5,4.64,1.12,1.18,iron,-4.32)
        plate(-17,.5,3.46,.59,1.26,gold,-4.32)


def shotgun_trim():
    plate(10,4.03,9.36,.54,5.64,iron)
    plate(10,4.32,7.92,.28,3.87,rubber)
    for x in (6.51,13.41):
        bolt((x,0,4.51),Z,.52)
    for s in (-1,1):
        plate(10.1,4.49,8.07,.14,.24,gold,2.02*s)
    # Paired tubes sit in a common figure-eight band. Cap the lower magazine.
    for x,w in [(-62.08,2.62),(-54.77,1.34)]:
        plate(x,-1.81,w,1.56,4.26,iron)
        for z in (0,-3.6):
            tube(x,w,2.23,ivory,z,hole=1.59)
            tube(x-w*.46,.26,2.29,brass,z,hole=1.92)
        for s in (-1,1):
            bolt((x,s*2.19,-1.85),Y,.64)
    tube(-63.74,.62,1.75,steel,-3.6,n=12)
    tube(-64,.37,1.27,ink,-3.6)
    tube(-64.24,.21,.75,gold,-3.6,n=8)
    tube(-64,.38,1.73,steel,hole=1.29)
    for s in (-1,1):
        panel([(-56,0),(-56,2),(-53,4),(-29,4),(-26,1),(-28,-.35),(-54,-.35)],2.89,s)
        for i in range(5):
            slot(-51+4.82*i,1.84,3.65,1.26,3.39*s)
        bolt((-54.48,3.38*s,1.38),Y,.47)
        plate(-52.7,4.6,3.1,2.77,.57,iron,1.65*s)
        plate(-3,5.6,2.95,1.2,.26,steel,2.36*s)
    plate(-41,3.55,28,1.3,4.21,rubber)
    for i in range(10):
        plate(-53+i*2.41,4.38,1.68,.74,4.28,steel)


def lens(x, r, direction):
    """Faceted amber glass and a reflected crescent inside a recessed rim."""
    z = 10.4
    tube(x,.23,r,brass,z)
    tube(x+.12*direction,.1,r*.92,gold,z)
    with turn(Z,pi/2,(x+.25*direction,0,z)):
        profile([(-.8*r,-.25*r),(-.46*r,-.74*r),(.6*r,.45*r),(.34*r,.74*r)],.16,yellow)
        profile([(-.26*r,-.83*r),(.41*r,-.68*r),(.83*r,-.09*r),(.78*r,.25*r)],.15,brass)
        ring((-.39*r,-.13*direction,.42*r),Y,.16,.21*r,shine,16)
        ring((-.06*r,-.14*direction,.59*r),Y,.14,.09*r,shine,12)


def scope_trim():
    for x,w,r,c in [(-38.9,.67,4.86,iron),(-37.01,.48,4.79,gold),(-32,.5,4.57,shade),
                    (-28.7,2.6,3.56,steel),(-20,.54,3.11,brass),(-9,.54,3.12,brass),
                    (1,.61,4.33,iron),(8,.28,4.44,ink),(12.7,.83,4.67,steel)]:
        tube(x,w,r,c,10.4,hole=r-.72)
    tube(-39.68,1.11,4.6,ink,10.4,hole=3.81)
    tube(13.77,1.68,4.47,ink,10.4,hole=3.37)
    tube(14.55,.18,4.21,steel,10.4,hole=3.65)
    lens(-39.56,3.8,-1)
    lens(13.65,3.39,1)
    for s in (-1,1):
        ring((-15,s*4.62,10.4),Y,.33,1.98,gold,24)
        ring((-15,s*4.82,10.4),Y,.28,1.61,iron,24)
        bolt((-15,s*5,10.4),Y,.85)
        for x in (-25,-4):
            plate(x,10.4,3.72,2.51,1.08,iron,s*3.78)
            bolt((x,4.41*s,10.4),Y,.72)
            plate(x,5.71,5.3,1.33,.58,rubber,2.59*s)
    for i in range(16):
        with turn(X,tau*i/16,(0,0,10.4)):
            plate(10.87,4.55,2.54,.28,.66,iron)
            for x in (-25,-4):
                plate(x,3.99,2.67,.26,.47,iron)
            if i%2==0:
                for x in (-34.56,4.56):
                    bolt((x,0,4.36),Z,.39)
        with turn(Z,tau*i/16,(-15,0,0)):
            plate(2.4,14.07,.27,1.43,.51,iron)
            plate(2.47,15.41,.11,.39,.28,ivory if i%4 else yellow)
    ring((-15,0,15.71),Z,.48,2.16,steel,24)
    bolt((-15,0,15.95),Z,1.3)


def rifle_trim():
    tube(-90.6,.92,2.5,iron,hole=1.2)
    tube(-91.02,.25,2.35,steel,hole=1.4)
    for i in range(6):
        with turn(X,tau*i/6):
            for x in (-88,-86,-84):
                plate(x,2.38,1.16,.19,1.53,ink)
            plate(-31,3.32,4.8,.38,1.74,iron)
    for x in (-79,-75,-67,-63):
        tube(x,.46,1.81,steel,hole=1.39)
    for s in (-1,1):
        plate(-17,-7.71,10.71,3.13,.47,ink,s*2.98)
        slot(-17,-7.64,6.61,1.54,s*3.29,gold)
        plate(-17,-11.83,9.01,.55,.36,steel,s*3.03)
        plate(-41,-.32,5.47,3.29,.83,ink,s*4.71)
        plate(-41,-.32,4.81,2.63,.97,gold,s*4.77)
        slot(-41,-.32,3.36,1.63,s*5.34,brass)


def revolver_frame():
    # A swept wood butt, with the backstrap continuing into the frame.
    grip_shape = [(-2.93,-4),(-.38,-1.5),(3.3,-2.3),(3.6,-6.1),(5.7,-13.3),
                  (7.14,-15.32),(6.62,-16.82),(.54,-17.41),(-.31,-16.69),
                  (-.21,-14.01),(-1.48,-8.9),(-3.51,-7.33)]
    profile(grip_shape,3.64,iron)
    for s in (-1,1):
        panel(grip_shape,1.83,s,.28,hide,.082)
        with turn(Y,-.29,(1.4,2.21*s,-10.53)):
            # Cross-hatching is inset into the grip panel.
            profile([(-1.58,-3.6),(1.66,-3.6),(1.67,3.61),(-1.58,3.61)],.15,'633628')
            for i in range(-4,5):
                for slope in (-1,1):
                    z = i*.76
                    rod((-1.52,.09*s,z-.49*slope),(1.51,.09*s,z+.49*slope),.054,hide,6)
            ring((0,.16*s,.61),Y,.23,1.14,brass)
            ring((0,.29*s,.61),Y,.12,.91,ink)
            profile([(-.72,.62),(0,1.38),(.72,.62),(0,-.13)],.14,gold,.38*s)
        profile([(.58,-15.32),(6.68,-14.73),(6.68,-16.24),(.58,-16.98)],.34,gold,2.09*s)
        for x,z in [(1.34,-16.04),(5.81,-15.67)]:
            bolt((x,2.32*s,z),Y,.36)
    # Rounded trigger bow and curved trigger.
    profile([(-9.54,-4.48),(-9.24,-8.64),(-8.12,-10.09),(-6.55,-10.58),
             (-3.4,-10.58),(-1.74,-9.78),(-.55,-7.82),(-.6,-5.29),(-1.47,-5.29),
             (-1.61,-7.47),(-2.57,-9.08),(-3.91,-9.71),(-6.67,-9.71),
             (-7.82,-9.24),(-8.56,-8.11),(-8.6,-4.48)],1.85,iron)
    profile([(-5.51,-5),(-4.61,-6.81),(-4.76,-7.88),(-5.59,-9.02),
             (-4.12,-8.32),(-3.53,-6.7),(-3.96,-5)],1.03,gold)
    # Stepped shroud, lower rib and separate front blade.
    tube(-20,15.87,1.57,iron,hole=1.02)
    tube(-27.54,.91,1.84,gold,hole=1.06)
    tube(-27.91,.49,1.55,ink,hole=1.01)
    plate(-19.99,.6,14.78,4.48,4.22,iron,cut=1.17)
    plate(-19.88,-2.4,14.88,1.69,4.35,iron)
    plate(-18.41,2.54,17.69,1.12,4.43,ivory)
    plate(-13,-.5,2.86,7.71,5.32,iron)
    plate(-6,-4.48,14.24,2.04,4.69,ivory)
    plate(-6,2.78,15,1.14,4.81,rubber)
    plate(0,-1,5,7,5.3,ivory)
    profile([(1,-1.6),(3,-2.3),(5,-2.3),(4.11,-3.8),(1,-4.51)],5.24,iron)
    for s in (-1,1):
        bolt((2.59,s*1.72,.49),X,.51)
        plate(2.61,-1.24,.4,1.24,.55,iron,1.76*s)
    profile([(-27,2.9),(-25.34,4.69),(-24.11,4.69),(-24,2.86)],1.19,ink)
    plate(-24.29,4.59,.72,.66,.8,gold)
    for j in range(6):
        plate(-22.66+2.19*j,3.21,1.56,.52,3.06,iron)
    for s in (-1,1):
        panel([(-27.61,-.92),(-27.61,1.29),(-26.28,2.97),(-14.07,2.97),(-14.07,-.92)],2.1,s)
        for x in (-25,-20.91,-16.82):
            slot(x,1.89,3.42,.58,s*2.55)
            slot(x,-2.38,3.58,.83,s*2.23,brass)
        slot(-20.43,.21,10.42,.93,s*2.54,gold)
        panel([(-14.87,2.32),(-14.18,3.46),(-11.59,3.46),(-11.59,-5.42),
               (-13.46,-5.42),(-14.87,-3.71)],2.66,s,.27)
        panel([(-11.66,-4.15),(-1.42,-4.15),(-1.42,-5.81),(-10.87,-5.81)],2.36,s,.21)
        panel([(-2.65,3.11),(.62,3.11),(2.92,.27),(3.38,-2.26),(5.01,-2.26),
               (4.21,-3.94),(1.17,-4.28),(-1.91,-6.71),(-2.65,-5.54)],2.61,s,.23)
        profile([(-2,-5.32),(1.44,-3.36),(4.45,-2.89),(3.14,-3.64),
                 (1.31,-3.88),(-2,-6.37)],.18,gold,2.94*s)
        for x,z in [(-13.08,1.26),(-13.08,-3.23),(-.48,1.04),(1.68,-2.02),(-8,-4.92)]:
            bolt((x,3.03*s if x!=-8 else 2.68*s,z),Y,.58)
        ring((-.59,s*2.97,-2.37),Y,.47,1.21,iron,16)
        bolt((-.59,3.33*s,-2.37),Y,.82)


def drum():
    tube(-7,9.21,3.84,ivory,-1.22,n=36)
    for x in (-11.25,-2.75):
        tube(x,.64,4.03,iron,-1.22,n=36)
        tube(x,.19,4.06,brass,-1.22,n=36)
    for i in range(6):
        with turn(X,tau*i/6,(0,0,-1.22)):
            plate(-7.84,3.79,5.89,.37,1.85,shade)
            plate(-7.84,3.98,5.62,.11,1.37,iron)
            plate(-7.84,4.06,5.13,.09,.43,brass,-.31)
            plate(-3.84,3.79,.77,.19,.96,ink)
            tube(-2.36,.23,1.05,brass,2.41,n=16)
            tube(-2.21,.13,.88,gold,2.41,n=16)
            tube(-2.12,.17,.46,iron,2.41,n=12)
