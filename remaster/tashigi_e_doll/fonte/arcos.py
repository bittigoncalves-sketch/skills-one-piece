"""Os arcos têm profundidade no avanço e curvatura transversal de ombro a ombro."""
if corte:
    g=eco(8)
    motion('Passo relâmpago',g,8,18,lambda t:(raiz(8)*(1-resto(t,15,19)**.4)-Y*.039*(t-8),resto(t,15,19)**.4,Q()))
def ponto(t,v):return mao(t,1)+poses[t]['espada']@fio(v)
azul='1264e4+0.62'
ciano='29cbff+1.15'
neve='e6fcff+1.5'
# O fio emite um reflexo desde o colar até a ponta.
reflexo=G().tube([fio(v)+X*.017*(1-v**6) for v in np.linspace(.04,1,23)],.006,'bdedff+0.84',6)
motion('Fio',reflexo,1,N-1,lambda t:(mao(t,1),1,poses[t]['espada']))
if i>2:
    disparo=16 if tiro else 15
    # Pontos reais do terço externo da lâmina. A fita acompanha a espada e se contrai pela cauda.
    for t in range(disparo-4,disparo+8):
        g=G()
        for v,larg,cor in [(1,.022,neve),(.89,.043,ciano),(.77,.022,azul)]:
            pts=[ponto(f,v) for f in range(max(disparo-5,t-4),t+1)]
            pts=[pts[0].lerp(pts[1],.2),*pts[1:]]
            curva=[]
            for a,b in zip(pts,pts[1:]):
                delta=b-a
                curva.extend([a+delta*m-Y*(.075*delta.length*sin(pi*m)) for m in [0,.25,.5,.75]])
            fita(g,curva+[pts[-1]],larg*resto(t,disparo+3,disparo+8),cor)
        motion('Rastro • aço',g,t,t,lambda f:(O,1,Q()))
    # Um único crescente com face larga, dorso azul e ponta afilada.
    # A onda nasce na extremidade no quadro da soltura, sem outro arco parado.
    def crescente():
        g=G()
        # Quatro faixas compartilham a mesma seção, entre um fio branco
        # convexo e o dorso azul. A espessura se mantém na câmera de ombro.
        def perfil(v,d=0,z=0):
            return V((1.46*v,.91*v*v+d,.52*v*v-.77*d+z))
        verts=[]
        for v in np.linspace(-1,1,53):
            w=max(.002,(1-v*v)**.9)
            for d,z in [(-.043,0),(.038,-.069),(.143,-.078),(.293,-.014),(.204,.028),(.087,.084),(.023,.059)]:
                verts.append(perfil(v,d*w,z*w))
        g.grid(verts,7,53,neve)
        g.cols[-366:]=[neve]+[neve,ciano,azul,'164db6+0.41',ciano,'9feeff+1.1',neve]*52+[neve]
        for lado in [-1,1]:
            # Filetes de vento, com comprimento desigual e caudas afiladas.
            for j in range(3):
                v=lado*(.21+j*.265)
                pts=[perfil(v*(1+.12*t),.116+(.94-j*.26)*t,.053*sin(t*pi)+(.76-j*.2)*t)
                     for t in np.linspace(0,1,12)]
                fita(g,pts,.018-j*.003,neve if j!=1 else ciano)
            pts=[perfil(lado*t,-.077*(1-t),.034) for t in np.linspace(.26,.95,20)]
            fita(g,pts,.009,neve)
        return g
    # Um ponto especular percorre a lâmina antes do golpe.
    brilho=G()
    for eixo in [X,Z]:
        brilho.tube([-eixo*.135,O,eixo*.135],[.0001,.016,.0001],neve,4)
    motion('Reflexo • passagem',brilho,5,disparo-1,
           lambda t:(ponto(t,.18+.8*e(t,4,disparo-1)),janela(t,4,8,10,disparo),rot(0,18+t*4)))
    if tiro:
        origem=ponto(disparo,1)
        angulo=(1 if i in (5,8) else -1)*(24 if i<7 else 11)
        def onda(t):
            v=u(t,disparo,27)
            return origem.lerp(golpe(0),v),.25+.81*e(t,15,20),rot(0,angulo)
        motion('Corte aéreo • crescente',crescente(),disparo,27,onda)
        # A esteira se abre atrás do centro, sem um segundo projétil.
        for j in range(7):
            v=(-1)**j*(.17+.108*j)
            def desprender(t):
                p,esc,q=onda(t)
                atraso=u(t,17+j%3,28)
                pos=V((1.46*v,.91*v*v+.32+.84*atraso,.52*v*v+.21*atraso*(-1)**j))
                return p+q@pos*esc,.83*janela(t,16+j%3,20+j%3,23,28),q
            motion('Esteira • agulha',G().tube([O,Y*.19,Y*.56],[.001,.015,.0001],ciano if j%2 else neve,5),
                   17+j%3,27,desprender)
    else:
        def varredura(t):
            a=e(t,12,16)
            p=ponto(15,.94)+Y*(.45*(1-a)-.1*e(t,15,21))
            return p,(.24+.72*a)*(1-e(t,17,22)),rot(0,(-1 if ar else 1)*(32+11*a))
        motion('Corte • arco',crescente(),12,21,varredura)
    # Concentração de pequenos reflexos perto da ponta na preparação.
    for j in range(7):
        v=V((r.uniform(-.19,.19),r.uniform(-.18,.18),r.uniform(-.16,.16)))
        a=4+j%3
        motion('Faísca • têmpera',G().box(O,.027,ciano if j%2 else neve),a,12,
               lambda t:(ponto(t,.52+.46*u(t,a,12))+v*resto(t,a,12),janela(t,a-1,a+2,10,13),rot(t*17,t*12)))
    # Breve leque de estilhaços orientado transversalmente ao golpe.
    h=hits[0]
    for j in range(13):
        v=rot(0,360*j/13)@Z*r.uniform(.55,1.09)+Y*r.uniform(-.35,.44)
        g=G().tube([O,v*.16,v*.39],[.003,.021,.001],ciano if j%3 else neve,5)
        motion('Impacto • cristal',g,h,h+8,lambda t:(golpe(0)+v*u(t,h,h+8),resto(t,h+2,h+9),Q()))
