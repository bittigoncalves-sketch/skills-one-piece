"""Leva as malhas deformadas, materiais e câmera ao renderizador do filme da Dough."""
import bpy,sys,numpy as np,os,subprocess as sp,time,math
from pathlib import Path
src=Path(__file__).resolve().parent
sys.path.insert(0,str(src))
from plano import *
s=bpy.context.scene
tmp=Path(os.environ.get('VG','/tmp/victor_anime'))
s.frame_set(1)
dg=bpy.context.evaluated_depsgraph_get()
dados=[];n=0;tr=[];co=[]
for o in s.objects:
    if o.type!='MESH':continue
    m=o.evaluated_get(dg).data
    cores=[]
    for mat in m.materials:
        b=mat.node_tree.nodes.get('Principled BSDF')
        cores.append([*(max(0,255*(1.055*t**(1/2.4)-.055)) for t in mat.diffuse_color[:3]),b.inputs['Emission Strength'].default_value,b.inputs['Metallic'].default_value,b.inputs['Alpha'].default_value])
    for a in m.loop_triangles:
        tr.append([i+n for i in a.vertices]);co.append(cores[a.material_index])
    ar=np.empty((len(m.vertices),3),'f')
    m.vertices.foreach_get('co',ar.ravel())
    dados.append((o,ar,n,bool(o.modifiers)))
    n+=len(ar)
prova=os.environ.get('AMOSTRAS')
seq=list(map(int,prova.split())) if prova else list(range(int(os.environ.get('DE',1)),int(os.environ.get('ATE',TOTAL))+1))
cmd=['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','30','-i','-']
if prova:cmd+=['-threads','1',str(tmp/'p%02d.png')]
else:cmd+=['-c:v','libx264','-crf','14','-pix_fmt','yuv420p','-preset','veryfast','-threads','3',str(tmp/os.environ.get('PLANO','base.mp4'))]
ff=sp.Popen(cmd,stdin=sp.PIPE)
proc=sp.Popen([str(tmp/'luz')],stdin=sp.PIPE,stdout=ff.stdin,env=dict(os.environ,OMP_NUM_THREADS='8'))
ff.stdin.close()
def enviar(d,fmt='f'):proc.stdin.write(np.asarray(d,dtype=fmt).tobytes())
enviar([n,len(tr),len(seq)],'i');enviar(tr,'i');enviar(co)
start=time.time()
buf=np.zeros((n,3),'f')
print('Vértices',n,'triângulos',len(tr),flush=True)
if prova and not os.getenv('QUADROS_REAIS'):seq=[eventos(f)[0] for f in seq]
for j,f in enumerate(seq):
    s.frame_set(f)
    for o,ar,idx,mod in dados:
        ob=o.evaluated_get(dg)
        if mod:ob.data.vertices.foreach_get('co',ar.ravel())
        if ob.scale.x<.0001:
            buf[idx:idx+len(ar)]=0
            continue
        m=np.array(ob.matrix_world,'f')
        buf[idx:idx+len(ar)]=ar@m[:3,:3].T+m[:3,3]
    enviar(buf)
    q=s.camera.rotation_quaternion
    h=sum(math.exp(-.64*(f-z)) for z in impactos if 0<=f-z<10)
    dados_cam=[v for col in q.to_matrix().col for v in col]+list(s.camera.location)+[39,.135*h,.27 if 397<=origem(f)<=499 else .096,f,.45*h]
    proc.stdin.write((' '.join(map(str,dados_cam))+'\n').encode())
    if j%50==0:print(j,f,round(time.time()-start,2),flush=True)
proc.stdin.close()
assert proc.wait()==ff.wait()==0
print('FILME OK',len(seq),flush=True)
