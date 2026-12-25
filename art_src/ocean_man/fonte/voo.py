"""F • Corrente do Stand (23/12/2026, no lugar da Passagem das Marés): o capitão voa deitado numa corrente d'água com o Stand à esquerda.
Decolagem 0–20, LAÇO 20–64 (44 quadros, como o da onda), saída 64–92. O deslocamento é do jogo; a cauda de água daqui só existe no estúdio."""
marujo_original=marujo
def marujo(modo='guarda',ar=False,k=0):
    if modo!='voa':return marujo_original(modo,ar,k)
    p=marujo_original('guarda',False,0)
    p.update(peito=orienta(9*k,(.09*k,.1,1)),cabeca=orienta(-5*k,(0,.78,1)))
    lado(p,'d',(.24+.05*k,-.34,1),(.06,-.2+.07*k,1))
    lado(p,'e',(-.52,.16-.1*k,-1),(-.3,.1,-1))
    for l,x in [('e',-1),('d',1)]:
        p['coxa_'+l]=V(.13*x,.1+.13*k*x,-1)
        p['canela_'+l]=V(.07*x,.34-.17*k*x,-1)
        p['pe_'+l]=V(.05*x,.12,-1)
        for onde in 'ft':
            for i in (1,2):p[f'aba{i}_{onde}{l}']=V(.2*x,.2+.13*k*(-1)**i,-1)
    return p

def cauda():
    a=Forma()
    ys=np.linspace(-.3,6.4,40)
    for i in range(7):
        r=lambda y:.12+.44*min(1,max(0,y+.3)/2.1)
        pts=[Q((r(y)*cos(i*tau/7+y*1.3),y,r(y)*sin(i*tau/7+y*1.3))) for y in ys]
        a.tubo(pts,[.02+.13*sin(pi*(j+.6)/41) for j in range(40)],(0,1,10,0,2,10,1)[i],7)
    return a.malha('Cauda da corrente')

def voo_do_stand():
    H=1.35
    def sobe(t):return float(np.interp(t,[0,7,20,64,78,N],[0,0,H,H,.25,0]))
    def deita(t):return float(np.interp(t,[0,7,18,64,76,N],[0,0,68,68,8,0]))
    for t in (0,6,10,14,*range(20,65,4),70,76,84,N):
        z=alt+sobe(t);k=sin(W*t)
        voando=14<=t<=70
        pirata(t,'voa' if voando else 'prepara' if t in(6,76) else 'chama' if t==10 else 'pose',0,z,k=k,ar=False)
        fx(cap.raiz,t,(0,0,z+apoio),r=(radians(deita(t)),0,radians(7*k) if voando else 0))
        if voando:stand(t,'voo',x=.98+.07*k,y=-.16+.1*cos(W*t),z=z-.18+.08*sin(2*W*t),rx=deita(t)*.6)
        else:stand(t,{0:'',6:'comprime',10:'alto',76:'freia',84:'chama'}.get(t,'pose'),x=.78 if t else .64,y=.24,z=z+.21,rx=deita(t)*.6)
    alvo(0,-6.5,0);alvo(N,-6.5,0)
    # O jato da partida e os anéis que ficam para trás.
    for t,r in ((7,1.2),(80,.9)):ondas(t,(0,0,.05),min(r,1.2)) if t+22<N else choque(t,(0,.1,.35),.8)
    for t in range(8,69,4):
        o=reutilizar('Anel da corrente',onda,t,t+18)
        for j in range(0,19,2):
            u=j/18
            fx(o,t+j,(.3*sin(W*(t+j)*2)*u,-.7+4.6*u,alt+sobe(t)+.5-.25*u),max(.001,(.2+.62*u**.6)*min(1,(1-u)*4)),(pi/2,0,W*2*(t+j)))
    for i in range(2):
        b=efeito('Espiral da corrente',funil,8,72)
        for t in range(8,73,2):
            s=min(1,(t-7)/9,(73-t)/8)
            fx(b,t,(.45*i,.5,alt+sobe(t)+.55),(max(.001,.72*s),max(.001,.72*s),max(.001,1.5*s)),(-pi/2,W*2*t+i*pi,0))
    for i,t in enumerate(range(8,69,2)):
        i%=22
        o=reutilizar('Respingos',pingos,t,t+14)
        for j in range(0,15,2):
            u=j/14
            fx(o,t+j,((.5+.5*u)*cos(i*2.4)+.4,-.5+3.4*u,alt+sobe(t)+.55+(.5+.4*u)*sin(i*2.4)-.9*u*u),max(.001,.95*sin(pi*u)),(2*u,i,0))
    c=obj('Estúdio • cauda da corrente',cauda(),col=FILMAGEM)
    for f in (1,inicio+7,inicio+76,inicio+N):key(c,f,(0,0,0),.0001)
    for t in range(8,76,2):
        s=max(.0001,min(1,(t-7)/12,(76-t)/10))
        key(c,inicio+t,(.3,.2,alt+sobe(t)+.5),(s,s,s),(0,W*2*t,0))

direcao_do_clique=direcao
def direcao(c):
    if not c['acao'].startswith('F_'):return direcao_do_clique(c)
    h=alt+1.35
    gravar_planos(c,[(0,'Decolagem',((-150,14,6.6,.1,1.4+alt),(-142,12,7,.2,1.3+h))),
        (20,'Corrente',((-128,16,7.6,.7,1+h),(-60,14,7.6,.7,1+h))),
        (66,'Retomada',((-60,12,6.8,.2,1.3+alt*.8),(-40,9,6.4,0,1.25+alt)))],[])
