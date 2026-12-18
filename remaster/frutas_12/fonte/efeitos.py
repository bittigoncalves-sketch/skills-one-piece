"""Coreografias e efeitos em coordenadas da cena. Executado depois da amostragem do corpo."""
def polar(a,r=1,z=0):return V((cos(a)*r,sin(a)*r,z))
def aro(r=1,w=.017,h=MID,q=Q()):
    return G().arc(O,r,w,h,q)
def pulso(p,r=1,a=15,d=None,h=MID,q=Q(),w=.021):
    d=d or a+24
    anim('Frente de onda',aro(1,w,h,q),lambda t:(p,r*e(t,a,d)*janela(t,a,a+3,d-4,d),q0))
def giro(label,g,p=O,r=1,vel=6,a=13,b=23,c=None,d=None,q=Q()):
    anim(label,g,lambda t:(p,r*janela(t,a,b,c or N-17,d or N-7),q@rot(0,0,vel*t)))
def surto(p,r,h=H,a=20,d=40,n=25):
    g=G()
    for j in range(n):
        v=unit((rng.uniform(-1,1),rng.uniform(-1,1),rng.uniform(-.5,1)))
        g.line(v*.29,v*rng.uniform(.5,1.14),[rng.uniform(.011,.059),.001],h if j%3 else MID,5)
    fx('Estilhaços',g,p,r,Q(),a,a+6,d-6,d)
def chuva(p,r,h=H,n=34,z=1.45):
    for k in range(3):
        g=G()
        for j in range(n//3):
            v=polar(rng.uniform(0,tau),rng.uniform(.59,1.11)*r,rng.uniform(0,z))
            g.line(v,v+Z*rng.uniform(.025,.16),[.019,.002],h if j%3 else MID,5)
        giro('Partículas',g,p,1,1.3+k,11+k*3,21+k*3)
def onda(p,r=1):
    for j in range(3):pulso(p,r,13+j*6,N-16+j*4,[L,MID,H][j],w=.009)
def corpo_cor(h,olhos,estilo):
    for n,cen,tam in [('Head',(0,0,.189),(.398,.402,.40)),('Chest',(0,0,.024),(.409,.236,.348)),('Torso',(0,0,.101),(.403,.211,.235))]:
        g=G().box(O,tam,h)
        if n=='Head':
            for side in (-1,1):
                g.box((.092*side,-.205,.004),(.12,.018,.033),olhos,rot(0,-17*side))
                if estilo=='vampiro':g.line((side*.063,-.21,-.091),(side*.063,-.21,-.166),[.024,.001],'ffefdf',6)
                if estilo=='neve':
                    for k in range(3):g.put(cristal(),(.062*k*side,0,.15),rot(0,side*18),.16+k*.025)
        else:
            for k in (-1,1):g.box((0,-tam[1]/2,k*tam[2]*.34),(.40,.014,.015),olhos)
        prender(estilo+' • '+n,g,n,cen)
    for side in ('_L','_R'):
        for n,z in [('UpperArm',.24),('ForeArm',.294),('Thigh',.286),('Shin',.271)]:
            g=G().box((0,0,-z*.49),(.224,.224,z+.023),h).box((0,0,-z*.78),(.233,.233,.028),olhos)
            if estilo in ('neve','fuligem','mochi','gás'):
                for k in range(7):
                    p=polar(k*2.4,.115,-z*rng.random())
                    if estilo=='neve':g.put(cristal(),p,rot(0,61,k*137),.24)
                    else:g.ball(p,(.105,.103,.14),h,10)
            prender(estilo+' • '+n,g,n+side)
def crescente(largura, flecha, espessura, cor, miolo, cauda, n=32):
    # O arco atravessa X e avança em -Y. A seção elíptica mantém uma
    # face visível durante a inclinação, com duas pontas finas.
    g=G()
    def faixa(inicio,fim,recuo,altura,raio,h):
        pontos=[];raios=[]
        for j in range(n+1):
            u=j/n
            x=inicio+(fim-inicio)*u
            perfil=sin(pi*u)**.8
            pontos.append(V((largura*x,flecha*x*x+recuo*perfil,altura*perfil)))
            raios.append(.0005+espessura*raio*perfil)
        g.tube(pontos,raios,h,8)
    faixa(-1,1,.06*espessura,0,1,cor)
    faixa(-.95,.96,-.25*espessura,.62*espessura,.52,miolo)
    faixa(-.95,.96,-.25*espessura,-.62*espessura,.52,miolo)
    faixa(-1.07,.71,1.8*espessura,.23*espessura,.31,cauda)
    faixa(-.61,1.09,2.65*espessura,-.32*espessura,.17,cor)
    return g

def fio_quente(j):
    # A lâmina tem largura radial e altura. O fio branco atravessa a
    # faixa dourada, ladeado por dois rastros vermelhos mais estreitos.
    g=G()
    pontos=[];raios=[]
    for k in range(49):
        x=k/48
        perfil=sin(pi*x)**.84
        a=-2.75+j*.13+(2.61-j*.17)*x
        r=1.87+[-.25,-.115,0,.137,.296,.414][j]*perfil
        pontos.append(polar(a,r,.53*x+[0,.061,.159,.044,-.012,.013][j]*perfil))
        raios.append(.002+[.058,.148,.1,.137,.053,.021][j]*perfil)
    g.tube(pontos,raios,[L,'ff6214+1.3','fffade+3',MID,L,MID][j])
    if j==1:
        for m in range(7):
            k=9+m*5
            p=pontos[k]
            v=unit((p.x,p.y,.6))
            g.tube([p,p-v*.16+Z*.09,p-v*(.35+.14*sin(m*5))+Z*.21],
                   [.102,.073,.001],'ff4512+1.5',7)
    return g

def viajar(l,g,p,v,a,b,r=1,q=Q(),curva=O):
    def movimento(t):
        dt=u(t,a,b)
        return V(p).lerp(V(v),dt)+V(curva)*sin(pi*dt),r*janela(t,a-2,a+3,b-3,b+2),q
    anim(l,g,movimento)
def jato(h,r=.08,ate=None):
    ate=alvo if ate is None else V(ate)
    linha('Feixe',G().tube([O,.41*Z,.97*Z,Z],[.38,.78,1.21,.7],h,14),mao,lambda t:mao(t).lerp(ate,e(t,15,28)),r,14,18)
    for k in range(4):
        g=G()
        for j in range(5):
            pts=[polar(j*1.28+x*.28,r*(.6+.17*x),x/12) for x in range(13)]
            g.tube(pts,[.003+.014*sin(x*pi/12) for x in range(13)],H if j%2 else MID,5)
        if k==0:linha('Filamentos',g,mao,lambda t:mao(t).lerp(ate,e(t,15,28)),1,14,20)
def nuvem(h,h2,n=18):
    g=G()
    for j in range(n):
        p=polar(2.4*j,rng.uniform(.18,.73),rng.uniform(-.48,.48))
        g.ball(p,rng.uniform(.28,.58),h2 if j%5==0 else h,10)
    return g
def defesa():
    cam=(-25,12,4.9,.12,1.09)
    onda((0,0,.05),1.7)
    chuva(O,1.26,n=51,z=2.14)
    return cam
q0=Q();frente=rot(90);vertical=rot(90,0,-68);alvo=V((0,-3.21,1.01))

# Bara Bara • ordem dos blocos por índice i
# [0] Z — Lâminas Dispersas (leque)
#     Separar os segmentos do corpo e soltar lâminas em leque. A prancha mostra várias
#     trajetórias frontais em alturas diferentes.
# [1] X — Giro Desmembrado (giro)
#     Fazer os membros separados girarem ao redor do eixo do usuário para atingir adversários
#     que o cercam.
# [2] C — Lâminas Cruzadas (cruz)
#     Lançar duas lâminas diagonais em sentidos opostos para formar um X à frente. A região
#     central concentra o encontro dos cortes.
# [3] V — Chuva de Retalhos (chuva)
#     Elevar o corpo fragmentado e lançar uma chuva de lâminas para todos os lados. A ação
#     cobre o entorno do usuário.
if nome=='bara':
    for n in ('SpineLower','Chest','ForeArm_R','ForeArm_L','Thigh_R','Thigh_L'):
        prender('Corte luminoso',aro(.204 if n in ('Chest','SpineLower') else .116,.012,H),n)
    if i==0:
        for j in range(7):
            # Alternar a inclinação separa as silhuetas no leque visto de trás.
            lado=(-1,1,-1,1,-1,1,0)[j]
            g=crescente(.51,.34,.067,L,H,MID)
            viajar('Gume disperso',g,(.15*sin(j*3),-.1,1.05),
                   (.7*sin(j*4),-3.91,.25+j*.298),14+j*1.72,38+j*1.72,
                   1,rot(-18,25*lado+6*sin(j),-10*lado),(.83*lado,0,.32*sin(j*3.7)))
        pico=32
    if i==1:
        cam=(-29,18,5.4,0,1.03)
        for j in range(6):
            r=1.48+.23*sin(j)
            g=G().arc(O,r,[.002+.087*sin(pi*(k/48)**1.7)**.76 for k in range(49)],L,start=j,end=j+4.8,dy=.24)
            g.arc(O,r-.113,[.002+.041*sin(pi*k/48)**1.4 for k in range(49)],MID,start=j+.87,end=j+4.63,dy=.24)
            g.arc(O,r+.045,.025,H,start=j+1.7,end=j+4.8,dy=.16)
            giro('Órbita cortante',g,(0,0,.22+.25*j),1,16+2*j,q=rot(7,6))
    if i==2:
        cam=(-22,13,5.7,.84,1.01)
        for k in [-1,1]:
            g=crescente(1.96,.68,.168,L,H,MID)
            viajar('Lâmina diagonal',g,(-k*.39,-.45,.65),(k*.24,-3.08,1.22),
                   15,45,1,rot(-14,-34*k,0),(0,0,.21))
        surto((0,-2.2,.96),1.13,a=27,d=47);pico=32
    if i==3:
        cam=(-18,22,6.2,0,1)
        for j in range(25):
            a=tau*j/25;f=17+3*(j%4)
            g=crescente(.37,.29,.057,L,H,MID,16)
            viajar('Retalho radial',g,polar(a,.33,1.2),polar(a,2.61,.24+.1*(j%5)),
                   f,f+27,.95,rot(31,23*sin(j*4),90+360*j/25),(0,0,.27*sin(2.4*j)))
        onda((0,0,.055),2.75);pico=39

# Atsu Atsu • ordem dos blocos por índice i
# [0] Z — Explosão Térmica (tiro)
#     Expulsar uma onda de calor pela mão para queimar e empurrar os inimigos à frente. O
#     golpe abre espaço na direção da mira.
# [1] X — Lâmina Incandescente (corte)
#     Concentrar o calor num corte arqueado de alta temperatura. A lâmina deve cobrir a faixa
#     varrida pelo braço e permitir acertar inimigos lado a lado.
# [2] C — Campo de Superaquecimento (campo)
#     Criar uma zona de calor extremo ao redor do usuário. Inimigos que permanecerem sobre o
#     piso aquecido devem receber dano contínuo.
# [3] F — Corpo de Calor (corrida)
#     Converter o corpo em calor puro e aumentar velocidade, resistência e dano enquanto a
#     forma estiver ativa.
if nome=='atsu':
    if i==0:
        jato(MID,.157)
        for j in range(5):
            a=14+4*j
            viajar('Compressão térmica',aro(1,.056,MID,frente).arc(O,.92,.028,H,frente),(.1,-.65,1.07),alvo-Y*.58,a,a+24,.855-j*.144)
        surto(alvo,.84,a=25,d=48);pico=35
    if i==1:
        cam=(-36,13,5.87,.88,1.15)
        for j in range(6):
            g=fio_quente(j)
            anim('Fio de calor',g,lambda t:((0,0,.61),janela(t,12,23,29+j,46),rot(-11,-30,94-167*e(t,12,40))))
        surto((0,-1.92,1.4),.68,a=19,d=40);pico=26
    if i==2:
        cam=(-33,24,6.71,0,1.02);onda((0,0,.04),2.48)
        for k in range(3):
            g=aro(1.86+.06*k,.024,[L,MID,H][k])
            for j in range(22):
                p=polar(j*2.4+k,.85+rng.random())
                g.tube([p,p+Z*.18,p+Z*rng.uniform(.26,1.27)+X*.12],[.078,.05,.001],[L,MID,H][k])
            giro('Labaredas',g,(0,0,.05),1,k+1)
        chuva(O,1.79,z=1.95)
    if i==3:
        corpo_cor('ea3617+0.6',H,'calor')
        for k in range(22):
            p=V((rng.uniform(-.35,.35),.11,rng.uniform(.12,1.44)))
            g=G().tube([O,.38*Y,.96*Y+Z*.14,1.45*Y+Z*.25],[.073,.056,.031,.001],[L,MID,H][k%3])
            anim('Rastro térmico',g,lambda t:(osso(t,'Torso')+p-Z*.41,janela(t,15+k%7,28,65,72),rot(4*sin(.33*t+k))))
        cam=(-60,13,6.3,1.02,.93)
# Enxames. As asas são peças articuladas ao longo da trajetória do animal.
def voador(j,morcego):
    ini=14+j%5*3;fim=ini+33
    v=V((rng.uniform(-1.05,1.05),0,rng.uniform(-.63,1.16)))
    def voo(t):
        x=u(t,ini,fim)
        return V((.1,-.18-3.81*x,1.17))+v*sin(pi*x)+Z*.107*sin(j+t*.38)
    def escala(t):return (.294 if morcego else .41)*janela(t,ini,ini+6,fim-5,fim)
    g=G().ball(O,(.24,.33,.32),'1e1328',10)
    for k in (-1,1):
        g.line((k*.14,0,.18),(k*.21,0,.48),[.114,.001],'170e22')
        g.ball((k*.107,-.295,.073),.052,H,6)
    if not morcego:g.line((0,-.26,.05),(0,-.73,-.06),[.137,.001],'422954')
    anim('Morcego' if morcego else 'Corvo',g,lambda t:(voo(t),escala(t),rot(0,0,-35)))
    # Contorno nas duas faces para separar os animais do fundo escuro.
    perfil=asa(morcego)
    for lado in (-1,1):
        y=lado*.041
        if morcego:
            perfil.tube([(0,y,0),(.23,y,.31),(.44,y,.52),(.68,y,.46),(1,y,.08)],
                        [.024,.045,.053,.035,.003],'ff275e+1.2',6)
        else:
            perfil.tube([(0,y,0),(.44,y,.54),(.96,y,.6)],[.024,.046,.005],'bc72ff+1.1',6)
            for m in range(1,8,2):
                perfil.line((.33,y,.35),(.96-.45*m/7,y,.6-.83*m/7),[.025,.003],'935ade+0.8',5)
    for k in (-1,1):
        anim('Membrana' if morcego else 'Penas',perfil,lambda t:(voo(t),escala(t),rot(0,-k*39*sin(t*.63+j),-35+(180 if k<0 else 0))))

# Batto Batto • ordem dos blocos por índice i
# [0] Z — Mordida Vampírica (mordida)
#     Executar uma mordida rápida de curta distância com as presas. A referência mostra
#     contato direto com a vítima, sem indicar recuperação de vida.
# [1] X — Rajada Sombria (tiro)
#     Disparar energia negra em linha frontal. É a opção de alcance direto da fruta.
# [2] C — Enxame de Morcegos (bando)
#     Invocar uma revoada de morcegos que avança sobre o inimigo. O volume do bando aumenta
#     durante o percurso e se fecha no destino.
# [3] F — Transformação Vampírica (asas)
#     Assumir a aparência de um vampiro alado, com presas, casaca e asas abertas. Voo livre,
#     cura e bônus numéricos não estão definidos na prancha.
if nome=='batto':
    if i==0:
        cam=(-64,12,4.46,1.02,.89)
        g=G()
        for k in (-1,1):
            g.line((k*.11,0,0),(k*.085,0,-.21),[.049,.001],'fff5e3')
            g.box((k*.095,.01,.093),(.13,.028,.039),MID,rot(0,-14*k))
        prender('Presas',g,'Head',(0,-.2,.10),a=6,b=13)
        surto((0,-1.95,1.04),.76,MID,18,41)
        for j in range(3):
            g=crescente(.67-.066*j,.37,.052,'bf0347+1.2','ffbdcf+2.1',MID,22)
            fx('Rasgo',g,((j-1)*.18,-1.95,1.22+.083*j),1,rot(-53,47,-21),18+j,24+j,30+j,42)
        pico=25
    if i==1:
        jato('201128',.22)
        for k in range(6):
            g=G().tube([polar(k+.21*t,.5-.032*t,t/12) for t in range(13)],[.004+.094*sin(t*pi/12) for t in range(13)],'b921c8+1' if k%2 else '170e24')
            linha('Cauda sombria',g,mao,lambda t:alvo,1,15,26)
        # A coroa irregular contorna o núcleo, sem cobrir o ponto de impacto.
        for j in range(3):
            g=G()
            for k in range(3):
                a=tau*k/3
                g.arc(O,.53,[.004+.066*sin(pi*m/48) for m in range(49)],'d50880+1.4',start=a,end=a+1.72)
                g.arc(O,.61,.012,'ff68dd+2',start=a+.69,end=a+1.75)
            viajar('Vórtice sombrio',g,(0,-.69,1.16),alvo,15+j*5,36+j*5,
                   .69+j*.19,rot(88,j*44))
        surto(alvo,.87,'ff2edc+2',24,46)
    if i==2:
        for j in range(14):voador(j,True)
        pico=36;cam=(-43,15,6,1.48,1.14)
    if i==3:
        cam=defesa();cam=(-8,11,5.37,0,1.21)
        corpo_cor('241627',MID,'vampiro')
        for k in (-1,1):
            anim('Asa vampírica',asa(),lambda t:(osso(t,'Chest',(k*.14,.17,.05)),1.78*janela(t,15,32,N-23,N-9),rot(0,-k*(9+12*sin(.23*t)),(180 if k<0 else 0)+k*8)))
            prender('Casaca',G().box(O,(.28,.11,.76),'550c28').box((0,-.064,-.33),(.29,.033,.047),'ed933d#'),'Torso',(k*.23,.123,-.11),q=rot(16,-k*16))
        prender('Colete',G().box(O,(.25,.07,.39),'380e21').box((0,-.044,0),(.034,.022,.37),'ffb13b#'),'Chest',(0,-.128,-.022))

# Gasu Gasu • ordem dos blocos por índice i
# [0] Z — Nuvem Tóxica (bruma)
#     Lançar uma nuvem de gás venenoso que causa dano contínuo aos inimigos expostos.
# [1] X — Explosão Gasosa (estouro)
#     Comprimir o gás e detoná-lo em uma área à frente. O principal impacto ocorre no momento
#     em que o volume se expande.
# [2] C — Paralisia Asfixiante (prender)
#     Envolver um inimigo em gás denso para reduzir movimento e capacidade de ataque. A
#     descrição da prancha indica redução, sem exigir paralisia total.
# [3] F — Forma Gasosa (flutuar)
#     Converter o usuário em gás, aumentar a mobilidade e permitir que atravesse alvos e
#     ataques por tempo limitado.
# Susu Susu • ordem dos blocos por índice i
# [0] Z — Nuvem de Fuligem (bruma)
#     Disparar uma massa de fuligem que empurra o inimigo e prejudica temporariamente sua
#     visão.
# [1] X — Corvos de Fuligem (bando)
#     Formar corvos de fuligem que perseguem a vítima e atacam em sequência.
# [2] C — Cúpula de Sufocação (cupula)
#     Formar uma cúpula de fuligem densa que reduz a visão e a velocidade dos inimigos dentro
#     dela.
# [3] F — Corpo de Fuligem (sombra)
#     Converter o corpo em fuligem, melhorar mobilidade e resistência e aumentar o controle da
#     fumaça.
if nome in ('gasu','susu'):
    gas=nome=='gasu'
    fum='9025dd' if gas else '1e1628';borda='ce58ff' if gas else '493455'
    if i==0:
        for j in range(12):
            a=14+1.57*j
            p=alvo+V((.39*sin(j*2),-.34*cos(j*3),.45*sin(j*5)))
            anim('Vapor tóxico' if gas else 'Cinzas',nuvem(fum,borda,11),lambda t:(mao(t).lerp(p,e(t,a,a+18)),(.4+.3*u(t,a,a+24))*janela(t,a,a+15,47+j%4,59),rot(0,t*3,17*j+t*3)))
        for j in range(5):
            g=G().tube([polar(j*1.26+.31*k,k*.045,k/12) for k in range(13)],[.018+.005*k for k in range(13)],MID if gas else borda)
            linha('Turbulência',g,mao,lambda t:alvo,1,14,33)
        if gas:
            g=G().ball(O,.233,'eb93ff+0.6').box((0,0,-.187),(.244,.255,.136),'eb93ff+0.6')
            for k in (-1,1):g.ball((k*.088,-.186,0),(.067,.065,.081),'290a54')
            fx('Toxicidade',g,(-.62,-3.09,1.32),1.2,vertical@rot(-90),29,37,47,56)
        pico=39
    if i==1 and gas:
        jato(H,.087)
        for k in range(9):
            p=alvo+polar(k*tau/9,.81*sin(k),.66*cos(k))
            anim('Bolsa de gás',nuvem(fum,borda,9),lambda t:(alvo.lerp(p,e(t,23,34)),.51*janela(t,17,27,34,49),rot(t*5,k*40)))
        surto(alvo,1.41,H,25,44,35);pulso(alvo,1.39,25,46,H,vertical);pico=33
    if i==1 and not gas:
        for j in range(6):voador(j,False)
        pico=34;cam=(-48,14,5.8,1.55,1.04)
    if i==2:
        cam=(-41,18,6.41,1.42,.89)
        for k in range(4):
            g=G()
            for j in range(8):
                p=polar(j*tau/8,.68 if gas else 1.53*cos(.42*k),0)
                g.put(nuvem(fum,borda,8),p,s=.298 if gas else .58)
            giro('Cúpula' if not gas else 'Espiral asfixiante',g,(0,-2.72,.24+k*(.34 if gas else .48)),1,3+k,14+k*2,23+k*2)
            fx('Cinta',aro(.77 if gas else 1.97*cos(.38*k),.025,H if gas else MID),(0,-2.72,.23+.5*k),q=rot(14 if gas else 0,6))
    if i==3:
        cam=defesa();corpo_cor(fum,H,'gás' if gas else 'fuligem')
        for k in range(9):
            anim('Rolo de fumaça',nuvem(fum,borda,12),lambda t:(polar(k*2.4+.06*t,1.1,.34+.26*sin(.12*t+k)+.47*(k%3)),.34*janela(t,12,26,71,85),rot(t*3,0,k*37)))
        if gas:
            for k in range(2):giro('Névoa',G().arc(O,.76,.051,MID,start=k*pi,end=(k+2)*pi,dy=1.66),O,1,6)

# Yuki Yuki • ordem dos blocos por índice i
# [0] Z — Rajada de Neve (bruma)
#     Lançar uma rajada de neve gelada que causa dano e reduz a velocidade dos inimigos
#     alcançados.
# [1] X — Pilar Congelante (terra)
#     Fazer pilares de gelo crescerem ao redor do alvo para prendê-lo e congelá-lo.
# [2] C — Nevasca (giro)
#     Criar uma nevasca ao redor do usuário para reduzir a visão e a velocidade dos adversários e causar dano
#     contínuo aos que permanecerem na tempestade.
# [3] F — Forma de Neve (gelo)
#     Assumir a Forma de Neve para aumentar mobilidade e resistência e liberar ataques
#     congelantes.
if nome=='yuki':
    if i==0:
        jato('b3deff+0.8',.13)
        for j in range(38):
            p=alvo+polar(j*2.4,.91*sin(j),.81*sin(4*j))
            a=13+j%19
            viajar('Agulha de gelo',cristal(C if j%3 else B),(.18,-.68,1.04),p-Y*.64,a,a+20,.51,rot(89+13*sin(j),0,9*cos(j)))
        pico=34;cam=(-68,14,6.78,1.84,1.01)
    if i==1:
        cam=(-48,17,6.83,1.42,1.28);pico=36
        for j in range(16):
            a=tau*j/16;v=polar(a,.862,.01)-Y*2.45
            fx('Pilar facetado',cristal(['508ee8','89cfff','baeaff'][j%3]),v,1.27+.99*cos(a*3)**2,rot(0,19,360*j/16),14+j%6,24+j%10)
        onda((0,-2.45,.03),1.57)
    if i==2:
        cam=(-21,17,6.45,0,1.15)
        for j in range(7):
            g=G().arc(O,1.96-j*.084,[.006+.026*sin(k*pi/48) for k in range(49)],H if j%2 else MID,start=j,end=j+4.9,dy=.7)
            for k in range(14):g.put(cristal(),polar(k*2.4,1.16+rng.random(),rng.random()*.67),rot(65,23,k*137),rng.uniform(.11,.36))
            giro('Faixa de nevasca',g,(0,0,.25*j),1,8+j)
    if i==3:
        cam=defesa();corpo_cor('a7d9ff','10b5ff+3','neve')
        for k in [-1,1]:
            g=G()
            for j in range(11):g.put(cristal(),polar(j*2.4,.109),rot(0,k*(34+j*6),sin(j)*43),.31+.16*sin(j*4)**2)
            prender('Ombreira de gelo',g,'UpperArm_R' if k==1 else 'UpperArm_L',q=rot(45))
def ampulheta():
    g=aro(.287,.014 if i==1 else .019,MID,frente)
    for k in (-1,1):
        g.line((-.112,0,k*.163),(.112,0,k*.163),.021,H)
        for s in (-1,1):g.line(O,(s*.092,0,k*.14),.013,H)
        g.line((0,0,k*.129),(0,0,k*.058),[.067,.002],MID,5)
    return g
def relogio():
    g=aro(1.53,.028,MID,frente).arc(O,1.17,.014,H,frente)
    for k in range(60):
        q=rot(0,k*6)
        g.line(q@(Z*(1.38 if k%5 else 1.23)),q@(Z*1.49),.016 if k%5 else .025,H,6)
    for j,num in enumerate(('XII','III','VI','IX')):
        q=rot(0,j*90);v=q@Z*.954
        for k,ch in enumerate(num):
            p=v+q@X*((k-(len(num)-1)*.5)*.127)
            for ang in ([-30,30] if ch=='X' else [0]):
                dl=q@rot(0,ang)@Z*.113
                if ch=='V':
                    for d in [-1,1]:g.line(p-dl,p+dl+q@X*(.06*d),.017,H)
                else:g.line(p-dl,p+dl,.015,H)
    return g

# Noro Noro • ordem dos blocos por índice i
# [0] Z — Tiro Noro Noro (tiro)
#     Disparar um feixe de lentidão para atingir um inimigo à distância e reduzir sua
#     velocidade.
# [1] X — Anel de Lentidão (anel)
#     Expandir anéis de energia ao redor do usuário, desacelerando os inimigos que a frente
#     circular alcançar.
# [2] C — Marcação Noro Noro (apontar)
#     Marcar uma vítima específica com lentidão intensa por alguns segundos. A marca deve
#     continuar identificando o mesmo inimigo enquanto ele se move.
# [3] V — Explosão de Tempo (relogio)
#     Liberar uma explosão temporal ampla que causa forte lentidão em vários adversários na
#     região atingida.
if nome=='noro':
    if i==0:
        jato(MID,.096)
        # Três espirais transversais viajam junto com o tiro.
        for k in range(3):
            g=G().tube([polar(.218*j,.009*j) for j in range(42)],.026,MID,7)
            g.arc(O,.406,.015,H,start=.8,end=4.9)
            viajar('Pulso em espiral',g,(.04,-.78,1.17),alvo,14+5*k,31+5*k,
                   .84+k*.16,rot(90,45*k))
        g=G().tube([polar(.245*k,k*.005) for k in range(62)],.031,H)
        anim('Espiral',g,lambda t:(mao(t),janela(t,13,18,39,51),frente@rot(0,0,t*19)))
        fx('Lentidão',ampulheta(),alvo+Z*.77,1.29,q=rot(0,0,-17),a=24,b=33)
        surto(alvo,.57,H,26,45)
    if i==1:
        cam=(-27,23,7.09,0,.91)
        for k in range(4):
            pulso((0,0,.074),2.98,12+k*4,46+k*4,MID if k%2 else H,w=.012)
            fx('Marca de área',ampulheta(),polar(k*pi/2+.35,1.82,1.41),.84,rot(0,0,-27),21+k*2,29+k*2)
        pico=38
    if i==2:
        fx('Selo de lentidão',ampulheta(),alvo+Z*.49,2.04,rot(0,0,-17),18,26)
        for k in range(4):
            viajar('Eco temporal',aro(.53,.013,MID,frente),alvo-Y*.63,alvo+Y*.33,15+5*k,38+5*k,.97,rot(0,0,-24))
        onda((0,-3.21,.059),.96)
    if i==3:
        cam=(-154,11,7.8,1.62,1.66);p=V((0,-2.46,1.45))
        fx('Mostrador',relogio(),p,1,rot(0,0,180))
        for j in range(2):anim('Ponteiro',G().line(O,Z*(.72+j*.39),[.046,.014],H).ball(O,.072,MID),lambda t:(p,janela(t,12,22,N-19,N-7),rot(0,-(65+j*338)*e(t,14,43)-j*70,180)))
        onda((0,-2.46,.049),2.6);surto(p,1.98,MID,28,49)

# Oto Oto • ordem dos blocos por índice i
# [0] Z — Onda Sonora (onda)
#     Emitir ondas sonoras concêntricas que avançam a partir da mão e atingem os inimigos no
#     caminho.
# [1] X — Explosão Sônica (estouro)
#     Produzir um estrondo concentrado num ponto à frente e liberar uma explosão sônica de
#     alta intensidade na área.
# [2] C — Projéteis Musicais (notas)
#     Enviar projéteis em forma de notas musicais que perseguem inimigos e explodem ao
#     contato.
# [3] V — Onda Sônica Massiva (grande)
#     Varrer uma faixa ampla à frente com uma onda sonora colossal, causando dano elevado e
#     empurrando os inimigos alcançados.
if nome=='oto':
    if i==0:
        for k in range(8):
            anim('Onda harmônica',aro(1,.023,H if k%2 else MID,frente),lambda t:((0,-.78-k*.381-.23*sin(.34*t),1.07),(.269+.117*k)*janela(t,13+k*2,18+k*2,39+k,48+k),Q()))
        surto(alvo,.67,MID,27,43);pico=35
    if i==1:
        cam=(-56,14,7.21,2,1.16)
        for k in range(4):
            pulso(alvo-Z*.72,1.95,19+k*2,45+k*2,MID if k%2 else H,vertical)
        onda((0,-3.21,.049),1.93)
        surto(alvo-Z*.67,2.29,H,21,43,54);pico=32
    if i==2:
        g=G()
        # As colcheias têm bordas coloridas e hastes claras nas duas faces.
        for x in (-.126,.126):
            g.ball((x-.056,0,-.14+x*.32),(.144,.053,.102),MID,14,rot(0,-21))
            g.line((x,0,-.136+x*.32),(x,0,.212+x*.32),.041,L)
            g.ball((x-.056,0,-.14+x*.32),(.111,.075,.074),H,14,rot(0,-21))
            for lado in (-1,1):
                g.line((x,lado*.034,-.136+x*.32),(x,lado*.034,.212+x*.32),.018,H)
        for z in (.15,.218):g.line((-.13,0,z-.042),(.13,0,z+.042),.025,MID)
        for k in range(7):
            a=12+4*k
            viajar('Colcheias',g,(.18,-.63,1.12),alvo-Y*.51,a,a+23,1.31,rot(0,-12+7*sin(k),-16),V((1.03*sin(k*2.39),0,.51+.36*cos(k*2.39))))
            surto(alvo,.44,H,a+21,a+32,12)
        pico=37
    if i==3:
        cam=(-158,9,7.3,1.32,1.41)
        for k in range(8):
            g=G().arc(O,1,.012,H if k%2 else MID,frente,0,pi,72)
            for j in range(43):
                v=V((cos(j*pi/42),0,sin(j*pi/42)))
                g.line(v,v*(1.032+.089*sin(j*3.6)**2),.004,H)
            anim('Arco de pressão',g,lambda t:((0,-.65-k*.41,.056),(.57+k*.302)*janela(t,12+2*k,21+2*k,46+k,55+k),Q()))
        onda((0,-2.4,.04),2.65);pico=40
def elo(realce=False):
    g=G()
    for k in (-1,1):
        g.line((-.041,0,k*.048),(.041,0,k*.048),.026 if realce else .018,'674c80#',7)
        if realce:
            g.line((-.049,0,k*.067),(.049,0,k*.067),.011,'cf8cff+1.4',6)
        g.arc((k*.041,0,0),.048,.018,'473557#',frente,-pi/2 if k>0 else pi/2,pi/2 if k>0 else 1.5*pi,8)
    return g
def corrente(n=18,altura=0,realce=False):
    g=G()
    for j in range(n):
        x=j/(n-1);a=4*altura*(1-2*x)
        g.put(elo(realce),(x*(n-1)*.131,0,altura*4*x*(1-x)),rot(90*(j%2),-math.degrees(math.atan(a/(.131*(n-1))))))
    return g
def grade(l):
    g=G()
    for k in [-1,1]:
        for h in [.08,1.94]:
            g.box((0,l*k,h),(l*2+.14,.146,.185),'574272#')
            g.box((l*k,0,h),(.146,l*2+.14,.185),'574272#')
        for j in range(7):
            v=l*(j/3-1)
            for x,y in [(v,l*k),(l*k,v)]:
                g.box((x,y,1),(.082,.082,1.9),'353352#')
                if j%2==0:g.line((x,y,2),(x,y,2.27),[.094,.001],'31234d#',5)
    return g

# Ori Ori • ordem dos blocos por índice i
# [0] Z — Algemas Negras (tiro)
#     Lançar algemas negras e imobilizar um inimigo. As correntes fazem a ligação visual entre
#     a mão do usuário e a vítima capturada.
# [1] X — Gaiola de Ferro (terra)
#     Erguer uma gaiola de ferro ao redor do alvo para limitar o espaço em que ele pode se
#     mover.
# [2] C — Correntes de Repressão (puxar)
#     Prender vários inimigos com correntes independentes e trazê-los para perto do usuário.
# [3] V — Prisão Absoluta (selar)
#     Fechar uma prisão reforçada em uma região maior, retendo em conjunto os inimigos
#     capturados durante o fechamento.
if nome=='ori':
    if i in (0,2):
        for k in ([0] if i==0 else [-1,0,1]):
            def ancora(t):return V((k*1.08,-3.48+1.31*e(t,36,51)*(i==2),.91))
            for h in (-1,1):
                g=corrente(22,h*(.34 if i==0 else .61),True)
                def cabo(t):
                    p=mao(t);v=ancora(t)-p
                    return p,(v.length*e(t,14,27)/2.751,1,1) if 15<=t<N-14 else .0001,X.rotation_difference(v)
                anim('Corrente',g,cabo)
            g=G()
            for j in range(22):g.put(elo(True),polar(tau*j/22,.451,.14*sin(j*.58)),rot(j*90,0,j*360/22+90))
            if not i:
                g.arc(O,.298,.093,'2b1d42#',frente).arc(O,.397,.029,MID,frente)
                g.arc(O,.206,.018,H,frente)
                g.box((0,-.23,-.12),(.214,.153,.191),'645277#')
            anim('Algema',g,lambda t:(mao(t).lerp(ancora(t),e(t,14,28)),janela(t,13,19,N-19,N-10),rot(12,0,-18)))
            pulso(ancora(28),.75,24,41,MID,vertical)
            if not i:
                # Os dois arcos se fecham ao redor da algema no destino.
                g=G()
                for lado in (0,pi):
                    g.arc(O,.55,[.003+.043*sin(pi*m/48) for m in range(49)],
                          'b751fe+1.5',start=lado,end=lado+2.64)
                    g.arc(O,.59,.012,H,start=lado+.62,end=lado+2.4)
                giro('Trava da algema',g,ancora(28),1,9,21,27,36,45,q=frente)
        if i:cam=(-42,23,6.43,1.66,.83)
    else:
        l=.8 if i==1 else 1.247;p=V((0,-2.53,.02));cam=(-34,16,6.68,1.65,1.22)
        anim('Cela',grade(l),lambda t:(p,(1,1,e(t,17,30)) if 16<=t<N-12 else .0001,Q()))
        onda(p,l*1.59);chuva(p,l*1.29,n=28,z=2.04)
        if i==3:
            for k in (-1,1):
                fx('Trava cruzada',corrente(24),p+V((-l,l+.09,1-k*.89)),q=rot(0,-k*36),a=26,b=34)
            g=G().box(O,(.54,.165,.61),'8d769f#').ball((0,.096,.066),.108,'140f1f').box((0,.096,-.096),(.104,.056,.218),'140f1f')
            fx('Fechadura',g,p+V((0,l+.198,1)),a=31,b=37)
            cam=(-141,14,7.08,1.55,1.11);pico=41
def punho():
    g=G().box(O,(.69,.59,.57),'e8a4d0',bevel=.16)
    for j in range(4):g.box((-.308+.206*j,-.22,.037),(.212,.421,.64),['ffe0ee','ffcced'][j%2],bevel=.21)
    g.box((.117,-.044,-.27),(.52,.327,.247),'fff3f9',rot(0,-9,21),.22)
    for j in range(3):g.arc((0,.207+j*.112,0),.33-.051*j,.089,'ffdbeb',frente)
    return g
def poca(h,r):
    g=G().ball(O,(1,1,.059),h,28)
    for j in range(17):
        g.ball(polar(j*tau/17,.887),(.227,.24,rng.uniform(.04,.127)),h,12)
    return g
def lodo(g,h,h2):
    for j in range(6):
        v=polar(j*2.4,rng.uniform(.14,.42))
        g.tube([v,v-Z*.16,v-Z*rng.uniform(.22,.57)],[.12,.062,.023],h)
        g.ball(v,(.092,.107,.147),h2,10)
    return g

# Mochi Mochi • ordem dos blocos por índice i
# [0] Z — Punho Elástico de Mochi (soco)
#     Esticar o braço de mochi para acertar um soco pesado à distância e arremessar o alvo na
#     direção do golpe.
# [1] X — Lanças de Mochi (terra)
#     Fazer lanças de mochi emergirem do solo em sequência. Os alvos alcançados pela erupção
#     devem sofrer dano em área e ser derrubados.
# [2] C — Domínio Pegajoso (campo)
#     Espalhar uma superfície pegajosa que desacelera inimigos e os deixa vulneráveis a
#     ataques enquanto permanecem na área.
# [3] V — Metralhadora de Mochi (combo)
#     Bombardear um alvo com socos de várias direções e, no fim da sequência, envolvê-lo em
#     mochi para prendê-lo por alguns segundos.
# [4] F — Corpo de Mochi (massa)
#     Assumir o Corpo de Mochi mostrado na prancha. O volume dos braços, do peito e dos punhos
#     cresce e comunica a elasticidade da massa. A prancha deixa os bônus dessa forma em
#     aberto.
if nome=='mochi':
    if i==0:
        cam=(-64,12,6.68,1.81,1.03)
        def destino(t):return mao(t).lerp(alvo-Y*.35,janela(t,14,26,35,47))
        g=G().tube([O,Z*.13,Z*.66,Z*.87,Z],[.128,.147,.101,.236,.33],'ffd7ed',16)
        for j in range(5):
            g.tube([polar(j*1.25+k*.12,.127+.084*(k/8)**3,k/8) for k in range(9)],.018,'ffffff')
        linha('Braço elástico',g,mao,destino,1,13,16,45,50)
        anim('Punho gigante',punho(),lambda t:(destino(t),1.26*janela(t,14,25,35,48),rot(0,13,-8)))
        surto(alvo-Y*.6,1.06,MID,24,42);pico=29
    if i==1:
        for j in range(17):
            v=V((.84*sin(3.86*j),-.72-j*.179,.023))
            g=G().tube([O,Z*.22,Z*.63,Z],[.179,.213,.117,.0001],['ffe1f1','ecadd4','fff6fc'][j%3],9)
            g.line((0,-.19,.25),(0,-.07,.78),[.034,.005],H)
            fx('Estaca',g,v,rng.uniform(.89,1.96),rot(26,j%6*5-11),12+j,19+j)
        fx('Manto',poca('f7b9d9',1),(0,-2.29,.021),(1.19,1.76,.93));pico=37
        cam=(-57,15,7.28,1.92,1.05)
    if i==2:
        cam=(-34,24,7.34,1.64,.87)
        fx('Domínio',poca('e8abd5',1),(0,-2.25,.026),(2.41,1.97,1))
        for j in range(6):
            p=polar(j*pi/3,1.42,.054)-Y*2.25
            g=G().tube([O,Z*.14,Z*.83,Z],[.42,.21,.115,.186],'ffcde5',12)
            g.put(lodo(G().ball(O,(.41,.4,.134),'ffdbf7'),'ffd4ed','ffdbf7'),Z,s=.83)
            fx('Coluna pegajosa',g,p,.81+.53*sin(j*2)**2,a=15+j,b=24+j)
            giro('Laço',G().arc(O,.432,.044,'fff2fe',end=pi*5,dy=.72),p,1,6,21,32)
    if i==3:
        cam=(-126,18,6.86,1.77,1.2)
        for j in range(18):
            a=13+j*2.63;p=polar(j*2.399,1.19)
            v=V((p.x,-1.16,1.31+p.y*.79))
            def fist(t):return v.lerp(alvo,u(t,a,a+16))
            anim('Soco múltiplo',punho(),lambda t:(fist(t),.75*janela(t,a-2,a+2,a+14,a+19),Y.rotation_difference(v-alvo)))
            anim('Extensão',G().line(O,Z,[.095,.19],'ffd8f7'),lambda t:(v,(1,1,(fist(t)-v).length) if a+1<t<a+15 else .0001,Z.rotation_difference(alvo-v)))
            surto(alvo,.66,H,a+13,a+26,9)
        giro('Amarra final',G().arc(O,.527,.074,'fff4fc',end=9*pi,dy=1.49),alvo-Z*.87,1,11,42,57,77,87)
        pico=51
    if i==4:
        cam=defesa();corpo_cor('ffe0f7',MID,'mochi')
        for k in [-1,1]:
            prender('Manopla de massa',punho(),'Wrist_R' if k==1 else 'Wrist_L',(0,0,-.182),.61,q=rot(90))
            for j in range(3):
                g=G().ball(O,(.25,.168,.13),'ffe7f3',16,rot(0,-11*k))
                prender('Peitoral de mochi',g,'Chest',(.15*k,-.11,.087-.152*j))

# Numa Numa • ordem dos blocos por índice i
# [0] Z — Prisão de Pântano (prender)
#     Criar uma poça de pântano sob o inimigo e conter seu deslocamento com lama que sobe ao
#     redor do corpo.
# [1] X — Jato Lamacento (bruma)
#     Projetar uma rajada de lama em linha frontal. A força visual vem da massa concentrada
#     lançada pela mão.
# [2] C — Mergulho no Pântano (mergulho)
#     Afundar o próprio corpo na lama, deslocar-se pelo pântano e emergir no destino. É um
#     recurso de mobilidade.
# [3] V — Monstro do Pântano (evocar)
#     Erguer uma criatura de lama de grande porte e usar os braços pesados para atacar a
#     região à sua frente.
if nome=='numa':
    mud='695315#';luz='aa9125#'
    if i==0:
        fx('Poça',poca(mud,1),(0,-2.67,.03),1.42)
        for j in range(4):
            g=G().arc(O,.59+.053*j,.162,mud,start=j*2,end=j*2+5.3,dy=.26)
            g.put(lodo(G(),mud,luz),polar(j*2,.59),s=.68)
            giro('Laço do pântano',g,(0,-2.67,.17+j*.247),1,4+j,a=13+j*2,b=24+j*2)
    if i==1:
        for j in range(7):
            g=G().tube([polar(j*1.1+k*.23,.04+k*.016,k/12) for k in range(13)],[rng.uniform(.064,.128) for _ in range(13)],luz if j==2 else mud,8)
            linha('Jato viscoso',g,mao,lambda t:alvo,1,15,27)
        for j in range(24):
            v=polar(2.4*j,.73,sin(j*2)*.81)
            viajar('Respingo',G().ball(O,(.041,.138,.048),luz if j%3==0 else mud,8),(.17,-.84,1.02),alvo+v-Y*.62,13+j%16,37+j%16,1,rot(j*5),Z*.28)
    if i==2:
        cam=(-51,17,5.28,1.34,.54)
        fx('Trilha',poca(mud,1),(0,-1.39,.02),(.89,2.13,1.29),a=6,b=18,c=77,d=88)
        for j in range(5):
            anim('Marola',aro(.316+j*.112,.041,luz if j%2==0 else mud),lambda t:((0,osso(t,'Torso').y,.079+.023*sin(.33*t+j)),janela(t,14,22,68,81),Q()))
        prender('Olhar',G().box(O,(.38,.02,.166),'271d12').box((.085,-.017,0),(.091,.01,.031),'fff7c2+2',rot(0,-18)).box((-.085,-.017,0),(.091,.01,.031),'fff7c2+2',rot(0,18)),'Head',(0,-.207,.21))
    if i==3:
        cam=(-158,14,7.55,1.44,1.39);p=V((0,-2.72,.067))
        fx('Lama',poca(mud,1),p,(2.49,1.37,1.38))
        g=G().tube([O,Z*.32,Z*1.39,Z*1.97],[1.37,.81,.72,.61],mud,18)
        g.ball(Z*1.94,(.73,.62,.82),mud,20)
        for k in (-1,1):
            g.ball((k*.264,.58,2.01),(.193,.063,.072),'fff3bf+2',12,rot(0,-k*24))
            g.put(lodo(G(),mud,luz),(.38*k,.42,1.64))
            arm=G().tube([O,(k*.63,0,.27),(k*1.07,.23,.01),(k*1.37,.61,-.31)],[.38,.404,.362,.38],mud,14)
            hand=V((k*1.39,.67,-.32));arm.ball(hand,.425,mud)
            for j in range(4):
                v=hand+X*(j-1.5)*.24
                arm.tube([v,v+Y*.33,v+Y*.51-Z*.21,v+Y*.45-Z*.526],[.142,.146,.106,.029],mud)
            anim('Garra de lama',arm,lambda t:(p+V((k*.51,0,1.73)),janela(t,21,37,66,84),rot(19-49*janela(t,39+k*6,53+k*6,62,77))))
        fx('Colosso de lama',g,p,1,Q(),14,32,68,84);pico=44
# Fortaleza de dois estágios. Bastiões, artilharia e estandartes em malhas editáveis.
pedra='a6adbf';dente='d5daea';junta='69718b';ouro='edb337#'
def torre(bandeira=True):
    g=G().line(O,Z*.89,[.293,.244],pedra,16)
    for z in (.08,.47,.82,.91):
        g.line(Z*z,Z*(z+.057),.327 if z>.8 else .302,dente,16)
    for j in range(10):
        g.box(polar(j*pi/5,.267,1.028),(.114,.106,.148),dente,rot(0,0,j*36))
        if j%2==0:g.box(polar(j*pi/5,.271,.693),(.029,.066,.142),'282840',rot(0,0,j*36))
    if bandeira:
        g.line(Z*.92,Z*1.473,.023,ouro).ball(Z*1.48,.04,ouro)
        g.put(G().prism([(0,0),(.24,.06),(.51,-.022),(.39,-.098),(.51,-.18),(.26,-.122),(0,-.169)],.026,'bc1836'),Z*1.41)
    return g
def brasao():
    g=G().prism([(-.21,.32),(.21,.32),(.21,-.361),(0,-.23),(-.21,-.361)],.044,'a71938')
    for k in (-1,1):
        g.box((k*.208,-.013,0),(.033,.04,.673),ouro)
        g.box((0,-.039,.015),(.286,.021,.036),dente,rot(0,36*k))
    return g.ball((0,-.068,.072),(.075,.033,.081),ouro,12)
def muralha():
    g=G().box(O,(4.06,.41,1.61),junta)
    for j in range(8):
        for k in range(10):
            g.box((-.20*9+k*.4+.08*(j%2),-.159,-.7+.2*j),(.393,.185,.195),pedra if (j+k)%4 else '929cb5')
    for k in range(14):g.box((-1.89+.29*k,0,.891),(.171,.435,.25),dente)
    g.box((0,0,.756),(4.19,.519,.121),dente)
    for k in (-1,1):
        g.put(torre(),(k*1.86,0,-.8),s=2.075)
        g.put(brasao(),(k*.86,-.303,.25),s=1.35)
    return g

# Shiro Shiro • ordem dos blocos por índice i
# [0] F_etapa_1 — Castelo Humano (forte)
#     Primeiro estágio de F. Transformar o corpo em Castelo Humano, aumentando defesa, porte e
#     força. Na prancha original essa forma aparece em Z.
# [1] X — Muralha do Castelo (muro)
#     Erguer uma muralha larga com torres para proteger a área atrás do usuário e bloquear
#     ataques que venham de frente.
# [2] C — Canhões da Fortaleza (canhao)
#     Abrir os canhões da fortaleza e disparar uma salva de longa distância. Cada boca de fogo
#     tem seu próprio recuo e sua própria bala.
# [3] F_etapa_2 — Castelo Gigante (gigante)
#     Segundo estágio de F. Assumir o Castelo Gigante e avançar com massa suficiente para
#     esmagar inimigos no caminho. A prancha coloca essa transformação em V.
if nome=='shiro':
    if i==1:
        cam=(-147,14,8.29,.97,1.52)
        anim('Bastiões',muralha(),lambda t:((0,-1.32,.845*janela(t,12,29,42,56)),(1,1,janela(t,12,29,42,56)) if 12<t<56 else .0001,rot(0,0,180)))
        for j in range(9):
            fx('Poeira de pedra',nuvem('d1b481','ffe7b2',8),(-2+j*.51,-1.01,.12),.324,a=13+j,b=24+j,c=34+j,d=49+j)
        pico=34
    else:
        big=i==3
        cam=(-19,11,8.85,.64,1.98) if big else (-27,13,4.98,0,1.08)
        def vest(label,g,n,off=O,q=Q()):
            # O segundo estágio abre a muralha pelas costas e aumenta as proporções.
            esc=1.88 if big else 1
            def pose(t):
                v=osso(t,n,off);base=V((0,osso(t,'Torso').y,0))
                return base+(v-base)*esc,esc*janela(t,10,26,N-20,N-7),poses[t][0][n].to_quaternion()@q
            anim(label,g,pose)
        g=G().box(O,(.74,.59,.578),pedra)
        for j in range(5):g.box((-.328+j*.164,-.261,.33),(.098,.14,.137),dente)
        g.put(brasao(),(0,-.312,-.04),s=.65)
        for k in (-1,1):
            g.put(torre(),(k*.449,.086,.062),s=.67 if not big else .84)
            g.box((k*.416,0,.019),(.343,.588,.126),ouro)
            if big:g.put(torre(),(k*.242,.3,.26),s=.752)
        vest('Fortaleza',g,'Chest',(0,0,-.101))
        g=G().box(O,(.464,.466,.429),junta).box((0,-.238,.013),(.352,.034,.265),'323046')
        g.box((0,0,.21),(.58,.58,.11),dente)
        for j in range(8):g.box(polar(j*pi/4,.258,.296),(.107,.116,.159),pedra,rot(0,0,j*45))
        for k in (-1,1):g.box((k*.082,-.267,.041),(.092,.025,.027),H,rot(0,-k*18))
        vest('Coroa de ameias',g,'Head',(0,0,.157))
        for k,su in [(-1,'_L'),(1,'_R')]:
            for j,bone in enumerate(('UpperArm','ForeArm','Thigh','Shin')):
                g=G().box(O,(.312,.319,.337),pedra).box((0,0,.098),(.323,.33,.06),ouro if j<2 else junta)
                if j==1:
                    for l in range(3):g.box((l*.107-.107,-.033,-.168),(.104,.294,.161),dente)
                if j==3:g.box((0,-.041,-.113),(.35,.395,.155),junta)
                vest('Couraça • '+bone,g,bone+su,(k*(.155 if j<2 else .104),0,-.134))
        if i==2:
            cam=(-54,14,7.63,1.49,1.08);pico=44
            for j in range(4):
                a=24+j*8;v=V(((1 if j%2 else -1)*(.38 if j<2 else .16),-.32,1.23 if j<2 else .95))
                g=G().line(O,-Y*.617,[.114,.085],'232338#',14)
                for d in [.091,.326,.586]:g.line(-Y*d,-Y*(d+.061),.113,ouro,14)
                g.line(-Y*.64,-Y*.66,.072,'100e20',14)
                anim('Canhão',g,lambda t:(v+Y*.19*janela(t,a,a+2,a+2,a+7),janela(t,13,22,65,77),Q()))
                boca=v-Y*.67
                surto(boca,.576,H,a-3,a+10,21)
                viajar('Bala',G().ball(O,.129,'212336#').line(O,Y*.66,[.09,.001],'ff8a1b+2'),boca,boca-Y*3.38-Z*.52,a,a+17,1,Q(),Z*.25)
                fx('Fumaça',nuvem('8b8390','d2c9bf',7),boca-Y*.27,.32,a=a,b=a+5,c=a+8,d=a+16)
        else:
            onda((0,0,.03),2.16 if big else 1.45)
            if big:
                for j in range(19):
                    a=18+j*2.35
                    viajar('Escombros',G().box(O,.119+j%3*.046,junta),(.41*(-1)**j,-.61,.09),((1.1+.43*sin(j))*(-1)**j,-1.54,.02),a,a+16,1,rot(j*14,j*27),Z*(.54+.27*cos(j)))
