"""Renderiza Dadan, Rika e Helmeppo do remaster JÁ CONVERTIDOS (mapas/modelos/pi_*_ref.glb): frente, costas e quadros de clipes. Uso: blender -b -P este.py -- <pasta_de_saida>"""
import bpy, sys, math
from mathutils import Vector
saida = sys.argv[sys.argv.index('--') + 1]
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
sc = bpy.context.scene
for nome, x in [('pi_dadan_ref', -1.6), ('pi_rika_ref', 0.0), ('pi_helmeppo_ref', 1.6)]:
    bpy.ops.import_scene.gltf(filepath='/home/gabriel-bitti/dev/skills-one-piece/mapas/modelos/%s.glb' % nome)
    raiz = next(o for o in bpy.context.selected_objects if o.parent is None)
    raiz.location.x = x
world = bpy.data.worlds.new('Fundo'); world.use_nodes = True
next(n for n in world.node_tree.nodes if n.type == 'BACKGROUND').inputs['Color'].default_value = (.62, .64, .68, 1)
sc.world = world
cam = bpy.data.cameras.new('Camera'); obj = bpy.data.objects.new('Camera', cam); sc.collection.objects.link(obj)
cam.type = 'ORTHO'; cam.ortho_scale = 6.2; sc.camera = obj
for name, loc, power, size in [('Chave', (-3, -6, 6), 400, 6), ('Preenchimento', (5, -4, 3), 200, 5), ('Contra', (0, 6, 5), 250, 6)]:
    d = bpy.data.lights.new(name, 'AREA'); d.energy = power; d.size = size
    l = bpy.data.objects.new(name, d); sc.collection.objects.link(l); l.location = loc
    l.rotation_euler = (Vector((0, 0, 1.0)) - l.location).to_track_quat('-Z', 'Y').to_euler()
sc.render.engine = 'CYCLES'; sc.cycles.samples = 20
sc.render.resolution_x = 1500; sc.render.resolution_y = 640
sc.render.image_settings.file_format = 'PNG'; sc.view_settings.view_transform = 'Standard'

def cam_em(pos):
    obj.location = pos
    obj.rotation_euler = (Vector((0, 0, 1.15)) - obj.location).to_track_quat('-Z', 'Y').to_euler()

def tirar(nome, pos, clipe=None, quadro=0):
    for ob in sc.objects:
        if ob.animation_data:
            ob.animation_data.action = None
            for tr in ob.animation_data.nla_tracks:
                tr.mute = (clipe is None) or tr.name != clipe
    sc.frame_set(quadro)
    cam_em(pos)
    sc.render.filepath = '%s/trio_%s.png' % (saida, nome)
    bpy.ops.render.render(write_still=True)
    print('TRIO', nome)

tirar('frente', (0, -12, 1.4))          # o jogo olha para -Z (glTF) = -Y no Blender após importar? conferir nas imagens
tirar('costas', (0, 12, 1.4))
tirar('perfil', (12, 0, 1.4))
tirar('idle', (3.5, -9, 2.4), 'idle_loop', 8)
tirar('soco', (3.5, -9, 2.4), 'punch_right', 6)
tirar('andar', (3.5, -9, 2.4), 'walk_loop', 12)
