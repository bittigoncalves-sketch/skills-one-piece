"""Encenação e áudio. Obstáculos e superfícies de demonstração ficam na coleção de estúdio."""
r=random.Random(534+i)
def pos(t,n='Raiz'):return poses[t][n]
def palco(nome,g,p):
    return motion(nome,g,0,N,lambda t:(p,1,Q()),True)
def anel(nome,p,h,raio,cor):
    g=G()
    for j in range(3):
        g.arc(O,1+j*.09,.019 if j==0 else .009,cor,start=2*j,end=2*j+1.8)
    motion(nome,g,h,h+10,lambda t:(p,raio*(.23+u(t,h,h+10)),rot(0,0,(t-h)*9)))
def estalo(p,h,cor):
    g=G()
    for j in range(16):
        v=unit((r.uniform(-.6,.6),r.uniform(-1,1),r.uniform(-1,1)))*r.uniform(.26,.72)
        g.tube([O,v*.36,v],[.024,.015,.0001],cor if j%2 else branco,5)
    motion('Contato',g,h,h+5,lambda t:(p-X*.065,resto(t,h,h+6),rot(7*(t-h))))
    motion('Resíduos',G().put(g,O,rot(21),1.22),h+1,h+6,lambda t:(p,.61*resto(t,h,h+7),rot(-12*t)))
som.iniciar(clip,659+i)
som.vento(0,N/30,.58 if acao in ('soru','geppo','dash_air') else .22,[-.25,.29],125,1790)
if acao in andar or acao in ('wall_run','climb'):
    for a in (1,N//2):
        som.pancada(a,.38 if acao in ('sprint','run') else .24,.16 if a==1 else -.16,1.8)
if acao in ('jump','land','roll','slide','vault','knockdown','get_up','ko'):
    h={'jump':5,'land':6,'roll':14,'vault':24,'ko':28,'knockdown':21}.get(acao,8)
    som.pancada(h,.49,0,.86)
    som.fragmentos(h,.19,.19,8)
    anel('Onda • apoio',pos(h)+Z*.022,h,.47,'ffc374+0.65')
if acao in ('soru','dash_air','geppo'):
    a=8 if acao=='soru' else 7
    b=13 if acao=='soru' else 21
    som.vento(a-3,.29,.79,[-.52,.6],221,5500)
    som.pancada(a,.57,-.32,.86)
    som.pancada(b,.66,.38,1.15)
    tom='c897ff+1.3'
    for j in range(10):
        off=V((r.uniform(-.38,.38),.15,r.uniform(.15,1.67)))
        g=fita(G(),[O,Y*.53,Y*1.47],.014,tom if j%2 else branco)
        motion('Deslocamento',g,a,b+4,lambda t:(pos(t)+off,janela(t,a-1,a+2,b,b+5),rot(-39 if acao=='geppo' else 0)))
    if acao=='soru':
        # As quatro imagens usam duas malhas compartilhadas.
        ecos={}
        for j in range(4):
            g=ecos.get(j%2)
            if g is None:
                g=eco(a)
                g.cols=[fantasma('a495f8',.41) if j%2 else fantasma('c2b9ff',.36)]*len(g.cols)
            v=-Y*1.45*j
            ob=motion('Soru • imagem residual',g,a+j,a+j+7,lambda t:(v-Y*.04*(t-a-j),1,Q()))
            ecos[j%2]=ob.data
        for h in [a,b]:
            anel('Soru • pressão',pos(h)+Z*.026,h,.88,tom)
            som.fragmentos(h,.15,.27,10)
    if acao=='geppo':
        for j in range(2):anel('Geppo • plataforma de ar',pos(9,'Foot_L')-Z*.11,9+j,.83-j*.27,branco)
if acao in agua:
    nivel=1.57 if acao=='swim' else 1.42
    agua_g=G()
    azul=fantasma('32b7d5',.53)
    for x in range(-4,7):
        for y in range(-6,4):
            agua_g.box((x,y,-.031),(.998,.998,.06),azul)
            v=V((x+r.uniform(-.31,.31),y,.01))
            agua_g.line(v,v+X*r.uniform(.11,.34),.008,'8fe4eb')
    palco('Água',agua_g,Z*nivel)
    for h in [2,N//2]:
        p=pos(h).copy();p.z=nivel+.021
        anel('Espuma',p,h,.69,'aeefff+0.5')
        som.ploc(h,.38,0,.75)
        som.vento(h,.27,.42,0,440,4200)
if acao in parede or acao in ('wall_run','vault'):
    g=G()
    altura=2.43 if acao=='mantle' else 2.55 if acao=='hang' else 3.92 if acao=='climb' else .93
    if acao=='wall_run':
        for j in range(8):
            for k in range(9):g.box((.94,-j+1.5,.2+.4*k),(.5,.99,.396),'84899d')
    elif acao=='vault':
        g.box((0,-1.25,.45),(2.15,.27,.90),'875d43')
        g.box((0,-1.25,.91),(2.18,.29,.08),'cd975e')
    else:
        for j in range(6):
            g.box((0,-1.01,(j+.5)*altura/6),(1.62,1.26,altura/6-.009),'9694a0')
            g.box((0,-.351,(j+.88)*altura/6),(.96,.106,.066),'bb8952')
    palco('Obstáculo',g,O)
if acao in ('carry','pick_up','interact'):
    g=G().box(O,.368,'a56b42').box((-.19,0,0),(.018,.046,.472),'d29965',rot(45))
    for k in [-1,1]:g.box((-.19,k*.158,0),(.02,.044,.364),'cf935e')
    def objeto(t):
        h=(pos(t,'Grip_R')+pos(t,'Grip_L'))*.5
        if acao=='carry':return pos(t)+V((0,-.418,1.036)),1,Q()
        if acao=='interact':return V((0,-.61,1.036)),1,rot(0,0,35*e(t,10,19))
        return V((0,-.418,.185)).lerp(V((0,-.418,1.036)),e(t,17,29)),1,Q()
    motion('Caixa',g,0,N,objeto,True)
ataque=acao in ('kick','kick_air','sweep','combo','uppercut')
if ataque:
    membro='Grip_R' if acao=='uppercut' else 'Knee_R' if acao=='combo' else 'Foot_R'
    alvo=pos(hits[-1],membro).copy();alvo.x=0;alvo.y-=.18;alvo.z=max(0,alvo.z-1.05)
    if acao in ('uppercut','combo'):alvo.y-=.022;alvo.z=0
    if acao=='combo':alvo.y=-1.27
    g=G().box((0,0,1.05),(.49,.34,.59),'9696ad').box((0,0,1.57),.38,'c2bfd0')
    for k in [-1,1]:
        g.box((.145*k,0,.39),(.201,.236,.76),'71788e')
        g.box((.32*k,.01,1.01),(.17,.206,.48),'9e9daf',rot(-16,13*k))
    motion('Alvo',g,0,N,lambda t:(alvo,1,rot(sum(17*janela(t,h,h+3,h+3,h+9) for h in hits))),True)
for j,h in enumerate(hits):
    if ataque:
        osso=membro if j==len(hits)-1 else 'Grip_R' if j==0 else 'Grip_L'
        contato=pos(h,osso)
        for a in range(h-2,h+4):
            pts=[pos(t,osso) for t in range(a-4,a+1)]
            g=fita(G(),pts,.031,'ffb342+1.1')
            fita(g,[v-X*.024 for v in pts],.014,branco)
            motion('Rastro • impacto',g,a,a,lambda t:(O,1,Q()))
    else:contato=pos(h,'Chest')-Y*.19
    estalo(contato,h,'ffb442+1.2' if ataque else 'bb89ff+1.12')
    som.vento(h-4,.162,.47,[-.24,.18],170,3484)
    som.pancada(h,.81 if ataque else .58,.18,.85)
    if acao in ('block','parry'):som.vidro(h,.24,1256)
if acao=='stun':
    for j in range(3):
        motion('Estrela',G().box(O,.069,'ffe05a+1.4',rot(33,14,29)),1,N-1,
               lambda t:(pos(t,'Head')+Z*.41+rot(0,0,j*120+t*10)@X*.25,janela(t,0,4,N-4,N),rot(0,16*t)))
wav=pasta/'sons'/(acao+'.wav')
som.gravar(wav,som.fechar())
st=s.sequence_editor.strips.new_sound(acao,str(wav),i,start)
st.sound.pack();st.sound.filepath='//sons/'+wav.name
for t in range(N+1):
    foco=pos(t)+Z*.94
    if ataque:foco.y-=.32
    az=-.41
    if acao in ('salute','guard','parry','block','stun','idle') or acao.startswith(('strafe','dodge')):az=-2.13
    if acao in parede:az=.16
    if acao in ('combo','uppercut'):az=.26
    if acao in agua:foco.z+=.42;az=-.23
    if acao in ('roll','slide','knockdown','get_up','ko'):foco.z-=.17
    if acao=='soru':foco.y=-2.87;az=-.16
    if acao=='wall_run':az=1.07
    largura=7.94 if acao=='soru' else 4.65 if ataque or acao in ('roll','vault','wall_run') else 3.98
    olho=foco+unit((-1,az+.14*cos(pi*t/N),.26 if acao in agua else .12))*largura*1.33
    lente(t,olho,foco,41.4)
