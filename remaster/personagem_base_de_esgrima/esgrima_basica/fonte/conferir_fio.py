"""Aferição independente da trajetória pelas malhas, inclusive no GLB reimportado."""
from pathlib import Path
import bpy,sys,numpy as np,math,json
from mathutils import Vector as V
out=Path(__file__).resolve().parents[1]
old='antes' in sys.argv
glb='glb' in sys.argv
if glb:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps=45
    bpy.ops.import_scene.gltf(filepath=str(out/'esgrima.glb'))
else:bpy.ops.wm.open_mainfile(filepath='/tmp/ficha/antes.blend' if old else str(out/'esgrima.blend'))
s=bpy.context.scene
r=next(o for o in s.objects if o.type=='ARMATURE')
if glb:
    for tr in r.animation_data.nla_tracks:tr.mute=True
def pos(n):return bpy.data.objects[n].matrix_world.translation
def bone(n):return r.matrix_world@r.pose.bones[n].head
def vector(a):return a/max(np.linalg.norm(a),1e-12)
def transverse(v,d):return vector(v-d*np.dot(d,v))
def erro(a,b):return math.degrees(math.acos(np.clip(np.dot(a,b),-1,1)))
start=1
names=['01_Direita','02_Esquerda','03_De_Cima','04_De_Baixo','Z_Corte_a_Distancia','X_Sequencia_de_Cortes','C_Corte_Gigante','V_Combo_Relampago']
report={}
guarda=None
max_guard=0
for i,(name,frames,hits) in enumerate(zip(names,[29,29,29,29,48,62,63,72],[[14],[14],[14],[14],[22],[10,17,24,31],[32],[23,30,39,48]])):
    if glb:
        ac=bpy.data.actions['Esgrima_'+name]
        r.animation_data.action=ac
        start=round(ac.frame_range[0])
    data=[]
    for j in range(frames+1):
        s.frame_set(j+start)
        if j==0 or j==frames:
            matrizes=np.array([np.array(b.matrix) for b in r.pose.bones])
            if guarda is None:guarda=matrizes
            max_guard=max(max_guard,float(abs(matrizes-guarda).max()))
        g=np.array(pos('Espada'))
        d=vector(np.array(pos('Ponta.002'))-g)
        edge=transverse(np.array(pos('Gume')-pos('Dorso')),d)
        data.append((g,d,edge,bone('Grip_L')-bone('UpperArm_L'),bone('Foot_L'),bone('Foot_R'),bone('Torso'),(bone('Grip_R')-pos('Espada')).length))
    grip,axis,edge,arm,lf,rf,hip,gap=map(np.array,zip(*data))
    pts=grip+.61*axis
    def angle(j):return erro(edge[j],transverse(pts[j+1]-pts[j-1],axis[j]))
    center=[round(angle(j),4) for j in hits]
    window=[angle(j+dt) for j in hits for dt in range(-1 if i in [5,7] else -2,2 if i in [5,7] else 3)]
    def excursion(a):return float(np.linalg.norm(a[:,None]-a[None,:],axis=2).max())
    report[name]=dict(erro_no_corte_graus=center,max_janela_graus=round(max(window),4),curso_braco_livre_m=round(excursion(arm),4),curso_quadril_m=round(excursion(hip),4),desvio_pe_apoio_m=round(excursion(lf),6),passo_m=round(excursion(rf),5),erro_pega_m=round(float(gap.max()),8),alcance_m=[round(float(-grip[j,1]-.793*axis[j,1]),3) for j in hits])
    print(name,list(report[name].values()),flush=True)
    start+=frames
(out/'fonte'/('fio_antes.json' if old else 'fio_glb.json' if glb else 'fio_blender.json')).write_text(json.dumps(report,indent=2))
if glb:
    print('Diferença máxima entre guardas',max_guard,flush=True)
    assert max_guard<.0001
    assert all(max(d['erro_no_corte_graus'])<1 and d['max_janela_graus']<3 and d['erro_pega_m']<.0001 for d in report.values())
