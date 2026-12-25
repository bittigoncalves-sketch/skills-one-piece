"""G • Onda Final. Prancha, arrebentação, captura, transporte e saída.
23/12/2026: os quadros 72–116 são um LAÇO (44 quadros): tudo ali tem período de 44, 22 ou 14,67, para o jogo repetir o surfe pelo tempo que quiser."""
LACO=(72,116)
W=tau/44
def prancha_de_agua():
    a=Forma()
    # Quilha, borda laminada e bico elevado. A zona das botas é plana.
    pontos=[(1.08,.15,.035),(.91,.29,0),(.58,.35,0),(-.5,.36,0),
            (-.82,.32,.026),(-1.14,.19,.116),(-1.34,.025,.227)]
    for s in (-1,1):
        fita=[Q((s*w,y,z-.036)) for y,w,z in pontos]
        a.tubo(fita,.033,1)
        a.tubo([p+Q((0,0,.031)) for p in fita],.011,4)
        a.tubo([(s*w*.77,y,z+.008) for y,w,z in pontos],.013,3)
    for j in range(2):
        base=[]
        for y,w,z in pontos:
            base.append([a.b.verts.new((s*w,y,z-.068*j)) for s in (-1,1)])
        for u,v in zip(base,base[1:]):
            a.b.faces.new([*u,*v[::-1]]).material_index=0 if j==0 else 1
        if not j: topo=base
    for i in range(1,len(base)):
        for j in (0,1):
            a.b.faces.new([base[i-1][j],base[i][j],topo[i][j],topo[i-1][j]]).material_index=1
    for i in (0,-1):a.b.faces.new([*topo[i],*base[i][::-1]]).material_index=1
    a.aro((0,-.78,.037),.125,.014,3)
    for i in range(8):
        v=arco(.161,i*pi/4)
        a.tubo([Q((0,-.78,.037)),Q((0,-.78,.037))+v],.009,4)
    return a.malha('Prancha • leme de proa')

def crista():
    # Seção de uma onda quebrando. A crista central recua para o capitão
    # enquanto os flancos se adiantam em torno do inimigo.
    a=Forma()
    amostras=55
    curva=[(3.41,.018),(2.57,.18),(1.84,.55),(1.32,1.13),(.82,1.64),(.34,1.85),
            (-.1,1.88),(-.57,1.79),(-.92,1.57),(-1.17,1.26),(-1.34,.91),
            (-1.57,.68),(-1.94,.57),(-2.28,.32),(-2.62,.18),(-3.08,.018)]
    def secao(u,j):
        y,z=curva[j]
        r=abs(u)
        flanco=sin(pi*r)**2
        curl=flanco*(1 if u>0 else .085)
        if u<0:
            z*=1-.33*r**.86
            y+=.38*flanco
        if 3<=j<=5:z+=curl*(j-2)**2*.044
        if 6<=j<=10:
            y-=(.56+.4*sin((j-6)*.94))*curl
            z+=curl*(.53+.38*cos((j-7)*.72))
        if 11<=j<=14:z+=flanco*(.24 if u>0 else .05)
        z=(z+(.044*sin(15*u+j*.68)+.033*cos(27*u-j))*(r if j<14 else .28))*(1-r**4*.91)
        return Q((u*(2.23+.21*cos(j*.47)), y-.48*r**2+.087*sin(8*u+j*.91)*r,max(.01,z)))
    # Camadas de cor acompanham a curvatura, inclusive na vista lateral.
    cores=[9,0,10,10,11,0,10,11,1,2,11,10,0,11,1]
    ult=None
    for j in range(len(curva)):
        fileira=[a.b.verts.new(secao(u,j)) for u in np.linspace(-1,1,amostras)]
        if ult:
            for k in range(amostras-1):
                a.b.faces.new([ult[k],fileira[k],fileira[k+1],ult[k+1]]).material_index=cores[j-1]
        ult=fileira
    # Espuma irregular e linhas que descem da crista.
    rng=random.Random(51)
    for j in (7,9,14):
        pts=[secao(u,j) for u in np.linspace(-.994,.994,79)]
        a.tubo(pts,[.041+.029*(1+sin(10*p.x)) for p in pts],2 if j!=7 else 1)
        for k,p in enumerate(pts):
            if j==7 and abs(p.x)<.43:continue
            r=rng.uniform(.024,.105)
            a.bola(p+Q((0,0,.045)),(r*1.28,r,r*1.12),2 if k%5 else 1)
    for i in range(34):
        u=rng.uniform(-1,1)
        j=rng.choice([0,1,10,11])
        pts=[secao(u+.014*sin(k*3+u),k)+Q((0,-.01,.021)) for k in range(j,j+5)]
        a.tubo(pts,[.002,.018,.027,.013,.002],1 if i%3 else 2,6)
    # Canais de água fina seguem o costado sem cortar a silhueta do alvo.
    for i in range(12):
        u=-.94+i*.056
        pts=[secao(u+.028*sin(j*.54+i),j)+Q((-.025,0,.03)) for j in range(1,14)]
        a.tubo(pts,[.002+.024*sin(t*pi)**2 for t in np.linspace(0,1,13)],2 if i%3==0 else 1,6)
    # A espuma nas pontas abre duas volutas, com o centro livre para o alvo.
    for s in (-1,1):
        for k in range(4 if s>0 else 2):
            def dobra(t):
                u=t*4.42
                return Q((s*(1.22+.18*k+.3*t),-.66-.51*t-.64*(1-cos(u))+(0 if s>0 else .51),
                          (1 if s>0 else .48)*(1.32-k*.18+(.78-.07*k)*sin(u)+.74*t)))
            pts=[dobra(t) for t in np.linspace(0,1,36)]
            a.fita(pts,.12 if k%2==0 else .083,11 if k%2 else 1)
            for p in pts[12::3]:a.bola(p+Q((0,0,.075)),rng.uniform(.032,.086),2)
    return a.malha('Muralha da Onda Final')

def espuma_sol():
    a=Forma()
    rng=random.Random(65)
    for i in range(78):
        x=rng.uniform(-2.08,2.08)
        if abs(x)<.47:continue
        a.bola((x,-1.38+.34*cos(5*x)+rng.uniform(-.35,.29),rng.uniform(1.43,2.11)*(1-.66*(abs(x)/2.1)**3)),rng.uniform(.016,.057),2 if i%4 else 1)
    for s in [-1,1]:
        for j in range(6):
            a.fita([Q((s*(.19+.26*j+.35*t),.68+2.37*t,1.69*(1-t)**2+.11*sin(t*pi*3+j)**2)) for t in np.linspace(0,1,19)],.041,1)
    return a.malha('Leque de espuma')

def percurso(t):
    # A chegada da crista à posição do alvo define o início da paralisia.
    y=float(np.interp(t,[0,12,25,36,54,90,111,123,139,157,171], [0,0,-.34,-1.39,-3.55,-7.87,-10.39,-11.64,-12.31,-12.51,-12.51]))
    h=float(np.interp(t,[0,9,18,31,45,54,72,83,94,105,116,121,132,141,171],[0,0,.56,1.71,1.97,1.84,2,1.86,2,1.86,2,2.21,.72,0,0]))
    x=.23*sin((t-31)*W)*min(1,max(0,(t-21)/10),max(0,(140-t)/17))
    return x,y,h

def onda_final(avanco=0):
    pal.extend([pigmento('Azul do abismo','083c65',volume=.31),
                pigmento('Azul oceânico','008fac',volume=.33),
                pigmento('Turquesa da crista','0dc8cc',volume=.23)])
    onda_g=efeito('G • Onda Final',crista(),8,143)
    ondular_crista(onda_g)
    prancha=efeito('G • Prancha de água',prancha_de_agua(),7,143)
    spray=efeito('G • Espuma levantada',espuma_sol(),12,145)
    del pal[9:]
    # O alvo de madeira é parte do estúdio. Este pivô exportável guarda o
    # trajeto para encaixar um alvo externo sem levar o cenário ao GLB.
    transporte=obj('G • Transporte do alvo')
    for t in (0,6,10,15,19,24,28,35,47,51,55,61,66,*range(72,117,4),120,125,128,135,141,146,150,158,N):
        x,y,h=percurso(t)
        surfe=19<=t<=135
        modo='surfe' if surfe else ('chama' if t==10 else 'pose' if t>=150 else 'guarda')
        if t in (6,141):modo='prepara'
        pirata(t,modo,y,h,k=.88*sin(W*t-.68)+.21*sin(2*W*t))
        fx(cap.raiz,t,(x,y,h+apoio),r=(0,0,radians(-68 if surfe else -28 if t==10 else -51 if t==15 else -27 if t==141 else 0)))
        if t==0:stand(0,z=.21)
        elif t==6:stand(6,'comprime',1,x=.78,y=.45,z=.05)
        elif t==10:stand(t,'chama',x=.69,y=.31,z=.28)
        elif t==141:stand(t,'comprime',-.71,x=.43,y=y+.34,z=.09)
        elif t==146:stand(t,'freia',.89,x=.71,y=y+.62,z=.47)
        elif t>=141:stand(t,'pose',x=.61,y=y+.55,z=.38)
        else:
            comando='alto' if t<28 or 116<t<122 else 'conduz'
            if t in (51,120):comando='comprime'
            if t in (55,125):comando='dispara'
            if t in (61,135):comando='freia'
            giro=.86*sin(t*W-.11)
            stand(t,comando,giro if comando!='dispara' else 0,
                  x=x+.41+.28*giro,y=y+1.67+.27*cos(W*t),z=h+.23+.15*sin(t*W))
    maos(18,False);maos(19,True);maos(N,True)
    for t in range(7,146):
        x,y,h=percurso(t)
        s=max(.001,min(1,(t-6)/13,(144-t)/10))
        # O apoio segue a elevação da prancha em cada quadro, inclusive na quebra.
        fx(cap.raiz,t,(x,y,h+apoio))
        if t<=143:fx(prancha,t,(x,y,h),s)
        if 8<=t<=143:fx(onda_g,t,(x,y,0),(s,s,max(.0001,h/1.91)))
        if t>=12:
            fx(spray,t,(x+.085*sin(2*W*t),y+.12*sin(W*t),.14+.15*sin(2*W*t)),(s,s,max(.0001,h/1.88)))
    # Espuma que se solta da crista e cai nos dois flancos.
    for i,t in enumerate(range(20,125,4)):
        i%=11
        lado=1 if i%2 else -1
        o=reutilizar('Respingos',pingos,t,t+15)
        for j in range(16):
            u=j/15
            x,y,h=percurso(t+j)
            r=.67+.45*sin(i*1.42)**2
            pos=(x+lado*(r+.71*u),y-.57-.73*lado-1.33*u,
                 h*(.78+.22*lado)+u*(2.6+.42*cos(i))-3.25*u*u)
            fx(o,t+j,pos,max(.001,sin(pi*u)),(u*2.45,.41*lado,0))
    # Subida, transporte na frente da prancha e queda após a quebra.
    for t in range(N+1):
        x,y,h=percurso(t)
        px,py,pz,ang=.05,-5.62-avanco,0,0
        if 54<=t<=122:
            k=min(1,(t-54)/9)
            px=.05+k*(x+.15*sin(t*W))
            py=y-2.07
            pz=k*(.56*h/1.91+.09*sin(3*W*t))
            ang=k*(.21+.11*sin(t*W))
        elif t>122:
            k=min(1,(t-122)/24)
            x0,y0,h0=percurso(122)
            px=(.05+x0+.15*sin(122*W))*(1-k)
            py=y0-2.07-2.84*k
            pz=(1-k)*(.56*h0/1.91+.09*sin(122*3*W))+3.7*k*(1-k)+.286*k
            ang=.21+.11*sin(122*W)+k*1.258
        alvo(t,py,pz,math.degrees(ang),px)
        fx(transporte,t,(px,py,pz),r=(ang,0,0))
    choque(54,(.05,-5.62-avanco,1),1.24)
    for t in (28,50,72,94,116,133):
        x,y,h=percurso(t)
        ondas(t,(x,y+.67,.06),1.81)
    for t in (59,81,103):
        x,y,h=percurso(t)
        # Arcos na dianteira acompanham o inimigo capturado.
        o=efeito('G • Correnteza',onda,t,t+20)
        for j in range(0,21,2):
            x,y,h=percurso(t+j)
            s=.13+.61*sin(pi*j/20)
            fx(o,t+j,(x,y-2.08,.69+h*.16),s,(.15,0,.28*j))
    choque(123,(0,-13.78-avanco,1.2),1.73)
    ondas(124,(0,-13-avanco,.06),2.96)
    ondas(146,(0,-16.49-avanco,.06),1.55)

def planos_onda(c,plano,planos):
    plano(0,'A prancha',(-29,10,6.67,-.29,1.33),(-41,9,7.87,-.42,1.89))
    plano(22,'Formação',(-41,11,10.06,-1.48,1.95),(-61,12,10.63,-3.15,2.07))
    plano(47,'Captura',(-51,13,10.46,-3.38,2.18),(-47,10,10.41,-4.92,2.27))
    plano(68,'Surfe',(-77,7,10.72,-5.08,2.51),(-61,10,11.32,-9.69,2.53))
    plano(107,'Quebra',(-50,15,12.54,-10.28,2.61),(-54,14,12.46,-12.1,2.73),(-61,14,11.6,-14.28,1.23))
    plano(144,'Capitão',(-41,11,8.87,-13.98,1.35),(-14,6,6.71,-12.86,1.46))
    gravar_planos(c,planos,[[54,122]])

def ondular_crista(o):
    # Dois deslocamentos em quadratura fazem a ondulação viajar ao longo
    # da superfície. As bolhas e as volutas pertencem à mesma malha.
    base=o.shape_key_add(name='Repouso')
    seno=o.shape_key_add(name='Subida',from_mix=False)
    cosseno=o.shape_key_add(name='Rebentação',from_mix=False)
    for i,v in enumerate(base.data):
        x,y,z=v.co
        margem=suave((abs(x)-.13)/.87)
        forca=suave(z/.83)*(.19+.81*margem)
        fase=3.63*x+3.08*y+.53*z
        for alvo,angulo in [(seno,fase),(cosseno,fase+pi/2)]:
            alvo.data[i].co=v.co+forca*Q((.088*sin(angulo),.26*cos(angulo),.24*sin(angulo)))
    for t in range(N+1):
        # Pesos positivos para compatibilidade com o importador GLTF.
        u=2*W*t+.0024*max(0,t-116)**2
        for chave,w in [(seno,sin(u)),(cosseno,cos(u))]:
            chave.value=(.5+.48*w)*suave((t-7)/12)*suave((144-t)/12)
            chave.keyframe_insert('value',frame=inicio+t)
