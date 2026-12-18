"""Verifique os grupos, as coleções e a geometria dos seis arquivos no Blender."""
import bpy, json, struct, math
from pathlib import Path
assert bpy.app.background
root=Path(__file__).resolve().parents[1]
for asset in ['buggy','nami','zoro','galeao_pirata','galeao_naval','navio_creme']:
    path=root/(asset+'.glb')
    raw=path.read_bytes()
    magic,v,size,n,chunk=struct.unpack_from('<4s4I',raw)
    assert magic==b'glTF' and v==2 and size==len(raw)
    data=json.loads(raw[20:20+n])
    assert len(data['buffers'])==1 and 'uri' not in data['buffers'][0]
    assert not data.get('images') and not data.get('animations')
    nodes=data['nodes']
    bpy.ops.wm.open_mainfile(filepath=str(path.with_suffix('.blend')))
    objects=bpy.context.scene.objects
    assert not bpy.utils.blend_paths(absolute=True)
    assert {o.name for o in objects}=={o['name'] for o in nodes}
    assert {(o.parent.name,o.name) for o in objects if o.parent}=={(o['name'],nodes[c]['name']) for o in nodes for c in o.get('children',[])}
    scene=bpy.context.evaluated_depsgraph_get()
    triangles=0
    for node in nodes:
        if 'mesh' not in node:continue
        o=objects[node['name']].evaluated_get(scene)
        m=o.data
        mesh=data['meshes'][node['mesh']]
        assert len(m.materials) and len(m.vertices)
        assert all(math.isfinite(c) for v in o.bound_box for c in v)
        count=sum(data['accessors'][p['indices']]['count'] for p in mesh['primitives'])//3
        assert count==len(m.loop_triangles),(o.name,count,len(m.loop_triangles))
        triangles+=count
    if asset in ['buggy','nami','zoro']:
        for s in ['L','R']:
            for parent,child in [('Braço','Mão'),('Coxa','Pé')]:
                assert objects[child+'.'+s] in objects[parent+'.'+s].children_recursive
        assert objects['Cabelo'] in objects['Cabeça'].children_recursive
    else:
        for idx,title in enumerate(['Velame','Lateral removível','Cabine removível'],1):
            coll=bpy.data.collections[f'{idx:02d} • {title}']
            o=objects[title]
            assert set(coll.objects)=={o,*o.children_recursive}
        assert sum(o.name.startswith('Mastro ') and o.type=='EMPTY' for o in objects)==(2 if asset=='navio_creme' else 3)
    print('VALIDADO',asset,len(nodes),triangles,flush=True)
