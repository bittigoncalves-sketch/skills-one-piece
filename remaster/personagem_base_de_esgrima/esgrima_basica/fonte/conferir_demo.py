"""Acompanha a pega da cena completa e confere o deslocamento real no GLB."""
import bpy,numpy as np
from pathlib import Path
p=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.fps=45
bpy.ops.import_scene.gltf(filepath=str(p/'visualizar_esgrima.glb'))
r=next(o for o in s.objects if o.type=='ARMATURE')
t=bpy.data.objects['Teleporte V']
target=bpy.data.objects['Alvo móvel']
print('Faixas',len(bpy.data.actions),r.name,t.name,flush=True)
ref=np.loadtxt(p/'fonte/medidas.csv',delimiter=',')
errors=[]
for j in range(362):
    s.frame_set(j)
    point=r.matrix_world@r.pose.bones['Grip_R'].head
    hand=bpy.data.objects['Espada'].matrix_world.translation
    u=min(1,max(0,(j+1-304)/4))
    move=-2.1*u*u*(3-2*u)
    errors.append([abs(t.matrix_world.translation.y-move),abs(target.matrix_world.translation.y-(-1.37 if j<116 else -3.46)),(point-hand).length,abs(point.y-ref[j,4]-move)])
print('Erros máximos',np.max(errors,axis=0),flush=True)
assert np.max(errors)<.001
