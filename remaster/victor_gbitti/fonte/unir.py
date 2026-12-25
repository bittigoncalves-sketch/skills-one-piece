"""Compatibilidade com a exportação Blender que separa uma ação por objeto."""
import json,struct
from pathlib import Path
def unir(dest):
    b=dest.read_bytes()
    n=struct.unpack_from('<I',b,12)[0]
    doc=json.loads(b[20:20+n])
    anim=dict(name='O_ultimo_segundo',channels=[],samplers=[])
    usados=set()
    for acao in doc['animations']:
        off=len(anim['samplers'])
        for canal in acao['channels']:
            ident=(canal['target']['node'],canal['target']['path'])
            assert ident not in usados
            usados.add(ident)
            canal['sampler']+=off
            anim['channels'].append(canal)
        anim['samplers'].extend(acao['samplers'])
    doc['animations']=[anim]
    assert len(doc['skins'])==5
    j=json.dumps(doc,separators=(',',':'),ensure_ascii=False).encode()
    j+=b' '*(-len(j)%4)
    dest.write_bytes(b[:8]+struct.pack('<II',len(b)-n+len(j),len(j))+b[16:20]+j+b[20+n:])
    print('GLB OK',len(doc['nodes']),len(anim['channels']),flush=True)
if __name__=='__main__':unir(Path(__file__).resolve().parents[1]/'duelo.glb')
