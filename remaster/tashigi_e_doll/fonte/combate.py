"""Monta as ações independentes da personagem e o estúdio de demonstração."""
import sys,json,os
from pathlib import Path
src=Path(__file__).resolve().parent
out=src.parent
base=out.parent
sys.path[:0]=[str(src),str(base/'frutas_12/fonte'),str(base/'sons')]
from corpo import *
from shigure import *
import sintese as som
assert bpy.app.background
id=os.environ['OFICIAL']
doll=id=='doll'
pasta=out/id
bpy.ops.wm.open_mainfile(filepath=str(pasta/(id+'.blend')))
bpy.context.preferences.filepaths.save_version=0
s=bpy.context.scene
if not doll:
    texto=bpy.data.texts['00 • Modelo']
    texto.clear()
    texto.write((out/'LEIA.md').read_text())
s.name=id.title()+' • Combate'
s.render.fps=30 if doll else 45
s.render.fps_base=1
s.render.resolution_x=1600
s.render.resolution_y=900
s.render.resolution_percentage=100
s.view_settings.view_transform='Standard'
rig=bpy.data.objects[id.title()+' Rig']
if not doll:
    # Mão de apoio solidária à arma também durante a interpolação entre quadros.
    bpy.context.view_layer.objects.active=rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    ed=rig.data.edit_bones
    ed['Hand_L'].parent=ed['Weapon_R']
    bpy.ops.object.mode_set(mode='OBJECT')
bones=rig.data.bones
H={b.name:b.head_local.copy() for b in bones}
R={b.name:b.matrix_local.copy() for b in bones}
def collection(name):
    c=bpy.data.collections.new(name)
    s.collection.children.link(c)
    return c
stage=collection('Estúdio | fora do GLB')
def place(name,data):
    ob=bpy.data.objects.new(name,data)
    stage.objects.link(ob)
    return ob
cam=place('Câmera | sequência',bpy.data.cameras.new('Lente'))
cam.data.sensor_width=36
s.camera=cam
if not doll:
    ombro=place('Câmera | terceira pessoa',bpy.data.cameras.new('Ombro direito'))
    ombro.data.sensor_width=36
    ombro.data.lens=18*9/16/math.tan(rad(34))
cam.rotation_mode='QUATERNION'
def lente(t,eye,aim,fov):
    # O recuo segue o primeiro impulso e decai, sem travar as partículas.
    tremor=sum(p*math.exp(-.55*(t-j)) for j,p in choques if 0<=t-j<9)
    eye=V(eye)+V((-.84,cos(t*2.6)*.35,sin(t*2.14+.9)*.59))*tremor
    aim=V(aim)+V((0,sin(t*2.6)*.36,cos(t*2.1)*.57))*tremor
    cam.location=V(eye)
    olhos[t]=V(eye)
    q=(V(aim)-V(eye)).to_track_quat('-Z','Y')
    if cam.rotation_quaternion.dot(q)<0:q.negate()
    cam.rotation_quaternion=q
    cam.data.lens=18/math.tan(rad(fov)*.5)
    for prop in ('rotation_quaternion','location'):cam.keyframe_insert(prop,frame=start+t)
    cam.data.keyframe_insert('lens',frame=start+t)
def filmar(planos):
    for t in range(N+1):
        for (a,p,h,r),(b,q,k,m) in zip(planos,planos[1:]):
            if a<=t<=b:
                w=e(t,a,b)
                lente(t,V(p).lerp(V(q),w),V(h).lerp(V(k),w),r+(m-r)*w)
                break
def marker(t,label):s.timeline_markers.new(label,frame=start+t)

def motion(name,g,a,b,fn,demo=False):
    # Chaves de escala nas bordas isolam os clipes também após a exportação.
    dest=stage if demo else col
    if isinstance(g,G):ob=g.make(key+' | '+name,dest)
    else:
        ob=bpy.data.objects.new(key+' | '+name,g)
        dest.objects.link(ob)
    ob.rotation_mode='QUATERNION'
    last=None
    for t in range(max(0,a-1),min(N,b+1)+1):
        p,size,q=fn(min(b,max(a,t)))
        ob.location=p
        ob.scale=tuple(max(.00001,x) for x in vec(size)) if a<=t<=b and (demo or 0<t<N) else (.00001,)*3
        q=q.copy()
        if last and q.dot(last)<0:q.negate()
        last=q;ob.rotation_quaternion=q
        for prop in ('location','scale','rotation_quaternion'):ob.keyframe_insert(prop,frame=start+t)
    if demo:
        ob.scale=(.00001,)*3
        for f in (start-1,start+N+1):ob.keyframe_insert("scale",frame=f)
    return ob
def run(file):exec(compile((src/file).read_text(),file,'exec'),globals())
run('porto.py')
run('pose.py')
if not doll:run('kenjutsu.py')
clips=[]
start=1
s.sequence_editor_create()
(pasta/'sons').mkdir(exist_ok=True)
for i in range(1,7 if doll else 9):
    key='%02d'%i
    ar=i in (4,6,8)
    dash=i==1
    pulo=i==2
    rajada=doll and i>=5
    tiro=not doll and i>=5
    corte=not doll and i in (3,4)
    soco=doll and i in (3,4)
    titulo=['Dash','Pulo','Soco' if doll else 'Corte veloz','Metralhadora' if doll else 'Corte aéreo'][[0,1,2,2,3,3,3,3][i-1]]
    acao=titulo.lower().replace('é','e').replace(' ','_')
    if i>=3:
        titulo+=' • '+('ar' if ar else 'solo')
        acao+='_ar' if ar else '_solo'
    if i>6:
        titulo='Corte lateral • '+('ar' if ar else 'solo')
        acao='corte_lateral_'+('ar' if ar else 'solo')
    col=collection(key+' | '+titulo)
    N=30 if dash else 43 if pulo else 54 if rajada else 44 if tiro else 36
    hits=list(range(12,40,3)) if rajada else [27] if tiro else [15] if i>=3 else []
    av=3.25 if dash else 2.35 if pulo else 2.53 if corte else .54 if tiro else .74 if rajada else 1.33
    pico=13 if dash else 20 if pulo else 23 if tiro else 24 if rajada else 15
    marker(0,key+' | '+titulo)
    for j in hits:marker(j,'Contato '+str(j))
    if pulo:marker(34,'Pouso')
    if tiro:marker(16,'Soltar onda')
    if corte:marker(8,'Passo relâmpago')
    choques=[(j,.027 if rajada and j!=hits[-1] else .078 if doll else .056) for j in hits]
    if pulo:choques=[(34,.042)]
    olhos={};poses=[pose(t) for t in range(N+1)]
    clip=dict(tecla=key,titulo=titulo,acao=acao,inicio=start,quadros=N,fps=s.render.fps,contatos=hits,previas=[pico],
              raiz=[[round(x,5) for x in p['Raiz']] for p in poses])
    clips.append(clip)
    run('efeitos.py')
    run('som.py')
    start+=N+1
if doll:run('biblioteca.py')
run('salvar.py')
