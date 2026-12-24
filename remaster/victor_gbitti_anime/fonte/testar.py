"""Reabre a cena e mede a coreografia nas malhas e esqueletos avaliados."""
from pathlib import Path
import bpy,sys,json,os
from mathutils import Vector
out=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(out/'fonte'))
from plano import *
s=bpy.context.scene
assert bpy.data.texts['Roteiro completo'].as_string()==(out/'ROTEIRO.md').read_text()
obs=s.objects
v,g=obs['Victor'],obs['Gbitti']
assert len(v.data.bones)==len(g.data.bones)==69
assert s.frame_end==TOTAL and s.render.fps==30
assert s.sequence_editor.strips[0].sound.packed_file.data==(out/'duelo.wav').read_bytes()
assert all(n in obs for n in ('Pátio | basalto','Cinema • bandeiras e latão','Victor • Elmo'))
assert len([o for o in obs if o.name.startswith('X • Bala')])==12
print('Duas cópias de 69 ossos, cenário, áudio incorporado e 12 cápsulas',flush=True)
def loc(o,n):
    return o.matrix_world@o.pose.bones[n].head
def ponto(a):return [a.x,a.z,-a.y]
dg=bpy.context.evaluated_depsgraph_get()
def vertices(o):
    ob=obs[o.name+' • Corpo'].evaluated_get(dg)
    return [ob.matrix_world@a.co for a in ob.data.vertices]
def toca(f,t):
    lado='_R' if socos.index(t)%2==0 else '_L'
    corpo=obs['Gbitti • Corpo']
    inds={a.index for a in corpo.vertex_groups if a.name.endswith(lado) and a.name.startswith(('Wrist','Index','Little','Thumb','Middle','Ring'))}
    gn=vertices(g)
    pts=[gn[a.index] for a in corpo.data.vertices if any(k.group in inds for k in a.groups)]
    local=v.matrix_world@v.pose.bones['Head'].matrix@v.data.bones['Head'].matrix_local.inverted()
    rel=[local.inverted()@p-v.data.bones['Head'].head_local for p in pts]
    gap=min(sum(max(0,abs(p[i]-(.1875 if i==2 else 0))-.1875)**2 for i in range(3))**.5 for p in rel)
    print('Contato',f,lado,'distância até a cabeça (m)',round(gap,5),flush=True)
    return gap
nomes=['Victor','Gbitti','Eco 1','Eco 2','Eco 3','X • Bala 12','Z • Corte de energia','V • Campo Santo','C • Kamehameha','G • Pó 00']
from math import degrees
from collections import defaultdict
janelas=defaultdict(list)
for t in [*socos,280,281,397,421,708,832,991,1080,1134,1164,1200,230,522,920]:
    for f in eventos(t):
        if t==280 and f in eventos(281):f-=1
        janelas[f].append(t)
# Projeção na câmera 16:9. Inclui o plano detalhe das partículas de Victor.
cam=s.camera
limite=cam.data.sensor_width/(2*cam.data.lens)
def no_quadro(p):
    return p.z<0 and max(abs(p.x),abs(p.y)*16/9)<=-p.z*limite
particulas=[o for o in obs if o.name.startswith('G • Pó ')]
detalhes=[]
amostras=[];folgas=[];max_dif=0;angulos=[];giros=[];choques=[]
for f in range(1,TOTAL+1):
    s.frame_set(f)
    lente=cam.matrix_world.inverted()
    assert all(min(obs[n].scale)>0 for n in nomes[:5]),f
    if not any(no_quadro(lente@loc(o,n)) for o in (v,g) if o.scale.x>.1 for n in ('Chest','Head','Torso')):
        assert any(no_quadro(lente@o.matrix_world.translation) for o in particulas if o.scale.x>.1),f
        detalhes.append(f)
    amostras.append([ponto(obs[n].matrix_world.translation)+[obs[n].matrix_world.to_scale().x] for n in nomes])
    t=origem(f)
    for marca in janelas[f]:
        if marca==280:par=[o.location.copy() for o in [v,g]]
        if marca==281:assert (v.location-par[1]).xy.length<.001 and (g.location-par[0]).xy.length<.001
        if marca==421:assert (g.location-v.location).length<1
        if marca in socos:folgas.append(toca(f,marca))
        if marca in (708,832,991):
            cura=sum(o.scale.x>.1 for o in obs if o.name.startswith('V • Regeneração'))
            print('Cura',f,cura,flush=True)
            assert bool(cura)==(marca!=832)
        if marca==920:assert all(obs['Eco %d'%j].scale.x>.99 for j in [1,2,3])
        if marca==1080:assert v.scale.x<.001 and obs['G • Pó 00'].scale.x>.5
        if marca==1134:assert v.scale.x>.99 and obs['G • Pó 00'].scale.x<.001
        if marca in [230,522]:
            pts=vertices(v)
            choques.append(max(abs(p.x) for p in pts))
        if marca in (1164,1200):
            alturas=[round(min(p.z for p in vertices(o)),4) for o in (v,g)]
            print('Empate',f,'altura mínima dos corpos',alturas,flush=True)
            assert all(loc(o,'Head').z<.31 for o in (v,g))
    if 398<t<498.9:
        pontos=[loc(v,b) for b in ['Foot_R','Foot_L']]+[obs['X • Bala %02d'%j].location.copy() for j in (10,11,12)]
        if t<401:ref=pontos
        max_dif=max(max_dif,max((a-b).length for a,b in zip(ref,pontos)))
        assert all(obs['X • Bala %02d'%j].scale.x>.1 for j in (10,11,12))
        if t>433:
            b=v.pose.bones['Head']
            angulos.append(degrees((b.matrix@b.bone.matrix_local.inverted()).to_euler().z))
    if 850<t<985:
        giros.append(degrees(g.rotation_quaternion.to_euler().z))
    if t<849 or t>991:assert all(obs['Eco %d'%j].scale.x<.001 for j in [1,2,3])
print('Extremos de giro da cabeça',min(angulos),max(angulos),'e da raiz de Gbitti no domínio',min(giros),max(giros),flush=True)
print('Extremos laterais na parede',choques,flush=True)
print('Deslocamento dos pés e balas no bloqueio',max_dif,'maior folga dos punhos',max(folgas),flush=True)
(Path(os.environ.get('VG','/tmp/victor_anime'))/'amostras.json').write_text(json.dumps(dict(nomes=nomes,quadros=amostras)))
assert max_dif<.001 and max(folgas)<.035 and len(folgas)==12
assert min(angulos)<-25 and max(angulos)>25 and max(giros)-min(giros)<1
print('Enquadramento conferido. Quadros dedicados ao pó',detalhes,flush=True)
print('OK Blender',len(amostras),flush=True)
