"""Original, repeating surface paint for the Ink equipment. Blender includes NumPy."""
import bpy
import numpy as np

# Metallic, roughness, repeat distance (metres). Keep enough diffuse colour for Ink.
SURFACES = {
    'Ceramic': (.08, .44, .22),
    'Machined': (.49, .32, .18),
    'Checkering': (.02, .76, .083),
    'Saddle': (.0, .66, .135),
}
TEXTURED = {'marksman', 'autocannon', 'sniper', 'launcher', 'minigun', 'sentry', 'shotgun', 'mirage', 'demolisher', 'fangs', 'revolver', 'frontier'}


def tile(kind):
    """Draw wear in clusters, leaving broad clean areas for the stepped shadows."""
    size = 512
    y, x = np.indices((size, size))
    rng = np.random.default_rng(2417)

    def noise(step, width=None):
        w = width or step
        grid = rng.standard_normal((size//step, size//w))
        u, v = x % w / w, y % step / step
        a, b = x//w, y//step
        c, d = (a+1) % grid.shape[1], (b+1) % grid.shape[0]
        return ((1-v)*((1-u)*grid[b,a]+u*grid[b,c]) +
                v*((1-u)*grid[d,a]+u*grid[d,c]))

    grain = noise(1)
    patch = noise(32) + .5*noise(8)
    if kind == 'Checkering':
        # Moulded diamonds with a cut shadow and raised leading edge.
        seam = np.minimum((x+y) % 32, (x-y) % 32)
        value = np.select([seam < 4, seam < 8, seam > 27], [.54, 1, .68], .89)
        value += .023*grain
    elif kind == 'Saddle':
        line = y + 6*noise(32, 128) + 1.6*noise(8, 64)
        value = .93 + .047*noise(2, 32) + .027*grain + .036*patch
        value -= .19*(line % 25.6 < 2.4) + .17*(noise(2) > 1.65)
    else:
        steel = kind == 'Machined'
        value = .95 + .019*grain + .022*patch
        if steel:
            value += .06*noise(1, 64) + .035*noise(4, 128)
        # A few fine diagonal pen strokes on patches of worn paint.
        value -= .16*((patch < -1.15) & ((x+2*y) % 16 < 3))
        fleck = .65*noise(4) + .37*noise(2) + .21*grain + .29*patch
        chip = fleck > (1.47 if not steel else 1.68)
        # Long tapered scoring, including the bright lip of the cut.
        for _ in range(55 if steel else 32):
            a, b = rng.integers(size, size=2)
            length = rng.integers(8, 72)
            dx = np.arange(length)
            slope = rng.choice([-.14, -.45, -1.31, .28]) if not steel else -.05
            dy = np.rint(dx*slope).astype(int)
            chip[(b+dy)%size, (a+dx)%size] = True
            chip[(b+dy[:length//2]+1)%size, (a+dx[:length//2])%size] = True
        value[np.roll(chip, -2, axis=0)] = 1
        value[chip] = np.clip(.44 + .11*grain[chip], .18, .71)
    pixels = np.ones((size, size, 4), np.float32)
    pixels[:, :, :3] = np.clip(value, 0, 1)[:, :, None]
    if kind == 'Ceramic':
        pixels[chip, :3] *= [1, .72, .61]
    image = bpy.data.images.new('Ink '+kind, width=size, height=size, alpha=False)
    image.pixels.foreach_set(pixels.ravel())
    image.update()
    image.pack()
    return image


def material(kind):
    name = 'Ink '+kind
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    mat = bpy.data.materials.new(name)
    tree = mat.node_tree
    bsdf = next(n for n in tree.nodes if n.type == 'BSDF_PRINCIPLED')
    metal, rough, _ = SURFACES[kind]
    bsdf.inputs['Metallic'].default_value = metal
    bsdf.inputs['Roughness'].default_value = rough
    tex = tree.nodes.new('ShaderNodeTexImage')
    tex.image = tile(kind)
    tex.location = (-750, 200)
    paint = tree.nodes.new('ShaderNodeVertexColor')
    paint.layer_name = 'Ink'
    paint.location = (-750, 450)
    mix = tree.nodes.new('ShaderNodeMix')
    mix.location = (-360, 300)
    mix.data_type = 'RGBA'
    mix.blend_type = 'MULTIPLY'
    mix.inputs[0].default_value = 1
    tree.links.new(tex.outputs['Color'], mix.inputs[6])
    tree.links.new(paint.outputs['Color'], mix.inputs[7])
    tree.links.new(mix.outputs[2], bsdf.inputs['Base Color'])
    return mat


def apply(mesh, kinds):
    slots = {}
    for kind in dict.fromkeys(kinds):
        slots[kind] = len(mesh.materials)
        mesh.materials.append(material(kind))
    # Local box mapping keeps wear glued to the pump, rotor, hammer and cylinder.
    uv = mesh.uv_layers.new(name='Grain').data
    for face, kind in zip(mesh.polygons, kinds, strict=True):
        face.material_index = slots[kind]
        axis = max(range(3), key=lambda k: abs(face.normal[k]))
        u, v = [(1, 2), (0, 2), (0, 1)][axis]
        repeat = SURFACES[kind][2]
        for j in face.loop_indices:
            p = mesh.vertices[mesh.loops[j].vertex_index].co
            uv[j].uv = (p[u]/repeat, p[v]/repeat)
