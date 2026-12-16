"""Audita o arquivo Seiryu salvo: pegas, sequências, recursos e timings."""
import bpy
import sys
from mathutils import Vector

s=bpy.context.scene
errors=[]
def check(value, message):
    print(('PASS ' if value else 'FALHA ')+message)
    if not value: errors.append(message)

rig=bpy.data.objects.get('Jogador - Seiryu')
arma=bpy.data.objects.get('Seiryu - kanabo do jogo')
check(rig is not None and arma is not None, 'rig e kanabo existem')
if rig and arma:
    check(arma.parent==rig and arma.parent_type=='BONE' and arma.parent_bone=='Weapon_R', 'kanabo ligado ao osso correto')
    for f, eixo, esperado in [(1,1,0.0),(14,1,-2.778),(28,1,-3.0),
                              (493,2,2.464),(508,1,-5.8),(515,1,-5.8),
                              (730,1,0.0),(760,1,-0.778)]:
        s.frame_set(f)
        check(abs(rig.location[eixo]-esperado)<.025, f'trajetória do personagem no quadro {f}')
    for f in [1,12,135,255,390,500,650]:
        s.frame_set(f);bpy.context.view_layer.update()
        dist=(arma.matrix_world.translation-(rig.matrix_world@rig.pose.bones['Weapon_R'].head)).length
        check(dist<.001, f'pegada no quadro {f}: {dist:.6f} m')
    s.frame_set(134);bpy.context.view_layer.update()
    eixo=(arma.matrix_world.to_3x3() @ Vector((0,1,0))).normalized()
    check(eixo.dot(Vector((0,-1,0)))>.98, 'maça aponta na direção da Flecha Vajra')
    tracks=rig.animation_data.nla_tracks
    for tecla in 'ZXCVBN':
        check(tracks.get('Seiryu '+tecla) is not None, 'animação '+tecla)
    n=tracks.get('Seiryu N')
    check(n is not None and n.strips[0].action.name=='Seiryu N - carga e disparo', 'N tem pose de soltura')
for nome in ['Seiryu forma parcial head','Seiryu forma parcial body','Z arco de varredura 100 graus',
             'X Flecha Vajra 0','C Kaifu lamina 4','V casca','V nucleo','V sopro clarão da boca',
             'B onda externa','B onda interna','B onda de estouro', 'N Ikoku frente 2','N rastro solo 26',
             'Alvo humano - demonstração','Z onda de acerto','X onda de acerto','N onda de acerto']:
    check(bpy.data.objects.get(nome) is not None,nome)
for f, active in [(1,False),(241,True),(284,True),(285,False),(361,True),(436,True),(437,False)]:
    s.frame_set(f)
    human=bpy.data.objects['Corpo.001'].modifiers['Substituição parcial Seiryu']
    check(human.show_render==active, f'transformação parcial quadro {f}')
check(s.camera is not None, 'câmera presente')
check(s.sequence_editor is not None and len(s.sequence_editor.strips) in (14,22), 'eventos de áudio originais e opcionais')
if s.sequence_editor:
    check(all(x.sound.packed_file is not None for x in s.sequence_editor.strips if x.type=='SOUND'), 'sons empacotados')
    esperado={'Z deslocamento':9, 'Z impacto no alvo':14, 'X lançamento':134,
              'C preparo':241, 'C lamina 1':256, 'C lamina 2':259,
              'C lamina 3':262, 'C lamina 4':265, 'C lamina 5':268,
              'V preparo':361, 'V disparo':382, 'B impacto':508, 'N disparo':643,
              'J - deslocamento Z':758}
    for nome, quadro in esperado.items():
        faixa=s.sequence_editor.strips.get(nome)
        check(faixa is not None and faixa.type=='SOUND' and faixa.frame_final_start==quadro,
              f'áudio {nome} no quadro {quadro}')
forma=bpy.data.objects.get('Seiryu - forma completa J')
col=bpy.data.collections.get('Seiryu - forma completa J')
check(forma is not None and col is not None, 'forma J presente')
if forma and col:
    check(sum(o.type=='MESH' for o in col.objects)>=68, '68 malhas da forma J')
    check(rig.animation_data.nla_tracks.get('Seiryu J - exemplo de pose Z') is not None, 'pose Z na forma J')
    check(bpy.data.objects.get('J - arco do Z') is not None, 'arco Z na forma J')
    for f, visivel in [(721,False),(730,True),(810,True),(811,False)]:
        s.frame_set(f)
        check((forma.scale.x > .5)==visivel and bpy.data.objects['Corpo.001'].hide_render==visivel,
              f'troca de forma J no quadro {f}')
images=[i for i in bpy.data.images if i.users and i.source=='FILE']
check(all(i.packed_file is not None for i in images), 'texturas empacotadas')
print('SEIRYU_BLENDER_FINAL falhas=',len(errors))
if errors: sys.exit(1)
