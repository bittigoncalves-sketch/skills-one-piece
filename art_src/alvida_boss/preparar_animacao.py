#!/usr/bin/env python3
"""Prepara GLB experimental com a geometria do Blockbench e clipes do personagem atual.

O GLB original é lido, nunca alterado. A fonte editável é alvida_boss_em_trabalho.bbmodel.
Este resultado é uma hipótese de retarget, sujeita a revisão em jogo antes da instalação.
"""
import copy, json, math, struct
from pathlib import Path

AQUI=Path(__file__).resolve().parent
RAIZ=AQUI.parent.parent
ORIGEM=RAIZ/'mapas/modelos/mp_alvida.glb'
GEOMETRIA=AQUI/'alvida_estatica.glb'
DESTINO=AQUI/'alvida_animada_teste.glb'

def ler(path):
 data=path.read_bytes()
 magic,version,length=struct.unpack_from('<4sII',data,0)
 assert magic==b'glTF' and version==2 and length==len(data)
 n,tag=struct.unpack_from('<I4s',data,12)
 assert tag==b'JSON'
 doc=json.loads(data[20:20+n])
 pos=20+n
 size,tag=struct.unpack_from('<I4s',data,pos)
 assert tag==b'BIN\x00'
 return doc,bytearray(data[pos+8:pos+8+size])

def gravar(path,d,b):
 while len(b)%4:b.append(0)
 d['buffers'][0]['byteLength']=len(b)
 j=json.dumps(d,separators=(',',':'),ensure_ascii=False).encode()
 j+=b' '*((-len(j))%4)
 total=12+8+len(j)+8+len(b)
 path.write_bytes(struct.pack('<4sII',b'glTF',2,total)+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(b),b'BIN\x00')+b)

def valores(d,b,i):
 a=d['accessors'][i];v=d['bufferViews'][a['bufferView']]
 assert a['componentType']==5126 and not a.get('sparse')
 size={'SCALAR':1,'VEC3':3,'VEC4':4}[a['type']]
 stride=v.get('byteStride',size*4); start=v.get('byteOffset',0)+a.get('byteOffset',0)
 return [struct.unpack_from('<'+'f'*size,b,start+j*stride) for j in range(a['count'])]

def adicionar(d,b,vals,tipo,com_limite=False):
 while len(b)%4:b.append(0)
 off=len(b);size=len(vals[0])
 for v in vals:b.extend(struct.pack('<'+'f'*size,*v))
 view=len(d['bufferViews']);d['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(vals)*size*4})
 a={'bufferView':view,'byteOffset':0,'componentType':5126,'count':len(vals),'type':tipo}
 if com_limite:
  a['min']=[min(v[k] for v in vals) for k in range(size)]
  a['max']=[max(v[k] for v in vals) for k in range(size)]
 idx=len(d['accessors']);d['accessors'].append(a)
 return idx

def mult(a,b):
 ax,ay,az,aw=a;bx,by,bz,bw=b
 return (aw*bx+ax*bw+ay*bz-az*by,aw*by-ax*bz+ay*bw+az*bx,aw*bz+ax*by-ay*bx+az*bw,aw*bw-ax*bx-ay*by-az*bz)

d,b=ler(GEOMETRIA);old,ob=ler(ORIGEM)
names={n.get('name'):i for i,n in enumerate(d['nodes']) if n.get('name')}
assert all(x in names for x in ('body','head','torso','right_arm','left_arm','right_leg','left_leg','itemMainHand','maca_referencia'))
# Os ombros da Alvida são mais largos que os do corpo do mod; afastar os braços
# reduz a sobreposição da maça e das mangas com o casaco durante a animação.
for bone,offset in [('right_arm',-0.18),('left_arm',0.18)]:
 d['nodes'][names[bone]]['translation'][0] += offset
# Coloca a maça separada na mão do rig. O cabo é agarrado próximo ao meio.
weapon=names['maca_referencia'];hand=names['itemMainHand']
for scene in d['scenes']:
 if weapon in scene.get('nodes',[]):scene['nodes'].remove(weapon)
d['nodes'][hand].setdefault('children',[]).append(weapon)
d['nodes'][weapon]['translation']=[-0.65,0,0]
d['nodes'][weapon]['rotation']=[0,0,-math.sqrt(0.5),math.sqrt(0.5)]
# A ficha de referência é em T, os clipes do jogo pressupõem braços ao lado do corpo.
sq=math.sqrt(0.5)
rest={'right_arm':(0,0,sq,sq),'left_arm':(0,0,-sq,sq)}
ossos_animados=('body','head','torso','right_arm','left_arm','right_leg','left_leg')
# Separa os pivôs fixos dos nós animados. O AnimationMixer do Godot pode
# zerar a posição de um nó que tem só rotação; o pai conserva a posição real.
for bone in ossos_animados:
 idx=names[bone]; no=d['nodes'][idx]
 ancora={'name':'pivo_'+bone,'translation':no.get('translation',[0,0,0]),'children':[idx]}
 if bone in rest:ancora['rotation']=list(rest[bone])
 no['translation']=[0,0,0]
 no['rotation']=[0,0,0,1]
 novo=len(d['nodes']);d['nodes'].append(ancora)
 for pai in d['nodes'][:-1]:
  if idx in pai.get('children',[]):
   pai['children']=[novo if c==idx else c for c in pai['children']]
 for cena in d['scenes']:
  cena['nodes']=[novo if c==idx else c for c in cena.get('nodes',[])]
cache={};animations=[]
for anim in old.get('animations',[]):
 dest={'name':anim['name'],'samplers':[],'channels':[]}
 for ch in anim['channels']:
  onode=old['nodes'][ch['target']['node']];name=onode.get('name','')
  if name not in names or name=='maca_referencia':continue
  sampler=anim['samplers'][ch['sampler']]; path=ch['target']['path']
  old_in=sampler['input']
  if old_in not in cache:cache[old_in]=adicionar(d,b,valores(old,ob,old_in),'SCALAR',True)
  out=valores(old,ob,sampler['output'])
  if path=='rotation' and name in rest:
   inv=(0,0,-rest[name][2],rest[name][3])
   out=[mult(mult(inv,v),rest[name]) for v in out]
  elif path=='translation':
   old_t=onode.get('translation',[0,0,0])
   out=[tuple(v[k]-old_t[k] for k in range(3)) for v in out]
   if name in rest:
    inv=(0,0,-rest[name][2],rest[name][3]);q=rest[name]
    out=[mult(mult(inv,(v[0],v[1],v[2],0)),q)[:3] for v in out]
  tipo={'rotation':'VEC4','translation':'VEC3','scale':'VEC3'}[path]
  idx=adicionar(d,b,out,tipo)
  si=len(dest['samplers']);dest['samplers'].append({'input':cache[old_in],'output':idx,'interpolation':sampler.get('interpolation','LINEAR')})
  dest['channels'].append({'sampler':si,'target':{'node':names[name],'path':path}})
 if dest['channels']:animations.append(dest)
d['animations']=animations
gravar(DESTINO,d,b)
print(f'{DESTINO}: {len(animations)} animações; {sum(len(a["channels"]) for a in animations)} canais; maça presa à mão')
