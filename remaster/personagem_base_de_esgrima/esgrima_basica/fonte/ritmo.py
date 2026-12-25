"""Reindexar somente os relógios das ações de esgrima na exportação do personagem."""
import struct
file=out/'esgrima.glb'
raw=file.read_bytes()
size=struct.unpack_from('<I',raw,12)[0]
doc=json.loads(raw[20:20+size])
binary=bytearray(raw[28+size:])
clocks={}
for act in doc['animations']:
    if not act['name'].startswith('Esgrima_'):continue
    for sm in act['samplers']:
        idx=sm['input']
        if idx not in clocks:
            old=doc['accessors'][idx]
            assert old['type']=='SCALAR' and old['componentType']==5126
            view=doc['bufferViews'][old['bufferView']]
            pos=view.get('byteOffset',0)+old.get('byteOffset',0)
            times=[v/1.5 for v in struct.unpack_from('<%df'%old['count'],binary,pos)]
            a=dict(bufferView=len(doc['bufferViews']),componentType=5126,type='SCALAR',count=len(times),min=[times[0]],max=[times[-1]])
            binary.extend(bytes((-len(binary))%4))
            doc['bufferViews'].append(dict(buffer=0,byteOffset=len(binary),byteLength=len(times)*4))
            binary.extend(struct.pack('<%df'%len(times),*times))
            clocks[idx]=len(doc['accessors'])
            doc['accessors'].append(a)
        sm['input']=clocks[idx]
doc['buffers'][0]['byteLength']=len(binary)
encoded=json.dumps(doc,separators=(',',':')).encode()
encoded+=b' '*(-len(encoded)%4)
payload=struct.pack('<I',len(encoded))+b'JSON'+encoded+struct.pack('<I',len(binary))+b'BIN\0'+binary
file.write_bytes(raw[:8]+struct.pack('<I',len(payload)+12)+payload)
