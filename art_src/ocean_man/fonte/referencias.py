"""Silhuetas das seis fichas de ataque. Unidades em metros."""
def ressaca():
    # Frente curvada com dorso azul, espuma quebrando e lábios finos.
    a=Forma()
    rng=random.Random(46)
    prev=None
    gotas=[]
    for k in range(39):
        u=k/38
        h=sin(u*pi)**.77*(.87+.11*cos(u*17)+.052*sin(u*31))
        ang=(u-.5)*1.86
        pts=[]
        for j,(r,z) in enumerate([(1.26,0),(1.17,.37),(1.10,.81),(.99,1.03),(.87,1.06),(.76,.94),(.72,.77)]):
            v=arco(r+.038*cos(19*u+.36*j),ang,z*h)
            pts.append(a.b.verts.new(v))
        if prev:
            for j,mat in enumerate([0,0,1,2,1,2]):
                a.b.faces.new([prev[j],pts[j],pts[j+1],prev[j+1]]).material_index=mat
        if k%3==1:
            vs=[v.co.copy()+arco(-.016,ang) for v in pts]
            a.tubo(vs,[.002,.014,.021,.027,.031,.014,.002],2 if k%2 else 1,6)
        for j in (3,5):
            gotas.append((pts[j].co+Q((0,0,.041)),rng.uniform(.014,.055)))
        prev=pts
    for centro,raio in gotas:a.bola(centro,raio,2)
    return a.malha('Lábio da arrebentação')

def eco_punho():
    # Manopla projetada no eixo Z, com rebites, guarda e linhas de velocidade.
    a=Forma()
    a.tubo([(0,0,z) for z in (0,.12,.32,.68,.75)],[.001,.065,.12,.107,.08],0,10)
    for z,r in ((.25,.111),(.57,.115),(.63,.112),(.72,.09)):
        a.aro((0,0,z),r,.015,3,n=18)
    a.bola((0,0,.857),(.159,.13,.14),5)
    for j in range(4):
        x=(j-1.5)*.073
        a.bola((x,-.012,.93),(.048,.085,.082),0)
        a.bola((x,-.044,.982),.022,3)
    for j in range(4):
        a.fita([arco(.16*u**.54,j*1.57+u*2.86,u) for u in np.linspace(0,1,14)],.015,1)
    return a.malha('Punho de maré')
def trovoada():
    a=Forma()
    rng=random.Random(34)
    for i in range(3):
        k=tau*i/3
        pts=[arco(1+rng.uniform(-.11,.09),k+.17*sin(j*4.1+i),j*.21) for j in range(10)]
        a.tubo(pts,[.017-.0013*j for j in range(10)],1,5)
        a.tubo(pts[3:7],.021,2,6)
        a.tubo([pts[4],pts[5]+arco(.26,k),pts[6]+arco(.32,k)],[.016,.009,.001],2,4)
    return a.malha('Relâmpago de maré')

crista_lateral=ressaca()
punho_eco=eco_punho()
raios=trovoada()
a=Forma()
for i in range(13):
    d=arco(.18+.16*abs(sin(i*14)),i*2.4,.32+.23*cos(i*7))
    a.tubo([O,d*.36,d],[.02,.069,.001],4 if i%2 else 3,5)
a.bola(O,.132,4)
faisca=a.malha('Fogo da boca')
a=Forma()
for i in range(4):
    a.fita([arco(.34+.15*t,1.57*i+2.4*t,.27-.48*t) for t in np.linspace(0,1,24)],.046,1 if i%2 else 0)
coroa=a.malha('Espiral de boca')
a=Forma()
for j in range(4):
    a.fita([arco(.16+.36*t,j*pi/2+4.24*t,2.54*t) for t in np.linspace(0,1,42)],.057,7 if j%2 else 0)
jato=a.malha('Tromba da prisão')

def marolas(t,u,centro,r,h,n,giro):
    for i in range(n):
        o=reutilizar('Arrebentação',crista_lateral,t,u)
        for j in range(t,u+1):
            k=(j-t)/(u-t)
            forca=suave((j-t)/(7+i))*suave((u-j)/8)
            ang=i*tau/n+giro*(.7*k+.3*k*k)
            raio=r*(.84+.13*k+.052*cos(j*.25+i))
            fx(o,j,centro,(raio,raio,max(.001,h*forca*(.88+.24*sin(.29*j+i)))),(0,0,ang))

def ecos(t,l):
    p=ponto(t,l)
    for i in range(2):
        o=reutilizar('Eco do punho',punho_eco,t-5+i,t+5+i)
        s=1 if i else -1
        for j in range(11):
            k=j/10
            avanco=suave(j/5)-.28*suave((j-6)/4)
            v=Q((s*.22,-.77,s*(.19+.1*avanco)))
            fim=p+Q((s*.29,.88-.84*avanco,s*(.31+.24*k)))
            entre(o,t-5+i+j,fim-v,fim,max(.001,sin(pi*k)**.84*1.08))
def cauda_de_espuma():
    a=Forma()
    # O filete deixa a frente da corrente e se parte em pontas.
    for i in range(6):
        pts=[Q((.16*sin(7*t+i)+(.21+i*.054)*cos(1.8*i+3*t),2.9*t,
                .34*sin(i*2.11+3*t)-.26*t)) for t in np.linspace(0,1,30)]
        a.fita(pts,.034+i*.007,1 if i%2 else 0)
        for j in (19,23,27):a.bola(pts[j]+Q((.055,.11,.064)),.032,2)
    return a.malha('Arrasto do avanço')
cauda=cauda_de_espuma()
def vagas_do_avanco(h,d):
    for i in range(4):
        o=reutilizar('Rastro da travessia',cauda,9,35)
        for t in range(9,36):
            k=suave((t-9)/6)*suave((35-t)/7)
            y=float(np.interp(t,[9,12,27,31,35],[0,-.39,-4.1,-4.5,-4.55]))
            z=h+d*suave((t-11)/16)
            v=max(.001,k)
            fx(o,t,(.3*sin(i*1.57),y-.07+.23*i,z+.72+.14*cos(.41*t+i)),(v,v*(.82-.07*i),v*.86),
               (-.13,i*pi/2+.19*t,.04*cos(.22*t+i)))
