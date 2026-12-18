"""Agrupa as faixas simultâneas da cena sem mudar os dados binários de animação."""
from pathlib import Path
import json,struct,sys
item=next((n for n in ['morgan','mosquete'] if n in sys.argv),'katana')
p=Path(__file__).resolve().parents[1]/f'visualizar_{item}.glb'
f=p.read_bytes()
size=struct.unpack_from('<I',f,12)[0]
d=json.loads(f[20:20+size])
merged=dict(name=f'Demonstracao_{item}',samplers=[],channels=[])
seen=set()
for a in d['animations']:
    base=len(merged['samplers'])
    merged['samplers'].extend(a['samplers'])
    for c in a['channels']:
        key=c['target']['node'],c['target']['path']
        assert key not in seen
        seen.add(key)
        c['sampler']+=base
        merged['channels'].append(c)
d['animations']=[merged]
raw=json.dumps(d,separators=(',',':')).encode()
raw+=b' '*(-len(raw)%4)
payload=struct.pack('<I',len(raw))+b'JSON'+raw+f[20+size:]
p.write_bytes(f[:8]+struct.pack('<I',len(payload)+12)+payload)
print('Canais de demonstração',len(seen))
