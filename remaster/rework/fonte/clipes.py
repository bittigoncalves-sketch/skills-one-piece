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
    def add(x,kind):
        data=np.asarray(x,dtype='<f').tobytes()
        views.append(dict(buffer=0,byteOffset=len(binario),byteLength=len(data)))
        binario.extend(data)
        a=dict(bufferView=len(views)-1,componentType=5126,count=len(x),type=kind)
        if kind=='SCALAR':a.update(min=[float(x[0])],max=[float(x[-1])])
        acc.append(a)
        return len(acc)-1
    for item in clips:
        first=item['inicio']-1;N=item['quadros']
        anim=dict(name=item['acao'],channels=[],samplers=[])
        times=np.arange(N+1)/30;it=add(times,'SCALAR');ib=add(times[[0,-1]],'SCALAR')
        for channel in allanim['channels']:
            sam=allanim['samplers'][channel['sampler']]
            x=read(sam['input']).flatten();y=read(sam['output'])
            assert sam.get('interpolation','LINEAR')in ('LINEAR','STEP')
            z=np.array([np.interp(times+first/30,x,y[:,i]) for i in range(y.shape[1])]).T
            if z.shape[1]==4:z/=np.linalg.norm(z,axis=1)[:,None]
            assert np.isfinite(z).all()
            const=np.max(abs(z-z[0]))<1e-6
            if const:
                prop=channel['target']['path'];node=doc['nodes'][channel['target']['node']]
                base=node.get(prop,{'scale':[1]*3,'rotation':[0,0,0,1],'translation':[0]*3}[prop])
                if np.max(abs(z[0]-base))<1e-6 and prop!='scale':continue
                z=z[[0,-1]]
            anim['channels'].append(dict(target=channel['target'],sampler=len(anim['samplers'])))
            anim['samplers'].append(dict(input=ib if const else it,output=add(z,'VEC'+str(z.shape[1]))))
        doc['animations'].append(anim)
    doc['buffers'][0]['byteLength']=len(binario)
    meta=json.dumps(doc,separators=(',',':')).encode();meta+=b' '*(-len(meta)%4)
    path.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(binario),len(meta),b'JSON')+meta+struct.pack('<I4s',len(binario),b'BIN\0')+binario)
