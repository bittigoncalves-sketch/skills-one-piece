"""Reações do modelo base. Poses em espaço de personagem, depois em espaço dos ossos."""
print('Corpo original • reações',flush=True)
ATOR=colecao('05  ·  Jogador rival')
with bpy.data.libraries.load(str(RAIZ.parent/'corpo_original/corpo_original.blend'),link=False) as (fonte_r,alvo_r):
    alvo_r.objects=['Jogador_masculino','Corpo']
rig,corpo=alvo_r.objects
for parte in [rig,corpo]:
    ATOR.objects.link(parte)
    parte.animation_data_clear()
rig.name='Rival • Jogador básico'
rig.show_in_front=False
rig.rotation_mode='XYZ'
for pb in rig.pose.bones:pb.matrix_basis=Matrix.Identity(4)
ossos=rig.data.bones
resto={b.name:b.matrix_local.copy() for b in ossos}
juntas={b.name:b.head_local.copy() for b in ossos}
pele_r=pigmento('Rival • âmbar','d59266',volume=.41)
vinho=pigmento('Rival • carmim','cb3645',volume=.46)
calca=pigmento('Rival • índigo','304062',volume=.47)
bota=pigmento('Rival • couro','3b1f2e',volume=.47)
corpo.data.materials.clear()
for mat_r in [pele_r,vinho,calca,bota,ouro]:corpo.data.materials.append(mat_r)
def vinculo(v):
    return corpo.vertex_groups[max(v.groups,key=lambda a:a.weight).group].name
for face in corpo.data.polygons:
    nome=vinculo(corpo.data.vertices[face.vertices[0]])
    face.material_index=1 if nome.startswith(('Chest','UpperArm','Spine')) else 2 if nome.startswith(('Torso','Thigh','Knee','Shin')) else 3 if nome.startswith(('Foot','Ball','Wrist')) else 0
# Bandana, sobrancelhas, olhos e boca sobre a cabeça cúbica do corpo original.
def detalhe_cabeca():
    a=Forma()
    def caixa(p,lados,mat):
        pts=[a.b.verts.new(Q(p)+Q((i*lados[0],j*lados[1],k*lados[2]))) for i in (-1,1) for j in (-1,1) for k in (-1,1)]
        for ids in [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]:
            a.b.faces.new([pts[i] for i in ids]).material_index=mat
    pal.extend([vinho,bota])
    caixa((0,0,.318),(.196,.196,.057),10)
    caixa((0,0,.279),(.201,.201,.034),9)
    for s in [-1,1]:
        caixa((s*.075,-.191,.168),(.043,.009,.023),4)
        caixa((s*.064,-.202,.17),(.017,.005,.023),8)
        a.tubo([(s*.022,-.205,.2),(s*.123,-.205,.222)],.014,8,6)
    caixa((0,-.192,.075),(.036,.008,.013),10)
    a.tubo([(.12,.171,.287),(.16,.26,.251),(.195,.31,.119)],[.049,.039,.012],9,5)
    a.bola((-.125,-.207,.273),.022,3)
    m=a.malha('Expressão do rival')
    del pal[9:]
    return obj('Rival • expressão',m,col=ATOR)
rosto=detalhe_cabeca()
esc_r=1.19
prev_r={}
vertices_r={}
for v in corpo.data.vertices:
    vertices_r.setdefault(vinculo(v),[]).append(v.co.copy())
def rot_r(ax=0,ay=0,az=0):
    return Euler(tuple(map(radians,(ax,ay,az)))).to_quaternion()
def rampa(t,a,b):return suave((t-a)/(b-a))
def pulso_r(t,a,b,c):return rampa(t,a,b)*(1-rampa(t,b,c))
def linha_r(t,*p):
    for (a,x),(b,y) in zip(p,p[1:]):
        if t<=b:return x+(y-x)*rampa(t,a,b)
    return p[-1][1]

def atuar(tecla,t):
    # Pulso da reação, arqueamento do peito, inclinação lateral, quadril,
    # queda, passos e tentativas de levantar compartilham a mesma trajetória.
    f=INI[tecla]+t
    x=.1; y=-2.16; z=0; ang=180; lombar=0; giro=0; inclinacao=0
    golpe=0;queda=0;corrida=0;rastejo=0;nado=0;golpear=0;joelho=0;vivo=1
    respirar=sin(.22*f)
    if tecla=='Clique':
        y=linha_r(t,(0,-2.08),(8,-1.47),(17,-2.16))
        golpear=pulso_r(t,1,8,16)
        lombar=26*golpear
        giro=-34*golpear
    if tecla=='Z':
        y=linha_r(t,(0,-4.43),(29,-4.43),(33,-4.57),(53,-2.21))
        golpe=.94*pulso_r(t,28,31,40)
        z=.26*pulso_r(t,34,43,54)
        lombar=37*pulso_r(t,34,40,55)+13*pulso_r(t,0,14,29)
        nado=.65*pulso_r(t,32,42,54)
    if tecla in BATIDAS:
        tempos=BATIDAS[tecla];fim=tempos[-1]
        def distancia(j):
            # Duas ou três pancadas dividem o mesmo passo para trás.
            u=np.interp(tempos[j],DIRETOS[tecla],np.arange(len(DIRETOS[tecla])))
            return base_soco(tecla,float(u))
        for i,a in enumerate(tempos):
            if a<=t<=(tempos[i+1] if a!=fim else fim+16):
                ultimo=a==fim
                prox=fim+15 if ultimo else tempos[i+1]
                k=pulso_r(t,a,a+(2 if ultimo or prox-a>=4 else 1),prox)
                lado,regiao=ataque(tecla,a)
                sinal=1 if lado=='e' else -1
                baixo=regiao!='Head'
                # Contrair o abdômen nos golpes baixos e arquear a nuca nos altos.
                golpe=k*(1.24 if ultimo else -.51 if baixo else .61)
                y=distancia(i)-.052*k
                if not ultimo:y+=(distancia(i+1)-distancia(i))*rampa(t,a,prox)
                x+=sinal*.074*k
                giro=sinal*k*(33 if ultimo else 21)
                inclinacao=sinal*k*(14 if ultimo else 9)
                joelho=(24 if baixo else 12)*k
                if ultimo:
                    y=linha_r(t,(fim,distancia(i)),(fim+12,-4.43 if tecla=='Clique' else -3.89))
                    z=.39*sin(pi*min(1,(t-fim)/13))
                break
        if tecla=='Z' and t>=fim+12:
            y=linha_r(t,(110,-3.89),(125,-4.15))
            ang=180*(1-rampa(t,109,125))
            lombar=24*rampa(t,110,125)
            corrida=rampa(t,116,125)
        if tecla=='Clique' and t>=fim+12:y=-4.43
    if tecla=='X':
        ang=0
        y=-4.15-.041*min(t+1,33)-.49*rampa(t,33,42)-.48*rampa(t,45,54)-.67*rampa(t,57,69)
        x=.1+.34*pulso_r(t,31,38,46)-.39*pulso_r(t,43,49,59)+.25*rampa(t,56,66)
        corrida=1-rampa(t,32,57)
        lombar=24+14*pulso_r(t,30,38,49)
        for a in (33,45,57):
            k=pulso_r(t,a,a+3,a+11)
            giro+=k*(38 if a==45 else -38)
            inclinacao+=k*(21 if a==45 else -21)
            z+=k*(.18 if a!=57 else .52)
            nado+=k
        chute=rampa(t,56,69)
        queda=82*chute
        lombar*=1-chute
        joelho=30*pulso_r(t,57,64,74)
        z+=.12*pulso_r(t,69,71,75)
        rastejo=chute
        vivo=1-rampa(t,68,74)
    if tecla=='C':
        k=rampa(t,7,19)
        x=.35*(1-k)
        y=-7.143+(CENTRO_C+7.143)*k
        ang=176*rampa(t,14,31)
        queda=82*(1-rampa(t,1,17))
        rastejo=1-rampa(t,2,16)
        vivo=rampa(t,0,9)
        lombar=44*pulso_r(t,4,15,32)
        joelho=52*pulso_r(t,1,14,35)
        nado=rampa(t,30,39)*(1-rampa(t,82,95))
        z=.47*nado
        for a in [42,56,70]:
            k=pulso_r(t,a,a+3,a+10)
            golpe+=k*.93;giro+=k*28;y-=k*.16;z+=k*.21
    if tecla=='V':
        x=0
        y=CENTRO_C
        ang=176
        nado=pulso_r(t,22,41,125)
        if 23<=t<=108:
            k=rampa(t,23,31)
            raio=(.24+1.34*math.exp(-(t-24)*.063))*(1-rampa(t,99,108))
            v=(t-24)*.102+.57
            x=raio*sin(v)*k
            y=CENTRO_C*(1-k)+k*(CENTRO_V-raio*cos(v))
            ang+=k*(t-23)*7.3
            z=k*(.32+.21*sin(2*v))*(1-rampa(t,96,108))
            inclinacao=27*sin(.18*t)
            for a in (40,60,80):golpe+=pulso_r(t,a,a+4,a+13)
        if t>=108:
            k=rampa(t,108,137)
            ang=796.5-76.5*k
            y=linha_r(t,(108,CENTRO_V),(135,-8.45),(144,-8.59),(164,-8.59),(209,-9.44))
            z=1.42*sin(pi*min(1,(t-108)/27))+.17*pulso_r(t,135,138,142)
            queda=82*rampa(t,108,135)-14*pulso_r(t,141,153,173)-8*rampa(t,171,180)
            lombar=-22*pulso_r(t,146,151,159)+16*pulso_r(t,152,158,167)
            rastejo=rampa(t,122,137)
            vivo=1-rampa(t,128,139)+rampa(t,169,179)
            x=.075*sin(.18*t)*rampa(t,168,179)
    if tecla=='G':
        x=.05
        y=-9.44-.22*rampa(t,0,32)
        ang=0
        queda=74*(1-rampa(t,27,54))
        rastejo=1-rampa(t,24,51)
        joelho=47*pulso_r(t,25,42,57)
        lombar=32*pulso_r(t,27,46,60)
        if t>=54:
            x0,y0,h=percurso(min(t,122))
            k=min(1,(t-54)/9)
            ang=158*rampa(t,54,73)+35*sin(t*.2)*k
            x=.05+k*(x0+.15*sin(min(122,t)*.17))
            y=y0-2.07
            z=k*(.56*h/1.91+.09*sin(.37*t))
            nado=k
            inclinacao=k*23*sin(.23*t)
            for a in (54,74,94,114):golpe+=.68*pulso_r(t,a,a+3,a+11)
            if t>122:
                u=min(1,(t-122)/24)
                y-=2.84*u
                z=(1-u)*(.56*h/1.91+.09*sin(122*.37))+4.6*u*(1-u)+.15*pulso_r(t,146,149,153)
                queda=-92*rampa(t,122,146)
                ang=132+48*rampa(t,122,146)
                inclinacao*=1-u
                nado=1-rampa(t,135,148)
                vivo=1-rampa(t,133,151)
    fase=.402*(f-INI['X']) if tecla in ('X','Z') else .244*f
    passo=sin(fase)*corrida
    arrasto=sin(fase)*rastejo*vivo
    # -Y é a frente. Os joelhos dobram para trás e os cotovelos para a frente.
    M=Matrix
    D={'Raiz':M.Identity(4)}
    def pivot(n,p,q):
        D[n]=M.Translation(p)@q.to_matrix().to_4x4()@M.Translation(-juntas[n])
    tronco=lombar-34*golpe+2*respirar*vivo
    pivot('Torso',juntas['Torso'],rot_r(queda,0,giro*.22))
    for n,w in [('SpineLower',.41),('SpineMid',.69),('Chest',1),('Neck',.9),('NeckUpper',.85),('Head',.72)]:
        giro_cab=-19*golpe-23*rastejo if n=='Head' else 0
        pivot(n,D[ossos[n].parent.name]@juntas[n],rot_r(queda+tronco*w+giro_cab,inclinacao*w,giro*w+arrasto*7))
    for s,l in [(-1,'_L'),(1,'_R')]:
        thigh=D['Torso']@juntas['Thigh'+l]
        flex=12+joelho+27*nado+16*golpe
        avanco=-flex*.67+9*s+passo*s*42+arrasto*s*17
        canela=flex+corrida*(19+18*s*cos(fase))
        qa=rot_r(queda+avanco,-s*10)
        qb=rot_r(queda+avanco+canela,-s*8)
        if rastejo:
            qa=qa.slerp(rot_r(81-6*s*arrasto,-s*15),rastejo)
            qb=qb.slerp(rot_r(97+7*s*arrasto,-s*16),rastejo)
        knee=thigh+qa@Q((0,0,-.28125))
        foot=knee+qb@Q((0,0,-.2109375))
        pivot('Thigh'+l,thigh,qa);pivot('Knee'+l,knee,qa.slerp(qb,.53))
        pivot('Shin'+l,knee,qb);pivot('Foot'+l,foot,rot_r(queda+12*rastejo,0,13*s))
        cl='Clavicle'+l
        pivot(cl,D['Chest']@juntas[cl],D['Chest'].to_quaternion())
        sh=D[cl]@juntas['UpperArm'+l]
        elev=21+8*s+vivo*3*respirar+golpe*(42-19*s)+nado*(68+s*38*sin(.49*t))
        ab=24+golpe*31+nado*37
        bend=61+8*s-32*nado
        elev+=corrida*(12+48*s*sin(fase))
        if s==1:elev+=golpear*74;bend-=golpear*56;ab-=golpear*24
        elev=elev*(1-rastejo)+rastejo*(165+12*s*arrasto)
        bend=bend*(1-rastejo)+rastejo*(27+13*s*arrasto)
        if tecla=='G' and t>=140:
            elev=36+35*nado;ab=67;bend=8
        yaw=giro*.68+s*ab
        qa=rot_r(queda-elev+.43*bend,0,yaw)
        qb=rot_r(queda-elev-.57*bend,0,yaw)
        # Apoio no antebraço. A mão avança de cada vez e o cotovelo abre
        # para fora enquanto a caixa torácica se eleva para a tosse.
        if rastejo:
            alvo_mao=Q((sh.x+s*.05,sh.y-.24-.092*s*arrasto,.503+.035*s*arrasto))
            eixo=(alvo_mao-sh).normalized()
            d=min(.3983,(alvo_mao-sh).length)
            m=(.234375**2-.1640625**2+d*d)/(2*d)
            polo=Q((s*.68,.75,-.42))
            cot=sh+eixo*m+(polo-eixo*polo.dot(eixo)).normalized()*math.sqrt(max(0,.234375**2-m*m))
            qa=qa.slerp(Q((0,0,-1)).rotation_difference(cot-sh),rastejo)
            qb=qb.slerp(Q((0,0,-1)).rotation_difference(sh+eixo*d-cot),rastejo)
        elbow=sh+qa@Q((0,0,-.234375));hand=elbow+qb@Q((0,0,-.1640625))
        for n,p,q in [('UpperArm',sh,qa),('Elbow',elbow,qa.slerp(qb,.55)),('ForeArm',elbow,qb),('Wrist',hand,qb.slerp(rot_r(-84,0,-s*8),rastejo))]:
            pivot(n+l,p,q)
        for digit in ['Thumb','Index','Middle','Ring','Little']:
            for j in range(1,4):
                n=digit+str(j)+l
                par=ossos[n].parent
                while par.name not in D:par=par.parent
                ref=D[par.name]
                pivot(n,ref@juntas[n],ref.to_quaternion()@rot_r((1-rastejo)*[19,48,58][j-1]))
    for b in ossos:
        n=b.name
        if n not in D:D[n]=D[b.parent.name]
        if not b.parent:continue
        m=resto[n].inverted()@D[b.parent.name].inverted()@D[n]@resto[n]
        q=m.to_quaternion()
        if n in prev_r:q.make_compatible(prev_r[n])
        prev_r[n]=q
        pb=rig.pose.bones[n]
        pb.rotation_mode='QUATERNION';pb.rotation_quaternion=q
        pb.location=m.translation
        if n.startswith(('Thumb','Index','Middle','Ring','Little')) and f>1 and rastejo==0 and f%3:continue
        pb.keyframe_insert('rotation_quaternion',frame=f,group=n)
        if m.translation.length>.00001 or f==1 or n in ('Torso','Head'):pb.keyframe_insert('location',frame=f,group=n)
    minimo=min((D[n]@v).z for n,vs in vertices_r.items() for v in vs)
    loc=Q((x,y,z+.006-minimo*esc_r))
    key(rig,f,loc,esc_r,(0,0,radians(ang)))
    mundo=M.Translation(loc)@rot_r(0,0,ang).to_matrix().to_4x4()@M.Scale(esc_r,4)
    if tecla in REPLICAS and t in REPLICAS[tecla]:
        _,regiao=ataque(tecla,t)
        encaixes[f]=mundo@D[regiao]@M.Translation(juntas[regiao])
    cab=mundo@D['Head']@M.Translation(juntas['Head'])
    key(rosto,f,cab.translation,esc_r,cab.to_euler('XYZ',rosto.rotation_euler))
    return [mundo@D['Chest']@juntas['Chest'],cab@Q((0,-.2,.075)),mundo@D['Torso']@juntas['Torso']]

encaixes={}
pontos_r={}
for ident,_,dur in CAPITULOS:
    for dt in range(dur):pontos_r[INI[ident]+dt]=atuar(ident,dt)
# A tosse sai da boca avaliada depois da queda e molha o convés.
inicio=INI['V'];N=209
for dt in range(153,164):
    bico=pontos_r[inicio+dt][1]
    for lateral in [-1,1]:
        gota=reutilizar('V • Tosse',pingos,dt,dt+10)
        for j in range(11):
            u=j/10
            p=bico+Q((lateral*(.02+.097*u),-u*(.51+.14*cos(dt)),.19*sin(pi*u)-u*u*(bico.z-.031)))
            fx(gota,dt+j,p,.012+.85*sin(pi*u),(-pi/2-u,0,.4*lateral))
ondas(165,(0,-9.69,.046),.43)
