"""Recorta a avaliação da cena em animações independentes sem repetir as malhas."""
import json,struct,numpy as np
def dividir(path,clips):
    raw=path.read_bytes()
    n=struct.unpack_from('<I',raw,12)[0]
    doc=json.loads(raw[20:20+n]);binario=bytearray(raw[28+n:])
    acc=doc['accessors'];views=doc['bufferViews']
    allanim=dict(channels=[],samplers=[])
    for a in doc['animations']:
        for c in a['channels']:
            allanim['channels'].append(dict(target=c['target'],sampler=len(allanim['samplers'])))
            allanim['samplers'].append(a['samplers'][c['sampler']])
    doc['animations']=[]
    def read(i):
        a=acc[i];v=views[a['bufferView']]
        assert a['componentType']==5126 and 'byteStride' not in v
        return np.frombuffer(binario,dtype='<f',offset=v.get('byteOffset',0)+a.get('byteOffset',0),count=a['count']*{'SCALAR':1,'VEC3':3,'VEC4':4}[a['type']]).copy().reshape(a['count'],-1)
    cache={}
    def add(x,kind):
        data=np.asarray(x,dtype='<f').tobytes()
        if (kind,data) in cache:return cache[kind,data]
        cache[kind,data]=len(acc)
        views.append(dict(buffer=0,byteOffset=len(binario),byteLength=len(data)))
        binario.extend(data)
        a=dict(bufferView=len(views)-1,componentType=5126,count=len(x),type=kind)
        if kind=='SCALAR':a.update(min=[float(x[0])],max=[float(x[-1])])
        acc.append(a)
        return len(acc)-1
    for item in clips:
        first=item['inicio']-1;N=item['quadros']
        anim=dict(name=item['acao'],channels=[],samplers=[])
        times=np.arange(N+1)/item["fps"];it=add(times,'SCALAR');ib=add(times[[0,-1]],'SCALAR')
        for channel in allanim['channels']:
            sam=allanim['samplers'][channel['sampler']]
            # Chaves assadas em quadros inteiros. Usar segundos em float32
            # aqui misturaria a última pose com a tomada seguinte.
            x=np.rint(read(sam['input']).flatten().astype(float)*item['fps'])
            y=read(sam['output'])
            assert sam.get('interpolation','LINEAR')in ('LINEAR','STEP')
            z=np.array([np.interp(np.arange(first,first+N+1),x,y[:,i]) for i in range(y.shape[1])]).T
            idx=channel['target']['node']
            # Sob a escala 0,0001 do Soru, o cálculo de matrizes locais pelo
            # exportador amplifica o erro numérico. Interpole os filhos entre
            # as duas poses visíveis, mantendo o deslocamento e a escala reais.
            if item['acao']=='soru' and idx in doc['skins'][0]['joints'] and doc['nodes'][idx]['name'] not in ('Raiz','Torso'):
                fim=z[13]
                if z.shape[1]==4 and z[8].dot(fim)<0:fim=-fim
                for j in range(9,13):z[j]=z[8]+(fim-z[8])*((j-8)/5)
            if z.shape[1]==4:z/=np.linalg.norm(z,axis=1)[:,None]
            assert np.isfinite(z).all()
            const=np.max(abs(z-z[0]))<1e-6
            if const:
                prop=channel['target']['path'];node=doc['nodes'][channel['target']['node']]
                base=node.get(prop,{'scale':[1]*3,'rotation':[0,0,0,1],'translation':[0]*3}[prop])
                if np.max(abs(z[0]-base))<1e-6 and prop!='scale' and channel['target']['node'] not in doc['skins'][0]['joints']:continue
                # Alguns importadores descartam trilhas de repouso. Preservar a
                # reinicialização da raiz e o retorno do Soru com uma amostra
                # intermediária de 20 micrômetros, sem alterar as extremidades.
                if (node.get('name'),prop) in [('Raiz','translation'),('Torso','scale')]:
                    z[N//2,0]+=.00002
                    const=False
                else:z=z[[0,-1]]
            anim['channels'].append(dict(target=channel['target'],sampler=len(anim['samplers'])))
            anim['samplers'].append(dict(input=ib if const else it,output=add(z,'VEC'+str(z.shape[1]))))
        doc['animations'].append(anim)
    # Descarta a tomada contínua de origem depois de recortá-la. As trilhas
    # repetidas (em especial VFX inativos) compartilham a mesma amostra.
    novo=bytearray()
    indices={}
    doc['accessors']=[];doc['bufferViews']=[]
    def remapear(obj,k):
        i=obj[k]
        if i not in indices:
            a=acc[i].copy();v=views[a['bufferView']].copy()
            off=v.get('byteOffset',0)
            v['byteOffset']=len(novo)
            novo.extend(binario[off:off+v['byteLength']])
            novo.extend(bytes(-len(novo)%4))
            a['bufferView']=len(doc['bufferViews'])
            doc['bufferViews'].append(v)
            indices[i]=len(doc['accessors'])
            doc['accessors'].append(a)
        obj[k]=indices[i]
    assert not doc.get('images')
    for mesh in doc['meshes']:
        for p in mesh['primitives']:
            if 'indices' in p:remapear(p,'indices')
            for k in p['attributes']:remapear(p['attributes'],k)
    for skin in doc['skins']:remapear(skin,'inverseBindMatrices')
    for a in doc['animations']:
        for sam in a['samplers']:
            for k in ['input','output']:remapear(sam,k)
    binario=novo
    doc['buffers'][0]['byteLength']=len(binario)
    meta=json.dumps(doc,separators=(',',':')).encode();meta+=b' '*(-len(meta)%4)
    path.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(binario),len(meta),b'JSON')+meta+struct.pack('<I4s',len(binario),b'BIN\0')+binario)
