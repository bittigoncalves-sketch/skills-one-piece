"""Mede a distância das mãos ao cabo e a direção real da malha reaberta."""
import bpy
from mathutils import Vector

s = bpy.context.scene
rig = bpy.data.objects['Jogador - Seiryu']
arma = bpy.data.objects['Seiryu - kanabo do jogo']
falhas = []
frames = [f for inicio, fim in [(1,28),(121,148),(481,531),(601,697),(750,777)]
          for f in range(inicio, fim + 1)]
max_esquerda = 0.0
for f in frames:
    s.frame_set(f)
    bpy.context.view_layer.update()
    origem = arma.matrix_world.translation
    eixo = (arma.matrix_world.to_3x3() @ Vector((0, 1, 0))).normalized()
    direita = rig.matrix_world @ rig.pose.bones['Weapon_R'].head
    esquerda = rig.matrix_world @ rig.pose.bones['Weapon_L'].head
    erro_d = (direita-origem).length
    erro_e = (esquerda-(origem+eixo*.08)).length
    max_esquerda = max(max_esquerda, erro_e)
    frente = eixo.dot(Vector((0, -1, 0)))
    ok = erro_d < .015 and erro_e < .035 and frente > .98
    if not ok:
        print('PEGADA FALHA', f, 'direita', round(erro_d,4),
              'esquerda', round(erro_e,4), 'frente', round(frente,4))
        falhas.append(f)
if falhas:
    raise RuntimeError('Pegada incorreta nos quadros ' + str(falhas))
print('PEGADA PASS', len(frames), 'quadros; maior distância da mão esquerda', round(max_esquerda, 4), 'm')
