"""Small faceted solids for Ink equipment. Design in cm, write metres.
Local -X points downrange. Z is up. Each articulated part is one mesh.
"""
from contextlib import contextmanager
from math import cos, sin, tau, pi
from mathutils import Vector as V, Matrix
import bpy
import bmesh
import finishes

ink, rubber, iron, steel, shine = '181321','302838','514859','93889a','fef5ed'
ivory, shade, gold, brass, yellow = 'ffe9d5','c8a998','ffb923','b36725','ffda18'
teal, ocean, red, hide = '24dbec','076583','d94732','955537'
X,Y,Z = V((1,0,0)),V((0,1,0)),V((0,0,1))
O = V((0,0,0))
frame = Matrix.Identity(4)
textured = False


def finish(c):
    if c in (ink, rubber):
        return 'Checkering'
    if c in (hide, '633628', 'bc8051', 'd39863'):
        return 'Saddle'
    if c in (ivory, shade, yellow, shine):
        return 'Ceramic'
    return 'Machined'


@contextmanager
def turn(axis, angle, at=O):
    global frame
    old = frame
    frame = frame @ Matrix.Translation(at) @ Matrix.Rotation(angle,4,axis)
    try:
        yield
    finally:
        frame = old


def node(name, at, parent, mesh=None):
    ob = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(ob)
    ob.parent = parent
    ob.location = (V(at) - (V(parent['origin']) if parent else O)) * .01
    ob['origin'] = list(at)
    ob.empty_display_size = .015
    return ob


@contextmanager
def part(name, at, parent=None):
    global vertices, faces, paints
    mesh = bpy.data.meshes.new(name)
    ob = node(name,at,parent,mesh)
    vertices, faces, paints = [], [], []
    yield ob
    mesh.from_pydata([(p-V(at))*.01 for p in vertices],[],faces)
    assert not mesh.validate(), name
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges), name
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    paint = mesh.color_attributes.new(name='Ink', type='BYTE_COLOR',domain='CORNER')
    key = V((-.38,-.4,.84))
    for poly, c in zip(mesh.polygons,paints,strict=True):
        n = poly.normal
        d = key.dot(n)
        value = 1 if d>.32 else .9 if d>-.14 else .76
        if c == shine:
            value = 1
        if c in (gold,steel,iron,brass) and .53<d<.76:
            value = 1.32
        if textured:
            if c == ivory and d < -.14:
                c = 'e5c1b3'
            if c == iron and .53 < d < .76:
                c = '766e84'
            if c in (gold, brass, iron, steel):
                value *= 1.12
        rgb = [int(c[i:i+2],16)/255 for i in (0,2,4)]
        color = (*(min(1, v*value + max(0,value-1)*.52) for v in rgb),1)
        for i in poly.loop_indices:
            paint.data[i].color_srgb = color
    mesh.color_attributes.active_color = paint
    if textured:
        finishes.apply(mesh, [finish(c) for c in paints])
    else:
        mesh.materials.append(bpy.data.materials['Ink enamel'])


def loft(sections, color, bands=None, wrap=False, facets=None):
    base = len(vertices)
    n = len(sections[0])
    for row in sections:
        assert len(row)==n
        vertices.extend(frame @ V(p) for p in row)
    for i in range(len(sections) if wrap else len(sections)-1):
        a = base+i*n
        b = base+((i+1)%len(sections))*n
        for j in range(n):
            k = (j+1)%n
            faces.append((a+j,a+k,b+k,b+j))
            paints.append(facets[j] if facets else bands[i] if bands else color)
    if not wrap:
        for a in (base,base+n*(len(sections)-1)):
            faces.append(tuple(range(a,a+n)))
            paints.append(color)


def ring(center, axis, length, radius, color, n=24, hole=0, end=None):
    axis = V(axis).normalized()
    u = axis.orthogonal().normalized()
    v = axis.cross(u)
    radial = [u*cos(tau*i/n)+v*sin(tau*i/n) for i in range(n)]
    def row(s,r):
        return [V(center)+s*axis*length/2+r*q for q in radial]
    rows = [row(-1,radius),row(1,end if end is not None else radius)]
    if hole:
        loft(rows+[row(1,hole),row(-1,hole)],color,[color,color,ink,color],True)
    else:
        loft(rows,color)


def tube(x, length, r, color, z=0, y=0, **kw):
    ring((x,y,z),X,length,r,color,**kw)


def rod(p,q,r,c,n=10):
    a,b = V(p),V(q)
    ring((a+b)/2,b-a,(b-a).length,r,c,n)


def profile(points, width, c, y=0):
    loft([[(x,t,z) for x,z in points] for t in (y-width/2,y+width/2)],c)


def plate(x,z,w,h,depth,c,y=0,cut=.35):
    a,b = w/2,h/2
    l,r,t,u = x-a,x+a,z+b,z-b
    k = min(cut,a*.8,b*.8)
    profile([(l+k,u),(r-k,u),(r,u+k),(r,t-k),(r-k,t),(l+k,t),(l,t-k),(l,u+k)],depth,c,y)


def bolt(p,axis=Y,r=.44):
    ring(p,axis,r*.5,r,ink,12)
    ring(p,axis,r*.62,r*.73,gold,6)
    ring(p,axis,r*.7,r*.34,rubber,6)


def hazard(x,w,r):
    # Sloping section lines alternate around the sleeve without a UV seam.
    rows = []
    for j in range(7):
        row = []
        for i in range(48):
            a = tau*i/48
            dx = 0 if j in (0,6) else -.96*sin(a)
            row.append((x+w*(j+dx)/6,r*cos(a),r*sin(a)))
        rows.append(row)
    loft(rows,rubber,[yellow,rubber]*3)


def grip(x,z,wood=False):
    with turn(Y,-.24,(x,0,z)):
        plate(0,-6,5.2,14,3.8,rubber,cut=1)
        for sign in (-1,1):
            y = sign*1.93
            plate(.1,-6.9,4.1,10.6,.3,hide if wood else iron,y,.8)
            if wood:
                profile([(-1,-6),(0,-4),(1,-6),(0,-8)],.18,gold,y*1.1)
                bolt((0,y*1.12,-10))
            else:
                for i in range(7):
                    plate(0,-5-i,3.8,.43,.38,ink,y)
        plate(.1,-12.7,5.6,1.4,4.2,gold if wood else shade)
    with turn(Y,0,(x,0,z)):
        profile([(-8,0),(-7,-4),(-5,-5),(2,-5),(2,-6),(-6,-6),(-8,-5),(-9,0)],2.1,iron)
        profile([(-4,0),(-4,-2),(-3,-4),(-4.5,-3),(-5,0)],1,gold)


def sights(x,z):
    plate(x,z,3.2,1.4,4.8,ink)
    for s in (-1,1):
        plate(x,z+1,2.1,2,.95,iron,s*1.77)
        plate(x+1.08,z+1.4,.15,.65,.53,yellow,s*1.77)
