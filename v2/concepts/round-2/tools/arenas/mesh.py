"""Arena mesh construction in Godot metres. Blender axes are applied at commit."""
from math import cos, sin, tau, pi
from random import Random
import bpy
from mathutils import Vector as V, Matrix

X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
I = Matrix.Identity(3)
rng = Random()
parts = {}
materials = {}
CELL = 280
INK, GUN, ALLOY = '132039', '384965', '8595ac'
WHITE, BRASS, YELLOW, ORANGE = 'ecede5', 'c48141', 'ffbd28', 'f06124'
AMBER, BLUE, MINT, LILAC, PINK = 'ffb73c', '46c6ff', 'c4ff39', 'c689ff', 'ff3186'


def turn(axis, angle):
    return Matrix.Rotation(angle, 3, axis)


def reset(seed):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    parts.clear()
    materials.clear()
    rng.seed(seed)


def swatch(color, brightness=1):
    if isinstance(color, tuple):
        return color
    return tuple(((c/255 + .055)/1.055)**2.4 * brightness for c in bytes.fromhex(color)) + (1,)


def surface(name):
    if name not in materials:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        tree = m.node_tree
        bsdf = next(n for n in tree.nodes if n.type == 'BSDF_PRINCIPLED')
        paint = tree.nodes.new('ShaderNodeVertexColor')
        paint.layer_name = 'Pigment'
        paint.location = (-420, 260)
        tree.links.new(paint.outputs[0], bsdf.inputs['Base Color'])
        if name == 'Light':
            tree.links.new(paint.outputs[0], bsdf.inputs['Emission Color'])
            bsdf.inputs['Emission Strength'].default_value = 2
        materials[name] = m
    return materials[name]


def solid(points, faces, color, finish):
    # Keep sectors separate for frustum culling and local editing.
    center = points[0]
    key = (finish, *(round(c/CELL) for c in center),CELL)
    verts, polys, colors = parts.setdefault(key, ([], [], []))
    start = len(verts)
    verts.extend((p.x, -p.z, p.y) for p in points)
    polys.extend(tuple(i+start for i in face) for face in faces)
    colors.extend([swatch(color)]*len(points))


CUBE = [(0,3,2,1), (4,5,6,7), (0,1,5,4), (1,2,6,5), (2,3,7,6), (3,0,4,7)]
SIGNS = [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),
         (-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]


def box(p, size, color, finish='Enamel', rot=I):
    h = V(size)*.5
    points = [V(p) + rot @ (V(c)*h) for c in SIGNS]
    solid(points, CUBE, color, finish)


def beam(a, b, w, color, finish='Enamel', depth=None):
    v = V(b)-V(a)
    rot = v.to_track_quat('Z','Y').to_matrix()
    box((V(a)+V(b))*.5, (w, depth or w, v.length), color, finish, rot)


def tube(p, r, h, color, finish='Enamel', n=16, top=None, rot=I):
    loop = [Z*cos(i*tau/n)+X*sin(i*tau/n) for i in range(n)]
    pts = [V(p)+rot@(v*rad+Y*y) for rad,y in [(r,-h*.5),(r if top is None else top,h*.5)] for v in loop]
    faces = [(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
    faces.extend([tuple(reversed(range(n))), tuple(range(n,n*2))])
    solid(pts, faces, color, finish)


def rim(p, radius, width, depth, color, finish='Enamel', rot=I, n=48, gap=0, steps=None):
    # Ring in the XY plane. A rotated ring also serves as a collar on a vertical pipe.
    for i in range(steps or n):
        pivot = rot @ turn(Z, (i+.5)*tau/n)
        box(V(p)+pivot@X*radius,(width, (radius+.5*width)*tau/n*(1-gap),depth),color,finish,pivot)


def commit(group=None):
    target = bpy.context.collection
    if group:
        target = bpy.data.collections.new(group)
        bpy.context.scene.collection.children.link(target)
    for (kind,x,y,z,cell),(points,faces,colors) in parts.items():
        mesh = bpy.data.meshes.new(f'{kind} {x} {y} {z} {cell}')
        mesh.from_pydata(points, [], faces)
        mesh.update()
        if mesh.validate():
            raise ValueError('Invalid geometry '+mesh.name)
        mesh.materials.append(surface(kind))
        paint = mesh.color_attributes.new(name='Pigment', type='FLOAT_COLOR', domain='POINT')
        paint.data.foreach_set('color', [c for color in colors for c in color])
        uv = mesh.uv_layers.new(name='Metres')
        for face in mesh.polygons:
            axis = max(range(3), key=lambda k: abs(face.normal[k]))
            for i in face.loop_indices:
                a,b,c = points[mesh.loops[i].vertex_index]
                uv.data[i].uv = [(b,c),(a,c),(a,b)][axis]
        obj = bpy.data.objects.new(mesh.name, mesh)
        target.objects.link(obj)
        if group:
            obj.name = group+" · "+mesh.name
    print('Chunks',len(parts),'faces',sum(len(p[1]) for p in parts.values()))
    parts.clear()
