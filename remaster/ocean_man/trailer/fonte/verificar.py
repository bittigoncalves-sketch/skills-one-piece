"""Provas sobre o arquivo fechado e reaberto. Gera amostras para o Godot."""
import bpy,os,sys,json
from pathlib import Path
from mathutils import Vector
raiz=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(raiz/'fonte'))
from roteiro import *
sc=bpy.context.scene;obs=bpy.data.objects
rig=obs['Rival • Jogador básico'];o=obs['Corpo']
assert sc.frame_end==TOTAL and sc.render.fps==30
assert len(rig.data.bones)==69
assert all(f.packed_file for f in bpy.data.fonts if f.filepath and not f.filepath.startswith('<'))
assert any('オーシャン・マン' in o.data.body for o in obs if o.type=='FONT')
assert len([o for o in obs if o.name.startswith('Dano • ')])==len(DANOS)
sons=[t.sound for t in sc.sequence_editor.strips if t.type=='SOUND']
assert len(sons)==1 and sons[0].packed_file.data==(raiz/'mare.wav').read_bytes()
print('Corpo',len(o.data.vertices),'vértices',len(rig.data.bones),'ossos | áudio incorporado e fontes conferidos',flush=True)
def teste_punho(k,t):
    lado,regiao=ataque(k,t)
    extra=t in REPLICAS[k]
    prefixo=f'Rajada {k} {t:02} • ' if extra else ''
    nome='Stand mao punho '+lado
    b=obs[prefixo+nome]
    if extra:
        for item in (nome,'Manopla '+lado,'Stand pulseira '+lado,'Leme stand antebraco_'+lado):
            assert obs[prefixo+item].data==obs[item].data
    # Da superfície da luva para o volume rígido da cabeça, tórax ou abdômen.
    p=rig.matrix_world@rig.pose.bones[regiao].matrix@rig.data.bones[regiao].matrix_local.inverted()
    pts=[p.inverted()@b.matrix_world@v.co for v in b.data.vertices]
    lo,hi=caixas[regiao]
    erro=min(sum(max(0,lo[i]-v[i],v[i]-hi[i])**2 for i in range(3))**.5 for v in pts)*rig.scale.x
    print('Contato',INI[k]+t,lado,regiao,'réplica' if extra else 'direto','folga (m)',round(erro,5),flush=True)
    assert erro<.015
caixas={}
for regiao in ['Head','Chest','SpineMid']:
    indice=o.vertex_groups[regiao].index
    vs=[v.co for v in o.data.vertices if any(grupo.group==indice for grupo in v.groups)]
    caixas[regiao]=[[op(v[i] for v in vs) for i in range(3)] for op in (min,max)]
assert len(DANOS)==48 and len(BATIDAS['Clique'])==20 and len(BATIDAS['Z'])==12
assert not any(p.name.startswith('Eco do punho') for p in obs)
assert VIDA==1426
for tecla,primeiro,ultimo,forte,dano in [('Clique',25,94,68,194),('Z',168,210,85,208)]:
    grupo=[d for d in DANOS if d['tecla']==tecla]
    socos=[d for d in grupo if d['tipo']!='gancho']
    assert (socos[0]['quadro'],socos[-1]['quadro'],socos[-1]['valor'])==(primeiro,ultimo,forte)
    assert sum(d['valor'] for d in grupo)==dano

# Conferir o placar avaliado na cena, inclusive quando dois danos flutuam juntos.
textos=[n for n in obs if n.type=='FONT' and n.parent==obs['HUD • escala']]
vidas=[n for n in textos if n.data.body.endswith(' / 1426')]
contadores=[n for n in textos if n.data.body.endswith((' HIT',' HITS'))]
flutuantes={n:next(int(c.data.body[1:]) for c in n.children if c.type=='FONT')
            for n in obs if n.name.startswith('Dano • ')}
anteriores=set()
impactos={d['quadro']:d['valor'] for d in DANOS}
assert len(impactos)==len(DANOS)
saldo=VIDA
total=0
def visiveis(grupo):
    return [n.data.body for n in grupo if n.scale.x>.01]

def xyz(m):
    x,y,z=m.translation
    return [x,z,-y]
def bone(n):
    return rig.matrix_world@rig.pose.bones[n].matrix
lista=['Leme guardiao mao_e','Leme guardiao mao_d','Leme capitao peito','Rival • expressão']
replicas=[f'Rajada {k} {t:02}' for k in REPLICAS for t in REPLICAS[k]]
replicas.extend(f"Borrão {i}" for i in range(4))
lista+=replicas
presencas=[]
articulacoes=['Head','Torso','Wrist_L','Foot_R']
tr=[]
ondas=[]
ativos=[]
efeitos=[o for o in obs if o.type=="MESH" and o.parent is None and o.users_collection[0].name.startswith("03")]
sola=10;desvio=0;captura=[]
for f in range(1,TOTAL+1):
    sc.frame_set(f)
    atuais={n for n in flutuantes if n.scale.x>.01}
    novos=[flutuantes[n] for n in atuais-anteriores]
    anteriores=atuais
    assert novos==([impactos[f]] if f in impactos else []),(f,novos)
    if f in impactos:
        saldo-=impactos[f]
        total+=1
        esperado='01  HIT' if total==1 else f'{total:02}  HITS'
        assert visiveis(contadores)==[esperado],(f,visiveis(contadores))
    assert visiveis(vidas)==[f'{saldo} / {VIDA}'],(f,visiveis(vidas))
    ondas.append([k.value for k in obs['G • Onda Final'].data.shape_keys.key_blocks[1:]])
    ativos.append(sum(o.scale.length>.004 for o in efeitos))
    presencas.append(sum(obs[n].scale.x>.01 for n in replicas))
    if f>=INI['X']:assert presencas[-1]==0
    tr.append([xyz(obs[n].matrix_world) for n in lista]+[xyz(bone(n)) for n in articulacoes])
    desvio=max(desvio,(bone('Head').translation-obs['Rival • expressão'].matrix_world.translation).length)
    geo=o.evaluated_get(bpy.context.evaluated_depsgraph_get())
    sola=min(sola,min((geo.matrix_world@v.co).z for v in geo.data.vertices))
    for k,tempos in BATIDAS.items():
        if f-INI[k] in tempos:teste_punho(k,f-INI[k])
    if 54<=f-INI['G']<=122:
        captura.append(rig.location.y)
        assert abs(obs['G • Prancha de água'].location.y-rig.location.y-2.07)<.001
    if f-INI['C']==24 or f-INI['V']==108:
        for lado in ('ed' if f-INI['C']==24 else 'd'):
            b=obs['Stand mao punho '+lado]
            assert -.005<min((b.matrix_world@v.co).z for v in b.data.vertices)<.035
print('Altura mínima rival',sola,'m | desvio da bandana',desvio,'m | arrasto G',captura[0]-captura[-1],'m',flush=True)
assert sola>-.004 and desvio<.001 and captura[0]-captura[-1]>7.9
(Path(os.environ.get('OM_TMP','/tmp/om4'))/'rival.json').write_text(json.dumps(dict(lista=lista,presencas=presencas,ossos=articulacoes,amostras=tr,ondas=ondas,ativos=ativos,efeitos=[o.name for o in efeitos])))
print('Pico de manoplas projetadas',max(presencas),flush=True)
assert max(presencas)>=3
assert saldo==0
print('Danos flutuantes e contadores',total,'| vida do rival',VIDA,'→',saldo,flush=True)
print('Quadros conferidos',len(tr),flush=True)
