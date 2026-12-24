"""Emissão balística a partir da boca. O fogo já lançado não segue o alvo."""
for j in range(48):
    f=197+j
    rng_f=random.Random(107*j+201)
    a=poses[1][f]['boca']
    # Usar a previsão da mira com atraso. O jato passa atrás de Victor na esquiva.
    fim=poses[0][f-2]['centro']
    d=unit(fim-a)
    b=a+d*min(14.3,(fim-a).length+1.92)
    b.x=max(-11.07,b.x)
    b.z=max(.31,b.z-.72)
    g=G()
    # Os lóbulos crescem na frente do gás. As franjas laranja e rubras recuam em línguas.
    for k in range(10):
        ang=2.4*k+rng_f.uniform(-.62,.62)
        off=P(0,cos(ang),sin(ang))*(.027+.037*k)
        fase=rng_f.uniform(0,2*pi)
        if k<2:h='ffe482+2'
        elif k<6:h='ff8012+1.5'
        else:h='ec3609+0.95'
        l=rng_f.uniform(.37,.88)
        g.tube([off*.35-X*l*.78,off*.8-X*l*.33,off+Z*.094,off*1.33+X*l*.34+Z*.17,off*.97+X*l*.65+P(0,.14*cos(fase),.34)],
                [.009,.142,.179 if k<5 else .116,.082,.001],h,6)
    def jato(t):
        k=u(t,f,f+14)
        p=a.lerp(b,1-(1-k)**1.48)+Z*(.68*k**3+.073*sin(k*9+j)*k)
        tam=(.17+1.12*k)*(.8+.26*sin(j*2.346))*janela(k,0,.09,.72,1)
        return p,X.rotation_difference(d)@rot(18*sin(.47*t+j)),(tam*1.53,tam,tam)
    fx('Z • Chama turbulenta',g,f,f+14,jato)
    if j%2:continue
    g=G()
    for l in range(18):
        ang=rng_f.random()*tau
        off=P(rng_f.uniform(-1,1),sin(ang)*rng_f.random(),cos(ang)*rng_f.random())
        g.tube([off-X*rng_f.uniform(.06,.28),off,off+X*.031],[.002,.022,.003],rng_f.choice(['ff4a05+2','ffb527+2',luz]),4)
    def fagulha(t):
        v=u(t,f,f+23)
        p=a.lerp(b,min(1,1.6*v))+Z*(1.77*v*v+.13)
        return p,X.rotation_difference(d)@rot(41*v),(.23+v)*janela(v,0,.1,.71,1)
    fx('Z • Fagulhas',g,f,f+23,fagulha)
    if j%4:continue
    # Nuvens de fuligem que sobem por trás das chamas e deixam a trilha se dissipar.
    g=G()
    for k in range(5):
        g.ball(P(.31*cos(k*2.4),.29*sin(k*2.4),.073*k),rng_f.uniform(.13,.33),['4c3840','703731','583837'][k%3],8,smooth=False)
    fx('Z • Fuligem',g,f+11,f+29,lambda t:(b+Z*(.37+.094*(t-f-11))+Y*.36,rot(t,t),.89*pul(t,f+11,f+19,f+29)))
for f in [211,221,231,242]:
    p=poses[0][f-4]['centro']
    g=G()
    for j in range(41):
        d=P(rng.uniform(-.71,.71),rng.uniform(-.51,.51),0)
        v=P(.13,.02,rng.uniform(.28,1.06))
        g.tube([d,d+v*.44,d+v*.68-X*.06,d+v],[.045,.093,.064,.001],rng.choice(['ffac10+2','ff5606+1.3','fc3a0b+1']),5)
    fx('Z • Fogo no basalto',g,f,f+24,lambda t:(P(p.x,p.y,.03),rot(0,0,14*sin(t*.74)),janela(t,f,f+4,f+13,f+24)))
# O núcleo novo preenche o espaço entre duas emissões sem prender a frente ao personagem.
for j in range(5):
    g=G()
    for l in range(3):
        pts=[]
        for k in range(13):
            v=k/12
            a=v*(5+j)+l*2.094
            pts.append(P(v,.19*v*cos(a),.19*v*sin(a)+.032*v))
        g.tube(pts,[.022+.08*sin(pi*k/12) for k in range(13)],['ffdd64+1.5','ff8310+1.3','ff4306+1'][l],5)
    def ligacao(t):
        k=.18+j*.176
        a=poses[1][t]['boca']
        b=poses[1][t-round(k*5)]['boca'].lerp(poses[0][t-round(k*6)-2]['centro'],k*.83)
        return vector(a,b,.71+.26*sin(t*.8+j),t*(6+j))
    fx('Z • Fluxo quente',g,198+j,244+j,ligacao)
