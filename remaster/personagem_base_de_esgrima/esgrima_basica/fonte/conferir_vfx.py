"""Compara vértices deformados das faixas no Blender e no GLB de demonstração."""
import bpy,json,numpy as np
from pathlib import Path
out=Path(__file__).resolve().parents[1]
def coletar(offset):
    obj={o.name:o for o in bpy.context.scene.objects if o.type=='MESH' and o.data.shape_keys}
    assert len(obj)==51,len(obj)
    samples={}
    for frame in range(1,363):
        bpy.context.scene.frame_set(frame-offset)
        dg=bpy.context.evaluated_depsgraph_get()
        for nome,o in obj.items():
            ob=o.evaluated_get(dg)
            if ob.matrix_world.to_scale().length<.002:continue
            a=np.empty(len(ob.data.vertices)*3,np.float32)
            ob.data.vertices.foreach_get('co',a)
            mat=np.array(ob.matrix_world)
            a=a.reshape(-1,3)@mat[:3,:3].T+mat[:3,3]
            # Extremos em seis eixos, sem depender da ordem dos vértices na exportação.
            a=a@np.array([[1,0,0,1,1,0],[0,1,0,1,0,1],[0,0,1,0,1,1]])
            samples[nome,frame]=np.array([a.min(0),a.max(0)])
    return samples
bpy.ops.wm.open_mainfile(filepath=str(out/'visualizar_esgrima.blend'))
original=coletar(0)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps=45
bpy.ops.import_scene.gltf(filepath=str(out/'visualizar_esgrima.glb'))
glb=coletar(1)
assert glb.keys()==original.keys(),list(glb.keys()^original.keys())[:10]
errors={entry:float(abs(value-glb[entry]).max()) for entry,value in original.items()}
print('Amostras',len(errors),'maiores desvios',sorted(errors.items(),key=lambda p:-p[1])[:6],flush=True)
assert max(errors.values())<.001
relatorio={}
for nome,frame in errors:
    r=relatorio.setdefault(nome,dict(quadros=0,erro_maximo_m=0))
    r['quadros']+=1
    r['erro_maximo_m']=max(r['erro_maximo_m'],errors[nome,frame])
(out/'fonte/vfx_glb.json').write_text(json.dumps(relatorio,indent=2,ensure_ascii=False))
