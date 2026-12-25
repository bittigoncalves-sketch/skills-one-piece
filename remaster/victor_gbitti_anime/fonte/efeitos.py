"""Cada efeito tem início, trajetória e dissipação próprios no espaço da arena."""
rng=random.Random(220)
def fx(nome,g,a,b,fn,c=magia):
    o=g.make(nome,c)
    for f in range(a-1,b+2):
        p,q,k=fn(min(b,max(a,f)))
        if f<a or f>b:k=.00001
        chave(o,f,p,q,k)
    return o
def arco(h,n=16):
    g=G()
    for j in range(n):
        d=unit(P(rng.uniform(-1,1),rng.uniform(-1,1),rng.uniform(-1,1)))
        g.tube([d*.06,d*.18,d*rng.uniform(.28,.61)],[.002,.025,.001],h if j%3 else branco+'+2',4)
    return g
def choque(f,p,h,tam=1):
    fx('Impacto '+str(f),arco(h),f,f+7,lambda t:(p,rot(0,6*(t-f)),tam*(.47+.73*e(t,f,f+2))*(1-e(t,f+3,f+7))))
def anel(p,f,h,r=1):
    fx('Onda de pressão',G().arc(O,1,.015,h),f,f+12,lambda t:(p+Z*.029,Q(),(.05+r*e(t,f,f+11))*(1-e(t,f+10,f+12))))
def selo(r,h,tipo=''):
    g=G()
    for a in [1,.92,.67]:g.arc(O,r*a,.019,h,n=72)
    for j in range(60):
        q=rot(0,0,6*j)
        cube(g,q@X*r*.858,(r*(.107 if j%5==0 else .046),.023,.012),h,q)
    for j in range(8):
        q=rot(0,0,45*j);p=q@X*r*.72
        if tipo=='cura':
            g.arc(p,.16,.016,h,n=16)
            for k in [0,90]:cube(g,p,(.18,.035,.018),h,rot(0,0,k))
        else:g.box(p,(.14,.14,.02),h,rot(0,0,45))
        g.line(q@X*r*.65,rot(0,0,135)@q@X*r*.65,.011,h,5)
    return g
def rayito(a,b,h,grosor=.028):
    g=G();d=b-a
    pts=[a+d*j/10+(P(rng.uniform(-.21,.21),rng.uniform(-.16,.16),0) if j not in (0,10) else O) for j in range(11)]
    g.tube(pts,grosor,h,5)
    for j in (2,5,7):
        v=P(rng.uniform(-.72,.72),rng.uniform(-.37,.37),-.66)
        g.tube([pts[j],pts[j]+v*.43,pts[j]+v*.52+X*.17,pts[j]+v],[grosor*.56,.012,.008,.001],h,4)
    return g
def vector(a,b,k=1,torsion=0):
    return a,X.rotation_difference(b-a)@rot(torsion),((b-a).length,k,k)
def centro(i,t):
    return (poses[i][t]['L']+poses[i][t]['R'])*.5
montar(src/'combate.py')
for j in (143,499,790,937,1164):
    for i in ([0,1] if j in (47,1164) else [int(j==143)]):
        p=curso(i,j)
        anel(p,j,'c6ada0',.82)
        g=G()
        for k in range(19):
            a=k*2.4
            cube(g,(cos(a)*.44,sin(a)*.45,rng.random()*.22),rng.uniform(.034,.093),'76697c',rot(k*35,k*42))
        fx('Lascas',g,j,j+17,lambda t:(p+Z*(.042+.39*sin(pi*u(t,j,j+17))),rot(0,0,t-j),(.22+1.69*e(t,j,j+17))*(1-e(t,j+10,j+17))))
# Lâmina de aço e crescente com gumes separados.
g=G().line(-Z*.22,Z*.23,.043,'2a1b28',9)
for j in range(7):g.arc(Z*(.058*j-.176),.044,.009,'d4413c',n=10)
g.box(Z*.211,(.413,.115,.067),tinta).box(Z*.246,(.351,.079,.027),'ff253d+2')
g.prism([(-.103,.236),(.105,.236),(.113,1.18),(.014,1.52),(-.102,1.3)],.074,'160e20')
g.tube([(.108,0,.262),(.12,0,1.17),(.016,0,1.51)],[.021,.024,.001],'ff2532+3',6)
g.box((-.035,-.041,.75),(.016,.013,.95),'d42038+1')
def espada(t):
    d=linha(t,(84,-38),(102,13),(115,2),(127,123),(141,113),(156,148))
    return poses[0][t]['R'],rot(0,d,-20+38*e(t,108,130)),janela(t,82,103,143,157)
lamina=g
fx('Z • Banshita no Zamui',g,82,157,espada)
g=G()
for i,(r,h) in enumerate([(1.13,'ff1333+3'),(.99,'230b22'),(.821,'d0112f+1')]):
    g.tube([P(r*cos(a),0,r*sin(a)) for a in np.linspace(-1.56,1.53,38)],[.003+(.122 if i==1 else .053)*sin(pi*j/37) for j in range(38)],h,6)
for j in range(18):
    a=rng.uniform(-1.45,1.45);r=rng.uniform(.62,1.37)
    cube(g,P(r*cos(a),0,r*sin(a)),(.048,.034,.15),'ec283b+1' if j%2 else '220a20',rot(0,-math.degrees(a)))
crescente=g
fx('Z • Corte de energia',g,123,149,lambda t:(P(-1.58+3.06*u(t,123,144),0,1.11),rot(21,-19+31*u(t,123,144)),janela(t,123,129,143,149)))
fx('Z • Segundo corte',g,129,156,lambda t:(P(-1.42+3.29*u(t,129,150),0,1.15),rot(-55,9-26*u(t,129,150)),janela(t,129,135,151,156)))['atos']=[0]
choque(143,alvo(1,143),'ff3341+2',1.62)
# A mira acompanha a posição do tórax, inclusive durante os desvios.
vermelho='ff3328+2'
g=G().arc(O,.283,.016,vermelho,rot(90)).ball(O,.026,luz)
for j in range(4):
    q=rot(0,90*j)
    for a,b in [((.341,0,.184),(.341,0,.344)),((.184,0,.344),(.341,0,.344)),((.165,0,0),(.374,0,0))]:g.line(q@P(*a),q@P(*b),.014,vermelho,6)
for a,b in [(169,246),(750,798),(1028,1060)]:
    fx('TAB • Alvo automático',g,a,b,lambda t:(poses[0][t]['centro']-Y*.32+X*(.22 if t<196 else 0),rot(0,90*(1-e(t,a,a+9)),68 if t<196 else 0),janela(t,a,a+4,b-4,b)*(1.6-.62*e(t,a+3,a+14))))
fx('TAB • Rastreio',G().line(O,X,.009,vermelho),175,197,lambda t:vector(poses[1][t]['R'],poses[0][t]['centro']-Y*.32,janela(t,175,179,192,197)))
montar(src/'fogo.py')
# Arcos com setas em sentidos opostos para a troca de lugar.
for i,h in enumerate(['bd66ff+1.5',turq]):
    p=curso(i,280)
    fx('F • Portal',selo(.83,h),262,299,lambda t:(p+Z*.034,rot(0,0,t*5),janela(t,262,274,286,299)),tempo)
    g=G()
    pts=[P(-2.36*cos(a),.1,1.12*sin(a)*(-1)**i) for a in np.linspace(.22,2.9,33)]
    g.tube(pts,.032,h)
    for k in [-1,1]:g.line(pts[-1],pts[-1]+P(k*.2-.104,0,(-1)**i*.265),.044,h)
    fx('F • Troca',g,265,292,lambda t:(Z*1.61,rot(0,0,180*i),janela(t,265,276,284,292)),tempo)
    choque(281,p+Z*.87,h,2.1)
# Lançador e doze projéteis. O avanço usa o mesmo relógio que Victor.
g=G().box((.145,0,.014),(.46,.176,.201),'183254#').box((.197,0,.053),(.37,.182,.064),turq)
g.line(X*.25,X*.47,.081,'3478d5#').arc(X*.469,.081,.02,gelo,rot(0,90),n=16)
fx('X • Tenshōgun',g,309,396,lambda t:(poses[0][t]['R'],rot(0,0,180),janela(t,309,323,391,396)))
for j,f in enumerate(tiros):
    h=f+17
    if h>=397:h+=102
    a=poses[0][f]['R']-X*.46
    b=alvo(1,min(h,395),.79+.55*(j%3)/2)
    g=G().line(-X*.104,X*.064,.059,'2074f4+1').ball(X*.074,(.093,.058,.058),gelo,8)
    g.arc(-X*.05,.059,.012,'1b3979',rot(0,90),n=9).tube([-X*.87,-X*.116],[.002,.038],turq,5)
    def bala(t):
        k=u(t-(max(0,min(t-397,102))),f,f+17)
        return a.lerp(b,k)+P(0,.62*sin(j*4),.41*cos(j*4))*sin(pi*k),rot(0,0,180),1
    fx('X • Bala %02d'%(j+1),g,f,h,bala)
    if j%2==0 and j<9:
        def lateral(t):
            p,q,k=bala(t)
            return p+Z*.23+Y*.31,q,.87*k
        fx('X • Salva dupla',g,f,h,lateral)['atos']=[0]
    choque(f,a,gelo,.46)
    choque(h,b,turq)
# Relógio romano em pé e contorno no piso.
def relogio(r,h):
    g=G()
    for x in [1,.954,.743,.105]:g.arc(O,r*x,.016,h,rot(90),n=72)
    for j in range(60):
        q=rot(0,j*6)
        cube(g,q@Z*r*.705,(.016,.024,.083 if j%5==0 else .04),h,q)
    for j,n in enumerate(['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI']):
        q=rot(0,j*30)
        for k,ch in enumerate(n):
            x=(k-(len(n)-1)*.5)*.103
            for a,b in {'X':[(-.04,.04),(.04,-.04)],'V':[(0,.04),(0,-.04)],'I':[(0,0)]}[ch]:
                g.line(q@P(x+a,0,.849*r-.087),q@P(x+b,0,.849*r+.087),.012,h,5)
    return g
pc=P(-.62,1.19,1.69)
fx('X • Relógio romano',relogio(1.62,gelo),385,519,lambda t:(pc,Q(),janela(t,385,397,499,501)),tempo)
ponteiro=G().line(O,Z*1.16,.022,gelo).line(O,X*.81,.031,turq)
fx('X • Ponteiros',ponteiro,386,517,lambda t:(pc-Y*.05,rot(0,30+19*min(397,t)+18*max(0,t-499)),janela(t,386,397,499,501)),tempo)
fx('X • Tempo parado',G().arc(O,3.73,.029,turq).arc(O,3.57,.014,gelo),386,516,lambda t:(P(-.62,0,.019),rot(0,0,1.6*t),janela(t,386,397,499,503)),tempo)
for f in [420,421]:
    p=alvo(1,f,.83)
    choque(f,p,turq,1.71)
    g=G()
    for j in range(16):
        a=.391*cos(j*2.4);b=.39*sin(j*2.4)
        g.tube([(a,b,-.81),(a,b,.18),(a,b,1.4)],[.003,.021,.001],gelo,4)
    fx('X • Salto temporal',g,f-4,f+5,lambda t:(p,Q(),pul(t,f-4,f,f+5)),tempo)
for j,f in enumerate(socos):
    k='R' if j%2==0 else 'L'
    p=poses[1][f][k]
    impacto(f,p+X*.043-Y*(p.y+.174),1,.64 if j<11 else 1.85,luz)
    g=G().tube([O,-X*.19,-X*.56],[.025,.051,.001],turq,5)
    fx('X • Rastro de punho' if j!=12 else 'V • Investida',g,f-4,f+3,lambda t:(poses[1][t][k],rot(0,-12),pul(t,f-4,f,f+3)))
choque(500,poses[0][499]['centro'],gelo,1.32)
for i in range(12):
    ang=i*tau/12
    g=G().arc(O,1.62,.019,gelo,rot(90),ang,ang+.45,n=10)
    d=P(cos(ang),.21,sin(ang))
    fx('X • Relógio estilhaçado',g,499,512,lambda t:(pc+d*2.49*u(t,499,512),rot(8*(t-499),0,0),1-e(t,507,512)))
# A nuvem nasce no fim do raio emitido pela mão vazia.
for f in [553,998]:
    ponto=poses[0][f]['R']
    for j in range(5):
        g=rayito(O,P(-.96,0,4.96),gelo,.057)
        fx('C • Raio ascendente',g,f+2*j,f+2*j+1,lambda t:(ponto,Q(),(.87,1,.26+.74*e(t,f-1,f+3))))
    choque(f,ponto,gelo,.851)
for a,b,p in [(558,636,curso(1,558)+Z*.022),(1003,1147,curso(1,1003)+Z*.022)]:
    fx('C • Área elétrica',selo(5.92,turq),a,b,lambda t:(p,rot(0,0,1.35*t),janela(t,a,a+10,b-6,b)))
    g=G()
    for j in range(75):
        x=rng.uniform(-5.5,5.5);y=rng.uniform(-1.3,3.2)
        g.ball(P(x,y,rng.uniform(-.46,.36)),(rng.uniform(.73,1.39),1.19,rng.uniform(.47,.97)),rng.choice(['202952','162343','536999','464078']),9)
    for j in range(9):
        x=rng.uniform(-5.33,4.81)
        g.put(rayito(P(x,0,-.76),P(x+1.61,0,-.91),turq,.025))
    fx('C • Nuvem carregada',g,a,b,lambda t:(p+Z*(5.99+.08*sin(.12*t))+X*3.61*(1-e(t,a,a+12)),rot(0,0,4*sin(.053*t)),janela(t,a,a+10,b-6,b)))
    for f in range(a+12,b-3,4 if a<600 else 10):
        x=rng.uniform(-4.75,4.8);y=rng.uniform(-2.61,2.61)
        if a>600 and abs(x)<1.34:x-=2
        pt=p+P(x,y)
        g=rayito(Z*5.84+X*.83,O,turq,.036)
        fx('C • Descarga periférica',g,f,f+2,lambda t:(pt,Q(),1))
        choque(f,pt+Z*.069,gelo,1.06)
for f in raios:
    p=curso(1,f)
    anel(p,f-11,turq,.71)
    for j in range(3):
        g=G()
        for k in range(4):
            d=P(0,-.174,0) if k==0 else P(1.59*cos(k*2.1),1.24*sin(k*2.1),0)
            g.put(rayito(d+Z*5.94+X*.24,d,gelo if k==0 else turq,.056 if not k else .025))
            g.put(arco(luz,10),d)
        fx('C • Relâmpago',g,f+j*2,f+j*2+1,lambda t:(p,Q(),1))
    choque(f,p+Z*.31,gelo,2)
    anel(p,f,gelo,1.34)
    g=G()
    for j in range(21):
        q=rot(0,0,17*j)
        cube(g,q@X*rng.uniform(.36,1.24),rng.uniform(.046,.174),'755b52',rot(j*28,34*j))
    fx('C • Basalto rompido',g,f,f+15,lambda t:(p+Z*(.057+.51*sin(pi*u(t,f,f+15))),rot(0,0,t-f),janela(t,f,f+4,f+11,f+15)))
# Campo Santo. O centro é fixo. O volume só cura o ocupante que voltou ao círculo.
santo=curso(0,638)+Z*.021
fx('V • Campo Santo',selo(3.74,luz,'cura'),638,1142,lambda t:(santo,rot(0,0,.91*t),janela(t,638,649,1132,1142)))
for a,b in [(639,705),(1112,1141)]:
    g=G()
    for j in range(21):
        q=rot(0,0,j*137)
        p=q@X*rng.uniform(.48,1.6)
        g.tube([p,p+Z*1.74,p+Z*rng.uniform(2.8,6)],[.003,.009,.001],luz,4)
    fx('V • Consagração',g,a,b,lambda t:(santo,rot(0,0,t*.87),janela(t,a,a+11,b-7,b)))
cruz=G().box(O,(.137,.026,.039),luz).box(O,(.039,.026,.137),luz)
for j in range(21):
    q=rot(0,0,137*j)
    p=santo+q@X*(1.76+1.32*sin(8*j))
    def cura(t):
        ciclo=((t+j*13)%48)/48
        k=janela(ciclo,0,.21,.74,1)*janela(t,644,672,1133,1139)
        if (curso(0,t)-santo).length>3.74:k=0
        return p+P(.07*sin(t*.21),0,.18+ciclo*2.15),rot(0,0,24*sin(t*.09)),k
    fx('V • Regeneração %02d'%j,cruz,644,1139,cura)
# Energia concentrada entre as mãos. Eixo recalculado em cada quadro de rastreio.
g=G().ball(O,.293,'126eff+1.34',16)
for j in range(5):g.arc(O,.35+j*.019,.015,turq,rot(36*j,49*j,22*j),0,4.8,n=24)
fx('C • Carga',g,734,825,lambda t:(centro(1,t)+X*.128,rot(t*8,t*7,t*3),janela(t,734,776,812,825)*(.91+.061*sin(t*.82))))
def feixe(t):
    a=centro(1,t)+X*.141;b=poses[0][t]['centro']
    return a,a.lerp(b,janela(t,777,790,818,830))
g=G().line(O,X,.241,'197aff+1.3',24)
for k in range(10):
    ang=k*.628
    pts=[P(l,.252*cos(ang+l*7),.252*sin(ang+l*7)) for l in np.linspace(0,1,26)]
    g.tube(pts,.039 if k%2 else .026,"247fff+1" if k%2 else "0a38ff+0.8",5)
fx('C • Kamehameha',g,778,829,lambda t:vector(*feixe(t),.92+.111*sin(t*.72),t*13))
for j in range(5):
    g=G().arc(O,.504,.019,"2b8fff+1",rot(0,90)).arc(O,.541,.022,"1441ff+1",rot(0,90),0,4.5)
    def pulso(t):
        a,b=feixe(t);v=((t+j*4)%20)/20
        return a.lerp(b,v),X.rotation_difference(b-a)@rot(t*17),janela(v,0,.19,.77,1)*janela(t,778,790,818,828)
    fx('C • Anéis de choque',g,778,828,pulso)
for f in range(790,822,5):choque(f,poses[0][f]['centro']-X*.14,"1c7dff+1.4",1.44)
# Domo aberto entre meridianos para leitura dos quatro corpos em movimento.
violeta='986dff+1.2'
g=G().arc(O,5.99,.046,violeta,n=96).arc(O,5.81,.021,'d9c1ff+1',n=90)
for j in range(8):g.arc(O,5.99,.012,violeta,rot(90,0,22.5*j),0,pi,n=48)
for j in range(3):g.arc(Z*(1+j*1.34),sqrt(5.99**2-(1+j*1.34)**2),.013,'7474e4+0.7',n=80)
fx('V • Domínio Temporal',g,843,990,lambda t:(P(1.69,0,.024),rot(0,0,-.98*t),janela(t,843,868,960,990)),tempo)
for j in range(7):
    g=G().arc(O,.214,.013,'cfabff+1',rot(90),n=24).line(O,Z*.16,.012,gelo).line(O,X*.14,.014,gelo)
    fx('V • Relógios',g,858,980,lambda t:(P(-2.46+j*1.05,1.34,1.82+.63*sin(t*.038+j*3)),rot(0,t*.38+j*37),janela(t,858,877,961,980)),tempo)
# Pó em grupos independentes. Espalhar, suspender e reconstruir a silhueta.
fx('G • Catalisador',G().box(O,.161,luz).put(arco(luz),s=.55),1011,1129,lambda t:(poses[1][t]['R']+Z*.125,rot(t*5,t*4),janela(t,1011,1045,1107,1129)))
for j in range(58):
    z=rng.uniform(.07,1.48)
    p=curso(0,1051)+P(rng.uniform(-.27,.27),rng.uniform(-.18,.18),z)
    d=P(rng.uniform(-1.57,1.66),rng.uniform(-.87,.87),rng.uniform(.32,2.63)-z)
    g=G()
    for k in range(9):
        cube(g,P(*[rng.uniform(-.164,.164) for _ in range(3)]),rng.uniform(.013,.068),rng.choice(['462f27','bb895e','f3dfbb','aa7a47',luz]),rot(41*k,32*k))
    def po(t):
        x=janela(t,1049+6*z,1076+4*z,1105,1129)
        return p+d*x+P(.11*sin(.26*t+j),0,.1*sin(.21*t+j))*x,rot(j*8+t*4,t*3),janela(t,1049+6*z,1058+6*z,1120,1130)
    fx('G • Pó %02d'%j,g,1049,1130,po)
choque(1051,alvo(0,1051),luz,2.31)
choque(1129,alvo(0,1129),luz,2.11)
montar(src/'cintilas.py')
montar(src/'poderes_ar.py')
montar(src/'translucido.py')
