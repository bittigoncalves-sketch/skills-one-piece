"""Conferir clipes, pivô e ponta da espada após a reimportação do GLB."""
import bpy,json,numpy as np
from pathlib import Path
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.fps=45
bpy.ops.import_scene.gltf(filepath=str(out/'esgrima.glb'))
rig=next(o for o in s.objects if o.type=='ARMATURE')
for t in rig.animation_data.nla_tracks:t.mute=True
print(len(rig.data.bones),len(bpy.data.actions),bpy.data.objects.keys(),flush=True)
assert len(rig.data.bones)==69 and len(bpy.data.actions)==28
expected=np.loadtxt(out/'fonte/medidas.csv',delimiter=',')
clips=['01_Direita','02_Esquerda','03_De_Cima','04_De_Baixo','Z_Corte_a_Distancia','X_Sequencia_de_Cortes','C_Corte_Gigante','V_Combo_Relampago']
start=0
report={}
for suffix in clips:
    ac=bpy.data.actions['Esgrima_'+suffix]
    rig.animation_data.action=ac
    frames=round(ac.frame_range[1]-ac.frame_range[0])
    errors=[]
    for i in range(frames+1):
        s.frame_set(i+round(ac.frame_range[0]))
        point=rig.matrix_world@rig.pose.bones['Grip_R'].head
        diff=(point-bpy.data.objects['Espada'].matrix_world.translation).length
        tip=bpy.data.objects['Ponta.002'].matrix_world.translation
        errors.append([diff,abs(point.y-expected[start+i,4]),abs(tip.y-expected[start+i,5])])
    report[suffix]=[start+1,start+frames+1,np.max(errors,axis=0).tolist()]
    start+=frames
print(report,flush=True)
(out/'fonte/reimportacao.json').write_text(json.dumps(report,indent=2))
assert start==361 and max(max(r[2]) for r in report.values())<.001
print('GLB OK',flush=True)
