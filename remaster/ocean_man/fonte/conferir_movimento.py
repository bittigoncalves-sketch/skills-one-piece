"""Mede a desaceleração da Rajada e a ligação dos elos no arquivo salvo."""
import bpy, json
from mathutils import Vector
from pathlib import Path

sc=bpy.context.scene
objetos=bpy.data.objects
pasta=Path(__file__).resolve().parents[1]
clipes=json.loads((pasta/'clipes.json').read_text())
elos=sorted((o for o in objetos if o.name.startswith('Elos vivos')),key=lambda o:o.name)
assert len(elos)==7
def pulso(lado):
    return objetos['Leme guardiao mao_'+lado].matrix_world@Vector((0,0,-.091))
def erro(a,b):
    return (a-b).length
for c in clipes:
    nome=c['acao']
    if nome.startswith('Z_'):
        distancias=[]
        fim=32 if 'solo' in nome else 54
        for t in range(7,fim+1):
            sc.frame_set(c['inicio']+t)
            a,=[o for o in objetos if o.name.startswith('Âncora Fantasma') and o.scale.x>.001]
            inicio=pulso('d')
            for elo in elos:
                distancias.append(erro(inicio,elo.matrix_world.translation))
                inicio=elo.matrix_world@Vector((0,0,1))
            distancias.append(erro(inicio,a.matrix_world@Vector((0,0,.43))))
        print(nome,'maior desvio entre encaixes (mm)',round(max(distancias)*1000,5),flush=True)
        assert max(distancias)<.001
    if nome.startswith('Clique_'):
        for t,l in [(10,'e'),(21,'d'),(32,'e'),(47,'d')]:
            pos=[]
            for dt in range(-4,3):
                sc.frame_set(c['inicio']+t+dt)
                pos.append(pulso(l))
            velocidades=[erro(a,b)*30 for a,b in zip(pos,pos[1:])]
            print(nome,t,'m/s, 4 quadros até a batida e 2 após',*[round(v,2) for v in velocidades],flush=True)
            assert max(velocidades[:4])>max(velocidades[4:])*2
print('Encaixes e frenagem conferidos',flush=True)
