"""Contatos, rastros, deslocamentos e ricochetes nas duas paredes."""
def impacto(f,p,k,tam,cor):
    # Um núcleo que dura dois quadros e estilhaços que seguem para fora do contato.
    g=G()
    for j in range(14):
        q=rot(0,137.51*j,21*sin(j*2.3))
        d=q@X
        g.tube([d*.049,d*.147,d*rng.uniform(.25,.64)],[.003,.016,.001],cor if j%2 else 'ff7823+1.8',4)
    fx('Acerto • faíscas',g,f,f+5,lambda t:(p+X*.14*k*u(t,f,f+5),rot(0,t*4),tam*(.52+.53*e(t,f,f+3))*(1-e(t,f+2,f+5))))
    fx('Acerto • núcleo',G().ball(O,.092,'fff6bc+3',7),f,f+2,lambda t:(p,Q(),tam*(1-e(t,f,f+2))))
    g=G().arc(O,.25,.017,cor,rot(0,90),.1,4.45,n=22)
    fx('Acerto • ar',g,f,f+6,lambda t:(p+X*.146*k,rot(t*19,15,14),tam*(.33+e(t,f,f+5))*(1-e(t,f+3,f+6))))
for h,i,tipo,k in trocas:
    ponta=('pe' if tipo=='chute' else '')+('R' if k>0 else 'L')
    p=poses[i][h][ponta]
    cor=turq if not i else '77ffaf+1'
    impacto(h,p+P(.054*frente(i,h),-.131,.04),frente(i,h),1.11 if tipo=='chute' else .81,luz)
    g=G()
    pts=[poses[i][t][ponta]-p for t in range(h-6,h+1)]
    for j in [-1,1]:
        g.tube([d+Y*.046*j for d in pts],[.001,.007,.012,.021,.021,.011,.003],cor,5)
    fx('Arco • '+tipo,g,h-2,h+4,lambda t:(p,Q(),janela(t,h-2,h,h+1,h+4)))
for i,a,b in [(0,-68,-48),(1,-68,-48),(0,27,43),(1,-6,6),(0,191,209),(0,210,222),(0,234,249),(0,528,541),(1,569,587),(1,689,702),(1,885,910),(1,915,935),(0,960,989)]:
    cor='479dff+1.2' if not i else '54e38b+1'
    g=G()
    for j in range(15):
        off=P(0,rng.uniform(-.31,.31),rng.uniform(-.41,.5))
        g.tube([off,off-X*.38,off-X*rng.uniform(.64,2.23)],[.002,.016 if j%3 else .027,.001],cor if j%3 else 'fcf7db+1',4)
    def dash(t):
        d=curso(i,t+1)-curso(i,t-1)
        if d.length<.001:d=X*frente(i,t)
        return poses[i][t]['centro'],X.rotation_difference(d),janela(t,a,a+3,b-3,b)
    fx('Deslocamento • dash',g,a,b,dash)
    for j in range(a,b,5):
        p=curso(i,j)
        if (poses[i][j]['centro']-p).z>1.36:continue
        anel(p,j,'bdaea6',.51)
        g=G()
        for l in range(9):
            cube(g,P(rng.uniform(-.37,.37),rng.uniform(-.25,.25),rng.random()*.15),rng.uniform(.025,.084),'8c7880',rot(0,l*79))
        fx('Passada • poeira',g,j,j+11,lambda t:(p+Z*(.02+.16*sin(pi*u(t,j,j+11))),rot(0,0,t*4),janela(t,j,j+3,j+5,j+11)))
for f,k in [(230,-1),(522,1)]:
    p=poses[0][f]['centro'];p.x=11.16*k
    impacto(f,p,-k,1.56,luz)
    g=G()
    for j in range(11):
        q=rot(33*j)
        d=q@Z
        g.tube([O,d*.33,d*.54+Y*.11,d*rng.uniform(.74,1.43)],[.037,.021,.032,.002],'171321',5)
    fx('Parede • fissura',g,f,f+23,lambda t:(p,Q(),janela(t,f,f+2,f+19,f+23)))
    for j in range(8):
        g=G()
        for l in range(4):cube(g,P(rng.uniform(-.08,.08),rng.uniform(-.3,.3),rng.uniform(-.23,.23)),rng.uniform(.027,.126),'796078',rot(73*l,21*j))
        d=P(-k*rng.uniform(.56,2.39),rng.uniform(-1.47,1.47),rng.uniform(-.32,.81))
        fx('Parede • fragmentos',g,f,f+21,lambda t:(p+d*u(t,f,f+21)-Z*2.32*u(t,f,f+21)**2,rot(t*13,j*26),janela(t,f,f+2,f+13,f+21)))
