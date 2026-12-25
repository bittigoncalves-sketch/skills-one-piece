"""Exportação da dupla e dos efeitos. Sem os adereços de filmagem."""
import bpy,sys,json,struct
from pathlib import Path
raiz=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(raiz.parents[1]/'remaster/frutas_12/fonte'))
from clipes import dividir
from escala import proteger
sc=bpy.context.scene
sc.frame_set(1)
bpy.ops.object.select_all(action='DESELECT')
for co in sc.collection.children:
    if not co.name.startswith('04'):
        for o in co.objects:o.select_set(True)
path=raiz/'ocean_man.glb'
bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_apply=True,export_all_influences=True,
    export_morph=True,export_morph_animation=False,export_animation_mode='SCENE',export_frame_range=True,export_anim_slide_to_zero=True,export_optimize_animation_size=True)
print('Dividindo clipes',flush=True)
dividir(path,json.loads((raiz/'clipes.json').read_text()))
proteger(path)
# O nó de transparência de Cycles não vira alfa automaticamente no GLB.
raw=path.read_bytes()
n=struct.unpack_from('<I',raw,12)[0]
doc=json.loads(raw[20:20+n])
for m in doc['materials']:
    mat=bpy.data.materials[m['name']]
    if 'alpha' in mat:
        m['alphaMode']='BLEND'
        m['pbrMetallicRoughness']['baseColorFactor'][3]=mat['alpha']
meta=json.dumps(doc,separators=(',',':')).encode()
meta+=b' '*(-len(meta)%4)
path.write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(raw)-n+len(meta),len(meta),b'JSON')+meta+raw[20+n:])
print('GLB concluído',len(doc['animations']),len(doc['nodes']),flush=True)
sys.path.insert(0,str(raiz/'fonte'))
from pistas import corrigir,deformar_onda
atributos={'location':'translation','rotation_euler':'rotation','rotation_quaternion':'rotation','scale':'scale'}
animados={o.name:[] for o in sc.objects}
for o in sc.objects:
    if not o.animation_data or not o.animation_data.action:continue
    for camada in o.animation_data.action.layers:
        for faixa in camada.strips:
            for canais in faixa.channelbags:
                for fc in canais.fcurves:
                    if fc.data_path in atributos:animados[o.name].append(atributos[fc.data_path])
onda=bpy.data.objects['G • Onda Final']
g=json.loads((raiz/'clipes.json').read_text())[-1]
pesos=[]
for i in range(g['quadros']+1):
    sc.frame_set(g['inicio']+i)
    pesos.extend(k.value for k in onda.data.shape_keys.key_blocks[1:])
assert max(pesos)>.9
path.write_bytes(deformar_onda(corrigir(path.read_bytes(),animados),onda.name,pesos))
print('Deformação da onda exportada',len(pesos),flush=True)
