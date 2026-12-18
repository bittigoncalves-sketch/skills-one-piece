"""Evita que a otimização de escala constante reative objetos da técnica anterior."""
import struct,json
def proteger(path):
    raw=bytearray(path.read_bytes());n=struct.unpack_from('<I',raw,12)[0]
    d=json.loads(raw[20:20+n])
    for a in d['animations']:
        for c in a['channels']:
            if c['target']['path']!='scale':continue
            ac=d['accessors'][a['samplers'][c['sampler']]['output']]
            if ac['count']!=2:continue
            pos=28+n+d['bufferViews'][ac['bufferView']]['byteOffset']
            if max(struct.unpack_from('<6f',raw,pos))<.001:
                struct.pack_into('<3f',raw,pos+12,.00039,.00039,.00039)
    path.write_bytes(raw)
if __name__=='__main__':
    from pathlib import Path
    for p in Path('../../0.1').glob('*/*_*.glb'):proteger(p)
