"""Gera vistas auxiliares a partir dos próprios triângulos do GLB."""
import json,struct,tempfile,subprocess
from pathlib import Path
from PIL import Image
from io import BytesIO
from lotes import lotes,nomes
home=Path(__file__).resolve().parents[1]
def triangulos(path,j):
    buf=path.read_bytes()
    size=struct.unpack_from('<I',buf,12)[0]
    doc=json.loads(buf[20:20+size])
    def read(index):
        a=doc['accessors'][index]
        view=doc['bufferViews'][a['bufferView']]
        off=28+size+view.get('byteOffset',0)+a.get('byteOffset',0)
        code={5126:'3f',5123:'H',5125:'I',5121:'B'}[a['componentType']]
        step=struct.calcsize('<'+code)
        assert view.get('byteStride',step)==step
        return list(struct.iter_unpack('<'+code,buf[off:off+step*a['count']]))
    def visit(i,p):
        n=doc['nodes'][i]
        assert not any(k in n for k in ['rotation','scale','matrix'])
        pt=tuple(a+b for a,b in zip(p,n.get('translation',[0]*3)))
        if 'mesh' in n:
            for m in doc['meshes'][n['mesh']]['primitives']:
                c=doc['materials'][m['material']]['pbrMetallicRoughness'].get('baseColorFactor',[1]*4)
                rgb=[255*(1.055*u**(1/2.4)-.055) for u in c[:3]]
                verts=[tuple(a+b for a,b in zip(pt,q)) for q in read(m['attributes']['POSITION'])]
                idx=read(m['indices'])
                for k in range(0,len(idx),3):
                    yield struct.pack('<13f',j,*verts[idx[k][0]],*verts[idx[k+1][0]],*verts[idx[k+2][0]],*rgb)
        for child in n.get('children',[]):yield from visit(child,pt)
    yield from visit(doc['scenes'][0]['nodes'][0],(0,0,0))
with tempfile.TemporaryDirectory() as tmp:
    exe=tmp+'/vistas'
    subprocess.run(['g++','-O3','-std=c++17',str(home/'fonte/vistas.cpp'),'-o',exe],check=True)
    for i,lote in enumerate(lotes):
        pasta=home/lote
        if not pasta.exists():continue
        data=b''.join(t for j,n in enumerate(nomes(i)) for t in triangulos(pasta/(n+'.glb'),j))
        for name,angle in [('perspectiva',32),('costas',156)]:
            im=Image.open(BytesIO(subprocess.check_output([exe,str(len(nomes(i))),str(angle)],input=data)))
            im.resize((im.width//2,im.height//2),Image.Resampling.LANCZOS).save(pasta/(name+'.png'))
