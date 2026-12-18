"""Medições da animação e amostras dos vértices deformados da cena."""
import bpy,struct,json,numpy as np
from pathlib import Path
from mathutils import Vector
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(out/'visualizar_esgrima.blend'))
s=bpy.context.scene
r=bpy.data.objects['Jogador_masculino']
objs=[o for o in s.objects if o.type=='MESH' and o.name not in ['Pista','Linha','Linha.001'] and not o.name.startswith('Marca de distância')]
objs.sort(key=lambda ob:ob.name!='Corpo')
mat_cache={}
faces=[];colors=[];offset=0
for ob in objs:
    m=ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    for tri in m.loop_triangles:
        mat=m.materials[tri.material_index]
        if mat not in mat_cache:
            node=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            rgb=[255*(1.055*x**(1/2.4)-.055) for x in mat.diffuse_color[:3]]
            mat_cache[mat]=[*rgb,node.inputs['Emission Strength'].default_value,node.inputs['Metallic'].default_value]
        colors.append(mat_cache[mat])
        faces.append([i+offset for i in tri.vertices])
        # O rasterizador descarta o verso. Duplicar só aqui as faces dos efeitos.
        if mat_cache[mat][3]>0 and not mat.use_backface_culling:
            faces.append(faces[-1][::-1])
            colors.append(mat_cache[mat])
    offset+=len(m.vertices)
report=[]
with open('/tmp/esgrima_pranchas.bin','wb') as file:
    def put(data,tp=np.float32):file.write(np.array(data,dtype=tp).tobytes())
    put([offset,len(faces),s.frame_end],np.int32);put(faces,np.int32);put(colors)
    cache={}
    for f in range(1,s.frame_end+1):
        s.frame_set(f)
        dg=bpy.context.evaluated_depsgraph_get()
        for o in objs:
            ob=o.evaluated_get(dg)
            if ob.matrix_world.to_scale().length<.001:
                file.write(bytes(len(o.data.vertices)*12));continue
            if o not in cache or o.name=='Corpo' or o.data.shape_keys:
                a=np.empty(len(ob.data.vertices)*3,np.float32)
                ob.data.vertices.foreach_get('co',a)
                cache[o]=a.reshape(-1,3)
            M=np.array(ob.matrix_world)
            a=cache[o]@M[:3,:3].T+M[:3,3]
            put(a)
            if o.name=='Corpo':z=float(a[:,2].min())
            if o.name=='Ponta.002':tip=float(a[:,2].min())
        grip=r.matrix_world@r.pose.bones['Grip_R'].head
        dist=(grip-bpy.data.objects['Espada'].matrix_world.translation).length
        report.append([f,z,tip,dist,grip.y-r.matrix_world.translation.y,bpy.data.objects['Ponta.002'].matrix_world.translation.y-r.matrix_world.translation.y])
a=np.array(report)
print('Limites',a.min(0),a.max(0),a.argmin(0)+1,flush=True)
print('Cortes',a[[14,43,72,101,138,313]],flush=True)
np.savetxt(out/'fonte/medidas.csv',a,delimiter=',',header='quadro,piso_corpo,piso_ponta,erro_pega,y_pega,y_ponta',fmt='%.7f')
