"""Cais de pedra e fortaleza. O cenário pertence apenas ao estúdio."""
g=G()
r=random.Random(883)
def bloco(p,d,c,q=Q()):
    a,b,h=vec(d)*.5
    g.add([V(p)+q@V((x,y,z)) for z in (-h,h) for x,y in [(-a,-b),(a,-b),(a,b),(-a,b)]],
          [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],c)
for x in range(-5,14):
    for y in range(-14,11):
        bloco((x*.69,y*.91+.455*(x%2),-.09),(.679,.899,.18),r.choice(['aaa7b7','c1b9b5','b3aec0','bbb5c3','b9b4bf']))
bloco((4,0,-.21),(13,22,.12),'716e7d')
for j in range(22):
    a=r.uniform(-15,14)
    z=r.uniform(4,8.5)
    for k in range(3):bloco((18,a+k*.69,z+r.random()*.32),(.9,1.5,.41),'f3faff')
# Arco de meio ponto em aduelas e parapeito ameado.
pedra='b4b1b2'
centro=1
for lado in [-1,1]:
    y=centro+lado*5.15
    bloco((8,y,1.45),(1.2,6.5,2.9),pedra)
    argamassas=['b6b2b7','b2acb0','bdb8bb','b6b1ad']
    for fila in range(8):
        for d in range(8):
            bloco((7.39,centro+lado*(2.25+.77*d+.36*(fila%2)),.184+fila*.362),(.06,.747,.348),r.choice(argamassas))
    for j in range(4):
        a=centro+lado*(2.4+j*2.8)
        for z in [.24,2.78,3.19]:bloco((7.86,a,z),(1.77,.97,.26),'d9cfc3')
        bloco((7.91,a,1.6),(1.58,.73,3.16),'b8b6bf')
        if j>0:
            bloco((8.1,a,2.2),(2.32,2.49,4.4),pedra)
            for fila in range(12):
                for d in range(4):
                    bloco((6.92,a-.918+.612*d,.18+fila*.36),(.048,.603,.35),r.choice(argamassas))
            for z in [.2,2.7,4.3]:bloco((6.86,a,z),(.23,2.55,.15),'d4c9bd')
            for k in range(4):bloco((7.2,a-.94+k*.61,4.57),(.5,.34,.43),'d6d2cf')
            for k in [-1,1]:bloco((6.84,a+k*.48,3.52),(.1,.23,.63),'38425a')
            if not doll:
                for k in range(4):bloco((8.1,a,4.61+.19*k),(2.77-.48*k,2.86-.52*k,.21),'b4624e')
            else:
                g.line((6.5,a,4.92),(7.95,a,4.65),.159,'2d3447')
                g.line((6.48,a,4.92),(6.59,a,4.9),.19,'454558')
                g.line((6.465,a,4.925),(6.5,a,4.92),.12,'191a26')
                bloco((7.24,a,4.55),(.63,.5,.36),'51424b')
                g.line((7.83,a-.56,4.4),(7.83,a-.56,6.16),.029,'655345')
                bloco((7.83,a-.02,5.79),(.058,1.09,.63),'fffbf3')
                for k in [-1,1]:
                    g.tube([(7.78,a-.02+k*(.19+.19*cos(v)),5.77+.16*sin(v)) for v in np.linspace(0,pi,12)],.021,'1a4177')
    for j in range(5):
        bloco((7.36,centro+lado*1.86,.165+j*.33),(.46,.27,.32),'dfd6c9')
    for j in range(3):
        a=centro+lado*(4.74+1.1*j)
        for l in range(1+(j==1)):
            p=V((4.48,a,.51+1.02*l))
            g.box(p,1,'925833')
            for k in [-1,1]:
                bloco(p+V((-.51,k*.43,0)),(.07,.11,1),'bd8657')
                bloco(p+V((-.51,0,k*.43)),(.07,1,.11),'bd8657')
            bloco(p-X*.52,(.07,.09,1.16),'cb9664',rot(45))
for j in range(19):
    a=(j+.5)*pi/19
    y=centro+1.85*cos(a);z=1.6+1.85*sin(a)
    bloco((7.46,y,z),(.7,.31,.30),'e3d9d2',rot(math.degrees(a)-90))
    for k in [-1,1]:bloco((8,centro+k*(j+.5)*.1,(3.7+1.6+sqrt(1.85**2-min(1.85,j*.1)**2))/2),(1,.101,2.1-sqrt(1.85**2-min(1.85,j*.1)**2)),pedra)
bloco((8,centro,3.75),(1.34,7.8,.24),'d8cfc6')
for j in range(-6,7):bloco((7.7,centro+j*.56,4.03),(.46,.27,.4),pedra)
if doll:
    bloco((8.3,centro,4.67),(1.28,4.2,1.73),pedra)
    for k in [-1,1]:
        g.tube([(7.54,centro+k*(.62+.62*cos(a)),4.42+.46*sin(a)) for a in np.linspace(0,pi,24)],.055,'214d83')
    g.line((7.54,.65,4.45),(7.54,1.35,4.45),.049,'214d83')
    for j in range(7):bloco((8,centro+(j-3)*.59,5.74),(.66,.33,.47),pedra)
# O mar começa depois da arcada.
bloco((15,0,-.145),(11,29,.18),'4699cd')
for j in range(14):bloco((10.01,j-6,.45),(.18,.2,1.16),'815747')
for z in [.28,.87]:bloco((10.06,0,z),(.12,14,.116),'9c6e56')
if not doll:
    # Continuação do cais no sentido da corrida para a câmera de perseguição.
    for x in range(-21,-5):
        for y in range(-14,11):
            bloco((x*.69,y*.91+.455*(x%2),-.09),(.679,.899,.18),r.choice(['aaa7b7','c1b9b5','b3aec0','bbb5c3','b9b4bf']))
    bloco((0,-24,-.49),(76,20,.22),'489ad5')
    for j in range(-11,10):
        bloco((j,-12,.33),(.19,.21,.9),'785446')
    for z in [.24,.63]:bloco((0,-12,z),(23,.126,.117),'ac8262')
    for j in [-9,-5,4,8]:
        bloco((j,-10,1.62),(3.2,2.8,3.28),'c9bdad')
        for k in range(4):
            bloco((j,-10,3.32+k*.19),(3.58-k*.57,3.1-k*.49,.21),'b26150')
        for k in [-1,0,1]:
            for z in [1,2.44]:bloco((j+.9*k,-8.56,z),(.52,.144,.82),'35485a')
g.make('Pátio | Cais',stage)
