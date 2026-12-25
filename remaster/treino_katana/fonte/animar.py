"""Animação de katana e mosquete da base, em cópia. Executar com Blender em segundo plano."""
import bpy,math,sys,json,random
from pathlib import Path
from mathutils import Matrix as M, Quaternion as Q,Vector as V
from math import sin,cos,pi,radians as rad
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(out.parent/'corpo_original/corpo_original.blend'))
bpy.context.preferences.filepaths.save_version=0
sys.path.insert(0,str(out/'fonte'))
from figurino import vestir
s=bpy.context.scene
s.name='Katana • Combate e descanso'
s.render.fps=30
DISTANCIA_MAOS=.158
rig=bpy.data.objects['Jogador_masculino']
rifle='mosquete' in sys.argv
nodes=vestir(rig,rifle)
if rifle:
    s.name='Mosquete • Quatro movimentos'
    DISTANCIA_MAOS=-.224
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
guard=(19,-24,.065,.32,-.19,7,1,.02)
ready=(10,9,.012,.29,-.155,4,0,.025)
right=(93,10,.205,.24,-.105,46,-4,.055)
left=(-91,-10,-.215,.26,-.13,-36,9,.081)
low=(6,-36,.07,.337,-.245,-13,16,.109)
cut=(0,0,0,.406,-.073,-5,12,.077)
rise=(66,55,.18,.26,.106,26,-6,.028)
back=(114,-21,.25,.218,-.186,50,18,.144)
high=(1,102,0,.30,.20,15,-8,-.012)
center=(0,0,0,.35,-.075,8,13,.081)
strikes=[[15,29,52],[22],[9,15,21,27,34,39],[33],[22,31,42,56]]
def interpolate(keys,t,fast=()):
    for (f,a),(g,b) in zip(keys,keys[1:]):
        if t<=g:
            u=sat((t-f)/(g-f))
            x=u*u*(3-2*u)
            if g in fast:x+=1.38*u*u*(u-1)
            if f in fast:x+=1.38*u*(1-u)*(1-u)
            return [p+(q-p)*x for p,q in zip(a,b)]
    return keys[-1][1]
exec(compile((out/'fonte/espera.py').read_text(),'espera.py','exec'))
def action(i,t):
    if i>=5:return repouso(i,t)
    prep=(-72,-32,-.197,.268,-.23,-27,15,.098)
    peak=(-61,54,-.176,.25,.12,-22,-5,0)
    if i==0:
        keys=[(0,guard),(9,back),(15,cut),(21,left),(24,prep),(29,cut),(35,rise),(41,rise),(47,high),(52,center),(58,low),(63,low),(72,guard)]
    elif i==1:
        keys=[(0,guard),(6,ready),(15,back),(17,back),(22,cut),(28,left),(39,low),(45,low),(54,guard)]
    elif i==2:
        keys=[(0,guard),(5,(65,-33,.23,.09,-.24,33,10,.097)),(9,cut),(12,peak),(15,cut),(18,(64,-26,.22,.16,-.23,27,9,.08)),(21,cut),(24,left),(27,cut),(30,rise),(34,cut),(36.5,prep),(39,cut),(43,rise),(48,ready),(54,guard)]
    elif i==3:
        keys=[(0,guard),(6,ready),(13,(3,63,0,.305,.012,10,-2,.027)),(21,high),(27,(50,86,0,.295,.175,28,-7,0)),(33,center),(40,(-49,-28,-.16,.31,-.21,-34,20,.12)),(53,low),(68,guard)]
    else:
        keys=[(0,guard),(10,back),(17,prep),(22,cut),(26,rise),(31,cut),(36,prep),(42,cut),(47,rise),(51,right),(56,cut),(61,left),(65,(-64,-13,-.21,.30,-.113,-32,18,.164)),(74,(-55,-14,-.19,.29,-.122,-28,18,.155)),(81,ready),(88,guard)]
    return interpolate(keys,t,strikes[i])

# A rotação axial não muda o alcance. A pega acompanha a mão sem torcer a lâmina.
def solve_roll(i,t):
    return interpolate(roll_keys,t)[0]
def pose(i,t,roll):
    global D
    D={'Raiz':M.Identity(4)}
    az,el,side,fwd,ht,turn,tilt,drop=action(i,t)
    tempo=sin(pi*t/duration)**2
    strikes_i=strikes[i] if i<5 else []
    def accent(delay,width):
        if not strikes_i:return 0.
        return max(math.exp(-((t-h-delay)/width)**2) for h in strikes_i)*pulse(t,0,4,duration-6,duration)
    attack=accent(0,2.35)
    wind=accent(-4.8,2.8)
    liftarm=sat((el-24)/90)
    crouch=pulse(t,4,12,15,19) if i==4 else 0
    torque=action(i,min(duration,t+1.25*ease(t,0,3)))[5]
    drive=.017*tempo+.003*tilt+.032*attack-.032*wind
    sway=.00118*torque+.014*wind-.014*attack
    hip=V((sway,-drive,.49-drop*.60-.027*attack-.034*crouch))
    pouso=pulse(t,57,65,74,83) if i==4 and not rifle else 0
    hip.z-=.083*pouso
    tilt+=8*pouso
    sentado=sentando(i,t)
    descanso=apoiando(i,t)
    if sentado:
        hip=hip.lerp(V((-.016,.095,.140)),sentado)
    pivot('Torso',hip,yaw(-9+torque*.43)@Q(Y,rad(3*wind-4*attack)))
    for n,fac in [('SpineLower',.36),('SpineMid',.68),('Chest',1),('Neck',.48),('NeckUpper',.19),('Head',0)]:
        twist=(-12+turn)*fac
        if n=='Head':twist=turn*.14
        q=yaw(twist)@lean((6+tilt+4*attack)*(.23+.77*fac))@Q(Y,rad(fac*(.14*turn-5*liftarm)))
        if i>=5 and n in ('Neck','NeckUpper','Head'):
            direcao,altura=olhar(i,t,az,el)
            peso={'Neck':.34,'NeckUpper':.67,'Head':1}[n]
            q=yaw(direcao*peso)@q@lean(altura*peso)
        pivot(n,D[rig.data.bones[n].parent.name]@head[n],q)
    # Fechar a cadeia dos braços em torno de uma única empunhadura.
    blade=yaw(az)@lift(el)@Q(Y,rad(roll))
    apoios={}
    for suf,sign in [('_R',1),('_L',-1)]:
        clav='Clavicle'+suf
        ombro=D['Chest'].to_quaternion()@yaw(-sign*(25+10*attack))@Q(Y,rad(-sign*(20*liftarm+3*wind+4)))
        pivot(clav,D['Chest']@head[clav],ombro)
        a=D[clav]@head['UpperArm'+suf]
        # Abertura dos pulsos em lados opostos. O polegar de cada mão aponta para a guarda.
        # A palma acompanha o eixo do cabo. O fio pode virar sem inverter os cotovelos.
        eixo=yaw(az)@lift(el)
        mao=eixo@Q(Y,rad(sign*52+(.12*roll if not rifle else 0)))@yaw(sign*90)
        apoio=blade@Y*(DISTANCIA_MAOS if sign<0 else 0.)
        offset=apoio-mao@(head['Grip'+suf]-head['Wrist'+suf])
        apoios[suf]=(a,mao,offset)

    # Limitar o conjunto inteiro à região que os dois pulsos alcançam.
    centro=(apoios['_R'][0]+apoios['_L'][0])*.5
    ancora=centro+V((side,-fwd,ht))
    if descanso:
        # O eixo chega a 77,8 cm da pega. A ancoragem fica 1 mm acima do piso.
        ancora=ancora.lerp(V((.01,-.497,.779)),descanso)
        ancora.z=max(.779,ancora.z)
    for _ in range(5 if rifle else 24):
        for a,mao,offset in apoios.values():
            reach=ancora+offset-a
            if reach.length>.391:ancora=a+reach.normalized()*.391-offset
    for suf,sign in [('_R',1),('_L',-1)]:
        a=D['Torso']@head['Thigh'+suf]
        # Pequeno passo do pé da frente. A sola assenta antes da fase ativa.
        step=pulse(t,1,min(8,strikes_i[0]-3),duration-7,duration) if strikes_i else 0.
        length=(.085 if i in [0,1,3,4] else .054)*step if sign==1 else 0
        ankle=V((.135*sign,-.156*sign-length,.0703125+(.032*sin(pi*step) if sign>0 else 0)))
        if i==4:
            tuck=pulse(t,39,49,54,63)
            ankle+=V((sign*.075*pouso, (.22 if sign<0 else -.08)*tuck-.125*sign*pouso, (.22 if sign<0 else .31)*tuck))
        polo=V((sign*.31,-1,.025))
        if sentado:
            # Primeiro recolhe os pés, depois os calcanhares avançam. Joelhos para cima.
            fim=V((.223,-.329,.0703125)) if sign>0 else V((-.257,-.243,.0703125))
            # Um pé de cada vez para o corpo nunca perder os dois apoios.
            passo=pulse(t,13,32,176,197) if sign<0 else pulse(t,32,53,155,176)
            ankle=ankle.lerp(fim,passo)
            ankle.z+=.047*sin(pi*passo)
            polo=polo.lerp(V((sign*.56,-.14,1)),sentado)
        # A flexão respeita o alcance de cada segmento da perna.
        knee,ankle=ik(a,ankle,polo,.28125,.2109375)
        qa=align(knee-a);qb=align(ankle-knee)
        pivot('Thigh'+suf,a,qa)
        pivot('Knee'+suf,knee,qa.slerp(qb,.55))
        rise=max(0,.09375*(abs((qb@X).z)+abs((qb@Y).z))-ankle.z+.0001)
        if sentado:
            # O cano e a dobra da bota têm perfis diferentes. Testar a malha real.
            base=head['Shin'+suf]
            minimo=min((knee+qb@(v.co-base)).z for v in nodes['Shin'+suf].data.vertices)
            rise=max(rise,.0001-minimo)
        pivot('Shin'+suf,knee+Z*rise,qb)
        pivot('Foot'+suf,ankle,yaw((7-5*step if sign==1 else -27)+sign*sentado*13))
        a,mao,offset=apoios[suf]
        hand=mao
        wrist=ancora+offset
        pole=V((sign*.94,.32,-.82))
        assert (wrist-a).length<.39843,(i,t,suf,(wrist-a).length)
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
                q=lean(bend)
                if digit=='Thumb':q=Q(Y,rad(-sign*24))@q
                pivot(n,parent@head[n],parent.to_quaternion()@q)
    for b in rig.data.bones:
        if b.name not in D:D[b.name]=D[b.parent.name]
    # Giro de corpo inteiro, transferência de peso, voo e aterrissagem.
    spin=360*ease(t,35,48) if i==0 else -360*ease(t,44,56) if i==4 else 0
    u=sat((t-40)/24)
    jump=4*u*(1-u) if i==4 else 0
    step=pulse(t,3,12,56,69) if i==0 else 0
    xf=tr(V((0,-step*.115,jump*.74)),yaw(spin))
    if rifle:
        xf=tr(V((.68*pulse(t,4,15,37,50) if i==1 else 0,-.93*pulse(t,8,17,46,63) if i==2 else 0,0)),yaw(-360*ease(t,26,44) if i==2 else 0))
    for n in D:
        if n!='Raiz':D[n]=xf@D[n]
    return D

def solve(i):
    # Aproximar primeiro pelo plano do golpe. Nas inversões o punho vira fora do contato.
    global roll_keys
    seed=[[90,-120,0],[90],[130,-50,90,-90,40,-130],[32],[-125,51,-125,90]][i]
    centers=strikes[i]
    spans=[2 if i not in (2,4) else 1 for _ in centers]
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
clips=[('Katana_Clique_Combo',72,[15,29,52]),('Katana_Z_Corte_a_distancia',54,[38]),('Katana_X_Rajada_de_cortes',54,[20,26,32,38,46,49]),('Katana_C_Corte_gigante',68,[51]),('Katana_V_Danca_relampago',88,[22,31,42,56])]
if rifle:
    exec(compile((out/'fonte/mosquete.py').read_text(),'mosquete.py','exec'))
else:clips.extend(esperas)
first=1
tracks=[]
poses={}
for i,(name,duration,hits) in enumerate(clips):
    if i<5:solve(i)

    ac=bpy.data.actions.new(name)
    ac.use_fake_user=True
    ad.action=ac
    prev={}
    sequencia=[pose(i,t,solve_roll(i,t) if i<5 else 0.) for t in range(duration+1)]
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
    s.timeline_markers.new(name.replace('Katana_','').replace('Mosquete_','').replace('_',' '),frame=first)
    first+=duration
s.frame_start=1;s.frame_end=first
for ac,slot,first in tracks:
    track=ad.nla_tracks.new()
    track.name=ac.name
    strip=track.strips.new(ac.name,first,ac)
    strip.action_slot=slot
    strip.extrapolation='NOTHING'
s.frame_set(1)
print('Ações prontas',s.frame_end,flush=True)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active
        sp.shading.color_type='MATERIAL'
        sp.shading.show_cavity=True
        sp.overlay.show_overlays=False
        v=sp.region_3d
        v.view_rotation=yaw(-48)@lean(74) if not rifle else yaw(116)@lean(66)
        v.view_location=V((0,-.41,.85)) if not rifle else V((0,-1.43,.85))
        v.view_distance=3.4 if not rifle else 4.17
        v.view_perspective='ORTHO'
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
def save(name):
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)

if rifle:
    save('mosquete')
    for track in ad.nla_tracks:track.mute=True
    ad.action=tracks[0][0]
    bpy.ops.export_scene.gltf(filepath=str(out/'mosquete.glb'),export_format='GLB',export_animation_mode='ACTIONS',export_frame_range=False,export_anim_slide_to_zero=True)
    ad.action=None
    for track in ad.nla_tracks:track.mute=not track.name.startswith('Mosquete_')
else:save('katana')
if 'glb' in sys.argv and not rifle:
    for track in ad.nla_tracks:track.mute=True
    ad.action=tracks[0][0]
    bpy.ops.export_scene.gltf(filepath=str(out/'katana.glb'),export_format='GLB',export_animation_mode='ACTIONS',export_frame_range=False,export_anim_slide_to_zero=True)
    ad.action=None
    for track in ad.nla_tracks:track.mute=not track.name.startswith('Katana_')
exec(compile((out/'fonte/palco.py').read_text(),'palco.py','exec'))
if rifle:
    exec(compile((out/'fonte/tiros.py').read_text(),'tiros.py','exec'))
    sys.stdout.flush()
    __import__('os')._exit(0)
# Um pai separado leva todo o conjunto até o alvo apenas na demonstração.
move=empty('Teleporte V')
rig.parent=move
vstart=tracks[4][2]
def desloca(f):
    t=f-vstart
    return V((.54*pulse(t,24,29,31,38)-.49*pulse(t,35,41,43,49),-2.19*pulse(t,13,18,75,84),0))
for t in range(89):
    key(move,vstart+t,desloca(vstart+t),k=0 if 14<=t<=16 or 79<=t<=81 else 1)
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
for f,p in [(1,-1.32),(72,-1.32),(73,-3.46),(337,-3.46),(355,-3.46),(1099,-1.32),(1123,-1.32)]:key(target,f,(0,p,0))
# O alvo se retrai quando o treino termina e volta para a próxima sequência.
for f,k in [(1,1),(337,1),(355,0),(1099,0),(1123,1)]:key(target,f,k=k)
for j,col in enumerate([material('Alvo • vermelho','bd3b32'),white,material('Miolo','e23220')]):
    cube('Mira',col,(0,.154+.009*j,.31),(.315-.102*j,.014,.315-.102*j),body)
cube('Pista',floor,(0,-1.46,-.055),(4.1,7,.10))
for i in range(-3,10):cube('Marca de distância',grid,(0,-.5*i,-.003),(3.98,.009,.003))
for x in (-.79,.79):cube('Linha',grid,(x,-1.46,-.003),(.021,6.99,.003))
rand=random.Random(83)
fx=out/'fonte/efeitos.py'
exec(compile(fx.read_text(),str(fx),'exec'))
# Silhuetas residuais obtidas da malha real em quadros da passagem.
for j,t in enumerate([11,18,26,35,41,48,57]):
    f=vstart+t;s.frame_set(f)
    vs=[];fs=[]
    for ob in nodes.values():
        m=ob.data
        if not m:continue
        base=len(vs)
        vs.extend([ob.matrix_world@v.co for v in m.vertices])
        fs.extend([tuple(base+i for i in p.vertices) for p in m.polygons])
    ghost=mesh('Eco %02d'%j,material('Vulto','215070',.32),vs,fs)
    ghost.location=V((.38,.41,.03))
    visible(ghost,f+1,f+4,.92)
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
for t,y in [(8,0),(55,1.15),(88,0),(232,3.38)]:
    burst(t,y,14,[dark,wood,cap],.82)
for t,y in [(vstart+12,0),(vstart+17,2.1),(vstart+63,2.18),(vstart+80,0)]:
    burst(t,y,24,[blue,aqua,white],3.1)
for t,y in [(50,0),(202,0),(vstart+13,0),(vstart+63,2.19)]:
    par=empty('Anéis de vento')
    arc('Halo',par,.77,.026,.017);arc('Halo',par,.9,.009,.021)
    for dt,k in [(-4,0),(0,.75),(4,1),(7,1.25),(9,0)]:key(par,t+dt,(0,-y,0),k=k)
for t,y,r,rise in [(201,0,.75,1.48),(206,0,.86,1.66),(vstart+50,2.19,1.25,1.28),(vstart+56,2.19,1.34,-1.5)]:
    par=empty('Órbita')
    for h,col in enumerate([aqua,white,blue]):
        rows=[]
        for j in range(85):
            u=j/84;a=9.2*u;d=V((sin(a),cos(a),0))
            p=d*(r+.055*h)+Z*(rise*(u-.5))
            rows.append((p,p+(Z*.086+d*.11)*sin(pi*u)*[1,.48,.65][h]))
        ribbon('Fita',col,rows,par)
    for dt,k in [(-8,0),(-4,.76),(0,1),(4,1.12),(7,0)]:
        key(par,t+dt,(0,-y,1.22 if y else .91),(0,0,.32*dt),k)
s.frame_set(1)
exec(compile((out/'fonte/trail_branco.py').read_text(),'trail_branco.py','exec'))
s.sync_mode='FRAME_DROP'
exec(compile((out/'fonte/luz.py').read_text(),'luz.py','exec'))
for a in bpy.context.screen.areas:
    if a.type=='VIEW_3D':
        sp=a.spaces.active
        sp.region_3d.view_distance=4.62
        sp.region_3d.view_location=(0,-1.5,1.05)
        sp.region_3d.view_rotation=yaw(-69)@lean(73)
        sp.shading.type='MATERIAL';sp.shading.use_compositor='ALWAYS';sp.shading.studiolight_intensity=.85
        sp.shading.use_scene_lights=True;sp.shading.use_scene_world=True
        sp.shading.studiolight_background_alpha=1
        sp.shading.show_specular_highlight=True
        sp.shading.background_type='VIEWPORT';sp.shading.background_color=(.011,.021,.046)
save('visualizar_katana')
