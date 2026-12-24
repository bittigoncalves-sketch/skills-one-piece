"""Provas da v2: blender -b --factory-startup salto_pirata_v2.blend --python fonte/v2/previas_v2.py [-- frente ...]"""
import bpy, sys, math
from pathlib import Path
from mathutils import Vector, Matrix

RAIZ = Path(__file__).resolve().parents[2]
SAI = RAIZ / 'previas' / 'v2'
SAI.mkdir(parents=True, exist_ok=True)
quais = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['frente', 'rosto', 'tres_quartos', 'costas', 'quadros']
cena = bpy.context.scene
cena.view_settings.view_transform = 'Standard'
cena.render.image_settings.file_format = 'PNG'
if hasattr(cena, 'eevee'):
    cena.eevee.taa_render_samples = 24
nossas = {'Capitão do Leme v2', 'Guardião v2', 'Aura e onomatopeias', 'Impacto', 'Filmagem'}


def tira(nome, largura, altura):
    cena.render.resolution_x, cena.render.resolution_y = largura, altura
    cena.render.filepath = str(SAI / (nome + '.png'))
    bpy.ops.render.render(write_still=True)


def estudio():
    for c in cena.collection.children:
        if c.name not in nossas or c.name == 'Impacto':
            c.hide_render = True
    w = bpy.data.worlds.new('estudio')
    w.use_nodes = True
    f = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
    lin = lambda c: ((c + .055) / 1.055) ** 2.4
    f.inputs['Color'].default_value = (lin(.957), lin(.964), lin(.972), 1)
    cena.world = w


cena.frame_set(cena.frame_end)
cam_salto, mundo = cena.camera, cena.world
if 'quadros' in quais:                                   # primeiro: com a cidade
    for f in (1, 56, 92, 126, 133, 168, 196, 214, 285):
        cena.frame_set(f)
        tira('q%03d' % f, 640, 360)
if set(quais) - {'quadros'}:
    estudio()
    cena.frame_set(cena.frame_end)
    arte = bpy.data.objects['Camera da arte']
    cena.camera = arte
    if 'frente' in quais:
        tira('frente', 1728, 2304)
    alvo = arte.matrix_world @ Vector((0, 0, -14.0))
    base = arte.location - alvo
    orbita = bpy.data.objects.new('orbita', bpy.data.cameras.new('orbita'))
    cena.collection.objects.link(orbita)
    cena.camera = orbita
    orbita.data.sensor_fit, orbita.data.sensor_height, orbita.data.lens = 'VERTICAL', 24, arte.data.lens

    def olha(alvo_, giro, sobe, dist, lente):
        v = Matrix.Rotation(math.radians(giro), 3, 'Z') @ base.normalized() * dist + Vector((0, 0, sobe))
        orbita.location = alvo_ + v
        orbita.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
        orbita.data.lens = lente

    letras = bpy.data.objects['Onomatopeias da arte']
    if 'rosto' in quais:
        cab = bpy.data.objects['Leme esqueleto']
        c = cab.matrix_world @ cab.pose.bones['cabeca'].head.lerp(cab.pose.bones['cabeca'].tail, .45)
        for nome, giro in (('rosto', 0), ('rosto_3q', 35)):
            olha(c, giro, 0, 14, arte.data.lens * 6.5)
            tira(nome, 900, 900)
    for c in ('Aura e onomatopeias',):
        bpy.data.collections[c].hide_render = True
    for nome, giro in (('tres_quartos', 40), ('tres_quartos_esq', -45), ('costas', 180)):
        bpy.data.collections['Guardião v2'].hide_render = nome == 'costas'
        if 'tres_quartos' in quais and nome.startswith('tres') or nome in quais:
            olha(alvo, giro, .8, 14, arte.data.lens * .97)
            tira(nome, 864, 1152)
    if 'costas' in quais:
        bpy.data.collections['Guardião v2'].hide_render = False
        bpy.data.collections['Capitão do Leme v2'].hide_render = True
        olha(alvo, 180, .8, 14, arte.data.lens * .97)
        tira('costas_guardiao', 864, 1152)
