"""Efeitos animados em malha, no mesmo espaço que a trajetória de Raiz."""
r=random.Random(i+24*doll)
branco='fffdf1+1.05'
luz='ff9423+1.2' if doll else '149eff+1.2'
filete='bb85ff+1.05' if doll else '59bfff+1.2'
def raiz(t):return poses[t]['Raiz']
def mao(t,k):return poses[t]['Grip_R' if k==1 else 'Grip_L']
def golpe(j):
    t=hits[j]
    if corte:return poses[t]['ponta']
    if tiro:return V((0,-4.97,1.12+raiz(t).z))
    if rajada:
        return V((0,-av-1.17,1.14+raiz(t).z+.12*sin(j*2.7)))
    return mao(t,(-1)**(j+1))-Y*.056
def fita(g,pontos,larg,cor):
    g.tube(pontos,[larg*sin(pi*t)**.7 for t in np.linspace(0,1,len(pontos))],cor,5)
    return g
def resto(t,a,b):return 1-u(t,a,b)
def fantasma(c,alpha):
    m=mat(c);m.diffuse_color=(*m.diffuse_color[:3],alpha)
    m.node_tree.nodes.get('Principled BSDF').inputs['Alpha'].default_value=alpha
    return c
def eco(t):
    # Amostra a silhueta real no instante anterior à aceleração.
    s.frame_set(start+t)
    dg=bpy.context.evaluated_depsgraph_get()
    g=G()
    for ob in rig.children:
        if ob.type!='MESH':continue
        ob=ob.evaluated_get(dg);m=ob.data
        c=fantasma('467ff7' if ob['junta'] not in ('Head','Torso','Thigh_L','UpperArm_L') else '72b6ff',.65)
        g.add([ob.matrix_world@v.co for v in m.vertices],[tuple(p.vertices) for p in m.polygons],c)
    return g
# Flechas finas em torno da silhueta.
if dash or corte or soco:
    fim=22 if dash else 16
    for j in range(10):
        a=r.randrange(5,10);b=fim-r.randrange(3)
        v=V((r.uniform(-.32,.32),r.uniform(-.05,.36),r.uniform(.28,1.43)))
        g=fita(G(),[O,Y*.38,Y*r.uniform(.85,1.92)],r.uniform(.006,.017),filete if j%3 else branco)
        motion('Vento',g,a,b,lambda t:(raiz(t)+v,(1,janela(t,a-1,a+2,b-2,b+1),1),Q()))
if pulo:
    for k in [-1,1]:
        pts=[raiz(t)+X*k*.125+Z*.13 for t in range(7,21)]
        motion('Impulso',fita(G(),pts,.018,branco),7,21,lambda t:(O,(1,e(t,6,17),e(t,6,17)),Q()))
if not ar:
    for a in ([7,33] if pulo else [6,21] if dash else [7]):
        for j in range(9):
            v=V((r.uniform(-.45,.45),r.uniform(-.22,.69),0))
            c=r.choice(['fff5e3','eddad2','dbced3'])
            p=raiz(a).copy();p.z=.03
            b=min(N-1,a+r.randrange(8,14))
            g=G().box(O,r.uniform(.095,.245),c,rot(j*23,28,j*47),.127)
            motion('Poeira',g,a,b,lambda t:(p+v*u(t,a,b)+Z*(.19*sin(pi*u(t,a,b))),resto(t,a,b)**.6,rot(t*4)))
if not doll:run('arcos.py')
if rajada:
    # Luvas residuais com os nós dos dedos e a pulseira marcados.
    punho=G().box((0,.14,0),(.097,.235,.103),fantasma('ef9a69',.68))
    punho.box((0,.064,0),(.128,.086,.127),'332835')
    punho.box((0,.075,0),(.133,.013,.132),'f4b148')
    punho.box((0,-.021,0),(.137,.102,.135),'fab386')
    for a in range(4):punho.box((-.026,-.069,.047-a*.031),(.106,.032,.032),'ffcb9b')
    for j,h in enumerate(hits):
        for k in [-1,1]:
            off=Z*(k*(.151+.07*(j%2)))+X*(-.206+.065*k)
            a=h-4;b=h+5
            origem=O
            def replicar(t):
                pos=golpe(j)+off+Y*(.67*abs(sin(.41*(t-h)+k*.41+j*.3)))
                return pos-origem,.93*janela(t,a-1,a+1,b-1,b+1),Q()
            motion('Rajada • réplica',punho,a,b,replicar)
            g=G()
            for l in range(4):
                z=r.uniform(-.066,.066)
                fita(g,[Z*z,Y*.3+Z*z,Y*r.uniform(.39,.81)+Z*z],.003,filete)
            motion('Rajada • fio',g,a,b,lambda t:(replicar(t)[0]+origem,1,Q()))
if doll and hits:
    boca=G().box(O,(.067,.008,.049),'512030').box((0,-.004,.015),(.057,.004,.01),'fff3dd').box((0,-.004,-.015),(.042,.004,.013),'f55663')
    def grito(t):
        q=poses[t]['rosto']
        return poses[t]['Head']+q@V((0,-.141,.034)),(1,1,janela(t,8,12,hits[-1]+1,hits[-1]+6)),q
    motion('Grito',boca,9,hits[-1]+5,grito)
    for k in [1,-1]:
        pts=[V((-.26,.79+.79*cos(a),k*.72*sin(a)**1.45)) for a in np.linspace(.07,2.83,28)]
        g=fita(G(),pts,.021,branco)
        fita(g,[p*1.066 for p in pts],.009,filete)
        motion('Onda de pressão',g,11,hits[-1]+5,lambda t:(golpe(0),janela(t,10,15,hits[-1]+1,hits[-1]+6),Q()))
for j,h in enumerate(hits):
    p=golpe(j)
    fim=j==len(hits)-1
    g=G().ball(O,.098,branco)
    for k in range(13):
        v=rot(360*k/13+r.uniform(-8,8))@Y*r.uniform(.18,.58)
        g.tube([O,v*.36,v],[.044,.02,.0001],branco if k%2 else luz,5)
    motion('Contato',g,h,h+3,lambda t:(p-X*.157,(1 if fim else .6)*resto(t,h,h+4),rot((t-h)*9)))
    g=G()
    for k in range(17):
        v=unit((r.uniform(-.47,.47),r.uniform(-1,1),r.uniform(-1,1)))*r.uniform(.28,.87)
        fita(g,[v*.59,v*.78,v],.013,luz)
    motion('Fagulhas',g,h,h+5,lambda t:(p,.39+.16*(t-h),rot(t-h)))
    if doll and fim:
        for k in range(9):
            v=V((r.uniform(-.32,.32),r.uniform(-.49,.67),r.uniform(-.25,.81)))
            motion('Lasca',G().box(O,r.uniform(.05,.11),'665c63'),h,h+10,lambda t:(p+v*u(t,h,h+10)-Z*(u(t,h,h+10)**2),resto(t,h,h+11)**.5,rot(t*23,t*17)))
# Manequim e câmera ficam fora dos arquivos de intercâmbio.
alvo=golpe(0)-Y*.22 if hits else V((0,-av-1.37,1))
alvo.x=.025
alvo.z=alvo.z-1.10 if ar else 0
g=G()
for k in [-1,1]:
    g.box((k*.153,0,.4),(.208,.23,.79),'828290',rot(0,-k*6))
    g.box((k*.31,-.069,1.03),(.157,.19,.41),'9b9ba8',rot(-26,k*13))
g.box((0,0,1.035),(.45,.33,.56),'aba9b3')
g.box((0,0,1.535),(.397,.372,.409),'c4c3ce')
def reacao(t):
    f=sum(janela(t,h-1,h+2,h+2,h+8)*(.36 if rajada and j<len(hits)-1 else 1) for j,h in enumerate(hits))
    return alvo+V((0,-.105*f,.062*f)),1,rot(14*f+3,0,212)
motion('Manequim',g,0,N,reacao,True)
for t in range(N+1):
    centro=raiz(t).copy()
    centro.z+=.91
    if pulo:centro.z-=.13
    if dash or pulo:centro.y-=.55
    else:
        centro.y=centro.y*.54+alvo.y*.46+.14
    largura=(5.15 if pulo else 4.7 if dash else 6.45 if tiro else 4.25+(.91*(1-e(t,10,20)) if corte else 0))
    if doll:largura+=.24
    elif corte:largura+=.49
    elif tiro:largura+=.63
    if not doll:
        # Recuo de 4 m, ombro direito de 1,10 m e 68° verticais do CameraRig.
        foco=raiz(t)+V((-1.1,0,1.8))
        ombro.location=foco+rot(10)@Y*4
        ombro.rotation_euler=(foco-ombro.location).to_track_quat('-Z','Y').to_euler()
        ombro.keyframe_insert('location',frame=start+t)
    if corte:
        centro.y+=.62*janela(t,7,11,16,26)
        largura+=.68*janela(t,6,12,15,24)
    # A aproximação desacelera antes do contato e abre na recuperação.
    pulso=janela(t,1,12,hits[-1] if hits else 15,N)
    largura*=1-.067*pulso
    olho=centro+unit((-1,(-.18 if doll else -.36)-.17*cos(pi*t/N),-.087 if ar else .114+.085*pulso))*largura*1.32
    if tiro and i in (5,8):
        # Ver o plano da lâmina pelo outro lado nos cortes da esquerda para a direita.
        olho=centro+unit((-1,.32-.15*cos(pi*t/N),-.12 if ar else .032))*largura*1.32
    lente(t,olho,centro,41.4)
