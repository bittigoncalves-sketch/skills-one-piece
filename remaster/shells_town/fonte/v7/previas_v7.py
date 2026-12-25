"""blender -b --factory-startup salto_pirata_v7.blend --python fonte/v7/previas_v7.py -- [pose|quadros|vistas]"""
import bpy, sys, math
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
SAIDA = RAIZ / 'previas' / 'v7'
SAIDA.mkdir(parents=True, exist_ok=True)
args = sys.argv[sys.argv.index('--') + 1:]
cena = bpy.context.scene


def render(nome, w, h):
    cena.render.resolution_x, cena.render.resolution_y = w, h
    cena.render.filepath = str(SAIDA / nome)
    bpy.ops.render.render(write_still=True)


if 'quadros' in args:
    for f in (1, 20, 44, 61, 75, 92, 110, 126, 131, 150, 168, 196, 200, 214, 250, 285):
        cena.frame_set(f)
        render('q%03d.png' % f, 640, 360)
if 'cinza' in args:                                    # sem textura, 0/45/90 graus, pose neutra
    cena.frame_set(214)
    for o in cena.objects:
        o.animation_data_clear()
        if o.type == 'EMPTY' and o.name.startswith('Leme'):
            o.rotation_mode = 'QUATERNION'
            o.rotation_quaternion, o.scale = (1, 0, 0, 0), (1, 1, 1)
        if o.type == 'ARMATURE':
            for pb in o.pose.bones:
                pb.rotation_quaternion = (1, 0, 0, 0)
    cena.objects['Leme casaco ossos'].data.pose_position = 'REST'
    cena.render.engine = 'BLENDER_WORKBENCH'
    sh = cena.display.shading
    sh.light, sh.color_type, sh.show_object_outline = 'STUDIO', 'SINGLE', True
    sh.single_color = (.62, .62, .62)
    cena.world = bpy.data.worlds.new('branco2')
    cena.world.color = (1, 1, 1)
    bpy.context.view_layer.update()
    for raiz, curto, z in (('Leme capitao', 'pirata', 1.75), ('Leme guardiao', 'stand', 1.75)):
        r = cena.objects[raiz]
        r.location, r.scale = (0, 0, 0), (1, 1, 1)
        col = bpy.data.collections['Capitão do Leme v7' if curto == 'pirata' else 'Guardião v7']
        nomes = {o.name for o in col.objects if not any(k in o.name for k in ('mao aponta', 'mao aberta', 'Aura', 'corrente'))}
        for o in cena.objects:
            if o.type == 'MESH':
                o.hide_render = o.hide_viewport = o.name not in nomes
        cam = bpy.data.objects.new('orto', bpy.data.cameras.new('orto'))
        cena.collection.objects.link(cam)
        cam.data.type, cam.data.ortho_scale, cam.data.clip_end = 'ORTHO', 756 * 3.4 / 640, 100
        cena.camera = cam
        for ang in (0, 45, 90):
            d = Vector((math.sin(math.radians(ang)), -math.cos(math.radians(ang)), 0))
            cam.location = Vector((0, 0, z)) + d * 20
            cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
            render('cinza_%s_%02d.png' % (curto, ang), 420, 756)
if 'pose' in args:
    cena.frame_set(285)
    render('pose_16x9.png', 1920, 1080)
if 'vistas' in args:                                   # ortográficas em pose neutra, fundo branco
    cena.frame_set(214)                                # guardião ainda neutro: correntes no lugar de repouso
    for o in cena.objects:
        if o.type == 'ARMATURE':
            o.data.pose_position = 'REST'
    S = 3.4 / 640
    for o in cena.objects:
        o.animation_data_clear()
        if o.type == 'EMPTY' and o.name.startswith('Leme'):
            o.rotation_mode = 'QUATERNION'
            o.rotation_quaternion = (1, 0, 0, 0)
    bpy.context.view_layer.update()
    for nome_col, raiz, cx in (('Capitão do Leme v7', 'Leme capitao', 200.5), ('Guardião v7', 'Leme guardiao', 201.0)):
        r = cena.objects[raiz]
        r.location, r.scale = (0, 0, 0), (1, 1, 1)
        col = bpy.data.collections[nome_col]
        mostra = set()
        for o in col.objects:
            ok = not any(k in o.name for k in ('mao aponta', 'mao aberta', 'Aura'))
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
