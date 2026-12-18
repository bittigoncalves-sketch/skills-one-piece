# Conferência do lote navio base. As prévias mostram a geometria reimportada do GLB.
import bpy,struct,json,sys,math
from pathlib import Path
from mathutils import Vector
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
view=args[0] if args else 'perspectiva'
test='teste' in args
# O enquadramento depende da quantidade de GLBs. Mantenha na pasta somente os arquivos deste lote.
assets=sorted(out.glob('*.glb'))
report={}
for path in assets:
    b=path.read_bytes()
    # O primeiro bloco JSON permite conferir a árvore antes que o importador renomeie objetos.
    magic,v,length,n,chunk=struct.unpack_from('<4s4I',b)
    assert length==len(b) and v==2 and magic==b'glTF'
    doc=json.loads(b[20:20+n])
    bpy.ops.wm.open_mainfile(filepath=str(path.with_suffix('.blend')))
    objects=bpy.context.scene.objects
    assert {o.name for o in objects}=={n['name'] for n in doc['nodes']}
    assert not bpy.utils.blend_paths(absolute=True)
    # Compare os pares de pai e filho pelo nome, sem depender da ordem dos nós no arquivo.
    links={(n['name'],doc['nodes'][c]['name']) for n in doc['nodes'] for c in n.get('children',[])}
    assert links=={(o.parent.name,o.name) for o in objects if o.parent}
    assert len(doc['meshes'])==len([o for o in objects if o.type=='MESH'])
# Descarte a cena editável antes de importar todos os GLBs em um estúdio vazio.
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
roots=[]
for path in assets:
    bpy.ops.import_scene.gltf(filepath=str(path))
    root=bpy.data.objects[path.stem]
    roots.append(root)
    meshes=[o for o in root.children_recursive if o.type=='MESH']
    # Calcule os limites em coordenadas da cena antes de posicionar as peças para a imagem.
    pts=[o.matrix_world@Vector(v) for o in meshes for v in o.bound_box]
    bounds=[round(max(r)-min(r),4) for r in zip(*pts)]
    assert min(bounds)>0 and all(len(o.data.polygons) and len(o.data.materials) for o in meshes)
    report[path.stem]=dict(malhas=len(meshes),grupos=1+len(root.children_recursive)-len(meshes),xyz=bounds,triangulos=sum(len(o.data.polygons) for o in meshes))
print(report,flush=True)
# O relatório é atualizado inclusive no modo de teste, antes dos ajustes de apresentação.
(out/'fonte'/'medidas.json').write_text(json.dumps(report,indent=2))
# Um arquivo seleciona o navio, quatro selecionam a prancha de ferro e três a de adereços.
ship=len(roots)==1
if ship:
    assert 'Lateral removível' in bpy.data.objects
    # A visibilidade muda apenas na cena de prévia. O GLB conserva todas as peças.
    if view in ('corte','planta'):
        for g in (['Lateral removível'] if view=='corte' else ['Velame']):
            for ob in bpy.data.objects[g].children_recursive:ob.hide_render=True
    if view=='corte':
        for ob in bpy.data.objects['Cabine removível'].children_recursive:ob.hide_render=True
    angles=[32 if view=='perspectiva' else 0 if view in ('planta','corte','frente') else -151]
    pitch={'perspectiva':12,'planta':90,'corte':2,'frente':0}.get(view,20)
    xs=[0];zs=[0]
    dim=(1400,1000) if view!='planta' else (1400,730)
    roots[0].scale*=.128
elif len(roots)==4:
    angles=[35,35,31,28] if view=='perspectiva' else [0]*4 if view=='frente' else [-147]*4
    xs=[-1.82,-.56,.54,1.51];zs=[0]*4
    if view!='perspectiva': xs=[-1.53,-.54,.53,1.5] if view=='costas' else [-2.08,-.68,.53,1.5]
    pitch=18 if view!='frente' else 0
    dim=(2100,800)
else:
    angles=[39,33,43] if view=='perspectiva' else [0]*3 if view=='frente' else [-140,-145,-137]
    xs=[-1.23,.14,1.60] if view=="perspectiva" else [-1.48,.10,1.52];zs=[.14,-.14,.02]
    pitch=19 if view!='frente' else 0
    dim=(2190,800)
for r,a,x,z in zip(roots,angles,xs,zs):
    r.rotation_mode='XYZ'
    r.rotation_euler.z=math.radians(a)
    r.location.x=x
    r.location.z=z
    if not ship and len(roots)==3:
        # A escala de apresentação varia por item. O relatório já registrou os valores de importação.
        r.scale*=dict(fogo_01=1.53,fogo_02=2.55,fogo_03=.89)[r.name]
bpy.context.view_layer.update()
# A iluminação e o fundo pertencem apenas ao estúdio de conferência.
sc.render.engine='CYCLES'
sc.cycles.samples=4 if test else (5 if ship else 12)
sc.cycles.max_bounces=4
sc.cycles.use_denoising=True
sc.render.resolution_percentage=65 if test else 100
sc.render.image_settings.file_format='PNG'
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.view_settings.exposure=-.86 if ship else -.55
sc.world=bpy.data.worlds.new('Estúdio')
sc.world.use_nodes=True
bg=sc.world.node_tree.nodes.get('Background')
bg.inputs[0].default_value=(.87,.9,1,1)
bg.inputs[1].default_value=.68
# Aponte o eixo de emissão da luz de área para a região central do modelo.
def light(x,y,z,w,size,color):
    bpy.ops.object.light_add(type='AREA',location=(x,y,z))
    ob=bpy.context.object
    ob.data.energy=w
    ob.data.shape='DISK'
    ob.data.size=size
    ob.data.color=color
    ob.rotation_euler=(Vector((0,0,1))-ob.location).to_track_quat('-Z','Y').to_euler()
light(-2.7,-3.5,4.7,405,3.4,(1,.94,.88))
light(2.8,-3,2.3,192,3.1,(1,.97,.94))
light(1.4,1.8,3.4,440,2.8,(1,.96,.88))
if view=='corte':light(0,-1,.48,56,3,(1,.87,.7))
bpy.ops.object.camera_add()
sc.camera=cam=bpy.context.object
cam.data.type='ORTHO'
cam.rotation_euler=(math.radians(90-pitch),0,0)
mat=cam.rotation_euler.to_matrix()
# Projete os limites visíveis nos eixos da câmera para enquadrar a vista sem cortar as bordas.
pts=[mat.transposed()@(o.matrix_world@Vector(v)) for o in sc.objects if o.type=='MESH' and not o.hide_render for v in o.bound_box]
bounds=[(min(r),max(r)) for r in zip(*pts)]
mid=Vector([(a+b)/2 for a,b in bounds])
cam.location=mat@(mid+Vector((0,0,8)))
cam.data.ortho_scale=1.062*max(bounds[0][1]-bounds[0][0],(bounds[1][1]-bounds[1][0])*dim[0]/dim[1])
bpy.ops.mesh.primitive_plane_add(size=40,location=mat@(mid-Vector((0,0,4))),rotation=cam.rotation_euler)
mb=bpy.data.materials.new('Fundo')
mb.use_nodes=True
bs=mb.node_tree.nodes['Principled BSDF']
bs.inputs['Base Color'].default_value=(.53,.6,.72,1)
bs.inputs['Emission Color'].default_value=(.66,.72,.84,1)
bs.inputs['Emission Strength'].default_value=1.25
bpy.context.object.data.materials.append(mb)
sc.render.resolution_x,sc.render.resolution_y=dim
# O teste direciona o PNG a uma pasta temporária. A renderização final usa o nome da vista.
sc.render.filepath=str((Path('/tmp/estaleiro_voxel')/(assets[0].stem+'_'+view+'.png')) if test else (out/(view+'.png')))
bpy.ops.render.render(write_still=True)
