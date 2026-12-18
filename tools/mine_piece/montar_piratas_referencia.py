#!/usr/bin/env python3
"""Combina as malhas autorais exportadas pelo Blender com o rig animado existente.

Uso: python3 tools/mine_piece/montar_piratas_referencia.py modelo_original.glb
      /tmp/codex_pirata_vermelho.glb /tmp/pirata_animado.glb
O arquivo original nao e alterado. As curvas de translacao sao deslocadas por
diferenca entre pivôs, sem alterar variacoes da animacao original.
"""
import copy
import json
import struct
import sys
from pathlib import Path

PARTS = ('head','torso','left_arm','right_arm','left_leg','right_leg')

def read_glb(path):
    data=Path(path).read_bytes()
    magic,version,length=struct.unpack_from('<4sII',data)
    if magic!=b'glTF' or version!=2 or length!=len(data):
        raise ValueError('GLB invalido: '+path)
    jsonlen,kind=struct.unpack_from('<I4s',data,12)
    if kind!=b'JSON': raise ValueError('JSON ausente')
    doc=json.loads(data[20:20+jsonlen])
    pos=20+jsonlen
    binlen,kind=struct.unpack_from('<I4s',data,pos)
    if kind!=b'BIN\0': raise ValueError('BIN ausente')
    return doc,bytearray(data[pos+8:pos+8+binlen])

def align(buf):
    buf.extend(b'\0' * (-len(buf)%4))

def add_binary(doc,buf,data):
    align(buf); pos=len(buf); buf.extend(data)
    i=len(doc['bufferViews'])
    doc['bufferViews'].append({'buffer':0,'byteOffset':pos,'byteLength':len(data)})
    return i

def write_glb(path,doc,buf):
    align(buf); doc['buffers'][0]['byteLength']=len(buf)
    raw=json.dumps(doc,ensure_ascii=False,separators=(',',':')).encode()
    raw+=b' ' * (-len(raw)%4)
    total=12+8+len(raw)+8+len(buf)
    Path(path).write_bytes(struct.pack('<4sII',b'glTF',2,total)+struct.pack('<I4s',len(raw),b'JSON')+raw+struct.pack('<I4s',len(buf),b'BIN\0')+buf)

def vec_accessor(doc,buf,index):
    a=doc['accessors'][index]; view=doc['bufferViews'][a['bufferView']]
    if a['componentType']!=5126 or a['type']!='VEC3' or 'sparse' in a:
        raise ValueError('Curva de translacao nao suportada')
    stride=view.get('byteStride',12); start=view.get('byteOffset',0)+a.get('byteOffset',0)
    return [struct.unpack_from('<fff',buf,start+i*stride) for i in range(a['count'])]

def main(original,model,out):
    base, binary=read_glb(original); art, artbin=read_glb(model)
    names={n.get('name'):i for i,n in enumerate(base['nodes'])}
    source={n.get('name','').split('.')[0]:n for n in art['nodes']}
    if not all(k in names and any(s == 'Geo_'+k or s.startswith('Geo_'+k+'__') for s in source) and 'Pivot_'+k in source for k in PARTS) or 'Geo_itemMainHand' not in source:
        raise ValueError('Rig ou partes ausentes')
    if len(base['buffers'])!=1 or len(art['buffers'])!=1 or art.get('images'):
        raise ValueError('Formato de recursos inesperado')
    # A geometria fica relativa ao pivo novo; body continua no lugar original.
    body=base['nodes'][names['body']]['translation']
    shifts={}
    for part in PARTS:
        node=base['nodes'][names[part]]
        old=node.get('translation',[0.,0.,0.])
        world=source['Pivot_'+part].get('translation',[0.,0.,0.])
        new=[world[i]-body[i] for i in range(3)]
        shifts[names[part]]=[new[i]-old[i] for i in range(3)]
        node['translation']=new
        node.pop('mesh',None)
    # Copiar views e accessors de malha sem tocar no binario original.
    align(binary); start=len(binary); binary.extend(artbin)
    view_off=len(base['bufferViews']); acc_off=len(base['accessors'])
    mat_off=len(base.get('materials',[])); mesh_off=len(base.get('meshes',[]))
    for view in art.get('bufferViews',[]):
        v=copy.deepcopy(view); v['byteOffset']=v.get('byteOffset',0)+start
        base['bufferViews'].append(v)
    for accessor in art.get('accessors',[]):
        a=copy.deepcopy(accessor)
        if 'bufferView' in a: a['bufferView']+=view_off
        if 'sparse' in a: raise ValueError('Accessor esparso nao suportado')
        base['accessors'].append(a)
    base.setdefault('materials',[]).extend(copy.deepcopy(art.get('materials',[])))
    for mesh in art['meshes']:
        m=copy.deepcopy(mesh)
        for prim in m['primitives']:
            prim['attributes']={k:v+acc_off for k,v in prim['attributes'].items()}
            if 'indices' in prim: prim['indices']+=acc_off
            if 'material' in prim: prim['material']+=mat_off
            if 'targets' in prim: raise ValueError('Morph targets nao suportados')
        base['meshes'].append(m)
    for part in PARTS:
        geos=[(key,value) for key,value in source.items() if key=='Geo_'+part or key.startswith('Geo_'+part+'__')]
        for key,geo in geos:
            node={'name':'PirataRef_'+key.removeprefix('Geo_'),'mesh':geo['mesh']+mesh_off}
            index=len(base['nodes']); base['nodes'].append(node)
            base['nodes'][names[part]].setdefault('children',[]).append(index)
    # A empunhadura acompanha o mesmo osso e é ajustada à nova mão.
    hand=base['nodes'][names['itemMainHand']]
    hand.pop('mesh',None); hand['translation']=[.135,-.71,0.0]
    index=len(base['nodes'])
    base['nodes'].append({'name':'PirataRef_sabre','mesh':source['Geo_itemMainHand']['mesh']+mesh_off})
    hand.setdefault('children',[]).append(index)
    # Cada trilha mantem o mesmo movimento relativo, mas em torno do pivo novo.
    cache={}; adjusted=0
    for animation in base.get('animations',[]):
        for channel in animation['channels']:
            target=channel['target']; node=target['node']
            if target['path']!='translation' or node not in shifts: continue
            sampler=animation['samplers'][channel['sampler']]
            if sampler.get('interpolation','LINEAR') not in ('LINEAR','STEP'):
                raise ValueError('Interpolacao de translacao nao suportada')
            old=sampler['output']; key=(old,node)
            if key not in cache:
                values=vec_accessor(base,binary,old); delta=shifts[node]
                shifted=[tuple(v[i]+delta[i] for i in range(3)) for v in values]
                blob=b''.join(struct.pack('<fff',*v) for v in shifted)
                bv=add_binary(base,binary,blob)
                accessor={'bufferView':bv,'componentType':5126,'count':len(shifted),'type':'VEC3',
                          'min':[min(v[i] for v in shifted) for i in range(3)],
                          'max':[max(v[i] for v in shifted) for i in range(3)]}
                cache[key]=len(base['accessors']); base['accessors'].append(accessor)
            sampler['output']=cache[key]; adjusted+=1
    write_glb(out,base,binary)
    print('Gerado:',out,'clipes:',len(base['animations']),'trilhas ajustadas:',adjusted,'partes:',len(PARTS))

if __name__=='__main__':
    if len(sys.argv)!=4: raise SystemExit(__doc__)
    main(*sys.argv[1:])
