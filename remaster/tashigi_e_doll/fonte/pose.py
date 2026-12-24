"""Cinemática em metros. Apoio resolvido no tornozelo, joelho anterior, capa em dois tempos."""
prev={}
lados=[(1,'_R'),(-1,'_L')]
def pose(t):
    def w(a,b,c,d):return janela(t,a,b,c,d)
    voo=u(t,7,34)
    troca=w(4,10,19,26) if dash else w(5,10,29,35) if pulo else 1 if ar else w(7,11,11,15) if corte else 0
    preparo=w(0,6,6,12)
    acao=w(4,11,(39 if rajada else 18),N-4)
    panc=w(9,15,16,24) if soco or corte else w(10,16,22,33) if tiro else 0
    punhos={1:0,-1:0}
    if rajada:
        for j,f in enumerate(hits):
            k=(-1)**(j+1)
            punhos[k]=max(punhos[k],w(f-3,f,f,f+3))
    elif soco:punhos[-1]=panc
    impulso=punhos[-1]-punhos[1]
    if dash:passo=e(t,5,24)
    elif pulo:passo=voo
    elif corte:passo=e(t,8,12)
    elif tiro:passo=e(t,9,17)
    elif rajada:passo=.8*e(t,5,12)+.2*e(t,12,39)
    else:passo=e(t,6,15)
    altura=(1.32*4*voo*(1-voo) if pulo else .053*troca if dash else 1.63+.36*sin(pi*t/N)-.21*t/N if ar else .12*troca)
    root=V((0,-av*passo,altura))
    D={'Raiz':M.Translation(root)}
    def pivot(n,p,q):
        D[n]=M.Translation(p)@q.to_matrix().to_4x4()@M.Translation(-H[n])
    inc=6+8*preparo+((59 if dash else 23)*troca if i<3 else (14 if rajada else 15)*acao+14*panc+4*abs(impulso))
    giro=-9+(-19 if doll else 32)*preparo
    giro+=(-20*troca if doll else 15*troca) if i<3 else 37*impulso if doll else -39*panc-13*w(15,20,21,27)
    if not doll and i>=3:
        fase=(1 if not ar else -1) if corte else (-1 if i in (5,8) else 1)
        giro= -7+fase*(38*w(0,8,11,16)-37*w(13,20,22,31))
        inc-=6*panc
    abaixa=.069+.11*preparo+.078*acao+.052*panc+(.12*w(31,35,35,43) if pulo else 0)
    hip=root+V((0,.049*preparo-.052*panc,H['Torso'].z-abaixa))
    bacia=rot(0,0,giro*.42)
    pernas=[]
    for k,suf in lados:
        d=bacia@(H['Thigh'+suf]-H['Torso'])
        l1=(H['Shin'+suf]-H['Thigh'+suf]).length
        l2=(H['Foot'+suf]-H['Shin'+suf]).length
        # A perna da frente avança primeiro, o pé traseiro fecha a passada depois do impacto.
        frente=1 if doll else -1
        lado=k*frente
        pe=V((k*.155,lado*.18,H['Foot'+suf].z))
        if i<3 or corte:pe+=root
        else:
            lead=e(t,5,15 if tiro else 12)
            fecha=e(t,hits[-1]+1,N-2)
            pe.y-=av*(lead if lado<0 else fecha)
            if lado<0:pe.y-=.15*acao
            pe.z+=.085*sin(pi*(lead if lado<0 else fecha))
            # O pé traseiro se solta quando o avanço supera a passada normal.
            if lado>0:pe.y=min(pe.y,root.y+.52)
            else:pe.y=max(pe.y,root.y-.49)
        if corte:pe.y+=lado*.155*panc
        if i<3 or ar or corte:
            # Alternância de joelho no dash e suspensão assimétrica no ar.
            dianteira=(1-lado)*.5
            if dash:dianteira=.5-.5*lado*cos((t-13)*.48)
            alvo=root+V((k*.155,.47-.63*dianteira,.135+.27*dianteira))
            if ar or pulo:
                # O joelho sobe próximo ao ápice e começa a baixar antes da retomada.
                arco=sin(pi*(voo if pulo else t/N))
                alvo.z+=.042*arco*dianteira
                alvo.y+=(.069+.016*dianteira)*arco
            pe=pe.lerp(alvo,troca)
        delta=hip+d-pe
        hip.z=min(hip.z,pe.z+sqrt(max(0,(l1+l2-.001)**2-delta.x**2-delta.y**2))-d.z)
        pernas.append((suf,d,l1,l2,pe,k))
    pivot('Torso',hip,bacia)
    for n,v in [('SpineLower',.36),('SpineMid',.69),('Chest',1),('Neck',.74),('NeckUpper',.48),('Head',.23)]:
        pivot(n,D[bones[n].parent.name]@H[n],rot(inc*v,0,giro*v-(19 if n=='Head' else 0)))
    for suf,d,l1,l2,pe,k in pernas:
        a=hip+d
        jo,pe=ik(a,pe,V((k*.23,-1,.02)),l1,l2)
        qa=(H['Shin'+suf]-H['Thigh'+suf]).rotation_difference(jo-a)
        qb=(H['Foot'+suf]-H['Shin'+suf]).rotation_difference(pe-jo)
        pivot('Thigh'+suf,a,qa);pivot('Knee'+suf,jo,qa.slerp(qb,.5))
        pivot('Shin'+suf,jo,qb)
        # Evita que a biqueira atravesse o piso ao levantar ou baixar o calcanhar.
        ponta=32*troca*e(pe.z,H['Foot'+suf].z,H['Foot'+suf].z+.119)
        pivot('Foot'+suf,pe,rot(ponta,0,k*9))
    if doll:
        for k,suf in lados:
            n='Clavicle'+suf
            pivot(n,D['Chest']@H[n],rot(inc,0,giro))
            a=D[n]@H['UpperArm'+suf]
            eleva=27 if doll else 25 if k>0 else 16
            dobra=111 if doll else 61 if k>0 else 74
            az=k*12
            if dash or pulo:
                frente=(k<0) if not doll else k>0
                eleva+=((55 if frente else -81)-eleva)*troca
                dobra+=((66 if frente else 36) if doll else (30 if frente else 9))*troca-dobra*troca
                if dash:
                    eleva+=k*(14 if doll else -10)*sin((t-13)*.48)*troca
                elif pulo:
                    eleva+=k*13*sin(2*pi*voo)*troca
            elif doll:
                hit=punhos[k]
                eleva+=-47*preparo*(k<0)+hit*(65+(5*sin(t*.77) if rajada else 0))-18*punhos[-k]
                dobra+=-107*hit-21*punhos[-k]
                az-=k*8*hit
            qa=rot(-eleva,0,az)@rot(0,k*29)
            qb=rot(-eleva-dobra,0,az-k*21*(1-punhos[k]) if doll else az-k*7)@rot(0,k*32)
            b=a+qa@(H['ForeArm'+suf]-H['UpperArm'+suf])
            c=b+qb@(H['Wrist'+suf]-H['ForeArm'+suf])
            pivot('UpperArm'+suf,a,qa);pivot('Elbow'+suf,b,qa.slerp(qb,.5))
            pivot('ForeArm'+suf,b,qb);pivot('Wrist'+suf,c,qb)
            for n in ['Hand','Grip']:D[n+suf]=D['Wrist'+suf]
            for dedo in ['Index','Middle','Ring','Little','Thumb']:
                for j in range(1,4):
                    n=dedo+str(j)+suf
                    pai=D[bones[n].parent.name]
                    fecha=(1 if doll or k>0 else .76-.6*panc)
                    ang=([52,121,173] if dedo!='Thumb' else [23,51,80])[j-1]
                    pivot(n,pai@H[n],qb@rot(0,-k*29)@rot(-ang*fecha)@rot(0,k*29))
        flex=(37+7*sin(t*.36))*troca if i<3 else 24*acao+12*panc
        pivot('Capa',D['Chest']@H['Capa'],rot(inc*.81+flex*.57,0,34*troca if i<3 else giro*.58+14*acao))
        pivot('BarraCapa',D['Capa']@H['BarraCapa'],rot(inc*.56+flex+9*sin(.37*t-1)*acao,0,39*troca if i<3 else giro*.33+22*acao))
    else:
        emp,espada=esgrima(t,D,hip,inc,giro,pivot)
    return gravar_pose(t,D,emp if not doll else None,espada if not doll else None)
def gravar_pose(t,D,emp=None,espada=None):
    # Converte as matrizes de deformação em canais locais do esqueleto.
    pontos={'rosto':D['Head'].to_quaternion()}
    for b in bones:
        n=b.name
        pai=D[b.parent.name] if b.parent else M.Identity(4)
        if n not in D:D[n]=pai
        pontos[n]=D[n]@H[n]
        if n=='Weapon_R' and not doll:pontos.update(ponta=emp+espada@fio(1),espada=espada)
        m=R[n].inverted()@pai.inverted()@D[n]@R[n]
        q=m.to_quaternion()
        if n in prev and q.dot(prev[n])<0:q.negate()
        prev[n]=q
        pb=rig.pose.bones[n];pb.rotation_mode='QUATERNION'
        pb.location=m.translation;pb.rotation_quaternion=q
        for prop in ['location','rotation_quaternion']:pb.keyframe_insert(prop,frame=start+t,group=n)
    return pontos
