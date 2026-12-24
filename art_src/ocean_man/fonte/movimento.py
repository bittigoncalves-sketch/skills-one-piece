"""Coreografia. Poses globais viram rotações locais em dupla.aplica."""
cap=capitao
rg,rc=rest_dirs(g),rest_dirs(cap)
antg,antc={},{}
def lado(p,l,a,b):
    p['braco_'+l]=V(*a)
    p['antebraco_'+l]=V(*b)
    p['mao_'+l]=quat_mao(b,(.23 if l=='d' else -.23,-.54,.86) if b[2]<.6 and b[2]>-.6 else (0,-1,0))
def postura(acao='',s=0,ar=False):
    p=dict(quadril=orienta(s*8),peito=orienta(s*22,(.1*s,-.12,1)),cabeca=orienta(0,(0,-.09,1)))
    for l,x in [('e',-1),('d',1)]:
        lado(p,l,(.49*x,.16,-.94),(.11*x,-.87,.42))
        p['coxa_'+l]=V(.24*x,-.46+.19*x,-1)
        p['canela_'+l]=V(.1*x,.51-.16*x,-1)
        p['pe_'+l]=V(.1*x,-1,-.72)
        if acao=='comprime':
            p['peito']=orienta(13*s,(.17*s,-.43,1))
            lado(p,l,(x*.63,.62,-.84),(-.33*x,-.49,.91))
            p['coxa_'+l]=V(.43*x,-.94+.27*x,-.74)
            p['canela_'+l]=V(.08*x,.88,-.64)
        if acao=='freia':
            p['peito']=orienta(-16*s,(-.18*s,.18,1))
            lado(p,l,(x*.89,-.35,-.26),(-.12*x,-.78,.31+x*s*.45))
            p['coxa_'+l]=V(.31*x,-.83-.24*x,-.91)
            p['canela_'+l]=V(.09*x,.74,-.97)
        if acao=='traciona':
            p['peito']=orienta(36,(.21,.29,1))
            lado(p,'d',(.43,.92,-.31),(-.52,-.94,.16))
            lado(p,'e',(-.32,-.93,-.24),(.67,-.76,.13))
            p['coxa_'+l]=V(.33*x,-.48+.52*x,-.72)
        if acao=='dispara':
            p['peito']=orienta(19*s,(.18*s,-.21,1))
            if s==x or s==0:lado(p,l,(.82*x,-.67,.25),(-.16*x,-.96,.23))
            else:lado(p,l,(x,.14,.36),(.2*x,-.24,1))
        if acao=='conduz':
            p['peito']=orienta(22*s,(.23*s,-.38-.11*s,1))
            lado(p,l,(x*.78,-.51,-.29+.49*x*s),(-x*.38,-.92,-.28+.55*x*s))
        if acao=='alto':
            lado(p,l,(x,-.34,.37+.41*x*s),(.18*x,-.18-.27*x*s,1))
        if acao=='chama':
            lado(p,l,(.85*x,-.32,-.6),(-.65*x,-.71,.7))
        if acao=='mergulho':
            lado(p,l,(x*.02,-1,-.12),(-.28*x,-1,-.04))
            p['coxa_'+l]=V(.14*x,.07,-1)
            p['canela_'+l]=V(.12*x,.24,-1)
            p['cabeca']=orienta(0,(0,.61,1))
        if acao=='voo':
            lado(p,l,(x*.48,.85,-.36),(x*.25,.86,-.35))
            p['peito']=orienta(0,(0,-.7,1))
        if acao=='bate':
            if x==s:
                z=-.47 if ar else -.12
                lado(p,l,(-.23*x,-1,z),(-.44*x,-1,z))
                p['peito']=orienta(-x*24,(0,-.22,1))
            else:lado(p,l,(x*.62,.91,-.56),(-x*.3,-1,.52))
        if acao=='arma' and x==s:
            lado(p,l,(x*.53,1,-.13),(x*.1,-.58,.76))
            p['peito']=orienta(26*x,(0,.04,1))
        if acao=='pose' and x==-1:lado(p,l,(-.92,-.18,.44),(.3,-.18,.94))
    return p
def marujo(modo='guarda',ar=False,k=0):
    p=dict(FINAL)
    p.update(quadril=orienta(0),peito=orienta(-8+k*12,(-.08,-.03,1)),cabeca=orienta(-2,(0,-.07,1)))
    for l,x in [('e',-1),('d',1)]:
        p['coxa_'+l]=V(x*.66,-.47,-1)
        p['canela_'+l]=V(x*.27,.29,-1)
        p['pe_'+l]=Quaternion(Z,x*.21)
        if ar:
            p['coxa_'+l]=V(x*.44,-.65+.43*x,-.76)
            p['canela_'+l]=V(x*.31,1,-.77)
            p['pe_'+l]=V(.2*x,-1,-1)
        if modo!='pose':
            lado(p,l,(.5*x,.24,-1),(-.22*x,-.91,.36 if x==-1 else -.26))
        for onde in 'ft':
            for i in (1,2):
                vento=.85 if modo=='corre' else .24+.09*k+i*.04
                p[f'aba{i}_{onde}{l}']=V(x*(.58 if modo=='pose' else .21+.1*k),vento,-.93+i*.04)
    if modo=='surfe':
        # As botas permanecem apoiadas, o tronco contrabalança os braços.
        p.update(peito=orienta(22+17*k,(.25+.21*k,-.22+.17*k,1)),cabeca=orienta(54,(.09,-.07,1)))
        lado(p,'e',(-1,.23,-.24+.46*k),(-.96,.16,.29+.15*k))
        lado(p,'d',(.86,-.46,-.13-.36*k),(.91,-.42,.19-.09*k))
        for l,x in [('d',1),('e',-1)]:
            for i in (1,2):
                for onde in 'ft':p[f'aba{i}_{onde}{l}']=V(.29*x-.46,.36+.16*k,-.73)
    if modo=='pose':
        p.update(peito=orienta(-16+9*k,(-.14+.1*k,-.09+.14*k,1)),braco_e=V(-.66,-.74,.1),antebraco_e=V(-.51,-.84,.34),
                 mao_e=quat_mao((-.61,-.85,.24),(.1,-.38,1)))
    if modo=='chama':
        lado(p,'e',(-.8,.2,-.54),(.42,-.46,1))
        p['peito']=orienta(23+13*k,(.04+.15*k,.11+.18*k,1))
    if modo=='prepara':
        p['peito']=orienta(14*k,(.16*k,-.43,1))
        p['cabeca']=orienta(-6,(0,-.11,1))
        for l,x in [('e',-1),('d',1)]:
            lado(p,l,(x*.52,.78,-.86),(-.16*x,-.96,.41))
    if modo=='corre':
        p['peito']=orienta(-18,(0,-1.31,1))
        p['cabeca']=orienta(22*s,(.23*s,-.38-.11*s,1))
        lado(p,'e',(-.29,-.98,.03),(-.13,-.97,.07))
        lado(p,'d',(.24,1,-.25),(.05,.82,-.27))
        p['coxa_e']=V(-.2,.13,-.93)
        p['canela_e']=V(-.05,1,-.41)
        p['coxa_d']=V(.12,.72,-.8)
        p['canela_d']=V(.12,.9,-.5)
    return p
def pirata(t,modo='guarda',y=0,z=0,k=0,ar=None):
    f=inicio+t
    if ar is None:ar=aereo
    aplica(cap,rc,marujo(modo,ar,k),f,antc)
    key(cap.raiz,f,(0,y,z+apoio))
    for l in 'ed':
        key(cap.j['mao_'+l],f,esc=1.25 if modo=='pose' else 1.02)
    guardar_pose(t,cap)
def tecido(f):
    for pb in ARM.pose.bones:
        if pb.name=='quadril':continue
        M=pb.bone.matrix_local.to_quaternion()
        pb.rotation_mode='QUATERNION'
        pb.rotation_quaternion=M.inverted()@cap.j[pb.name].rotation_quaternion@M
        pb.keyframe_insert('rotation_quaternion',frame=f)
def maos(t,abre):
    for o in (*PUNHOS.values(),MAO_APONTA,MAO_ABERTA):
        mostra=(o in [MAO_APONTA,MAO_ABERTA])==abre
        # Troca no pulso, com pivô da malha no centro da mão.
        key(o,inicio+t,esc=1 if mostra else .0001)
def stand(t,modo='',s=0,x=.64,y=.24,z=.24,rx=0,e=1,punho=1,baixo=False):
    f=inicio+t
    aplica(g,rg,postura(modo,s,baixo),f,antg)
    key(g.raiz,f,(x,y,z),ESCALA_STAND*e,(radians(rx),0,0))
    key(g.j['mao_d'],f,esc=1.32*punho)
    guardar_pose(t,g)
def alvo(t,y,z=0,rx=0,x=.1):
    key(boneco,inicio+t,(x,y,z),1,(radians(rx),0,0))
def camera(t,a,el,w,y,z,x=0):
    enquadrar(inicio+t,a,el,w,x,y,z)

# O apoio independe da oscilação do peito. Medida da sola com a base aberta.
aplica(cap,rc,marujo(),1,{})
bpy.context.view_layer.update()
apoio=-min((o.matrix_world@v.co).z for o,j in cap.pecas if 'bota_' in o.name for v in o.data.vertices)+.004
for o in [*PUNHOS.values(),MAO_APONTA,MAO_ABERTA]:
    o.data.transform(Matrix.Translation(o.location))
    o.location=O
# Alvo de ensaio de madeira, faixas, aros e alvo circular.
a=Forma()
a.tubo([(0,0,z) for z in (0,.12,.18,.85,1.41,1.53)],[.29,.27,.103,.113,.137,.1],5,12)
a.tubo([(0,0,z) for z in (.55,.61,1,1.29,1.37)],[.19,.22,.267,.239,.17],3,16)
for z,r in [(.11,.27),(.61,.22),(.74,.237),(1.19,.257),(1.29,.245)]:
    a.aro((0,0,z),r,.022,5)
for j in range(12):
    a.tubo([arco(r,j*tau/12,h) for r,h in [(.22,.61),(.266,1),(.24,1.29)]],.006,5,5)
a.bola((0,0,1.5),.17,5)
a.aro((0,0,1.54),.159,.028,3)
for s in (1,-1):
    a.tubo([(s*.16,0,1.17),(s*.41,0,1.11)],.064,5)
    a.bola((s*.418,0,1.11),.076,3)
    a.aro((s*.254,0,1),.133,.022,5,(1,0,0),24)
    a.bola((s*.267,0,1),.062,4)
boneco=obj('Alvo de treino',a.malha('Alvo'),col=FILMAGEM)
# Microvariação da escala torna a troca de clipe determinística na importação.
def efeito(nome,m,t,u,pai=None):
    o=obj(nome,m,pai)
    for f in (1,inicio+t-1,inicio+u+1):key(o,f,esc=.0001)
    return o
def fx(o,t,p=None,e=None,r=None):
    key(o,inicio+t,p,e,r)
def brota(nome,m,t,u,p,esc,ang=0,giro=0,rx=0):
    o=efeito(nome,m,t,u)
    for i,v in [(t,.05),(min(t+4,(t+u)//2),1),(max(u-4,(t+u)//2),1),(u,.04)]:
        k=(i-t)/(u-t)
        fx(o,i,p,esc*v,(rx,0,ang+giro*k))
    return o
def marca_alvo(t,u,pts):
    o=efeito('Marca da Maré',marca,t,u)
    for j,y,z in pts:fx(o,j,((.68 if j<=7 else .1) if N==104 else (.9 if j<=23 else .12) if N==145 else .1,y,z+2.1),r=(0,0,-.94))
    for j,e in [(t,.12),(t+4,.7),(t+8,.51),(u-4,.51),(u,.05)]:fx(o,j,e=e)
    b=obj('Sinal • âncora',anc,o)
    b.scale=(.61,)*3
def choque(t,p,r=.75):
    salpicos(t,p,r,10 if r>1 else 6)
    o=efeito('Choque',clar,t,t+8)
    for j,s in [(0,.26),(2,1),(5,.73),(8,.03)]:fx(o,t+j,p,s*r,(0,.2*j,-1.04))
    b=efeito('Frente de espuma',onda,t,t+9)
    for j,s in [(0,.08),(4,.54),(9,1)]:
        fx(b,t+j,p,(r*s,r*s,max(.0001,.55-j*.06)),(pi/2,0,j*.13))
def ondas(t,p,r=1):
    for i in range(2):
        o=efeito('Ondulação',onda,t+4*i,t+17+4*i)
        for j in range(18):
            u=j/17
            s=.08+.92*(1-(1-u)**2.1)
            h=.04+.86*sin(pi*u)
            fx(o,t+j+4*i,p,(r*s,r*s,h),(.0,.0,i+1.77*u-.59*u*u))
def ponto(t,l,offset=(0,0,-.091)):
    finalizar_poses()
    cena.frame_set(inicio+t)
    return g.j['mao_'+l].matrix_world@Q(offset)
def entre(o,t,A,B,esc=1):
    d=B-A
    if d.length<.0001:
        fx(o,t,A,.0001)
        return
    esc=max(.0001,esc)
    rot=Q(Z).rotation_difference(d.normalized()).to_euler('XYZ',o.rotation_euler)
    fx(o,t,A,(esc,esc,max(.001,d.length)),rot)
