"""Cais noturno. Pranchas, rebites, cabeços e uma rosa dos ventos sob a luta."""
def porto():
    cena.world.color=cor('254860')[:3]
    tintas=[pigmento('Cais '+str(i),h) for i,h in enumerate(
         ['1a2a3b','223548','26394b','243748','203346','2a4152','435365','806649','0a293c','214965','49667e','15273a','d49153'])]
    pal.extend(tintas)
    rng=random.Random(214)
    a=Forma()
    def placa(x,y,z,w,h,i):
        vs=[a.b.verts.new((x+k*w,y+l*h,z)) for k,l in [(-1,-1),(1,-1),(1,1),(-1,1)]]
        a.b.faces.new(vs).material_index=i+9
    placa(0,-7,-.025,5.45,22,0)
    placa(0,-7,-.39,115,115,8)
    for j in range(27):
        x=(j-13)*.402
        y=-29-rng.random()*3
        while y<15:
            largo=3.8+rng.random()*1.15
            placa(x,y+largo/2,-.018,.197,largo/2-.011,rng.choice((1,2,3,4)))
            for _ in range(4):
                placa(x+rng.uniform(-.17,.17),y+rng.uniform(1,2.65),-.016,.002,rng.uniform(.16,.8),rng.choice([1,4,5]))
            for s in [-1,1]:
                placa(x+s*.12,y+.061,-.015,.015,.015,6)
            y+=largo
    for j in range(480):
        x,y=rng.uniform(-31,31),rng.uniform(-38,20)
        if abs(x)>5.5:placa(x,y,-.36,.021,rng.uniform(.19,1.83),rng.choice([9,9,10]))
    for s in [-1,1]:
        placa(s*5.12,-7,-.009,.051,22,7)
        for j in range(-26,14,4):
            x=s*5.27
            a.tubo([(x,j,h) for h in (-.57,.5,.59,.65)],[.13,.14,.187,.17],20,9)
            a.aro((x,j,.45),.14,.024,16,n=14)
            a.aro((x,j,.57),.176,.014,21,n=14)
            a.tubo([(x,j+4*u,.45-.27*sin(u*pi)) for u in np.linspace(0,1,15)],.025,16,5)
    for j in (-2,-11,-20):
        for r in (3.23,3.32,3.87):a.aro((0,j,-.003),r,.006,15,n=140)
        for k in range(96):
            u=k*tau/96
            a.tubo([arco(r,u,-.001)+Q((0,j,0)) for r in (3.32,3.69 if k%8==0 else 3.41)],.007,16,4)
    obj('Porto • praça da maré',a.malha('Convés de combate'),col=FILMAGEM)
    del pal[9:]
    pal.append(pigmento('Oclusão','010912',alpha=.62))
    for actor in (cap.raiz,rig,g.raiz):
        a=Forma()
        a.bola(O,(.49,.36,.006),9)
        sh=obj('Sombra • '+actor.name,a.malha('Sombra curta'),col=FILMAGEM)
        c=sh.constraints.new('COPY_LOCATION');c.target=actor;c.use_z=False
        sh.location.z=.003
        if actor==g.raiz:
            d=sh.constraints.new('COPY_SCALE');d.target=actor
    del pal[9:]
porto()
