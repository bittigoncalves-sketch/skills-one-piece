"""Exporta o combate contínuo e os seis capítulos como animações selecionáveis."""
import bpy,sys,struct,json
import numpy as np
from pathlib import Path
raiz=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(raiz/'fonte'))
from roteiro import *
sc=bpy.context.scene
sc.frame_set(1)
bpy.ops.object.select_all(action='DESELECT')
for co in sc.collection.children:
    if co.name[:2] in ('01','02','03','05'):
        for o in co.objects:o.select_set(True)
path=raiz/'trailer.glb'
bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_apply=True,export_all_influences=True,
    export_morph=True,export_morph_animation=True,export_animation_mode='SCENE',export_frame_range=True,export_anim_slide_to_zero=True,export_optimize_animation_size=True)
raw=path.read_bytes()
n=struct.unpack_from('<I',raw,12)[0]
doc=json.loads(raw[20:20+n]);blob=bytearray(raw[28+n:])
for m in doc['materials']:
    mat=bpy.data.materials[m['name']]
    if 'alpha' in mat:
        m['alphaMode']='BLEND'
        m['pbrMetallicRoughness']['baseColorFactor'][3]=mat['alpha']
acc=doc['accessors'];views=doc['bufferViews']
def dados(i):
    a=acc[i];v=views[a['bufferView']]
    assert a['componentType']==5126 and 'byteStride' not in v
    return np.frombuffer(blob,dtype='<f',offset=v.get('byteOffset',0)+a.get('byteOffset',0),count=a['count']*{'SCALAR':1,'VEC3':3,'VEC4':4}[a['type']]).copy()
def adicionar(y,kind):
    data=np.asarray(y,dtype='<f').tobytes()
    views.append(dict(buffer=0,byteOffset=len(blob),byteLength=len(data)))
    blob.extend(data)
    a=dict(bufferView=len(views)-1,componentType=5126,count=y.size if kind=='SCALAR' else len(y),type=kind)
    if kind=='SCALAR':a.update(min=[float(y.min())],max=[float(y.max())])
    acc.append(a)
    return len(acc)-1
todos=dict(name='OCEAN_MAN',channels=[],samplers=[])
# Só exporte canais realmente animados nos objetos de cena. A decomposição
# numérica das matrizes também produz pequenos deslocamentos em nós fixos.
atributos={'location':'translation','rotation_euler':'rotation','rotation_quaternion':'rotation','scale':'scale'}
trilhas={o.name:set() for o in sc.objects}
for o in sc.objects:
    if not o.animation_data or not o.animation_data.action:continue
    for camada in o.animation_data.action.layers:
        for faixa in camada.strips:
            for canais in faixa.channelbags:
                for fc in canais.fcurves:
                    if fc.data_path in atributos:trilhas[o.name].add(atributos[fc.data_path])
dados_animados=[]
for anim in doc['animations']:
    for c in anim['channels']:
        alvo=c['target']
        nome=doc['nodes'][alvo['node']]['name']
        if nome in trilhas and alvo['path']!='weights' and alvo['path'] not in trilhas[nome]:continue
        s=anim['samplers'][c['sampler']]
        assert s.get('interpolation','LINEAR') in ('LINEAR','STEP')
        x=np.rint(dados(s["input"]).astype(float)*30)/30;y=dados(s['output']).reshape(len(x),-1)
        if s.get("interpolation")=="STEP":assert np.max(abs(y-y[0]))<1e-5
        dados_animados.append((c['target'],x,y,acc[s['output']]['type']))
        todos['channels'].append(dict(target=c['target'],sampler=len(todos['samplers'])))
        todos['samplers'].append(s)
assert any(t['path']=='weights' for t,_,_,_ in dados_animados)
doc['animations']=[todos]
for tecla,titulo,dur in CAPITULOS:
    anim=dict(name=tecla,channels=[],samplers=[])
    tempo=np.arange(dur)/30
    ti=adicionar(tempo,'SCALAR');ts=adicionar(tempo[[0,-1]],'SCALAR')
    for alvo,x,y,tipo in dados_animados:
        z=np.array([np.interp(tempo+(INI[tecla]-1)/30,x,a) for a in y.T]).T
        if alvo['path']=='rotation':z/=np.linalg.norm(z,axis=1)[:,None]
        assert np.isfinite(z).all()
        const=np.max(abs(z-z[0]))<1e-6
        if const:
            z=z[[0,-1]]
            if alvo['path']=='scale':z[1]+=.00004
            if alvo['path']=='translation':z[1,0]+=.00004
            if alvo['path']=='rotation':
                a,b,c,w=z[1]
                z[1]+=.000045*np.array([w,c,-b,-a])
        anim['channels'].append(dict(target=alvo,sampler=len(anim['samplers'])))
        anim['samplers'].append(dict(input=ts if const else ti,output=adicionar(z,tipo),interpolation='LINEAR'))
    doc['animations'].append(anim)
doc['buffers'][0]['byteLength']=len(blob)
meta=json.dumps(doc,separators=(',',':')).encode();meta+=b' '*(-len(meta)%4)
path.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(blob),len(meta),b'JSON')+meta+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
print('Animações',len(doc['animations']),'nós',len(doc['nodes']),'pistas',len(dados_animados),flush=True)
