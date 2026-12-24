"""Medir a folga dos apoios nas faces reais do pátio e dos pilares."""
from mathutils.bvhtree import BVHTree
from mathutils import Vector
import bpy,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from plano import *
def apoiar():
    s=bpy.context.scene
    dg=bpy.context.evaluated_depsgraph_get()
    paredes=[BVHTree.FromObject(s.objects[n],dg) for n in ('Pátio | basalto','Cinema • bandeiras e latão')]
    v=s.objects['Victor']
    deslocar={}
    for golpe,lado in [(230,-1),(522,1)]:
        for f in eventos(golpe):
            lado=(1 if golpe==522 else -1)*(-1 if trecho(f)[4]==1 else 1)
            pen={}
            for j in range(f-15,f+16):
                s.frame_set(j)
                if abs(v.location.x)<9.88:continue
                ob=s.objects['Victor • Corpo'].evaluated_get(dg)
                qtd=-1.
                for vert in ob.data.vertices:
                    p=ob.matrix_world@vert.co
                    if p.x*lado<10.47:continue
                    for parede in paredes:
                        hit=parede.ray_cast(Vector((9.8*lado,p.y,p.z)),Vector((lado,0,0)),2.7)[0]
                        if hit is not None:qtd=max(qtd,lado*(p.x-hit.x))
                pen[j]=qtd
            print('Parede',f,'maior penetração antes',max(pen.values()),flush=True)
            # Transição progressiva em ambos os lados da posição extrema.
            for j in range(f-18,f+19):
                correcao=max(0,max(d+.004-.012*(j-a)**2 for a,d in pen.items()))
                if max(pen.values())<-.024 and lado==1 and abs(j-f)<7:
                    correcao=-min(-max(pen.values())-.005,.19)*(.5+.5*__import__("math").cos((j-f)*3.14159265/7))
                if abs(correcao)>.00002:
                    s.frame_set(j)
                    deslocar[j]=v.location.x-lado*correcao
    for f,x in deslocar.items():
        v.location.x=x
        v.keyframe_insert('location',index=0,frame=f)
    print('Correções',len(deslocar),'quadros',sorted(deslocar),flush=True)
    s.frame_set(1)
    return deslocar
if __name__=='__main__':
    bpy.context.preferences.filepaths.save_version=0
    if apoiar():bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath,compress=True)
