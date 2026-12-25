"""Personagem base de esgrima: corpo original (esqueleto + animações) com a Espada 01 presa ao osso Weapon_R.
Uso, a partir de remaster/: blender -b --factory-startup -P personagem_base_de_esgrima/fonte/montar.py"""
import bpy, math, os
from mathutils import Matrix, Vector

RAIZ = os.getcwd()
SAIDA = os.path.join(RAIZ, 'personagem_base_de_esgrima')
ESCALA = 0.65      # a espada solta tem a altura do corpo; assim a lâmina fica com cerca de 0,65 m

bpy.ops.wm.open_mainfile(filepath=os.path.join(RAIZ, 'corpo_original/corpo_original.blend'))
arm = bpy.data.objects['Jogador_masculino']
with bpy.data.libraries.load(os.path.join(RAIZ, 'bandos_e_espadas/espadas/espada_01.blend')) as (de, para):
    para.objects = de.objects
novos = [o for o in para.objects if o is not None]
for o in novos:
    bpy.context.scene.collection.objects.link(o)
bpy.context.view_layer.update()
raiz = next(o for o in novos if o.name.startswith('espada_01'))

# pose de repouso para prender a espada
acao = arm.animation_data.action if arm.animation_data else None
arm.data.pose_position = 'REST'
bpy.context.view_layer.update()

pega = arm.matrix_world @ arm.data.bones['Grip_R'].head_local
# lâmina (+Z da espada) para a frente (-Y), gume (+X) para baixo
giro = Matrix(((0, 1, 0), (0, 0, -1), (-1, 0, 0))).to_4x4()
alvo = Matrix.Translation(pega) @ giro @ Matrix.Scale(ESCALA, 4) @ Matrix.Translation((0, 0, -0.218))      # 0,218 = meio da empunhadura
raiz.parent = arm
raiz.parent_type = 'BONE'
raiz.parent_bone = 'Weapon_R'
bpy.context.view_layer.update()
raiz.matrix_world = alvo
bpy.context.view_layer.update()
arm.data.pose_position = 'POSE'
bpy.context.view_layer.update()

bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SAIDA, 'personagem_base_de_esgrima.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(SAIDA, 'personagem_base_de_esgrima.glb'), export_format='GLB', export_animation_mode='ACTIONS')

# prévia: parado, três quartos e lado
if arm.animation_data and 'parado' in bpy.data.actions:
    arm.animation_data.action = bpy.data.actions['parado']
bpy.context.scene.frame_set(1)
cena = bpy.context.scene
for o in list(cena.collection.all_objects):
    if o.type in ('CAMERA', 'LIGHT'):
        bpy.data.objects.remove(o)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
cam.data.type = 'ORTHO'
cam.data.ortho_scale = 1.9
cena.collection.objects.link(cam)
cena.camera = cam
cena.render.engine = 'BLENDER_WORKBENCH'
cena.display.shading.light = 'STUDIO'
cena.display.shading.color_type = 'MATERIAL'
cena.render.resolution_x = cena.render.resolution_y = 700
for nome, direcao in (('previa', Vector((0.8, -1, 0.35))), ('previa_lado', Vector((1, 0, 0.05)))):
    meio = Vector((0, -0.2, 0.75))
    cam.location = meio + direcao.normalized() * 5
    cam.rotation_euler = (meio - cam.location).to_track_quat('-Z', 'Y').to_euler()
    cena.render.filepath = os.path.join(SAIDA, nome + '.png')
    bpy.ops.render.render(write_still=True)
print('OK ossos', len(arm.data.bones), 'acoes', len(bpy.data.actions))
