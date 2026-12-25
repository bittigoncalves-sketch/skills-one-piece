"""Confere a versão cinematográfica reaberta, incluindo o encaixe da forma J."""
import bpy
from mathutils import Vector

s = bpy.context.scene
erros = []
def verificar(ok, nome):
    print('CINEMA', 'PASS' if ok else 'FALHA', nome)
    if not ok: erros.append(nome)

corpo = bpy.data.objects['Corpo.001']
arma = bpy.data.objects['Seiryu - kanabo do jogo']
rig = bpy.data.objects['Jogador - Seiryu']
forma = bpy.data.objects['Seiryu - origem da forma completa']
verificar(corpo.data.materials[0].name == 'Jogador - atlas da campanha', 'atlas do personagem')
verificar(any(i.name.startswith('skin_historia_masculino') and i.packed_file for i in bpy.data.images), 'textura empacotada')
verificar(min(v.co.y for v in arma.data.vertices) > -.12, 'cabo encurtado atrás da pegada')
verificar(len(arma.data.materials)==4 and all('Kanabo -' in m.name for m in arma.data.materials), 'quatro materiais do kanabo')
verificar(all(bpy.data.objects.get(n) for n in ['Z - filete azul','X - borda dourada','J - filete azul','Kanabo - reflexo breve']), 'acabamento visual')
sons = [x for x in s.sequence_editor.strips if x.type=='SOUND']
verificar(len(sons)==22 and all(x.sound.packed_file for x in sons), '22 sons empacotados')
for nome, quadro in [('Cinema Z deslocamento',8),('Cinema Z contato',14),('Cinema X onda',134),
                     ('Cinema C vento',256),('Cinema V sopro',382),('Cinema B impacto',508),
                     ('Cinema N pressão',643),('Cinema J deslocamento',758)]:
    faixa=s.sequence_editor.strips.get(nome)
    verificar(faixa is not None and int(faixa.frame_final_start)==quadro, nome)

# Calcula a extremidade de cada caixa rígida no espaço do próprio braço.
for nome, mao in [('LeftArm_c1','Weapon_R'),('RightArm_c1','Weapon_L')]:
    objeto=next(o for o in forma.children if o.name.split('.')[0]==nome)
    s.frame_set(750)
    bpy.context.view_layer.update()
    pontos=[]
    def colher(no):
        if no.type=='MESH':
            pontos.extend(objeto.matrix_world.inverted() @ no.matrix_world @ v.co for v in no.data.vertices)
        for filho in no.children: colher(filho)
    colher(objeto)
    p=Vector(((min(v.x for v in pontos)+max(v.x for v in pontos))*.5,
              (min(v.y for v in pontos)+max(v.y for v in pontos))*.5,
              min(v.z for v in pontos)))
    pior=0.0
    for quadro in range(750,779):
        s.frame_set(quadro)
        bpy.context.view_layer.update()
        distancia=((objeto.matrix_world @ p)-(rig.matrix_world @ rig.pose.bones[mao].head)).length
        pior=max(pior,distancia)
    verificar(pior < .07, f'{nome} acompanha a pega (maior erro {pior:.3f} m)')
print('CINEMA TOTAL', len(erros), 'falhas')
if erros: raise RuntimeError(', '.join(erros))
