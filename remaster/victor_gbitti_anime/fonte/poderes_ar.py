"""Técnicas dirigidas pela mão, pé ou boca, sem ponto de lançamento predefinido."""
def ponto(i,n,b='centro'):
    return poses[i][BASE+max(0,min(1499,n))][b]
def efeito(nome,g,a,b,fn):
    return fx(nome,g,BASE+a,BASE+b,lambda t:fn(t-BASE))
def particula(tipo,n,p,v,esc=.61,vida=14):
    emitir(tipo,BASE+n,p,v,esc,vida)
def alvo_ar(n):
    if 1321<=n<=1379:
        return ponto(0,n).lerp(ponto(1,n),.5)+Z*(.23*sin(.33*n))
    return ponto(1,n)
# Alterar a cadência e os ângulos. O tiro pensa no instante de chegada.
for j,n in enumerate(salvas):
    a=ponto(0,n,'L' if j%2 else 'R')
    h=n+max(4,min(16,round((a-alvo_ar(n)).length*1.25)))
    b=alvo_ar(h)+P(0,.13*sin(j),.12*cos(j))
    if 865<n<918 and j%2:b+=P(0,.95,-.47)
    curvatura=P(0,.57*sin(j*2.08),min(1.3,.085*(b-a).length)*(-1)**j)
    g=G().ball(O,(.132,.063,.063),gelo,8)
    for k in range(3):
        pts=[P(-v,.059*cos(7*v+k*2.09),.059*sin(7*v+k*2.09)) for v in np.linspace(0,1,11)]
        g.tube(pts,[.024*(1-r/11) for r in range(11)],turq if k else '2d61ff+2',5)
    def disparo(t):
        v=u(t,n,h)
        p=a.lerp(b,v)+curvatura*sin(pi*v)
        q=X.rotation_difference(b-a+curvatura*(pi*cos(pi*v)))
        return p,q,(min(1.74,.16+(b-a).length*.154),1,1)
    efeito('X • Mana em movimento',g,n,h,disparo)
    particula('X',n,a,(b-a).normalized()*.67,.34,8)
    particula('X',h,b,(b-a).normalized()*.67+Z*.46,.78)
    choque(BASE+h,b,turq,.93)
for j,n in enumerate(cortes_ar):
    a=ponto(0,n,'R')
    d=direcao(0,n)
    b=ponto(1,n+6)
    q=X.rotation_difference(d)
    def fio(t):
        return ponto(0,t,'R'),X.rotation_difference(direcao(0,t))@rot(20*(-1)**j,-41+165*e(t,n-7,n+4),-15),janela(t,n-15,n-7,n+3,n+13)
    efeito('Z • Lâmina em voo',lamina,n-15,n+13,fio)
    def meia_lua(t):
        v=u(t,n,n+13)
        return a.lerp(b,v)+d*(v-.77)*.62,q@rot(37*(-1)**j+43*v,-33+66*v),janela(t,n,n+3,n+9,n+13)*(.84+.23*sin(pi*v))
    efeito('Z • Foice rubra',crescente,n,n+13,meia_lua)
    for f in range(n,n+12,2):
        particula('Z',f,meia_lua(f)[0],d*.42+Z*(.92*sin(f)),.73)
# Pontos de mira presos ao alvo e inversão da altura e do lado.
for a,b in [(184,213),(1009,1069)]:
    g=G().arc(O,.39,.014,vermelho,rot(90),.41,4.74,n=28)
    for j in range(4):g.line(rot(0,j*90)@Z*.21,rot(0,j*90)@Z*.47,.012,vermelho,4)
    efeito('TAB • Perseguição',g,a,b,lambda n:(ponto(0,n)-Y*.36,rot(0,n*5),janela(n,a,a+6,b-4,b)))
    for f in range(a,b,7):particula('T',f,ponto(0,f),Z*.44,.27)
for i in range(2):
    p=ponto(i,515)
    for k in range(2):
        efeito('F • Espelho',selo(.96-.24*k,['be72ff+2',turq][i]),500,530,lambda n:(p,rot(72*k,0,6*n*(-1)**k),janela(n,500,512,517,530)))
    for t in range(501,525,2):particula('F',t,p,Z*(.34+.98*sin(.79*t)),.92)
    choque(BASE+516,p,gelo,2.45)
# Bolhas de combustão em expansão. Cada pacote se desprende da boca e perde velocidade.
for u0,u1 in sopros:
    for n in range(u0,u1,2):
        a=ponto(1,n,'boca')
        b=alvo_ar(n+7) if 1314<n<1352 else ponto(0,n-3)
        d=unit(b-a)
        if n<1300:b+=d*.91
        g=G()
        for k in range(13):
            ang=2.4*k
            off=P(0,cos(ang),sin(ang))*(.023+.032*k)
            l=neve.uniform(.45,1.52)
            g.tube([-X*l,off*.73-X*.51,off+X*.06,off*1.16+Z*.139+X*.36,off+Z*.22+X*.61],
                [.001,.11,.127,.061,.002],['ffe27c+2.4','ff8b0b+1.6','ff3806+1'][min(2,k//4)],5)
        def fogo(t):
            k=u(t,n,n+15)
            p=a.lerp(b,1-(1-k)**1.53)+Z*(k**3*.59)
            r=(.17+1.23*k)*janela(k,0,.11,.69,1)
            return p,X.rotation_difference(d)@rot(n*17+t*9),(r*1.68,r,r)
        efeito('Z • Chama livre',g,n,n+15,fogo)
        if n%6<2:
            particula('Zf',n+8,fogo(n+8)[0],Z*1.66+d*.91,1.16,23)
            particula('Zf',n,a,d*1.68+Z*.28,.49,10)
# Feixe fluido com cordões espirais independentes e pulsos que correm no sentido do golpe.
for ini,fim in feixes:
    def palmas(n):return centro(1,BASE+n)
    def eixo(n):
        a=palmas(n)
        b=ponto(0,n-3)+P(0,.39*sin(n*.25),.05)
        if ini>900:b+=P(-.46,1.2,-.7)*e(n,ini+8,ini+22)
        return a,a.lerp(b,max(.003,janela(n,ini,ini+10,fim-5,fim)))
    efeito('C • Carga em trânsito',G().ball(O,.31,'3f97ff+1.5',12),ini-13,fim,lambda n:(palmas(n),rot(n*7,n*3),janela(n,ini-13,ini,ini+8,fim)))
    for k in range(3):
        g=G()
        for j in range(4):
            r=.074+.083*k
            pts=[P(v,r*cos(v*12+j*1.57),r*sin(v*12+j*1.57)) for v in np.linspace(0,1,42)]
            g.tube(pts,[.057,.044,.024][k],['8edfff+2','207cff+1.3','064bff+2.1'][k],5)
        efeito('C • Canhão de fluxo',g,ini,fim,lambda n:vector(*eixo(n),.91+.13*sin(n*.48+k),n*(11+k*4)*(-1)**k))
    for n in range(ini,fim-6,5):
        def onda(t):
            a,b=eixo(t)
            return a.lerp(b,u(t,n,n+7)),X.rotation_difference(b-a)@rot(16*t),janela(t,n,n+2,n+5,n+7)
        efeito('C • Anéis soltos',G().arc(O,.438,.017,turq,rot(0,90),.24,5.56),n,n+7,onda)
        particula('C',n,palmas(n),direcao(1,n)*.81,.49)
        if n>ini+7:particula('C',n,eixo(n)[1],Z*.74+direcao(1,n)*1.32,1.23)
for n in range(1324,1382,3):
    p=alvo_ar(min(n,1379))
    particula('Zf' if n%2 else 'X',n,p,P(.44*sin(n),.94*cos(n),1.14),1.37)
    if n%4==0:choque(BASE+n,p,gelo,1.73)
# A força dos socos emite filamentos da trajetória real do punho.
for j,(n,i,tipo,lado) in enumerate(combos):
    chave_osso=('pe' if tipo=='chute' else '')+('R' if lado==1 else 'L')
    p=ponto(i,n,chave_osso)
    particula('P' if i else 'X',n,p,direcao(i,n)*.81+Z*.38,.66,11)
    if n in faiscas:particula('H',n,p,Z*.67,.77)
for i in range(2):
    for n in range(8,1487,5):
        d=caminho(i,n+1)-caminho(i,n-1)
        if d.length<.39 and not apoio(i,n):continue
        p=ponto(i,n,'peR' if n%2 else 'peL')
        particula('X' if i==0 else 'P',n,p,-d*.71+Z*.21,.36,10)
        if n%3==0 and d.length>.45:
            g=G()
            for j in range(8):
                off=P(0,.27*cos(j*2.4),.38*sin(j*2.4))
                g.tube([off,off-X*.39,off-X*neve.uniform(.67,2.39)],[.002,.016,.001],turq if not i else '7dffb6+1',4)
            efeito('Véu • velocidade',g,n,n+7,lambda t:(ponto(i,t),X.rotation_difference(d),pul(t,n,n+2,n+7)))
for n in [436,612,791,993,1156,1404,1494]:
    for i in range(2):
        p=caminho(i,n);p.z=.042
        anel(p,BASE+n,'d7d9ff+1',1.09)
        particula('H',n,p,Z*.43,.81,12)
# As duas correntes reagem ao encontro. O ponto de choque deriva com o avanço do par.
for j in range(7):
    cor=('66eaff+2.4' if j%2 else 'ff8723+2')
    g=G()
    for l in range(3):
        pts=[]
        for v in np.linspace(0,1,23):
            a=v*3.5+l*2.09+.5*j
            r=.17+v*1.58
            pts.append(P(.64*v*(-1)**j,r*cos(a),r*sin(a)))
        g.tube(pts,[.006+.044*sin(k*pi/22) for k in range(23)],cor,5)
    def colisao(n):
        f=1327+j*5
        return alvo_ar(min(n,1378)),rot((n-f)*12*(-1)**j,9,13),(.17+1.44*e(n,f,f+13))*(1-e(n,f+8,f+20))
    efeito('Véu • Confluência',g,1327+j*5,1347+j*5,colisao)
for h in [1364,1368,1371]:
    p=alvo_ar(h)
    choque(BASE+h,p,luz,3.9)
    for j in range(5):particula('Zf' if j%2 else 'C',h,p,P(neve.uniform(-1,1),neve.uniform(-1,1),neve.uniform(-1,1))*2.6,1.23,19)
# Os dois selos nascem das mãos enquanto os pés trocam de apoio.
for i,a,b in [(0,358,400),(1,1065,1123),(0,1293,1351),(1,1307,1359)]:
    cor=turq if not i else 'ff742c+2'
    for j in range(2):
        def cast(n):
            d=direcao(i,n)
            base=ponto(i,n,'R') if not i else ponto(i,n,'boca' if a>1200 else 'R')
            return base+.21*d,Z.rotation_difference(d)@rot(0,0,(7+j)*n*(-1)**j),janela(n,a,a+7,b-6,b)
        efeito('Selo • Corrida na parede',selo(.51,cor) if not j else G().arc(O,.56,.014,cor,Q(),.14,4.8),a,b,cast)
