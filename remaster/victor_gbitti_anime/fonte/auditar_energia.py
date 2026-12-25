"""Medidas de emissão, giro e movimento a partir da cena gravada e do GLB."""
import json,bpy,sys,struct
from pathlib import Path
out=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(out/'fonte'))
from plano import *
from mathutils import Quaternion
from math import degrees,dist
s=bpy.context.scene
def curvas(o):
    ad=o.animation_data
    return ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves
def ler(o,n,dim):
    return [curvas(o).find(n,index=i) for i in range(dim)]
def chaveadas(o,n,dim):
    fs=ler(o,n,dim)
    return [tuple(fc.evaluate(f) for fc in fs) for f in range(1,TOTAL+1)]
def vidas(o):
    return [v[0]>.002 for v in chaveadas(o,'scale',1)]
def nascimentos(o):
    ativo=vidas(o)
    return [f+1 for f,x in enumerate(ativo) if x and (f==0 or not ativo[f-1])]
def soma(serie):
    return sum(dist(a,b) for a,b in zip(serie,serie[1:]))
energia={}
for nome in ('X • Tempo parado','V • Campo Santo','C • Área elétrica','C • Área elétrica.001','V • Domínio Temporal','F • Portal','Selo • Corrida na parede'):
    ob=s.objects[nome]
    q=[Quaternion(x).normalized() for x,ativo in zip(chaveadas(ob,'rotation_quaternion',4),vidas(ob)) if ativo]
    giro=sum(degrees(a.rotation_difference(b).angle) % 360 for a,b in zip(q,q[1:]))
    assert giro>30
    energia[nome]=[len(q),round(giro,2)]
def grupo(prefixo):return [o for o in s.objects if o.name.startswith(prefixo)]
def alfas(prefixo):return [m.diffuse_color[3] for o in grupo(prefixo) if o.type=='MESH' for m in o.data.materials]
emissoes={k:sum(len(nascimentos(o)) for o in grupo('Partículas • '+k)) for k in ['Z','Zf','X','V','C','F','T','P','H']}
assert all(emissoes.values())
a=[x for n in ('X • Mana','Z • Chama','V • Campo','C • Canhão','G • Pó','TAB •','F •','Selo •') for x in alfas(n)]
assert max(a)<1 and min(a)>0
with (out/'duelo.glb').open('rb') as arquivo:
    arquivo.seek(12)
    tam=struct.unpack('<I',arquivo.read(4))[0]
    arquivo.seek(20)
    glb=json.loads(arquivo.read(tam))
misturas=[m for m in glb['materials'] if m.get('alphaMode')=='BLEND']
assert len(misturas)>20
trajetos={}
for i,n in enumerate(('Victor','Gbitti')):
    xyz=chaveadas(s.objects[n],'location',3)
    seg=xyz[669:2169]
    mov=sum(dist(a,b)>.008 for a,b in zip(seg,seg[1:]))
    assert mov>1450
    trajetos[n]=dict(deslocamentos_acima_8mm=mov,pares_de_quadros=len(seg)-1,altura_max=round(max(p[2] for p in seg),3))
    outro=chaveadas(s.objects[('Gbitti','Victor')[i]],'location',3)
    assert dist(xyz[1185],outro[1184])<.002
mana=grupo('X • Mana em movimento')
assert len(mana)==len(salvas)
habilidades={}
for n in ('X • Mana em movimento','Z • Chama livre','Z • Foice rubra','C • Canhão de fluxo','F • Espelho'):
    pts=[]
    for ob in grupo(n):
        f=nascimentos(ob)[0]
        pts.append([f,*[round(fc.evaluate(f),3) for fc in ler(ob,'location',3)]])
    habilidades[n]=pts
dados=dict(selos_quadros_e_graus=energia,lotes_emitidos=emissoes,materiais_translucidos_glb=len(misturas),movimento_na_galeria=trajetos,origens_quadro_xyz=habilidades)
(out/'validacao/energia.json').write_text(json.dumps(dados,indent=2,ensure_ascii=False)+'\n')
print(energia,emissoes,len(misturas),trajetos,flush=True)
