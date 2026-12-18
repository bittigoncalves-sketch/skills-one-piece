"""Reabrir as fontes, comparar a hierarquia e renderizar os GLBs importados."""
import bpy,math,sys,json,struct
from pathlib import Path
from mathutils import Vector
assert bpy.app.background
home=Path(__file__).resolve().parents[1]
exec((home/'fonte/lotes.py').read_text())
args=sys.argv[sys.argv.index('--')+1:]
view=args[0]
test='teste' in args
for idx in args[1:]:
    if idx=='teste':continue
    out=home/lotes[int(idx)]
    assets=[out/(n+'.glb') for n in nomes(int(idx))]
    if test:assets=list(out.glob('*.glb'))
    if view=='frente':
        for path in assets:
            data=path.read_bytes()
            doc=json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
            bpy.ops.wm.open_mainfile(filepath=str(path.with_suffix('.blend')))
            obs=bpy.context.scene.objects
            assert not doc.get('skins') and not doc.get('animations')
            assert not bpy.utils.blend_paths(absolute=True)
            assert {o.name for o in obs}=={n['name'] for n in doc['nodes']}
            assert {(o.parent.name,o.name) for o in obs if o.parent}=={(n['name'],doc['nodes'][c]['name']) for n in doc['nodes'] for c in n.get('children',[])}
            assert all(o.type in ['MESH','EMPTY'] for o in obs)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc=bpy.context.scene
    report={}
    cols=2 if len(assets)==4 else len(assets)
    for j,path in enumerate(assets):
        bpy.ops.import_scene.gltf(filepath=str(path))
        r=bpy.data.objects[path.stem]
        mesh=[o for o in r.children_recursive if o.type=='MESH']
        pts=[o.matrix_world@Vector(v) for o in mesh for v in o.bound_box]
        assert min(p.z for p in pts)>-.0001 and min(p.z for p in pts)<.001
        assert all(o.data.materials and len(o.data.polygons)>0 for o in mesh)
        report[path.stem]=dict(malhas=len(mesh),triangulos=sum(len(o.data.polygons) for o in mesh),xyz=[round(max(x)-min(x),4) for x in zip(*pts)])
        r.rotation_mode='XYZ'
        r.rotation_euler.z=math.radians(dict(frente=0,costas=158,perspectiva=31)[view])
        r.location.x=(j%cols-(cols-1)/2)*(2.62 if cols==2 else .62 if cols==6 else 2.23)
        r.location.z=(1-j//cols)*2.21 if cols==2 else 0
    if view=='frente':(out/'medidas.json').write_text(json.dumps(report,indent=2))
    bpy.context.view_layer.update()
    pitch=0 if view=='frente' else 6
    dim=(1490,665) if cols==3 else (1390,1200) if cols==2 else (1650,760)
    ship=False
    label=lotes[int(idx)]
    sc.render.engine='CYCLES'
    sc.cycles.samples=2 if test else 3
    sc.cycles.max_bounces=4
    sc.cycles.use_denoising=True
    sc.render.resolution_percentage=90 if test else 100
    sc.render.image_settings.file_format='PNG'
    sc.view_settings.view_transform='Khronos PBR Neutral'
    sc.view_settings.exposure=-.98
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
    if view=='corte':light(0,-1,.48,215,3,(1,.87,.7))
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
    bs.inputs['Emission Strength'].default_value=1.6
    bpy.context.object.data.materials.append(mb)
    sc.render.resolution_x,sc.render.resolution_y=dim
    # O teste direciona o PNG a uma pasta temporária. A renderização final usa o nome da vista.
    sc.render.filepath=str((Path('/tmp') if test else out)/((label+'_'+view if test else view)+'.png'))
    bpy.ops.render.render(write_still=True)
