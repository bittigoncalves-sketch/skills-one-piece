"""Reabre o Blender e confronta topologia, cores e hierarquia com cada GLB."""
from pathlib import Path
from collections import Counter
import bpy, math, json, struct
root=Path(__file__).resolve().parents[1]
assert bpy.app.background
# Validar antes de mar.py. O mar acrescenta ao Blender um objeto ausente do GLB.
# As repetições do mesmo nome no JSON dão a quantidade esperada de raízes.
entries=json.loads((root/'fonte/montagem.json').read_text())
names=Counter(i[0] for i in entries)
assert {p.stem for p in (root/'pecas').glob('*.glb')}==set(names)
report={}
for path in [*(root/'pecas').glob('*.glb'),root/'shells_town.glb']:
    # Os 12 bytes do cabeçalho e os 8 do primeiro bloco precedem o JSON do GLB.
    # A leitura dos acessores dispensa outra importação que poderia renomear nós.
    raw=path.read_bytes()
    magic,v,size,n,chunk=struct.unpack_from('<4s4I',raw)
    assert magic==b'glTF' and v==2 and size==len(raw)
    data=json.loads(raw[20:20+n])
    assert len(data['buffers'])==1 and 'uri' not in data['buffers'][0]
    nodes=data['nodes']
    bpy.ops.wm.open_mainfile(filepath=str(path.with_suffix('.blend')))
    objects=bpy.context.scene.objects
    assert not bpy.utils.blend_paths(absolute=True)
    assert {o.name for o in objects}=={o['name'] for o in nodes}
    assert {(o.parent.name,o.name) for o in objects if o.parent}=={(o['name'],nodes[c]['name']) for o in nodes for c in o.get('children',[])}
    # As peças avulsas ficam na origem. A montagem acrescenta sufixos numéricos
    # aos objetos repetidos e preserva uma raiz independente para cada ocorrência.
    origins=[o for o in objects if not o.parent]
    if path.stem=='shells_town':
        assert Counter(o.name.split('.')[0] for o in origins)==names
    else:
        assert len(origins)==1 and origins[0].location.length==0
    triangles=0
    for node in nodes:
        if 'mesh' not in node:continue
        o=objects[node['name']]
        m=o.data
        mesh=data['meshes'][node['mesh']]
        assert len(m.materials) and len(m.vertices)
        assert all(math.isfinite(c) for v in o.bound_box for c in v)
        for p in mesh['primitives']:
            assert {'POSITION','NORMAL','COLOR_0'}<=p['attributes'].keys()
        # Cada grupo de três índices representa um triângulo. A comparação cobre
        # contagens e presença de atributos, sem testar igualdade de cada componente.
        count=sum(data['accessors'][p['indices']]['count'] for p in mesh['primitives'])//3
        assert count==len(m.loop_triangles),(o.name,count,len(m.loop_triangles))
        triangles+=count
    report[path.stem]=dict(raizes=len(origins),objetos=len(objects),malhas=len(data['meshes']),triangulos=triangles)
(root/'fonte'/'medidas.json').write_text(json.dumps(report,indent=1,sort_keys=True))
print('PARES OK',len(report),report['shells_town'],flush=True)
