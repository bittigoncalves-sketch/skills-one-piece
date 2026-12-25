"""Animação corporal. A base gira com o tronco nas acrobacias e a passada usa apoio em espaço mundial."""
def movimento(t):
    nome=acao
    f=t/N
    fase=tau*f
    seno=sin(fase)
    def w(a,b,c,d):return janela(f,a,b,c,d)
    def at(a,b):return e(f,a,b)
    base=w(0,.28,.66,1)
    run=nome in andar
    nat=nome in agua
    esc=nome in parede
    lado=-1 if nome.endswith('_l') else 1
    giro=0
    incl=0
    lateral=0
    torce=-7
    frente=7
    caimento=.054
    onda=0
    nuca=0
    guarda=.86
    raiz=O.copy()
    ap=0
    deita=0
    acerto=0
    aberto=0
    pulso=lambda j:w((j-5)/N,j/N,(j+1)/N,(j+7)/N)
    if nome=='idle':
        frente=2+1.4*seno;torce=5*cos(fase);caimento=.04+.012*seno;guarda=0;aberto=1
    if run:
        av={'walk':1.31,'run':2.25,'sprint':2.85,'backpedal':-.96,'crouch_walk':.93,'carry':1.04}.get(nome,0)
        passo=V((lado*1.03 if 'strafe' in nome else 0,-av,0))
        raiz=passo*f
        ritmo=1 if nome=='sprint' else .67 if nome=='run' else .14
        torce=-(9+12*ritmo)*cos(fase)
        frente=5+28*ritmo
        caimento=.072+.038*ritmo+(.021+.03*ritmo)*cos(fase*2-.65)
        if nome=='crouch_walk':caimento+=.238;frente=33
        onda=9+ritmo*33
        guarda=.27+.52*ritmo
    if nome=='turn':giro=180*at(.13,.91);torce=25*base;caimento+=.064*base
    if nome=='crouch':caimento+=.27*at(.08,.84);frente+=27*at(.1,.8)
    if nome=='jump':
        ap=at(.24,.83);raiz=V((0,-.63*ap,1.24*(1-(1-u(f,.29,1))**2)))
        caimento+=.18*w(0,.23,.27,.48);frente+=18*base;onda=24*ap
    if nome=='fall':
        ap=1;raiz=V((0,-.68*f,1.24-.99*f*f));frente=7+13*seno;torce=-7+18*seno;onda=24+2*f+33*sin(f*pi)
    if nome=='land':
        ap=1-at(0,.22);raiz=V((0,-.16*at(0,.23),.25*ap));frente+=35*w(.05,.34,.4,1)
        caimento+=.315*w(.05,.33,.39,.97);onda=26*(1-at(.15,.77))
    if nome in ('slide','roll'):
        raiz=-Y*(3.25*at(.05,.91));onda=31*base;caimento+=.385*base
        if nome=='slide':frente=-24*base;lateral=8*base;torce=-25*base;onda=72*base
        else:incl=360*at(.11,.86);frente=44*base;nuca=46*base;caimento-=.1*base
    if nome.startswith('dodge'):
        raiz=V((lado*1.34*at(.13,.76),.23*base,.08*base))
        lateral=lado*27*base;torce=-lado*21*base;caimento+=.105*base
    if nome in ('kick','kick_air','sweep','uppercut','combo'):
        h=hits[-1]
        acerto=pulso(h);pre=w((h-10)/N,(h-5)/N,(h-4)/N,h/N)
        raiz.y=-(.89 if nome=='combo' else .44)*at(.08,h/N)
        caimento+=.125*pre
        torce=32*pre-41*acerto
        frente+=14*pre-23*acerto
        if nome=='sweep':caimento+=.375*base;frente+=16*base;lateral=-24*base
        if nome=='kick_air':raiz.z=.89*4*f*(1-f);ap=base;onda=33*base
        if nome=='uppercut':frente=26*pre-9*acerto;caimento+=.14*pre;raiz.z=.105*acerto
        if nome=='combo':
            raiz.y=-.53*at(.02,.22)-.11*at(.32,.43)-.25*at(.57,.71)
            torce+=-32*pulso(9)+38*pulso(18)
    if nome in ('guard','block','parry'):
        guarda=1;acerto=1 if nome=='guard' else pulso(hits[0])
        caimento+=.046*acerto+.01*sin(fase);frente+=10*acerto
        if nome=='block':raiz.y=.27*at(.34,.59);frente-=15*acerto
        if nome=='parry':torce=-43*acerto;lateral=-19*acerto
    if nome in ('hit_light','hit_heavy','stun'):
        peso=1 if nome=='hit_heavy' else .48
        acerto=w(.1,.27,.32,.97)*peso
        frente=-34*acerto;torce=39*acerto;nuca=-28*acerto
        raiz.y=peso*.64*at(.15,.68);onda=27*acerto;guarda-=.66*acerto
        if nome=='stun':
            acerto=0;frente=22+6*seno;nuca=17+13*cos(fase);lateral=11*seno;guarda=.09;caimento=.134+.036*seno;raiz=O.copy();torce=9*seno;onda=0
    if nome in ('knockdown','get_up','ko'):
        levantar=nome=='get_up'
        deita=1-at(.15,.84) if levantar else at(.2,.75)
        incl=-90*deita
        frente=4*(1-deita)+(44*w(.12,.38,.57,.91) if levantar else -6*sin(pi*deita))
        torce=-7*(1-deita);guarda=.83*(1-deita);aberto=deita
        caimento=.064+.58*deita+.29*sin(pi*deita)
        onda=-8*deita
        if levantar:raiz.y=-.5*at(.4,.87)
        else:raiz=V((0,1.24*deita,.24*sin(pi*deita)))
    if nome in ('soru','geppo','dash_air','wall_run','vault'):
        if nome=='soru':
            raiz.y=-5.8*at(.31,.48);ap=w(.25,.36,.45,.58);caimento+=.21*w(0,.25,.29,.48)+.16*w(.42,.5,.56,.93)
            frente=9+47*w(0,.28,.51,.84);onda=52*base
        if nome=='geppo':
            ap=1;raiz=V((0,-1.23*f,.71+1.23*at(.28,.82)-.2*sin(pi*f)))
            frente=17+12*base;onda=33*base
        if nome=='dash_air':
            ap=1;raiz=V((0,-3.1*at(.16,.78),1.16+.29*base));frente=15+39*base;onda=54*base
        if nome=='wall_run':
            ap=1;raiz=V((0,-4.18*f,.35+.83*sin(pi*f)));lateral=-49*base;frente=30;onda=38
        if nome=='vault':
            ap=base;raiz=V((0,-2.45*f,1.05*4*f*(1-f)));lateral=-39*base;frente=17+42*base;onda=33*base
    if nat:
        guarda=0;aberto=1;frente=0;torce=0
        if nome=='swim_idle':incl=13;raiz.z=.28+.056*seno;onda=13;frente=2+3*seno;torce=5*seno;nuca=-5-4*seno
        if nome=='swim':incl=81;raiz=V((0,-1.68*f,.64+.045*sin(2*fase)));nuca=-33;torce=24*seno;onda=6
        if nome=='dive':incl=15+101*at(.1,.74);raiz=V((0,-2.15*at(.12,1),.53+.57*base));nuca=-17*base;onda=11*base;frente=14*base;torce=7*seno
    if esc:
        guarda=.1;aberto=1;torce=0;frente=6
        if nome=='climb':raiz.z=.35+.66*f;torce=8*seno
        elif nome=='hang':raiz.z=.94+.023*seno;frente=-7;caimento=.12
        else:raiz=V((0,-.89*at(.46,.94),.94+1.49*at(.05,.83)));frente=4+43*base;caimento+=.22*base
    if nome in ('pick_up','interact','salute','carry'):
        aberto=1
        if nome=='pick_up':caimento+=.46*base;frente+=46*base
        if nome=='interact':frente+=18*base;torce=-25*base
        if nome=='salute':guarda=0;frente=-3.1*base;torce=2.7*seno
    q0=rot(incl,lateral,giro)
    # Rotação da bacia e do tórax em oposição, sem esticar o fêmur.
    bacia=q0@rot(0,0,torce*(-.5 if run else .46))
    centro=raiz+Z*(H['Torso'].z-caimento)
    D={'Raiz':M.Translation(raiz)}
    def pivot(n,p,q):
        D[n]=M.Translation(p)@q.to_matrix().to_4x4()@M.Translation(-H[n])
    pernas=[]
    for k,suf in lados:
        delay=0 if k>0 else .5
        p=(f+delay)%1
        a=(H['Thigh'+suf]-H['Torso'])
        b=H['Shin'+suf]-H['Thigh'+suf];c=H['Foot'+suf]-H['Shin'+suf]
        pe=raiz+V((k*.157,k*.14,H['Foot'+suf].z))
        ponta=0
        if run:
            apoio=.6-.29*ritmo
            v=u(p,apoio,1)
            pe=raiz+V((k*(.24 if 'strafe' in nome else .143),0,H['Foot'+suf].z))
            pe+=passo*(apoio*.5-p+e(p,apoio,1))
            pe.z+=(.096+ritmo*.235)*sin(pi*v)**2
            ponta=(16+25*ritmo)*sin(pi*v)**2
        if nome=='turn':
            pe=raiz+rot(0,0,180*at(.06+.35*delay,.64+.51*delay))@V((.16*k,0,.092))
            pe.z+=.135*w(.06+.35*delay,.34+.35*delay,.36+.35*delay,.64+.35*delay)
        if nome=='slide':
            pe.y+=(-.75 if k==1 else -.14)*base
            ponta=-26*base if k==1 else 0
            pe.z+=.052*base
        if nome=='roll' or deita>0 or nat:
            flex=base if nome=='roll' else .6*sin(pi*deita) if deita else 0
            perna=V((.15*k,.14*flex,-.845+.57*flex))
            if nat:
                perna.y=.105*k*seno;perna.z+=.12+.14*k*cos(fase) if nome=='swim_idle' else .072
            pe=centro+q0@perna
            ponta=53 if nat else 30*flex
        if ap:
            joelho=.5+.5*k*(cos(4*fase) if nome=='wall_run' else cos(fase) if nome=='geppo' else 1)
            pp=V((k*.16,.46-.64*joelho,-.68+.28*joelho))
            if nome=='geppo' and k<0:pp.z-=.29*w(.17,.27,.3,.49)
            if nome=='vault':pp.z+=.19*base
            if nome=='wall_run':
                # O pé de apoio acompanha o muro enquanto a outra perna recolhe.
                apoio=.5+.5*k*cos(2*fase)
                pp.z=-.41-.37*apoio
                pp.y=.23*k*sin(2*fase)
                pp.x=.08*k+.069*apoio
            pe=pe.lerp(centro+q0@pp,ap);ponta=31*ap
        if nome.startswith('dodge'):
            pe.x+=lado*k*.16*base;pe.z+=.07*base
        if nome in ('kick','kick_air','sweep','combo') and k==1:
            alto=nome!='sweep'
            preparo=w((hits[-1]-10)/N,(hits[-1]-5)/N,(hits[-1]+2)/N,(hits[-1]+10)/N)
            pp=V((.11,-.16,-.29)) if alto else V((.29,-.16,-.32))
            chute=V((.13,-.81,.218)) if alto else V((.13,-.81,-.17))
            if nome=='combo':chute=V((.13,-.38,-.126))
            if nome=='sweep':chute=rot(0,0,103*(f-.48))@chute
            pe=pe.lerp(centro+pp.lerp(chute,acerto),preparo)
            ponta=-38*acerto if alto else 12*acerto
        if esc:
            v=.5+.5*k*cos(fase)
            apoio=V((k*.156,-.265,-.53+.24*v))
            if nome=='hang':apoio=V((.14*k,.12+.09*seno,-.75))
            pe=pe.lerp(centro+apoio,1-at(.66,.93) if nome=='mantle' else 1)
        if nome not in ('roll','knockdown','get_up','ko') and not nat:
            pe.z=max(pe.z,.092+.054*min(1,abs(ponta)/30))
            dif=centro+bacia@a-pe
            if not ap and not esc and not (k>0 and nome in ('kick','sweep','combo')):
                centro.z=min(centro.z,pe.z+sqrt(max(.01,(b.length+c.length-.001)**2-dif.x**2-dif.y**2))-(bacia@a).z)
        pernas.append((k,suf,a,b,c,pe,ponta))
    pivot('Torso',centro,bacia)
    for n,v in [('SpineLower',.37),('SpineMid',.69),('Chest',1),('Neck',.79),('NeckUpper',.56),('Head',.31)]:
        pivot(n,D[bones[n].parent.name]@H[n],q0@rot(frente*v+(nuca if n=='Head' else 0),0,torce*v))
    for k,suf,a,b,c,pe,ponta in pernas:
        h=centro+bacia@a
        j,pe=ik(h,pe,q0@V((.25*k,-1,.08)),b.length,c.length)
        qa=q0@b.rotation_difference(q0.inverted()@(j-h))
        qb=q0@c.rotation_difference(q0.inverted()@(pe-j))
        pivot('Thigh'+suf,h,qa);pivot('Knee'+suf,j,qa.slerp(qb,.5));pivot('Shin'+suf,j,qb)
        plano=q0 if (nat or esc or ap or nome=='roll' or deita) else rot(0,0,giro)
        pivot('Foot'+suf,pe,plano@rot(ponta,0,8*k))
    for k,suf in lados:
        n='Clavicle'+suf
        pivot(n,D['Chest']@H[n],q0@rot(frente,0,torce))
        a=D[n]@H['UpperArm'+suf]
        eleva=6+24*guarda;dobra=14+92*guarda;az=14*k
        if run:
            eleva=12-k*(24+46*ritmo)*cos(fase)
            dobra=21+56*ritmo
            az=10*k
        if nome=='idle':eleva+=k*4*seno
        if nome in ('jump','dash_air','soru','geppo','vault','wall_run','fall','land'):
            troca=cos(fase*2) if nome=='wall_run' else cos(fase) if nome=='geppo' else 1
            eleva+=k*ap*troca*63;dobra-=ap*36
            if nome in ('fall','vault'):
                abrir=base if nome=='fall' else 1
                az+=k*55*abrir;eleva+=(12-eleva)*abrir;dobra+=(22-dobra)*abrir
            if nome=='vault' and k==1:eleva=11;az=0
        if nome in ('roll','slide'):eleva+=base*(53 if nome=='roll' else k*49)
        if nome in ('kick','kick_air','sweep'):eleva+=k*acerto*55;dobra-=32*acerto
        if nome=='uppercut' and k==1:eleva+=54*acerto-54*pre;dobra-=60*acerto;az-=19*acerto
        if nome=='combo':
            golpe=pulso(9 if k==1 else 18)
            eleva+=65*golpe;dobra-=91*golpe;az-=21*k*golpe
        if nome in ('guard','block','parry'):
            eleva+=17*acerto;dobra+=9*acerto;az-=k*35*acerto
            if nome=='parry' and k==-1:az+=66*acerto;dobra-=73*acerto
        if nome in ('hit_light','hit_heavy'):eleva-=69*acerto;az+=k*22*acerto
        if deita:eleva+=19*deita;az+=k*19*deita
        if nome=='swim_idle':eleva=40+18*k*seno;dobra=29;az=k*64
        if nome=='swim':
            eleva=176-360*f+180*(k<0);dobra=12+38*max(0,-k*seno);az=k*(18+20*max(0,k*seno))
        if nome=='dive':eleva=168*at(.03,.47);dobra=8;az=8*k
        if esc:
            v=.5-.5*k*cos(fase)
            eleva=115+40*v if nome=='climb' else 151
            dobra=19+21*(1-v) if nome=='climb' else 8
            if nome=='mantle':eleva-=133*at(.08,.7);dobra+=36*base
            az=0
        if nome in ('interact','pick_up','carry'):
            v=base if nome!='carry' else 1
            eleva+=(6 if nome=='pick_up' else 49 if nome=='interact' else 18)*v
            dobra-=v*(70 if nome=='interact' else 42 if nome=='pick_up' else -5)
            az=6*k
        if nome=='salute' and k==1:eleva+=73*base;dobra+=110*base;az+=43*base
        qa=q0@rot(-eleva,0,az)@rot(0,k*29)
        qb=q0@rot(-eleva-dobra,0,az-18*k)@rot(0,k*32)
        b=a+qa@(H['ForeArm'+suf]-H['UpperArm'+suf])
        c=b+qb@(H['Wrist'+suf]-H['ForeArm'+suf])
        # Ajusta os punhos aos pontos de apoio sem esticar os ossos.
        fixar=0
        polo=V((k*.82,.28,-1))
        if nome=='combo':
            fixar=pulso(9 if k==1 else 18)
            destino=V((k*.093,-1.011,1.291))
        if nome in ('hang','mantle','climb'):
            fixar=1 if nome!='mantle' else 1-at(.29,.71)
            topo=2.49 if nome=='hang' else 2.40
            if nome=='climb':
                # A pegada permanece no degrau até a troca de apoio.
                passo=(f+delay)%1
                topo=2.17+.66*(f-passo+e(passo,.49,1))
            destino=V((k*.188,-.268,topo))
            polo=V((k*.51,.9,-.42))
        if nome in ('carry','pick_up','interact'):
            fixar=1 if nome=='carry' else at(.12,.47) if nome=='pick_up' else base
            destino=raiz+V((k*.196,-.388,1.036))
            if nome=='pick_up':destino.z-=.734*base
            if nome=='interact':destino=V((k*.165,-.403,1.045))
        if nome=='salute' and k==1:
            fixar=base;destino=V((.202,-.191,1.555));polo=V((1,0,-.3))
        if fixar>0:
            ante=H['ForeArm'+suf]-H['UpperArm'+suf]
            mao_local=H['Wrist'+suf]-H['ForeArm'+suf]
            b,c=ik(a,c.lerp(destino,fixar),polo,ante.length,mao_local.length)
            qa=(qa@ante).rotation_difference(b-a)@qa
            qb=(qb@mao_local).rotation_difference(c-b)@qb
        pivot('UpperArm'+suf,a,qa);pivot('Elbow'+suf,b,qa.slerp(qb,.5))
        pivot('ForeArm'+suf,b,qb);pivot('Wrist'+suf,c,qb)
        D['Hand'+suf]=D['Wrist'+suf]
        for dedo in ['Index','Middle','Ring','Little','Thumb']:
            for j in range(1,4):
                n=dedo+str(j)+suf
                ang=([52,121,173] if dedo!='Thumb' else [23,51,80])[j-1]*(1-.92*aberto)
                pivot(n,D[bones[n].parent.name]@H[n],qb@rot(0,-k*29)@rot(-ang)@rot(0,k*29))
    pivot('Capa',D['Chest']@H['Capa'],q0@rot(frente*.79+onda*.51+3*seno*(1-deita),0,torce*.59))
    pivot('BarraCapa',D['Capa']@H['BarraCapa'],q0@rot(frente*.65+onda+6*sin(fase-.7)*(1-deita),0,torce*.4))
    # Contato com o solo para a capa e os ombros na queda e no rolamento.
    if not nat and not esc:
        for osso in bones:
            if osso.name not in D:D[osso.name]=D[osso.parent.name]
        piso=min(float(np.min(v@np.array(D[n][2]))) for n,v in volumes.items() if n!='Capa')
        pano=volumes['Capa']
        piso=min(piso,float(np.min((pano@np.array(D['Capa'][2]))*(1-peso_barra)+(pano@np.array(D['BarraCapa'][2]))*peso_barra)))
        if piso<.003 or deita>.97:
            trans=M.Translation(Z*(.003-piso))
            D={n:trans@m if n!='Raiz' else m for n,m in D.items()}
    if nome=='soru' and t in (8,9,12,13):
        tronco=rig.pose.bones['Torso']
        tronco.scale=(.0001 if t in (9,12) else 1,)*3
        tronco.keyframe_insert('scale',frame=start+t,group='Torso')
    return gravar_pose(t,D)
