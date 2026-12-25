"""Amostras da geometria final da animação a 30 fps para a prévia."""
from pathlib import Path
import bpy,sys,numpy as np
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(out/('rei_gorila.blend')))
sc=bpy.context.scene
objs=[o for o in sc.objects if o.type=='MESH']
with open(sys.argv[-1],'wb') as data:
    def send(a,t=np.float32):data.write(np.array(a,dtype=t).tobytes())
    faces=[];colors=[];offset=0
    for ob in objs:
        m=ob.data
        lut=[]
        for mat in m.materials:
            bs=mat.node_tree.nodes.get('Principled BSDF')
            rgb=[min(255,max(0,255*(1.055*x**(1/2.4)-.055))) for x in mat.diffuse_color[:3]]
            lut.append([*rgb,bs.inputs['Emission Strength'].default_value,bs.inputs['Metallic'].default_value])
        for tri in m.loop_triangles:
            faces.append([i+offset for i in tri.vertices])
            colors.append(lut[tri.material_index])
        offset+=len(m.vertices)
    send([offset,len(faces),312],np.int32)
    send(faces,np.int32)
    send(colors)
    for j in range(312):
        sc.frame_set(1+2*j)
        dg=bpy.context.evaluated_depsgraph_get()
        for ob in objs:
            mesh=ob.evaluated_get(dg).data
            assert len(ob.data.vertices)==len(mesh.vertices)
            pts=np.empty(len(mesh.vertices)*3,np.float32)
            mesh.vertices.foreach_get('co',pts)
            send(pts)
print('Amostras prontas',flush=True)

