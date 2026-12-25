"""Animação de esgrima da base, em cópia. Executar com Blender em segundo plano."""
import bpy,math,sys,json,random
from pathlib import Path
from mathutils import Matrix as M, Quaternion as Q,Vector as V
from math import sin,cos,pi,radians as rad
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(out.parent/'personagem_base_de_esgrima.blend'))
bpy.context.preferences.filepaths.save_version=0
s=bpy.context.scene
s.name='Esgrima básica'
s.render.fps=45
# O cabo original só tem espaço para uma palma. Quatro voltas adicionais
# mantêm a guarda e a lâmina no lugar e dão 14,56 cm de apoio extra ao pomo.
recuo=.056*4
for n in ['Pomo','Remate']:
    bpy.data.objects[n].location.z-=recuo
for j in range(4):
    o=bpy.data.objects['Enrolamento.00'+str(4+j%2)].copy()
    o.data=o.data.copy()
    o.location.z=-.14-.056*(j+1)
    o.name='Cabo longo %d'%(j+1)
    s.collection.objects.link(o)
DISTANCIA_MAOS=.158
rig=bpy.data.objects['Jogador_masculino']
ad=rig.animation_data
ad.action=None
for tr in ad.nla_tracks:tr.mute=True
for pb in rig.pose.bones:pb.matrix_basis=M.Identity(4)
s.timeline_markers.clear()
rest={b.name:b.matrix_local.copy() for b in rig.data.bones}
head={b.name:b.head_local.copy() for b in rig.data.bones}
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
O=V()
I=Q()
def yaw(a):return Q(Z,rad(a))
def lift(a):return Q(X,-rad(a))
def lean(a):return Q(X,rad(a))
def tr(p,q=I):return M.LocRotScale(p,q,(1,1,1))
def sat(v):return min(1,max(0,v))
def ease(x,a,b):
    t=sat((x-a)/(b-a))
    return t*t*(3-2*t)
def pulse(t,a,b,c,d):return ease(t,a,b)*(1-ease(t,c,d))
def pivot(n,pos,q):
    D[n]=tr(pos,q)@M.Translation(-head[n])
def ik(a,b,pole,l1,l2):
    # Solução no plano de flexão. O polo mantém o joelho para a frente.
    v=b-a
    d=min(l1+l2-.00001,max(abs(l1-l2)+.001,v.length))
    u=v.normalized()
    m=(l1*l1+d*d-l2*l2)/(2*d)
    return a+m*u+(pole-u*pole.dot(u)).normalized()*math.sqrt(max(0,l1*l1-m*m)),a+u*d
def align(v):return (-Z).rotation_difference(v.normalized())
# Ângulos da espada e posição do punho relativos à linha dos ombros.
guard=(7,26,.011,.279,-.22,0,0,0)
right=(101,20,.27,.04,-.116,38,-6,.028)
left=(-99,-15,-.36,.255,-.163,-30,9,.063)
top=(9,147,.119,.05,.30,19,-9,-.022)
low=(3,-53,.06,.337,-.339,-13,16,.109)
cut=(0,0,-.126,.473,-.106,-24,12,.077)
endhi=(-9,64,-.073,.361,.135,-19,2,.017)
back=(138,-29,.19,-.11,-.23,35,11,.058)
salute=(18,32,.132,.08,.30,19,-8,-.01)
# O impacto é uma passagem em velocidade, não uma parada no meio do corte.
strikes=[[14],[14],[14],[14],[22],[10,17,24,31],[32],[23,30,39,48]]
def interpolate(keys,t,fast=()):
    for (f,a),(g,b) in zip(keys,keys[1:]):
        if t<=g:
            u=sat((t-f)/(g-f))
            x=u*u*(3-2*u)
            if g in fast:x+=1.38*u*u*(u-1)
            if f in fast:x+=1.38*u*(1-u)*(1-u)
            return [p+(q-p)*x for p,q in zip(a,b)]
    return keys[-1][1]
def action(i,t):
    if i<4:
        a,b=[(right,left),(left,right),(top,low),(low,endhi)][i]
        keys=[(0,guard),(8,a),(9,a),(14,cut),(19,b),(21,b),(29,guard)]
    if i==4:keys=[(0,guard),(12,back),(15,back),(22,cut),(26,(-26,-7,-.19,.4,-.17,-26,14,.092)),(35,low),(40,low),(48,guard)]
    if i==5:
        keys=[(0,guard),(6,right)]
        for j in range(4):
            contact=list(cut)
            contact[1]=[7,-4,4,12][j]
            contact[4]=[-.12,-.19,-.065,-.107][j]
            keys.extend([(10+j*7,contact),(13.5+j*7,left if j%2==0 else right)])
        keys.extend([(44,salute),(52,salute),(62,guard)])
    if i==6:keys=[(0,guard),(17,(7,85,.13,.08,.32,25,-10,-.018)),(25,top),(32,cut),(38,low),(53,low),(63,guard)]
    if i==7:keys=[(0,guard),(12,(31,-28,.22,.19,-.24,19,21,.088)),(19,right),(23,cut),(26.5,left),(30,cut),(34,(68,49,.23,.11,.09,29,-4,.018)),(39,cut),(43,(-48,-43,-.20,.32,-.31,-21,15,.092)),(48,cut),(52,endhi),(60,(145,-17,.18,-.06,-.205,18,-4,0)),(65,back),(72,guard)]
    # A arma sobe pela frente do rosto com o segundo punho junto do pomo.
    if i in [2,6]:
        alto=(2,103,0,.30,.195,12,-7,-.016)
        baixo=(1,-49,0,.29,-.276,6,15,.104)
        centro=(0,0,0,.35,-.075,8,13,.081)
        juntar=(3,63,0,.305,.012,10,-2,.027)
        if i==2:keys=[(0,guard),(5,juntar),(9,alto),(14,centro),(19,baixo),(21,baixo),(29,guard)]
        else:keys=[(0,guard),(10,juntar),(18,(1,93,0,.295,.172,11,-5,-.01)),(25,alto),(32,centro),(39,baixo),(51,baixo),(63,guard)]
    return interpolate(keys,t,strikes[i])

# Os dois eixos no repouso foram aferidos nas malhas Dorso, Gume e Ponta.002.
# A rotação axial não muda o alcance. A pega acompanha a mão sem torcer a lâmina.
def solve_roll(i,t):
    return interpolate(roll_keys,t)[0]
def pose(i,t,roll):
    global D
    D={'Raiz':M.Identity(4)}
    az,el,side,fwd,ht,turn,tilt,drop=action(i,t)
    tempo=sin(pi*t/duration)**2
    strikes_i=strikes[i]
    def accent(delay,width):
        return max(math.exp(-((t-h-delay)/width)**2) for h in strikes_i)*pulse(t,0,4,duration-6,duration)
    attack=accent(0,2.35)
    wind=accent(-4.8,2.8)
    liftarm=sat((el-24)/90)
    crouch=pulse(t,4,12,15,19) if i==7 else 0
    torque=action(i,min(duration,t+1.25*ease(t,0,3)))[5]
    drive=.017*tempo+.003*tilt+.032*attack-.032*wind
    sway=.00118*torque+.014*wind-.014*attack
    hip=V((sway,-drive,.49-drop*.60-.027*attack-.034*crouch))
    pivot('Torso',hip,yaw(-9+torque*.43)@Q(Y,rad(3*wind-4*attack)))
    for n,fac in [('SpineLower',.36),('SpineMid',.68),('Chest',1),('Neck',.48),('NeckUpper',.19),('Head',0)]:
        twist=(-12+turn)*fac
        if n=='Head':twist=turn*.14
        q=yaw(twist)@lean((6+tilt+4*attack)*(.23+.77*fac))@Q(Y,rad(fac*(.14*turn-5*liftarm)))
        pivot(n,D[rig.data.bones[n].parent.name]@head[n],q)
    # Fechar a cadeia dos braços em torno de uma única empunhadura.
    junto=pulse(t,0,5,21,29) if i==2 else pulse(t,1,10,51,63) if i==6 else 0.
    blade=yaw(az)@lift(el)@Q(Y,rad(roll))
    apoios={}
    for suf,sign in [('_R',1),('_L',-1)]:
        clav='Clavicle'+suf
        ombro=D['Chest'].to_quaternion()@yaw(-sign*((8*attack-5*wind)*(1-junto)+junto*(25+10*attack)))@Q(Y,rad(-sign*(8*liftarm+3*wind+junto*(12*liftarm+4))))
        pivot(clav,D['Chest']@head[clav],ombro)
        a=D[clav]@head['UpperArm'+suf]
        # Abertura dos pulsos em lados opostos. O polegar de cada mão aponta para a guarda.
        mao=blade@Q(Y,rad(sign*52))@yaw(sign*90)
        apoio=blade@Y*(DISTANCIA_MAOS if sign<0 else 0.)
        offset=apoio-mao@(head['Grip'+suf]-head['Wrist'+suf])
        apoios[suf]=(a,mao,offset)
    if junto:
        # Interseção das duas esferas de alcance dos pulsos. Deslocar o cabo
        # como um todo evita que a segunda mão escape ao limite de extensão.
        centro=(apoios['_R'][0]+apoios['_L'][0])*.5
        ancora=centro+V((0,-fwd,ht))
        for _ in range(5):
            for a,mao,offset in apoios.values():
                reach=ancora+offset-a
                if reach.length>.391:ancora=a+reach.normalized()*.391-offset
    for suf,sign in [('_R',1),('_L',-1)]:
        a=D['Torso']@head['Thigh'+suf]
        # Pequeno passo do pé da frente. A sola assenta antes da fase ativa.
        step=pulse(t,1,min(8,strikes_i[0]-3),duration-7,duration)
        length=(.085 if i in [4,6,7] else .054)*step if sign==1 else 0
        ankle=V((.135*sign,-.156*sign-length,.0703125+(.032*sin(pi*step) if sign>0 else 0)))
        # A flexão respeita o alcance de cada segmento da perna.
        knee,ankle=ik(a,ankle,V((sign*.31,-1,.025)),.28125,.2109375)
        qa=align(knee-a);qb=align(ankle-knee)
        pivot('Thigh'+suf,a,qa)
        pivot('Knee'+suf,knee,qa.slerp(qb,.55))
        rise=max(0,.09375*(abs((qb@X).z)+abs((qb@Y).z))-ankle.z+.0001)
        pivot('Shin'+suf,knee+Z*rise,qb)
        pivot('Foot'+suf,ankle,yaw(7-5*step if sign==1 else -27))
        a,mao,offset=apoios[suf]
        if sign==1:
            # O cabo atravessa a fileira dos dedos. Weapon_R recebe a orientação do fio.
            hand=blade@yaw(90)
            target=a+V((side,-fwd,ht))
            pole=V((.48,1.1,-.52+.32*liftarm))
            if junto:
                # A mão dominante leva o cabo ao centro antes de receber a outra.
                target=target.lerp(ancora,junto)
        else:
            # Mão livre à frente na armação, cotovelo recolhido e abertura no impacto.
            lag=accent(1.6,3.0)
            opening=accent(3.4,2.2)
            prime=accent(-3.6,2.98)
            forward=.125+.142*prime-.28*lag-.115*opening+.056*liftarm
            target=a+V((-.124-.112*opening-.085*lag+.026*prime-.092*attack,-forward,
                         -.265+.168*prime+.146*lag+.105*liftarm-.051*attack-.045*crouch))
            pole=V((-.55,.39,-1))
            hand=yaw(-28+40*prime-38*lag)@lean(16+41*lag-39*prime)@Q(Y,rad(25*opening))
        wrist=target-hand@(head['Grip'+suf]-head['Wrist'+suf])
        # Comprimir suavemente os últimos centímetros de extensão evita estalos no cotovelo.
        reach=wrist-a
        if reach.length>.326:
            wrist=a+reach.normalized()*(.326+.072*math.tanh((reach.length-.326)/.072))
        if junto:
            hand=hand.slerp(mao,junto)
            wrist=wrist.lerp(ancora+offset,junto)
            pole=pole.lerp(V((sign*.94,.32,-.82)),junto)
        elbow,wrist=ik(a,wrist,pole,.234375,.1640625)
        qa=align(elbow-a);qb=align(wrist-elbow)
        pivot('UpperArm'+suf,a,qa)
        pivot('Elbow'+suf,elbow,qa.slerp(qb,.5))
        pivot('ForeArm'+suf,elbow,qb)
        pivot('Wrist'+suf,wrist,hand)
        if sign==1:
            grip=wrist+hand@(head['Grip_R']-head['Wrist_R'])
            pivot('Weapon_R',grip,blade)
            pivot('Grip_R',grip,blade)
        for digit in ['Index','Middle','Ring','Little','Thumb']:
            for j in range(1,4):
                n=digit+str(j)+suf
                par=rig.data.bones[n].parent
                while par.name not in D:par=par.parent
                parent=D[par.name]
                bend=[26,63,68][j-1] if digit!='Thumb' else [19,31,27][j-1]
                q=lean(bend if sign>0 else bend*((.61+.26*prime-.39*lag)*(1-junto)+junto))
                if digit=='Thumb':q=Q(Y,rad(-sign*24))@q
                pivot(n,parent@head[n],parent.to_quaternion()@q)
    for b in rig.data.bones:
        if b.name not in D:D[b.name]=D[b.parent.name]
    return D

def solve(i):
    # Aproximar primeiro pelo plano do golpe. Nas inversões o punho vira fora do contato.
    global roll_keys
    seed=[[82],[-98],[0],[180],[100],[80,-100,80,-100],[0],[82,-98,44,180]][i]
    centers=strikes[i]
    spans=[2 if i not in (5,7) else 1 for _ in centers]
    rolls={h+j:float(r) for h,r,w in zip(centers,seed,spans) for j in range(-w,w+1)}
    # Projeção da velocidade do terço externo no plano perpendicular à espada.
    # A correção inclui a translação da mão e a solução do cotovelo.
    for k in range(9):
        roll_keys=[(0,[0])]+[(j,[r]) for j,r in rolls.items()]+[(duration,[0])]
        if k==8:break
        sweep={}
        for t in range(min(rolls)-1,max(rolls)+2):
            d=pose(i,t,solve_roll(i,t))['Weapon_R']
            sweep[t]=d@(head['Weapon_R']-Y*.61)
        for t in rolls:
            az,el=action(i,t)[:2]
            v=(yaw(az)@lift(el)).inverted()@(sweep[t+1]-sweep[t-1])
            angle=math.degrees(math.atan2(-v.x,-v.z))
            rolls[t]+=.82*((angle-rolls[t]+180)%360-180)
    return roll_keys
def continuidade(sequencia):
    # Transportar a orientação ao longo da trajetória evita que o antebraço gire
    # meia volta ao cruzar a vertical. Distribuir a torção restante até a guarda.
    for suffix in ['_L','_R']:
        for parte in ['UpperArm','ForeArm']:
            n=parte+suffix
            qs=[d[n].to_quaternion() for d in sequencia]
            traj=[qs[0]]
            for q in qs[1:]:
                ref=traj[-1]
                traj.append((ref@Z).rotation_difference(q@Z)@ref)
            resto=(traj[-1].inverted()@qs[-1]).normalized()
            angle=(2*math.atan2(resto.z,resto.w)+pi)%(2*pi)-pi
            for j,d in enumerate(sequencia):
                q=traj[j]@Q(Z,angle*ease(j,0,len(qs)-1))
                d[n]=tr(d[n]@head[n],q)@M.Translation(-head[n])
                if parte=='ForeArm':
                    d['ForeArmTwist'+suffix]=d[n]
        for d in sequencia:
            n='Elbow'+suffix
            v=d['UpperArm'+suffix].to_quaternion()
            w=d['ForeArm'+suffix].to_quaternion()
            q=(v@Z).rotation_difference(w@Z)
            d[n]=tr(d[n]@head[n],I.slerp(q,.5)@v)@M.Translation(-head[n])
clips=[('Esgrima_01_Direita',29,[14]),('Esgrima_02_Esquerda',29,[14]),('Esgrima_03_De_Cima',29,[14]),('Esgrima_04_De_Baixo',29,[14]),('Esgrima_Z_Corte_a_Distancia',48,[37]),('Esgrima_X_Sequencia_de_Cortes',62,[39,46,53,60]),('Esgrima_C_Corte_Gigante',63,[47]),('Esgrima_V_Combo_Relampago',72,[23,30,39,48])]
first=1
tracks=[]
poses={}
for i,(name,duration,hits) in enumerate(clips):
    solve(i)

    ac=bpy.data.actions.new(name)
    ac.use_fake_user=True
    ad.action=ac
    prev={}
    sequencia=[pose(i,t,solve_roll(i,t)) for t in range(duration+1)]
    continuidade(sequencia)
    for t,D in enumerate(sequencia):
        poses[first+t]=(D['Grip_R']@head['Grip_R'],D['Grip_R'].to_quaternion()@(-Y),D['Grip_R'].to_quaternion()@(-Z))
        for b in rig.data.bones:
            n=b.name
            if not b.parent or D[n] is D[b.parent.name]:continue
            pb=rig.pose.bones[n]
            m=rest[n].inverted()@D[b.parent.name].inverted()@D[n]@rest[n]
            q=m.to_quaternion()
            if n in prev and q.dot(prev[n])<0:q.negate()
            prev[n]=q
            pb.rotation_mode='QUATERNION'
            pb.rotation_quaternion=q
            pb.location=m.translation
            pb.keyframe_insert('rotation_quaternion',frame=1+t,group=n)
            pb.keyframe_insert('location',frame=1+t,group=n)
    slot=ad.action_slot
    for fc in ac.layers[0].strips[0].channelbag(slot).fcurves:
        for k in fc.keyframe_points:k.interpolation='LINEAR'
    ad.action=None
    tracks.append((ac,slot,first))
    s.timeline_markers.new(name.replace('Esgrima_','').replace('_',' '),frame=first)
    first+=duration
s.frame_start=1;s.frame_end=first
for ac,slot,first in tracks:
    track=ad.nla_tracks.new()
    track.name=ac.name
    strip=track.strips.new(ac.name,first,ac)
    strip.action_slot=slot
    strip.extrapolation='NOTHING'
# Corrigir a diferença de 0,26 mm do centro original da empunhadura.
s.frame_set(1)
sword=bpy.data.objects['espada_01']
delta=rig.pose.bones['Grip_R'].head-bpy.data.objects['Espada'].matrix_world.translation
sword.matrix_world=M.Translation(delta)@sword.matrix_world
bpy.context.view_layer.update()
print('Ações prontas',s.frame_end,flush=True)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active
        sp.shading.color_type='MATERIAL'
        sp.shading.show_cavity=True
        sp.overlay.show_overlays=False
        v=sp.region_3d
        v.view_rotation=yaw(116)@lean(66)
        v.view_location=V((0,-1.43,.85))
        v.view_distance=4.17
        v.view_perspective='ORTHO'
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
def save(name):
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)

if 'glb' in sys.argv:
    for track in ad.nla_tracks:track.mute=True
    ad.action=tracks[0][0]
    s.render.fps=30
    bpy.ops.export_scene.gltf(filepath=str(out/'esgrima.glb'),export_format='GLB',export_animation_mode='ACTIONS',export_frame_range=False,export_anim_slide_to_zero=True)
    s.render.fps=45
    exec(compile((out/'fonte/ritmo.py').read_text(),'ritmo.py','exec'))
    ad.action=None
    for track in ad.nla_tracks:track.mute=not track.name.startswith('Esgrima')
# As 20 ações herdadas conservam a duração ao trocar a cena de 30 para 45 fps.
for ac in bpy.data.actions:
    if ac.name.startswith('Esgrima_'):continue
    for fc in ac.layers[0].strips[0].channelbag(ac.slots[0]).fcurves:
        for pt in fc.keyframe_points:pt.co_ui.x*=1.5
        fc.update()
for track in ad.nla_tracks:
    if track.name.startswith('Esgrima_'):continue
    for st in track.strips:
        st.action_frame_end=st.action.frame_range[1]
        st.frame_end=st.frame_start+st.action_frame_end-st.action_frame_start
s.frame_set(1)
save('esgrima')
if 'movimento' in sys.argv:sys.stdout.flush();__import__('os')._exit(0)
# Elementos da demonstração, excluídos da exportação do personagem.
demo=bpy.data.collections.new('Treino e efeitos')
s.collection.children.link(demo)
def material(n,hexcode,glow=0):
    m=bpy.data.materials.new(n)
    m.use_nodes=True
    col=tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(hexcode))+(1,)
    m.use_backface_culling=False
    m.diffuse_color=col
    sh=next(node for node in m.node_tree.nodes if node.type=='BSDF_PRINCIPLED')
    sh.inputs['Base Color'].default_value=col
    sh.inputs['Emission Color'].default_value=col
    sh.inputs['Emission Strength'].default_value=glow
    return m
aqua=material('Turquesa','03e9e1',2.6)
white=material('Centro do corte','daffff',3)
blue=material('Rastro','087ba5',1.2)
wood=material('Madeira','ad6a3c')
dark=material('Couro','5c3425')
cap=material('Latão velho','e79e55')
floor=material('Tablado','243748')
grid=material('Juntas','456277')
def mesh(n,m,vs,fs,parent=None):
    data=bpy.data.meshes.new(n)
    data.from_pydata(vs,[],fs)
    assert not data.validate(),n
    data.materials.append(m)
    o=bpy.data.objects.new(n,data);demo.objects.link(o);o.parent=parent
    return o
def empty(n):
    o=bpy.data.objects.new(n,None);demo.objects.link(o);return o
def cube(n,m,p,size,parent=None):
    vs=[V([size[j]*((i>>j&1)-.5) for j in range(3)]) for i in range(8)]
    o=mesh(n,m,vs,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)],parent)
    o.location=p
    return o
def key(o,f,p=None,rot=None,k=None):
    if p is not None:o.location=p;o.keyframe_insert('location',frame=f)
    if rot is not None:o.rotation_euler=rot;o.keyframe_insert('rotation_euler',frame=f)
    if k is not None:o.scale=(k,)*3;o.keyframe_insert('scale',frame=f)
def visible(o,a,b,scale=1):
    for f,k in [(a-1,0),(a,scale),(b,scale),(b+1,0)]:key(o,f,k=k)
def ribbon(n,m,rows,parent=None):
    vs=[pt for row in rows for pt in row]
    faces=[]
    for j in range(0,len(vs)-2,2):
        faces.append((j,j+1,j+3,j+2))
    return mesh(n,m,vs,faces,parent)
def arc(n,parent,rad,w,v):
    samples=[]
    for i in range(49):
        a=2*pi*i/48
        u=V((cos(a),sin(a),0))
        samples.append((u*rad+Z*v,u*(rad+w)+Z*v))
    return ribbon(n,aqua,samples,parent)
# Um pai separado leva todo o conjunto até o alvo apenas na demonstração.
violet=material('Relâmpago','bd50ff',2)
gold=material('Carga','ffb11f',2.1)
move=empty('Teleporte V')
rig.parent=move
vstart=tracks[7][2]
for j in range(5):
    key(move,vstart+14+j,(0,-2.10*ease(j,0,4),0))
target=empty('Alvo móvel')
body=empty('Reação ao impacto');body.parent=target;body.location.z=.55
cube('Peito',wood,(0,0,.263),(.39,.29,.55),body)
cube('Cinto',dark,(0,0,.055),(.41,.31,.1),body)
cube('Cabeça',wood,(0,0,.733),(.35,.35,.35),body)
cube('Faixa',dark,(0,0,.743),(.36,.36,.073),body)
cube('Aba',dark,(0,.027,.806),(.4,.455,.049),body)
for sign in (-1,1):
    cube('Perna',dark,(.117*sign,0,.28),(.181,.204,.56),target)
    cube('Braço',wood,(.313*sign,0,.296),(.181,.195,.426),body).rotation_euler.y=rad(-sign*14)
    cube('Ombreira',dark,(.286*sign,0,.479),(.19,.22,.116),body)
for f,p in [(1,-1.37),(116,-1.37),(117,-3.46),(362,-3.46)]:key(target,f,(0,p,0))
cube('Pista',floor,(0,-1.46,-.055),(4.1,7,.10))
for i in range(-3,10):cube('Marca de distância',grid,(0,-.5*i,-.003),(3.98,.009,.003))
for x in (-.79,.79):cube('Linha',grid,(x,-1.46,-.003),(.021,6.99,.003))
rand=random.Random(83)
fx=out/'fonte/efeitos.py'
exec(compile(fx.read_text(),str(fx),'exec'))
ring=empty('Marca do avanço')
arc('Anel',ring,.417,.042,.02);arc('Anel',ring,.513,.014,.021)
for i in range(10):
    a=pi*i/5
    cube('Luz',aqua,(.44*sin(a),.44*cos(a),.135),(.012,.012,.27),ring)
for t,k in [(1,0),(6,1),(19,1),(22,0)]:key(ring,vstart+t,(0,-3.46,0),k=k)
for j in range(3):
    frame=vstart+14+j
    s.frame_set(frame)
    src=bpy.data.objects['Corpo'].evaluated_get(bpy.context.evaluated_depsgraph_get())
    data=bpy.data.meshes.new_from_object(src)
    data.materials.clear()
    data.materials.append(material('Vulto',['284060','325573','3a8094'][j]))
    obj=bpy.data.objects.new('Vulto',data);demo.objects.link(obj)
    obj.matrix_world=src.matrix_world.copy()
    visible(obj,frame+1,frame+4)
# Detritos no impacto vertical, carga dourada e dissolução no teleporte.
def burst(t,dist,count,palette,height):
    for j in range(count):
        a=rand.uniform(0,2*pi)
        u=V((cos(a),sin(a),0))
        p=-Y*dist+u*.18+Z*.04
        d=rand.uniform(.2,.66)
        w=rand.uniform(.018,.062)
        obj=cube('Partícula',rand.choice(palette),p,(w,w,w))
        for dt,h,k in [(-1,0,0),(0,0,.65),(4,1,1),(10,.35,.4),(13,0,0)]:
            key(obj,t+dt,p+d*u*dt/13+Z*(h*d*height),(a,dt*.23,0),k)
for t,y in [(76,1.08),(246,.05),(263,1.19),(274,3.35)]:
    burst(t,y,18,[dark,wood,cap,gold],1)
for t,y in [(vstart+13,0),(vstart+17,2.1),(vstart+48,3.46)]:
    burst(t,y,25,[violet,aqua,white],2.4)
# Espirais assimétricas, com pontas afiladas. O V se distingue da onda única do Z.
for t,y,mat,rise in [(250,0,gold,.79),(309,2.1,violet,.64),(320,2.1,aqua,-.5),(331,2.1,violet,-.48),(338,2.77,violet,.13)]:
    par=empty('Espiral')
    for side in [-1,1]:
        rows=[]
        for j in range(41):
            u=j/40
            a=side*pi/2+2.63*u
            r=V((sin(a),cos(a),0))
            p=r*(.73+.13*u)+Z*(.75+rise*(u-.5)*side)
            rows.append((p,p+(Z*.032+r*.079)*sin(pi*u)))
        ribbon('Fio',mat,rows,par)
    for dt,k in [(-5,0),(-2,.76),(0,1),(3,1.14),(5,0)]:
        key(par,t+dt,(0,-y,.05*(1-k)),(0,0,.42*dt),k)
s.frame_set(1)
save('visualizar_esgrima')
