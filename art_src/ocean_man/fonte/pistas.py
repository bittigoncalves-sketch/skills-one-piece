"""Evita a perda de transformações fixas na troca de ações no Godot.
Deriva os valores constantes do nó de repouso quando o recortador não
escreveu o canal. Descarta o ruído da inversão das matrizes acumuladas
para posições locais que nunca tiveram quadros de animação no Blender.
"""
import json,struct
def corrigir(raw,animados):
    n=struct.unpack_from('<I',raw,12)[0]
    d=json.loads(raw[20:20+n])
    binario=bytearray(raw[28+n:])
    defaults={'translation':[0,0,0],'rotation':[0,0,0,1],'scale':[1,1,1]}
    todos=set()
    for a in d['animations']:
        for c in a['channels']:
            t=c['target']
            i=t['node']
            prop=t['path']
            obj=d['nodes'][i]['name']
            if obj in animados and prop not in animados[obj]:continue
            todos.add((i,prop))
    for a in d['animations']:
        velhos={(c['target']['node'],c['target']['path']):a['samplers'][c['sampler']] for c in a['channels']}
        tempo=next(s['input'] for s in a['samplers'] if d['accessors'][s['input']]['count']==2)
        a['channels']=[]
        a['samplers']=[]
        for i,prop in sorted(todos):
            s=velhos.get((i,prop))
            if not s:
                base=d['nodes'][i].get(prop,defaults[prop])
                view=dict(buffer=0,byteLength=8*len(base),byteOffset=len(binario))
                d['bufferViews'].append(view)
                binario.extend(struct.pack('<%df'%(len(base)*2),*(base*2)))
                ac=dict(bufferView=len(d['bufferViews'])-1,componentType=5126,count=2,type='VEC'+str(len(base)))
                d['accessors'].append(ac)
                s=dict(input=tempo,output=len(d['accessors'])-1)
            # Uma diferença submilimétrica impede que o importador remova
            # a pista de reposição na troca entre clipes.
            ac=d['accessors'][s['output']]
            if ac['count']==2:
                pos=d['bufferViews'][ac['bufferView']]['byteOffset']
                if prop=='scale':
                    x=struct.unpack_from('<3f',binario,pos)
                    struct.pack_into('<3f',binario,pos+12,*(u+.00004 for u in x))
                elif prop=='rotation':
                    from math import cos,sin
                    x,y,z,w=struct.unpack_from('<4f',binario,pos)
                    c,r=cos(.000045),sin(.000045)
                    struct.pack_into('<4f',binario,pos+16,c*x+r*w,c*y+r*z,c*z-r*y,c*w-r*x)
                elif prop=='translation':
                    x=struct.unpack_from('<f',binario,pos)[0]
                    struct.pack_into('<f',binario,pos+12,x+.00004)
            a['channels'].append(dict(target=dict(node=i,path=prop),sampler=len(a['samplers'])))
            a['samplers'].append(s)
    d['buffers'][0]['byteLength']=len(binario)
    meta=json.dumps(d,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    return struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(binario),len(meta),b'JSON')+meta+struct.pack('<I4s',len(binario),b'BIN\0')+binario

def deformar_onda(raw,nome,pesos):
    """Adiciona os dois pesos por amostra após o recorte de posição, rotação e escala.
    O formato glTF armazena os pesos intercalados em um único vetor SCALAR.
    """
    n=struct.unpack_from('<I',raw,12)[0]
    d=json.loads(raw[20:20+n])
    blob=bytearray(raw[28+n:])
    no=next(i for i,no in enumerate(d['nodes']) if no['name']==nome)
    malha=d['meshes'][d['nodes'][no]['mesh']]
    assert len(malha['primitives'][0]['targets'])==2
    malha['weights']=[0.,0.]
    a=next(a for a in d['animations'] if a['name']=='G_Onda_Final')
    tempo=next(s['input'] for s in a['samplers'] if d['accessors'][s['input']]['count']==len(pesos)//2)
    d['bufferViews'].append(dict(buffer=0,byteOffset=len(blob),byteLength=4*len(pesos)))
    blob.extend(struct.pack('<%df'%len(pesos),*pesos))
    d['accessors'].append(dict(bufferView=len(d['bufferViews'])-1,componentType=5126,count=len(pesos),type='SCALAR'))
    a['channels'].append(dict(sampler=len(a['samplers']),target=dict(node=no,path='weights')))
    a['samplers'].append(dict(input=tempo,output=len(d['accessors'])-1,interpolation='LINEAR'))
    d['buffers'][0]['byteLength']=len(blob)
    meta=json.dumps(d,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    return struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(blob),len(meta),b'JSON')+meta+struct.pack('<I4s',len(blob),b'BIN\0')+blob
