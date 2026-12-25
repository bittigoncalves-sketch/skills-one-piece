"""Inspeciona o apoio no maciço (sem considerar os adornos de rocha)."""
import bpy
from pathlib import Path
from mathutils import Vector
# Executar sobre a cidade gerada por modelar.py, antes de mar.py. O objeto
# de água tem origem própria e não é um elemento terrestre a testar.
bpy.ops.wm.open_mainfile(filepath=str(Path(__file__).resolve().parents[1]/'shells_town.blend'))
obj=bpy.context.scene.objects
terrain=[m for m in obj if 'Maciço' in m.name]
# O primeiro maciço atingido de cima para baixo define a cota de apoio. Esse
# cálculo presume raízes dos patamares sem rotação ou escala, com X e Y zerados.
def level(x,y):
    for m in sorted(terrain,key=lambda m:-m.parent.location.z):
        ok,p,n,_=m.ray_cast((x,y,90),(0,0,-1))
        if ok:return round(p.z+m.parent.location.z,2)
    return 0
errors=[]
for o in obj:
    if o.parent or o.name.startswith(('patamar','rochedo','batel','escada')):continue
    x,y,z=o.location
    # Além do centro, examino os vértices no plano da base das construções
    # indicadas. Uma quina pode avançar sobre a falésia com o centro ainda apoiado.
    checks=[(x,y)]
    if o.name.startswith(('casa','sobrado','quartel','guarita','bastiao')):
        mesh=next(i for i in o.children if i.name.endswith(('Reboco','Alojamentos','Torre de pedra')))
        checks.extend((o.matrix_world@v.co).xy for v in mesh.data.vertices if v.co.z==0)
    # A margem de 3 cm absorve arredondamento e pequenos desvios da superfície.
    bad=set(level(*p) for p in checks if abs(level(*p)-z)>.03)
    if bad:errors.append((o.name,round(x,2),round(y,2),z,bad))
print('APOIO',len(errors),*errors,sep='\n',flush=True)
assert not errors

# Compara as superfícies das fachadas, portas e coberturas contra escadas e vizinhos.
from mathutils.bvhtree import BVHTree
from functools import lru_cache
@lru_cache(None)
# Transformo cada parte para coordenadas mundiais e reúno as faces por raiz.
# O cache evita recalcular a mesma árvore de volumes a cada par de vizinhos.
def geom(raiz):
    pontos,faces=[],[]
    for m in raiz.children:
        offset=len(pontos)
        pontos.extend(m.matrix_world@v.co for v in m.data.vertices)
        faces.extend([offset+i for i in p.vertices] for p in m.data.polygons)
    return BVHTree.FromPolygons(pontos,faces)
casas=[o for o in obj if not o.parent and o.name.startswith(('casa','sobrado'))]
escadas=[o for o in obj if not o.parent and o.name.startswith('escada')]
# A triagem de 22 m limita a busca a vizinhos desta escala. O teste cobre
# moradia contra moradia e moradia contra escada. Outros pares ficam fora.
for i,o in enumerate(casas):
    for outro in casas[i+1:]+escadas:
        if (o.location-outro.location).length>22:continue
        if geom(o).overlap(geom(outro)):
            errors.append((o.name,outro.name))
print('CASAS',len(casas),'ESCADAS',len(escadas),'INTERSEÇÕES',errors,flush=True)
assert not errors
