"""blender -b --factory-startup salto_pirata_v3.blend --python fonte/v3/previas_v3.py -- [pose|quadros|vistas]"""
import bpy, sys, math
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
SAIDA = RAIZ / 'previas' / 'v3'
SAIDA.mkdir(parents=True, exist_ok=True)
args = sys.argv[sys.argv.index('--') + 1:]
cena = bpy.context.scene


def render(nome, w, h):
    cena.render.resolution_x, cena.render.resolution_y = w, h
    cena.render.filepath = str(SAIDA / nome)
    bpy.ops.render.render(write_still=True)


if 'quadros' in args:
    for f in (1, 40, 56, 92, 110, 126, 150, 168, 196, 214, 285):
        cena.frame_set(f)
        render('q%03d.png' % f, 640, 360)
if 'pose' in args:
    cena.frame_set(285)
    render('pose_16x9.png', 1920, 1080)
if 'vistas' in args:                                   # ortográficas em pose neutra, fundo branco
    cena.frame_set(214)                                # guardião ainda neutro: correntes no lugar de repouso
    S = 3.4 / 640
    for o in cena.objects:
        o.animation_data_clear()
        if o.type == 'EMPTY' and o.name.startswith('Leme'):
            o.rotation_mode = 'QUATERNION'
            o.rotation_quaternion = (1, 0, 0, 0)
    bpy.context.view_layer.update()
    for nome_col, raiz, cx in (('Capitão do Leme v3', 'Leme capitao', 200.5), ('Guardião v3', 'Leme guardiao', 201.0)):
        r = cena.objects[raiz]
        r.location, r.scale = (0, 0, 0), (1, 1, 1)
        col = bpy.data.collections[nome_col]
        mostra = set()
        for o in col.objects:
            ok = not any(k in o.name for k in ('dedo', 'labareda'))
            o.hide_render = o.hide_viewport = not ok
            if ok:
                mostra.add(o.name)
        for o in cena.objects:
            if o.type in ('MESH', 'CURVE', 'FONT') and o.name not in mostra:
                o.hide_render = True
        cam = bpy.data.objects.new('orto', bpy.data.cameras.new('orto'))
        cena.collection.objects.link(cam)
        cam.data.type, cam.data.clip_end = 'ORTHO', 100
        cam.data.ortho_scale = 756 * S
        cena.camera = cam
        mundo = bpy.data.worlds.new('branco')
        mundo.use_nodes = True
        f = next(n for n in mundo.node_tree.nodes if n.type == 'BACKGROUND')
        f.inputs['Color'].default_value, f.inputs['Strength'].default_value = (1, 1, 1, 1), 1.15
        cena.world = mundo
        z = (698 - 378) * S
        curto = 'pirata' if 'capitao' in raiz else 'stand'
        for vista, dir_ in (('frente', (0, -1, 0)), ('esq', (1, 0, 0)), ('dir', (-1, 0, 0)), ('costas', (0, 1, 0))):
            d = Vector(dir_)
            cam.location = Vector((0, 0, z)) + d * 20
            cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
            render('v_%s_%s.png' % (curto, vista), 340, 756)
