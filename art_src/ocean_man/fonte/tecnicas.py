"""Os impactos são amostrados depois das poses. Todas as distâncias estão em metros."""
def retrato():
    pirata(0,'pose')
    stand(0,'pose',x=.67,y=.53,z=.31)
    stand(24,'pose',x=.66,y=.54,z=.39)
    stand(48,'pose',x=.67,y=.53,z=.31)
    pirata(48,'pose')
    maos(0,True)
    alvo(0,-22);alvo(N,-22);maos(N,True)
    camera(0,9,6,6.34,.08,1.48,.17)
    camera(48,32,4,6.27,.08,1.48,.17)
    brota('Ressaca',onda,1,46,(0,0,.12),1.34,giro=3)
    brota('Aura',funil,1,46,(.64,.5,.44),.72,giro=-4)

def rajada():
    h=alt
    contatos.update([10,21,32,47])
    stand(0,'comprime',-1,x=.72,z=h+.29,e=.02)
    stand(2,'comprime',-1,x=.68,y=.3,z=h+.11,e=.73)
    stand(4,'arma',-1,x=.43,y=-.41,z=h+.06)
    alvo(0,-2.16,h)
    maos(5,False);maos(6,True);maos(51,True);maos(52,False)
    for i,t in enumerate([10,21,32,47]):
        s=(-1)**(i+1)
        x=.08-s*.04
        if i:
            stand(t-6,'arma',s,x=.18+.12*s,y=-.65,z=h+.12)
        if i==3:
            stand(t-9,'comprime',1,x=.16,y=-.84,z=h+.01)
            stand(t-4,'arma',1,x=.39,y=-.41,z=h+.23,punho=1.19)
            pirata(t-5,'prepara',z=h,k=-1)
        stand(t,'bate',s,x=x,y=-1.078-.05*i,z=h-.04 if h else .025,punho=1.5 if i==3 else 1,baixo=bool(h and i==3))
        stand(t+2,'bate',s,x=x,y=-1.09-.05*i,z=h+.03,baixo=bool(h and i==3))
        pirata(t,'pose',z=h,k=s*.75)
        alvo(t,-2.16-.05*i-(.09 if i==3 and not h else 0),h)
        if i<3:alvo(t+3,-2.24-.05*i,h,7)
    stand(53,'freia',1,x=.3,y=-.85,z=h+.25)
    stand(58,'chama',-.7,x=.52,y=-.27,z=h+.36)
    stand(64,'',.5,x=.69,y=.31,z=h+.16)
    pirata(54,'chama',z=h,k=-.8)
    alvo(56,-3.27 if not h else -2.78,0 if h else .23,16)
    alvo(N,-3.48 if not h else -2.88,0)
    for t,l in [(10,'e'),(21,'d'),(32,'e'),(47,'d')]:
        p=trilha(t,l)
        ecos(t,l)
    marolas(4,60,(0,-.86,h+.014),1.47,.46,2,2.42)
    ondas(48,(.1,-2.69,.07),1.06)
    marca_alvo(47,N-1,[(47,-2.31 if h else -2.4,h),(56,-2.78 if h else -3.27,0 if h else .23),(N,-2.88 if h else -3.48,0)])
def ancora_fantasma(var,sequencia=None):
    h=alt
    bate=var!='parede'
    fim=54 if bate else 32
    contatos.update([18,56])
    stand(5,'comprime',1,x=.56,y=.42,z=h+.09)
    pirata(4,'prepara',z=h,k=1)
    pirata(9,'chama',z=h)
    pirata(20,'pose',z=h)
    maos(17,False);maos(18,True)
    stand(10,'arma',1,x=.72,y=.19,z=h+.22)
    stand(13,'arma',1,x=.78,y=.46,z=h+.38)
    stand(18,'bate',1,x=.74,y=-.55,z=h+.09,baixo=bool(h))
    stand(22,'bate',1,x=.7,y=-.68,z=h+.055,baixo=bool(h))
    stand(30,'bate',1,x=.72,y=-.58,z=h+.07,baixo=bool(h))
    if bate:
        stand(35,'bate',1,x=.7,y=-.75,z=h+.05,baixo=bool(h))
        stand(42,'traciona',1,x=.74,y=.14,z=h+.31)
        pirata(35,'pose',z=h,k=-.86)
        pirata(44,'pose',z=h,k=.93)
    if sequencia:
        sequencia()
    elif var=='marcado':
        # Soco à esquerda, na diagonal, como no Clique.
        mira=Q((.1,-2.21,h+1.2))
        soco_doll(50,-1,.98,-1.1,h+.13,mira,arma=True)
        for t in (56,59):soco_doll(t,-1,.94,-1.57,h+.06,mira)
        stand(63,'freia',-1,x=.7,y=-.48,z=h+.32)
        stand(70,'',.45,x=.7,y=.29,z=h+.16)
        trilha(56,'e')
    elif bate:
        stand(47,'freia',.67,x=.71,y=.28,z=h+.39)
        stand(55,'chama',-.48,x=.55,y=.09,z=h+.14)
    else:
        stand(36,'freia',1,x=.64,y=.11,z=h+.37)
        stand(44,'',-.52,x=.69,y=.27,z=h+.16)
    alvo(0,-4.43 if bate else -20)
    if bate:
        alvo(29,-4.43,0,7);alvo(34,-4.43)
        alvo(51,-2.21,h,-8);alvo(56,-2.21,h)
        if var=='marcado':
            alvo(63,-2.77,h+.08,13);alvo(N,-2.92,h)
            marca_alvo(1,61,[(1,-4.43,0),(34,-4.43,0),(51,-2.21,h),(56,-2.21,h),(61,-2.7,h)])
        else:alvo(N,-2.21,h)
    else:alvo(N,-20)
    a=efeito('Âncora Fantasma',anc,7,fim)
    global elos_z
    elos_z=[reutilizar('Elos vivos',trecho_cabo,7,fim) for _ in range(7)]
    aura_z=efeito('Z • Fluxo espectral',coroa,8,fim)
    A=ponto(17,'d')
    B=Q((.1,-4.16,1.06 if bate else .085))
    C=Q((.1,-1.94,1.08+h))
    for j in range(7,fim+1):
        mao=ponto(j,'d')
        if j<18:p=mao+Q((.09,-.14,-.16))
        elif j<29:p=A.lerp(B,(j-17)/12)+Q((0,0,.22*sin(pi*(j-17)/12)))
        elif j<=34:p=B
        else:
            k=(j-34)/20
            p=B.lerp(C,k*k*(3-2*k))
        esc=min(1.19,(j-6)*.156,(fim+1-j)*.27)
        # O anel da âncora fica junto ao último elo também durante o giro.
        face=(0,0,-1)
        mira=Q(face).rotation_difference((B-A).normalized())@Quaternion(Z,-1.29+.21*sin(.47*j))
        giro=Euler((.12,.38,-.88)).to_quaternion().slerp(mira,suave((j-12)/7))
        fx(a,j,p,esc,giro.to_euler('XYZ',a.rotation_euler))
        if j>=8:
            agua_z=giro@Quaternion(Z,.36*j)
            fx(aura_z,j,p,esc*(.92+.12*cos(.41*j)),agua_z.to_euler('XYZ',aura_z.rotation_euler))
        arremesso(j,mao,p+giro@Q((0,0,.43*esc)))
    choque(29,B)
    if not bate:ondas(29,B)
def canhoes(destinos=None):
    h=alt
    maos(10,False);maos(11,True);maos(54,True);maos(55,False)
    pirata(5,'prepara',z=h,k=-.76)
    pirata(10,'chama',z=h)
    stand(5,'comprime',-1,x=.71,y=.23,z=h+.05)
    stand(8,'chama',x=.54,y=.45,z=h+.19)
    stand(16,'alto',x=.6,y=.64,z=h+.36)
    contatos.update([22,34,46])
    for j,sinal in [(22,-1),(34,1),(46,0)]:
        stand(j-3,'alto',-.59*sinal,x=.6-.1*sinal,y=.76,z=h+.49)
        stand(j,'dispara',sinal,x=.58+.12*sinal,y=.43,z=h+.27)
        stand(j+4,'alto',.68*sinal,x=.6+.08*sinal,y=.86,z=h+.57)
        pirata(j+1,'pose',z=h,k=-.7)
        pirata(j+5,'pose',z=h,k=.85)
    stand(57,'freia',-.86,x=.6,y=.65,z=h+.28)
    stand(65,'comprime',.38,x=.69,y=.19,z=h+.09)
    stand(72,'',-.3,x=.66,y=.24,z=h+.26)
    pirata(60,'guarda',z=h,k=-.55)
    alvo(0,-4.32)
    for i,(t,x,z) in enumerate([(22,-1.33,1.34),(34,1.31,1.7),(46,.48,2.84)]):
        a=efeito('Canhão '+str(i+1),can,5+i*3,t+8)
        b=efeito('Portal',portal,3+i*3,t+8)
        c=efeito('X • Redemoinho',coroa,3+i*3,t+8)
        luz=efeito('X • Fogo de canhão',faisca,t,t+6)
        p=efeito('Disparo',bala,t,t+11)
        trail=efeito('Esteira',fio,t,t+11)
        D=Q(destinos[i] if destinos else (.1,-4.06-.18*i,1.06))
        for j in range(3+i*3,t+9):
            origem=Q((x,-.38,z+h+flutua(j)))
            v=(D-origem).normalized()
            rot=Q((0,-1,0)).rotation_difference(v).to_euler()
            escala=max(.001,min(1,(j-4-i*3)/8,(t+9-j)/6))
            if j>=5+i*3:fx(a,j,origem-v*(.27*max(0,1-abs(t+2-j)/2)),escala,rot)
            mira=Q(Z).rotation_difference(v)
            centro=origem-v*.29
            fx(b,j,centro,escala*.69,(mira@Quaternion(Z,j*.24)).to_euler('XYZ',b.rotation_euler))
            fx(c,j,centro,escala*1.07,(mira@Quaternion(Z,-j*.29)).to_euler('XYZ',c.rotation_euler))
            if j==t:A=origem+v*.64
        for j in range(7):
            fx(luz,t+j,A+v*.055*j,.012+1.26*sin(pi*(j+1)/7),mira.to_euler())
        choque(t,A,.64)
        for j in range(12):
            pos=A.lerp(D,j/11)+Q((.07*(-1)**i,0,.19))*sin(pi*j/11)
            fx(p,t+j,pos,1,(j*.43,0,0))
            entre(trail,t+j,pos,pos+(A-D).normalized()*min(1.23,.19*j+.09)+Q((0,0,.13*sin(pi*(j-5)/11))))
        choque(t+11,D,.94)
        alvo(t+11,D.y-.26);alvo(t+15,D.y-.44,.04,6)
    alvo(N,-4.86)
    marca_alvo(57,N-1,[(57,-4.68,0),(61,-4.86,0)])
def prisao_das_profundezas(y=-3.02):
    h=alt
    contatos.add(24)
    travas.append((24,28))
    stand(5,'comprime',.8,x=.72,y=.38,z=h+.04)
    stand(10,'alto',x=.42,y=-.16,z=h+.54)
    # Rotação em torno da raiz: o tronco fica horizontal e os punhos apontam para baixo.
    stand(13,'alto',-.41,x=.21,y=-.28,z=h+.83,rx=11)
    stand(17,'mergulho',x=0,y=-.64,z=h+1.09,rx=48)
    stand(24,'mergulho',x=0,y=y+1.65,z=.817,rx=90)
    stand(28,'mergulho',x=0,y=y+1.65,z=.817,rx=90)
    stand(31,'mergulho',x=.09,y=y+1.65,z=1.04,rx=76)
    stand(35,'comprime',-.48,x=.31,y=-.62,z=h+.45,rx=18)
    stand(40,'freia',1,x=.64,y=.07,z=h+.52)
    stand(46,'chama',-.48,x=.66,y=.26,z=h+.16)
    for j,sinal in [(56,-1),(70,1)]:
        stand(j+2,'conduz',.53*sinal,x=.6+.1*sinal,y=.09,z=h+.14)
        stand(j+8,'',-.49*sinal,x=.67,y=.32,z=h+.33)
    stand(89,'chama',-.36,x=.64,y=.33,z=h+.29)
    stand(95,'',.34,x=.6,y=.21,z=h+.16)
    pirata(24,'prepara',z=h,k=-.68)
    stand(54,x=.65,y=.26,z=h+.2)
    pirata(19,'chama',z=h)
    pirata(32,'guarda',z=h)
    alvo(0,y-.59,x=.68);alvo(7,y-.59,x=.68);alvo(19,y)
    marca_alvo(1,28,[(1,y-.59,0),(7,y-.59,0),(19,y,0)])
    brota('Aviso • rosa',selo,2,92,(0,y,.031),1.38,giro=-.58)
    for l in 'ed':
        p=ponto(24,l)
        print('Contato C',l,list(p),flush=True)
        choque(24,p,.71)
    ondas(24,(0,y,.05),1.45)
    marolas(24,53,(0,y,.07),1.21,.46,3,2.44)
    tromba=efeito('C • Tromba de água',jato,29,92)
    for j in range(29,93):
        k=suave((j-29)/13)*suave((92-j)/10)
        fx(tromba,j,(0,y,.04),(.94,.94,.001+k*(.96+.11*sin(.26*j))),(0,0,-.19*j))
    for i in range(3):
        o=efeito('Grilhão azul',prisao,31,91)
        for t in range(31,92):
            s=max(.001,suave((t-31-i)/11)*suave((91-t)/11))
            r=.83+.083*sin(t*.39+i)
            fx(o,t,(0,y,.05),(r,r,s*(1.17+.11*sin(t*.39+i))),(0,0,i*tau/3+t*.049+.16*sin(.19*t)))
    coluna_c=efeito('Coluna',cortina,32,89)
    for t in range(32,90):
        h=suave((t-32)/13)*suave((89-t)/12)
        r=.68+.052*cos(.44*t)
        fx(coluna_c,t,(0,y,.04),(r,r,max(.001,h*(.96+.1*cos(.44*t)))),(0,0,.088*t))
    for t in [42,56,70]:
        alvo(t,y,.41);alvo(t+4,y-.21,.63,7);alvo(t+9,y,.42)
        choque(t,(0,y,1.14),.69)
        ondas(t,(0,y,.05),1.12)
    alvo(86,y,.31);alvo(92,y);alvo(N,y)
def dominio(y=-6.3,R=2.4):
    # 23/12/2026, pedido do dono: vórtice 2,4x maior (raio ~6,1 m) e mais longe, para o capitão ficar na borda.
    pirata(9,'chama')
    pirata(17,'pose')
    pirata(83,'pose',k=1)
    pirata(111,'pose',k=-1)
    maos(13,False);maos(14,True)
    contatos.add(108)
    travas.append((108,112))
    stand(6,'comprime',-1,x=.74,y=.38,z=.08)
    stand(12,'chama',x=.63,y=.52,z=.34)
    stand(25,'alto',x=.62,y=.38,z=.34)
    for t,sinal in [(33,1),(44,-1),(55,1)]:
        stand(t,'alto',sinal*.92,x=.62+.17*sinal,y=.57,z=.38+.14*sinal)
        pirata(t,'pose',k=-.61*sinal)
    stand(63,'alto',x=.63,y=.48,z=.48)
    stand(68,'comprime',1,x=.58,y=.22,z=.07)
    stand(73,'voo',x=.6,y=.41,z=1.58,e=.01)
    stand(76,'arma',1,x=0,y=y,z=3.34,e=.01)
    stand(88,'arma',1,x=.05,y=y+.32,z=2.14,e=1.19,punho=1.93)
    stand(93,'comprime',.75,x=.24,y=y+.21,z=2.03,e=1.21,punho=2.14)
    stand(97,'arma',1,x=.06,y=y+.38,z=2.5,e=1.2,punho=2.4)
    stand(103,'bate',1,x=.13,y=y+1.03,z=2.18,rx=45,e=1.24,punho=3)
    stand(108,'bate',1,x=.05,y=y+1.91,z=1.695,rx=90,e=1.21,punho=3.4)
    stand(112,'bate',1,x=.06,y=y+1.91,z=1.695,rx=90,e=1.21,punho=3.4)
    stand(116,'bate',1,x=.24,y=y+1.67,z=1.98,rx=71,e=.89,punho=2.17)
    stand(121,'comprime',-.32,x=.1,y=y+.84,z=2.24,e=.001)
    stand(123,'voo',z=.67,e=.001)
    stand(130,'freia',1,x=.67,y=.35,z=.43)
    stand(136,'',-.45,x=.62,y=.21,z=.13)
    pirata(122,'chama',k=-.33)
    for t,v in [(0,0),(12,0),(35,tau*2),(69,tau*3),(N,tau*3)]:
        fx(timao_obj,t,r=(0,v,0))
    brota('Zona de perigo',selo,4,114,(0,y,.044),2.44*R,giro=-1)
    alvo(0,y-1.31,x=.9);alvo(23,y-1.31,x=.9)
    marca_alvo(1,49,[(1,y-1.31,0),(23,y-1.31,0),(46,y-.4,.08)])
    for t in range(24,107,2):
        r=.3+2.9*math.exp(-(t-24)*.063)
        v=(t-24)*.102+.57
        alvo(t,y-r*cos(v),.12+.13*sin(2*v),9*sin(v),r*sin(v))
    alvo(108,y);alvo(122,y-2.9,1.2,54);alvo(137,y-3.68,.28,85);alvo(N,y-3.73,.282,89)
    for i in range(3):
        b=efeito('Vórtice',funil,25,111)
        for t in range(25,112):
            e=max(.001,suave((t-25)/15)*(1-.4*suave((t-87)/17))*suave((111-t)/8))
            r=2.44*R*e*(1+.046*sin(.21*t+i*2))
            fx(b,t,(0,y,.06),(r,r,e*(1.56-i*.57)*1.7*(1+.19*sin(t*.23+i*2))),
               (0,0,i*2+t*(.122+i*.023)+.00083*(t-25)**2))
        b=brota('Grilhões',grilhao,32,107,(0,y,.27+i*.45),.94*R*.8,i*tau/3,11)
        a=obj('Âncora orbital',anc,b)
        a.location=(1.8,0,0)
        a.rotation_euler=(.47,.33,0)
        a.scale=(.79,)*3
    marolas(25,111,(0,y,.065),2.45*R,1.6,5,6.4)
    marolas(108,132,(0,y,.065),3.04*R*.85,1.2,4,-1.7)
    for t in (38,63,84,101):
        brota('V • Raio',raios,t,t+8,(0,y,.11),1.76*R*.8,ang=t*.5,giro=.29)
    for t in [40,60,80]:choque(t,(0,y,1),.91)
    p=ponto(108,"d",(0,0,-.11))
    print('Contato V',list(p),flush=True)
    choque(108,p,2.36)
    ondas(108,(0,y,.08),3.71*1.8)
    brota('Ruptura',cortina,108,121,(0,y,.14),1.54*1.6,giro=1)
def passagem():
    h=alt
    d=.69 if h else 0
    pirata(7,'chama',z=h)
    stand(4,'freia',-1,x=.76,y=.42,z=h+.32)
    stand(8,'comprime',.76,x=.47,y=.23,z=h+.08)
    pirata(9,'prepara',.078,h,k=-1)
    stand(13,'voo',x=.41,y=.41,z=h+.37,e=.86)
    stand(21,'voo',x=.67,y=-1.5,z=h+.45+.52*d,e=.95)
    stand(29,'voo',x=.51,y=-3.58,z=h+.31+d,e=.87)
    vagas_do_avanco(h,d)
    stand(34,'voo',x=.36,y=-4.22,z=h+d+.19,e=.73)
    stand(38,'freia',1,x=.72,y=-4.46,z=h+d+.49)
    stand(43,'comprime',-.58,x=.59,y=-4.02,z=h+d+.15)
    stand(49,'pose',.44,x=.73,y=-3.94,z=h+d+.39)
    stand(N,'pose',x=.67,y=-4.04,z=h+d+.33)
    pirata(12,'corre',-.39,h+.09,ar=True)
    pirata(27,'corre',-4.1,h+d+.14,ar=True)
    pirata(31,'prepara',-4.5,h+d+.05,k=1)
    pirata(36,'pose',-4.55,h+d,k=-1)
    pirata(43,'pose',-4.55,h+d,k=.72)
    pirata(N,'pose',-4.55,h+d)
    maos(10,False);maos(11,True);maos(N,True)
    alvo(0,-2.49,h);alvo(19,-2.49,h)
    alvo(25,-2.76,h+.046,11,.37);alvo(N,-2.79,h,0,-.78)
    marca_alvo(1,26,[(1,-2.49,h),(19,-2.49,h),(26,-2.76,h)])
    choque(19,(.1,-2.5,h+1.09),.93)
    for i in range(2):
        b=efeito('Envoltório',funil,7,37)
        for t,y,z,s in [(7,0,0,.04),(13,-.52,0,.78),(26,-4,d,.84),(32,-4.49,d,.68),(37,-4.55,d,.01)]:
            fx(b,t,(0,y-.48,h+1+z),(s,s,2*s),(-pi/2,t*.28+i*pi,0))
    for j in range(9):
        a=efeito('Esteira',onda,11+j*2,25+j*2)
        for t,r in [(0,.17),(5,.66),(14,.005)]:
            fx(a,11+j*2+t,(0,-.54*j,h+d*j/8+(.77 if h else .077)),(r,r,.57*r),((pi/2 if h else 0),0,j+.12*t))
