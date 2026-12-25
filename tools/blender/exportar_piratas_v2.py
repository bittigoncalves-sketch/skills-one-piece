"""Consolida por membro a geometria da dupla para experimentos de integracao.

Nao altera o .blend autoral. Os GLBs saem em /tmp ate a integracao e validacao.
"""
import bpy
from mathutils import Matrix
import math
import os

PALETA = os.environ.get('PIRATAS_PALETA') == '1'
PBR = os.environ.get('PIRATAS_PBR') == '1'
palette_materials = {}

sc=bpy.data.scenes['Piratas - estudo de referencia']
bpy.context.window.scene=sc
deps=bpy.context.evaluated_depsgraph_get()

def descendentes(root):
    yield root
    for ch in root.children:
        yield from descendentes(ch)

def consolidar(parent, name, source, extra):
    verts=[]; faces=[]; material_ids=[]; materials=[]
    for child in source.children:
        if child.type != 'MESH':
            continue
        evaluated=child.evaluated_get(deps)
        mesh=evaluated.to_mesh()
        transform=extra @ child.matrix_local
        offset=len(verts)
        verts.extend(tuple(transform @ v.co) for v in mesh.vertices)
        for poly in mesh.polygons:
            faces.append(tuple(offset+i for i in poly.vertices))
            mat=mesh.materials[poly.material_index] if len(mesh.materials) else None
            if mat not in materials: materials.append(mat)
            material_ids.append(materials.index(mat))
        evaluated.to_mesh_clear()
    if PBR:
        # Cada grupo tem um unico material para que o exportador preserve a cor
        # por vertice em todas as partes, inclusive as metalicas.
        by_key={}
        for face,mid in zip(faces,material_ids):
            mat=materials[mid]
            shader=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            key=(round(shader.inputs['Roughness'].default_value,2),round(shader.inputs['Metallic'].default_value,2))
            by_key.setdefault(key,[]).append((face,mid))
        for numero,(key,items) in enumerate(by_key.items()):
            mesh=bpy.data.meshes.new('consolidado_'+name+'_'+str(numero))
            mesh.from_pydata(verts,[],[f for f,_ in items]); mesh.update()
            if key not in palette_materials:
                novo=bpy.data.materials.new('Paleta PBR %.2f %.2f' % key); novo.use_nodes=True
                bsdf=next(n for n in novo.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
                bsdf.inputs['Base Color'].default_value=(1,1,1,1)
                bsdf.inputs['Roughness'].default_value=key[0]; bsdf.inputs['Metallic'].default_value=key[1]
                cor=novo.node_tree.nodes.new('ShaderNodeVertexColor'); cor.layer_name='CorDoMaterial'
                novo.node_tree.links.new(cor.outputs['Color'],bsdf.inputs['Base Color'])
                palette_materials[key]=novo
            mesh.materials.append(palette_materials[key])
            colors=mesh.color_attributes.new(name='CorDoMaterial',type='FLOAT_COLOR',domain='CORNER')
            for poly,(_,mid) in zip(mesh.polygons,items):
                for loop in poly.loop_indices: colors.data[loop].color=materials[mid].diffuse_color
            obj=bpy.data.objects.new('Geo_'+name+'__'+str(numero),mesh); sc.collection.objects.link(obj); obj.parent=parent
        return
    mesh=bpy.data.meshes.new('consolidado_'+name)
    mesh.from_pydata(verts,[],faces); mesh.update()
    if PALETA:
        # Experimento: cor por canto e um unico material fosco. Geometria e cores
        # sao preservadas; o brilho do metal muda e deve ser avaliado visualmente.
        vertex_color = mesh.color_attributes.new(name='CorDoMaterial', type='FLOAT_COLOR', domain='CORNER')
        grupos = []
        for mat in materials:
            shader = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
            key = (.8, 0.0)
            if key not in palette_materials:
                novo=bpy.data.materials.new('Paleta %.1f %.1f' % key); novo.use_nodes=True
                bsdf=next(n for n in novo.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
                bsdf.inputs['Base Color'].default_value=(1,1,1,1)
                bsdf.inputs['Roughness'].default_value=key[0]; bsdf.inputs['Metallic'].default_value=key[1]
                cor=novo.node_tree.nodes.new('ShaderNodeVertexColor'); cor.layer_name='CorDoMaterial'
                novo.node_tree.links.new(cor.outputs['Color'],bsdf.inputs['Base Color'])
                palette_materials[key]=novo
            grupos.append(palette_materials[key])
        unicos=[]
        for m in grupos:
            if m not in unicos: unicos.append(m); mesh.materials.append(m)
        for poly,index in zip(mesh.polygons,material_ids):
            poly.material_index=unicos.index(grupos[index])
            for loop in poly.loop_indices: vertex_color.data[loop].color=materials[index].diffuse_color
    else:
        for mat in materials: mesh.materials.append(mat)
        for poly,index in zip(mesh.polygons,material_ids): poly.material_index=index
    obj=bpy.data.objects.new('Geo_'+name,mesh); sc.collection.objects.link(obj); obj.parent=parent
    return obj

def espada(parent):
    # Lamina e guarda sao geometria propria; o visual antigo dependia de
    # regioes escuras do atlas que nao pertencem a estas roupas.
    materials=[]
    for name,rgba,metal in [('aco',(0.56,.60,.64,1),.55),('fio',(0.84,.85,.83,1),.35),('guarda',(.68,.38,.08,1),.45),('cabo',(.12,.045,.025,1),0)]:
        m=bpy.data.materials.get('Piratas arma | '+name)
        if not m:
            m=bpy.data.materials.new('Piratas arma | '+name); m.diffuse_color=rgba; m.use_nodes=True
            bsdf=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            bsdf.inputs['Base Color'].default_value=rgba; bsdf.inputs['Metallic'].default_value=metal
            bsdf.inputs['Roughness'].default_value=.42
        materials.append(m)
    verts=[]; faces=[]; ids=[]
    def cubo(center,size,mat):
        x,y,z=center; a,b,c=(v/2 for v in size); off=len(verts)
        verts.extend([(x+dx*a,y+dy*b,z+dz*c) for dx,dy,dz in [(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1)]])
        for f in [(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3),(0,2,3,1),(4,5,7,6)]: faces.append(tuple(off+i for i in f)); ids.append(mat)
    cubo((0,0,0),(.055,.16,.055),3)
    cubo((0,-.10,0),(.21,.035,.07),2)
    cubo((0,-.43,0),(.075,.63,.035),0)
    cubo((-.033,-.43,0),(.012,.61,.04),1)
    cubo((0,-.755,0),(.045,.04,.025),1)
    cubo((0,.095,0),(.085,.04,.075),2)
    mesh=bpy.data.meshes.new('Sabre'); mesh.from_pydata(verts,[],faces); mesh.update()
    for m in materials: mesh.materials.append(m)
    for poly,index in zip(mesh.polygons,ids): poly.material_index=index
    ob=bpy.data.objects.new('Geo_itemMainHand',mesh); sc.collection.objects.link(ob); ob.parent=parent

for tag in ('vermelho','azul'):
    original=next(o for o in sc.objects if o.type=='EMPTY' and o.parent is None and o.name=='Pirata '+tag)
    exportroot=bpy.data.objects.new('Prototipo_'+tag,None); sc.collection.objects.link(exportroot)
    mapnames={'cabeca':'head','torso':'torso','braco_esquerdo':'left_arm','braco_direito':'right_arm','perna_esquerda':'left_leg','perna_direita':'right_leg'}
    for part in original.children:
        key=part.name.split('.')[0]
        if key not in mapnames: continue
        name=mapnames[key]
        pivot=bpy.data.objects.new('Pivot_'+name,None); sc.collection.objects.link(pivot); pivot.parent=exportroot
        pivot.location=part.location
        extra=Matrix.Diagonal((part.scale.x,part.scale.y,part.scale.z,1))
        if name=='left_arm': extra=Matrix.Rotation(-(math.pi/2-.18),4,'Y') @ extra
        if name=='right_arm': extra=Matrix.Rotation(math.pi/2-.18,4,'Y') @ extra
        consolidar(pivot,name,part,extra)
    espada(exportroot)
    for obj in sc.objects: obj.select_set(False)
    for obj in descendentes(exportroot): obj.select_set(True)
    bpy.context.view_layer.objects.active=exportroot
    path='/tmp/codex_pirata_%s%s.glb' % (tag, '_pbr' if PBR else '_paleta' if PALETA else '')
    options = {'export_vertex_color':'NAME', 'export_vertex_color_name':'CorDoMaterial'} if PALETA or PBR else {}
    bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',use_selection=True,use_active_scene=True,export_animations=False, **options)
    print('EXPORTADO',tag,'nodes',len(list(descendentes(exportroot))),'arquivo',path)
