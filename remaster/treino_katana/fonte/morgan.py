"""Quatro ataques do machado. Usa uma cópia do personagem articulado do remaster."""
import bpy,sys,math
from math import pi,sin,cos,radians as rad
from mathutils import Vector as V,Quaternion as Q
from pathlib import Path
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(out.parent/'tripulacoes/robin_morgan/morgan.blend'))
bpy.context.preferences.filepaths.save_version=0
s=bpy.context.scene;s.name='Morgan • Machado';s.render.fps=30
s.frame_start=1;s.frame_end=257;s.timeline_markers.clear()
ob=bpy.data.objects
root=ob['morgan']
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
def yaw(a):return Q(Z,rad(a))
def lean(a):return Q(X,rad(a))
exec(compile((out/'fonte/palco.py').read_text(),'palco.py','exec'))
for part in ('Coxa.R','Coxa.L','Canela.R','Canela.L'):
    for child in ob[part].children:
        if child.type=='MESH' and 'Calça' in child.name:child.data.materials[0]=material('Brim','e3e6f5')
def ease(t,a,b):
    u=min(1,max(0,(t-a)/(b-a)))
    return u*u*(3-2*u)
def interp(seq,t):
    for (f,a),(g,b) in zip(seq,seq[1:]):
        if t<=g:return [i+(j-i)*ease(t,f,g) for i,j in zip(a,b)]
    return seq[-1][1]
# Azimute e elevação do machado, tronco, peso nos joelhos, avanço, salto e giro.
base=(22,-61,0,6,13,0,0,0)
prime=(-40,-18,-42,19,38,0,0,0)
corte=(91,-12,15,18,36,.22,0,0)
alto=(66,74,-12,-9,14,.04,0,0)
chao=(103,-43,12,43,47,.37,0,0)
rotinas=[
 ('01 Axe Sweep',[(0,base),(13,prime),(17,prime),(24,corte),(32,(149,-8,46,14,29,.23,0,0)),(39,(125,-26,29,10,23,.12,0,0)),(51,base)]),
 ('02 Iron Charge',[(0,base),(12,(35,-52,-25,26,43,0,0,0)),(17,(43,-47,-20,30,44,.09,0,0)),(26,(78,-32,-5,32,37,1.65,0,0)),(30,(93,-4,9,25,32,2.17,0,0)),(37,(96,59,32,-9,17,2.4,0,0)),(46,(70,28,16,0,12,2.31,0,0)),(59,base)]),
 ('03 Execution Fall',[(0,base),(11,(22,7,-21,-4,26,0,0,0)),(21,alto),(26,alto),(33,chao),(42,chao),(56,base)]),
 ('04 Tyrant’s Judgment',[(0,base),(15,prime),(20,prime),(30,(81,5,3,14,34,.16,0,0)),(51,(87,3,2,9,31,.18,0,720)),(59,(70,68,-17,-10,32,.25,.61,720)),(63,(78,70,-8,-5,26,.28,.57,720)),(69,(*chao[:7],720)),(77,(*chao[:7],720)),(90,(*base[:7],720))])]
hip=ob['Quadril'];home=hip.location.copy()
starts=[];first=1
for idx,(name,seq) in enumerate(rotinas):
    starts.append(first)
    s.timeline_markers.new(name,frame=first)
    for t in range(seq[-1][0]+1):
        f=first+t
        az,el,tw,pitch,bend,dist,h,spin=interp(seq,t)
        def rot(n,x,y,z):
            a=ob[n];a.rotation_mode='XYZ';a.rotation_euler=tuple(map(rad,(x,y,z)))
            a.keyframe_insert('rotation_euler',frame=f)
        root.location=(0,-dist,h);root.keyframe_insert('location',frame=f)
        rot('morgan',0,0,spin)
        hip.location=home-Z*(1.1*(1-cos(rad(bend))))
        hip.keyframe_insert('location',frame=f)
        rot('Tronco',pitch,0,tw)
        rot('Cabeça',-pitch*.62,0,-tw*.68)
        rot('Braço.R',0,el,az-tw)
        rot('Antebraço.R',0,5,9)
        rot('Braço.L',0,53+tw*.18,tw*.5-13)
        rot('Antebraço.L',0,-12,-33)
        for sign,suf in [(-1,'.R'),(1,'.L')]:
            stride=sign*(10+ (31*sin((t-17)*.7)*ease(t,13,18)*(1-ease(t,27,32)) if idx==1 else 0))
            rot('Coxa'+suf,-bend+stride,sign*-9,0)
            rot('Canela'+suf,2*bend,0,0)
            rot('Pé'+suf,-bend-stride,sign*9,sign*9)
    first+=seq[-1][0]
s.frame_end=first
treino(4.3)
red=material('Área de risco','f72a36',1.4)
blue=material('Luz de aço','2868fc',2.3)
for i,start in enumerate(starts):
    dist=[1.46,3.52,1.42,1.49][i]
    pt=V((0,-dist,0));tar=alvo('Treino '+str(i+1),pt)
    visible(tar,start,start+rotinas[i][1][-1][0]-1)
    # Sinalização no piso conforme o formato da investida.
    warn=empty('Aviso '+str(i+1))
    if i==1:
        for x in [-.62,.62]:cube('Limite',red,(x,-1.85,.02),(.04,3.7,.02),warn)
        for j in range(5):
            for sign in [-1,1]:cube('Seta',red,(sign*.18,-.59-j*.65,.02),(.4,.071,.014),warn).rotation_euler.z=sign*.47
    elif i==0:
        for j in range(32):
            a=(j/31-.5)*1.96
            cube('Setor',red,(1.82*sin(a),-1.82*cos(a),.02),(.123,.055,.02),warn).rotation_euler.z=a
    else:
        warn.location=pt if i==2 else V()
        for r in ([.88,1.04] if i==2 else [1.65,1.76]):arc('Perímetro',warn,r,.052,.021).data.materials[0]=red
    visible(warn,start+3,start+[19,19,29,26][i])
    hits=[[24],[30],[33],[30,40,50,69]][i]
    for j,t in enumerate(hits):
        hit=start+t;down=i==2 or i==3 and t==69
        choque(tar,hit,pt,1.65 if down else 1.08,blue)
        # Trajetória do fio em espaço de cena, determinada pela malha animada.
        rows=[]
        for f in range(hit-6,hit+4):
            s.frame_set(f)
            m=ob['Machado'].matrix_world
            rows.append((m@V((-.13,0,0)),m@V((-.49,0,-.16))))
        for q,col in enumerate([blue,white]):
            visible(ribbon('Fio do machado',col,[(a.lerp(b,.78 if q else .21),b if q else a.lerp(b,.79)) for a,b in rows]),hit-2,hit+3)
        if down:
            for j1 in range(22):
                a=j1*2.4;u=V((cos(a),sin(a),0))
                rock=cube('Pedra',grid,pt,(.17,.21,.16))
                for dt,k in [(-1,0),(0,.5),(4,1),(11,0)]:
                    key(rock,hit+dt,pt+u*(.23+dt*.11)+Z*(.1+(.74+.34*sin(j1))*sin(pi*dt/11)),(a,dt*.29,.3),k)
            for j1 in range(2 if i==3 else 1):
                e=empty('Onda de impacto')
                arc('Frente',e,1,.107,.033)
                for dt,k in [(-1,0),(2,.65),(6,1.5),(9,0)]:key(e,hit+j1*3+dt,pt,k=k)
    if i==3:
        for j in range(3):
            e=empty('Turbilhão')
            pts=[V((1.59*cos(q*.14),1.59*sin(q*.14),.32+j*.45+.011*q)) for q in range(41)]
            fita('Vento',blue if j==1 else aqua,pts,.127,1,s.frame_end,e)
            for dt,k in [(22,0),(29,1),(51,1),(56,0)]:key(e,start+dt,(0,-.16,0),(0,0,dt*.63+j),k)
tela(4.55,'visualizar_morgan')
