"""Partículas lançadas em lotes curtos. Origem amostrada na emissão e queda independente."""
neve=random.Random(818)
materias={'Z':('ff3558+2.5','ff9798+1'),'X':('42caff+2','b2feff+2'),'Zf':('ff7a13+2','ffe477+2.5'),
 'C':('517eff+2','36ebff+2.1'),'V':('aa71ff+2','e8d3ff+1.5'),'H':('ffcf47+2.1','fff6d1+1.5'),
 'F':('be7cff+1','49ffcf+1.7'),'T':('ff3522+2','ffb24b+2'),'P':('6cffbb+1','efffff+2')}
filas={}
def emitir(tipo,f,p,v,tamanho=.62,vida=15,grav=1):
    # Reutilizar o próximo emissor vago do mesmo espectro para reduzir o número de objetos.
    fila=filas.setdefault(tipo,[])
    livre=next((k for k,(_,fim) in enumerate(fila) if fim+2<f),len(fila))
    if livre==len(fila):
        g=G()
        for j in range(12):
            d=unit(P(neve.uniform(-1,1),neve.uniform(-1,1),neve.uniform(-.7,1)))
            r=neve.uniform(.19,1.26)
            g.tube([d*r*.54,d*r*.85,d*r],[.001,neve.uniform(.006,.025),.001],materias[tipo][j%2],4)
        o=g.make('Partículas • '+tipo,magia)
        fila.append((o,0))
    o=fila[livre][0]
    fila[livre]=(o,f+vida)
    fase=neve.random()*360
    for t in range(vida+1):
        k=t/vida
        centro=p+v*(1-(1-k)**1.7)-Z*(grav*k*k*.48)
        centro.z=max(.024,centro.z)
        chave(o,f+t,centro,rot(fase+k*39,k*19,fase+72*k),tamanho*(.18+k*.95)*janela(k,0,.13,.58,1))
def orla(tipo,a,b,p,r,h,velocidade):
    for j in range(3):
        g=G()
        for k in range(5):
            ang=k*tau/5+.07*j
            cor=materias[tipo][k%2]
            pts=[P(r*cos(x),r*sin(x),.018) for x in np.linspace(ang,ang+.68,19)]
            g.tube(pts,[.002+.019*sin(pi*l/18) for l in range(19)],cor,5)
            for z in (0,.085):
                g.line(pts[1]+Z*z,pts[1]+Z*(z+.043),.027,cor,5)
        fx('Véu • '+tipo,g,a,b,lambda t:(p+Z*(.02+.049*j),rot(0,0,velocidade*(t-a)*(-1)**j+37*j),janela(t,a,a+9,b-6,b)*(1-.046*j)))
    for j,f in enumerate(range(a+4,b-10,5)):
        d=rot(0,0,j*137)@X
        emitir(tipo,f,p+d*r*.94,Z*h-d*.35,.46,19,-.1)
# Emissão nas técnicas de abertura, parada e desfecho.
for f in range(123,148,2):emitir('Z',f,P(-1.3+3*u(f,123,144),0,1.1),P(.52,.05,neve.random()-.21),.75)
for f in range(170,251,6):emitir('T' if f<196 else 'Zf',f,poses[0][f]['centro'] if f<196 else poses[1][f]['boca'],P(-.61,.27,.43),.35)
for i in range(2):
    for f in range(263,289,3):emitir('F',f,curso(i,280),Z*1.72,.67,17,-.24)
for f in tiros:
    emitir('X',f,poses[0][f]['R'],P(-.95,0,.27),.38,10)
orla('X',386,504,P(-.62,0,.034),3.73,.84,1.89)
for f in socos:emitir('H',f,poses[0][f]['rosto'],P(.84,.33*(-1)**(f//6),.31),.49,9)
orla('C',558,636,curso(1,558),5.92,1.52,-2.8)
orla('H',638,1142,santo,3.74,.83,1.92)
for f in range(745,826,3):
    emitir('C',f,centro(1,f),P(.84,.08,.21),.36,12)
    if f>785:emitir('C',f,poses[0][f]['centro'],P(.67,.17,.44),.86,11)
orla('V',843,990,P(1.69,0,.033),5.94,1.21,-1.6)
for f in range(860,966,5):emitir('V',f,poses[1][f]['centro'],P(-.59,.19,.34),.41)
orla('C',1003,1147,curso(1,1003),5.92,1.23,2.16)
for f in range(1028,1131,3):
    emitir('H',f,poses[0][f]['centro'],P(.37*cos(f),sin(f)*.42,1.49 if f<1101 else -.5),.63,20,-.41)
