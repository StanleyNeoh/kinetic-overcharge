"""Build team materials on the saved Ink rigs. Run in Blender, from the repo root."""
from pathlib import Path
import sys

import bpy
import numpy as np


ROOT = Path(__file__).resolve().parents[2] / 'characters'
# Main enamel and cloth, shaded fabric, lining. Values are sRGB.
TEAMS = {
    'red': ('ef303c', '582938', '501829'),
    'blue': ('267aff', '20385d', '102b57'),
}


def srgb(hex_value):
    return np.array(list(bytes.fromhex(hex_value)), dtype=np.float32) / 255


def brushwork(name, team, paint):
    """Bake the palette into the material shared by albedo and low emission.

    Match the UV tiles in wardrobe.project. Keep normal maps, vertex shadows
    and the separate leather material (which also samples gear) unchanged.
    """
    material = bpy.data.materials['Brushwork | ' + name]
    node = material.node_tree.nodes['Image Texture']
    source = node.image
    w, h = source.size
    data = np.empty((h, w, 4), dtype=np.float32)
    source.pixels.foreach_get(data.ravel())
    paint(data[:, :, :3])
    baked = bpy.data.images.new(team + '-' + source.name, w, h, alpha=False)
    baked.pixels.foreach_set(data.ravel())
    baked.pack()
    node.image = baked
    material.name += ' | ' + team
    return baked


def outfit(pilot, team):
    # Blender exposes the byte-backed atlas samples in sRGB. Only shader
    # sockets use scene-linear values.
    main, shade, lining = map(srgb, TEAMS[team])

    def ceramic(rgb):
        # The ivory tile carries painted chips and dark outlines. Keep the
        # charcoal half of the atlas so the hinges and vents stay distinct.
        ivory = rgb[len(rgb)//2:, :rgb.shape[1]//2]
        value = ivory[:, :, 1:2] / .90
        glint = np.clip((value - 1.02) * 4, 0, .35)
        ivory[:] = value * main * (1 - glint) + ivory * glint

    def fabric(rgb):
        h, w = rgb.shape[:2]
        if pilot == 'hacker':
            coat = rgb[:h//2, w//2:]
            coat[:] = coat[:, :, 1:2] * main * 1.06
        # Cocoa and violet tiles have different rest values in the cloth atlas.
        trousers = rgb[h//2:, :w//2] if pilot == 'rogue' else rgb[h//2:, w//2:]
        base = .42 if pilot == 'rogue' else .25
        value = trousers[:, :, :1] / base
        trousers[:] = value * shade * .78 + trousers * .22

    def twill(rgb):
        # Red carries the fold value. Green separates the cream insignia and
        # thread highlights from the jacket dye, including on the rolled cuffs.
        value = rgb[:, :, :1]
        thread = np.clip((rgb[:, :, 1:2] - .24) * 2.5, 0, 1)
        rgb[:] = value * main * 1.22 * (1 - thread) + rgb * thread

    if pilot == 'hacker':
        # Keep the white lapels framing the face above the coloured sleeves.
        torso = bpy.data.objects['Torso'].data.materials
        slot = torso.find('Brushwork | cloth')
        assert slot >= 0, 'Missing lab coat material'
        torso[slot] = torso[slot].copy()
    gear = brushwork('ceramic and steel', team, ceramic)
    # Leather uses only the lower half, so it can still share the atlas.
    bpy.data.materials['Brushwork | leather'].node_tree.nodes['Image Texture'].image = gear
    brushwork('cloth', team, fabric)
    if pilot == 'rogue':
        brushwork('vermilion', team, twill)
        # Boot laces, wing flashes and lining have separate flat tints.
        for name, color in [('Jacket', main * .62), ('Lining | oxblood', lining)]:
            linear = ((color + .055) / 1.055)**2.4
            bpy.data.materials[name].node_tree.nodes['Mix'].inputs[7].default_value = (*linear, 1)


def export(pilot, team):
    folder = ROOT / pilot / 'ink-02'
    bpy.ops.wm.open_mainfile(filepath=str(folder / (pilot + '.blend')))
    outfit(pilot, team)
    rig = bpy.data.objects[pilot.title()]
    bpy.ops.object.select_all(action='DESELECT')
    for ob in [rig, *rig.children]:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = folder / f'{pilot}-{team}.glb'
    result = bpy.ops.export_scene.gltf(
        filepath=str(path), use_selection=True, export_animations=True,
        export_animation_mode='ACTIONS', export_force_sampling=False,
        export_skins=True, export_vertex_color='ACTIVE', export_all_influences=False)
    assert 'FINISHED' in result, path


if __name__ == '__main__':
    pilots = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    for pilot in pilots or ('hacker', 'operator', 'rogue'):
        for team in TEAMS:
            export(pilot, team)
