"""Medições da animação e amostras dos vértices deformados da cena."""
import bpy,struct,json,numpy as np
from pathlib import Path
from mathutils import Vector
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(out/'visualizar_katana.blend'))
s=bpy.context.scene
r=bpy.data.objects['Jogador_masculino']
objs=[o for o in s.objects if o.type=='MESH' and o.name not in ['Fundo do dojo','Pista','Linha','Linha.001'] and not o.name.startswith('Marca de distância')]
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
with open('/tmp/katana_pranchas.bin','wb') as file:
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
            if o.name=='Katana • aço temperado':tip=float(a[:,2].min())
            if o.name=='Equipamento Wrist_L':hand=float(a[:,2].min())
            if o.name=='Equipamento Foot_L':footL=float(a[:,2].min())
            if o.name=='Equipamento Foot_R':footR=float(a[:,2].min())
        if r.matrix_world.to_scale().length<.01:continue
        grip=r.matrix_world@r.pose.bones['Grip_R'].head
        w=bpy.data.objects['Equipamento Weapon_R'].matrix_world
        left=r.matrix_world@r.pose.bones['Grip_L'].head
        err=(grip-w.translation).length
        report.append([f,tip,err,(left-w@Vector((0,.158,0))).length,grip.z,hand,footL,footR])
a=np.array(report)
print('Extremos',a.min(0),a.max(0),a.argmin(0)+1,flush=True)
assert len(a)==1117 and a[:,2:4].max()<.00001 and a[:,1].min()>0
print('Pega máxima em metros',a[:,2:4].max(0),flush=True)
np.savetxt(out/'fonte/medidas.csv',a,delimiter=',',header='quadro,piso_lamina,erro_pega,distancia_esquerda,altura_pega,piso_mao_esquerda,piso_pe_esquerdo,piso_pe_direito',fmt='%.7f')
