"""Aproximar pelo volume real da mão ou do pé. Medir também apoios nas paredes."""
from mathutils.bvhtree import BVHTree
from mathutils import Vector
import bpy,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from plano import *
def medir(prova=False):
    s=bpy.context.scene
    dg=bpy.context.evaluated_depsgraph_get()
    bvs=[BVHTree.FromObject(s.objects[n],dg) for n in ('Pátio | basalto','Cinema • bandeiras e latão')]
    r=[s.objects[n] for n in ('Victor','Gbitti')]
    def quadro(n):s.frame_set(n+(670 if prova else BASE))
    def corpo(i):return s.objects[r[i].name+' • Corpo'].evaluated_get(dg)
    def pts(o):return [o.matrix_world@v.co for v in o.data.vertices]
    def mover(i,n,delta):
        quadro(n)
        r[i].location+=delta
        r[i].keyframe_insert('location',frame=n+BASE)
        for p in poses[i][n+BASE].values():p+=delta
    for n,i,tipo,lado in combos:
        quadro(n)
        a,b=corpo(i),corpo(1-i)
        grupos=('Foot','Ball','Toe') if tipo=='chute' else ('Wrist','Index','Middle','Ring','Thumb','Little')
        ids={g.index for g in a.vertex_groups if g.name.startswith(grupos) and g.name.endswith('_R' if lado==1 else '_L')}
        fim=[a.matrix_world@v.co for v in a.data.vertices if any(g.group in ids for g in v.groups)]
        m=BVHTree.FromPolygons(pts(b),[list(p.vertices) for p in b.data.polygons])
        eixo=(b.matrix_world.translation-a.matrix_world.translation).normalized()
        def folga(x):return min(m.find_nearest(p+eixo*x)[3] for p in fim)
        gap=folga(0)
        print('Atingiu',n+670,tipo,round(gap,4),flush=True)
        if prova:assert gap<.012
        if not prova and gap>.009:
            dist=min([.005*j for j in range(43)],key=lambda x:folga(x)+x*.025)
            for j in range(-6,7):mover(i,n+j,eixo*dist*(1-abs(j)/6)**1.35)
    for i,n1,n2 in [(0,316,388),(0,903,916),(1,1035,1104),(0,1303,1344),(1,1303,1344)]:
        limite={}
        for n in range(n1-10,n2+11):
            quadro(n)
            lado=1 if r[i].location.x>0 else -1
            def pen(p):
                return max([lado*(p.x-hit.x) for bv in bvs if (hit:=bv.ray_cast(Vector((9.7*lado,p.y,p.z)),Vector((lado,0,0)),3)[0]) is not None]+[-2])
            limite[n]=max([pen(p) for p in pts(corpo(i)) if abs(p.x)>10]+[-2])
        print('Apoio',r[i].name,n1+670,n2+670,round(max(limite.values()),4),flush=True)
        if prova:assert len(limite)==n2-n1+21
        if prova:assert max(limite.values())<.001
        else:
            xs={}
            for n in limite:
                quadro(n)
                xs[n]=abs(r[i].location.x)-limite[n]-.006
            for n in limite:
                quadro(n)
                p=abs(r[i].location.x)
                x=min(d+.041*(n-j)**2 for j,d in xs.items())
                corr=min(x-p,.09) if n1<=n<=n2 else min(x-p,0)
                mover(i,n,Vector((lado*corr,0,0)))
    s.frame_set(1)
medir('__file__' in globals() and Path(__file__).name=='contatos.py')
