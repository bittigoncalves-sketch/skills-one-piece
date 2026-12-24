"""Água articulada. As mesmas malhas podem reaparecer em outras ações."""
reservas={}
def reutilizar(nome,malha,t,u):
    fila=reservas.setdefault(malha,[])
    for i,(livre,o) in enumerate(fila):
        if livre<inicio+t-1:
            fila[i]=(inicio+u+1,o)
            fx(o,t-1,e=.0001)
            fx(o,u+1,e=.0001)
            return o
    o=efeito(nome,malha,t,u)
    fila.append((inicio+u+1,o))
    return o

def filamento():
    a=Forma()
    for lado,corpo in [(-1,7),(1,1)]:
        a.tubo([(.019*lado,0,z) for z in (-.038,.5,1.038)],[.043,.059,.047],corpo,8)
    a.tubo([(0,.051,z) for z in (-.02,.51,1.02)],[.007,.014,.007],2,6)
    return a.malha('Veio de água')

def borrifo():
    a=Forma()
    for x,y,z,r,i in [(0,0,0,.04,2),(.061,.02,-.12,.022,1),(-.055,.06,-.18,.016,2)]:
        a.bola((x,y,z),(r,r,r*1.56),i)
    return a.malha('Gotas em queda')

def espia():
    a=Forma()
    a.tubo([O,Z],.016,1)
    for j in range(4):
        a.tubo([(.044*cos(v)*(j%2),.044*cos(v)*(1-j%2),.12+.25*j+.162*sin(v))
                for v in np.linspace(0,tau,17)],.01,3,7)
    return a.malha('Grupo de quatro elos')

veio=filamento()
pingos=borrifo()
trecho_cabo=espia()

def salpicos(t,p,r,n=7):
    # Depois do impacto a espuma continua em voo e cai pela gravidade.
    for i in range(n):
        dur=min(N-t-1,12+i%5)
        o=reutilizar('Respingos',pingos,t,t+dur)
        ang=i*2.39996+.43*t
        for j in range(dur+1):
            u=j/dur
            h=(.41+.24*cos(i*7))*r
            pos=Q(p)+arco((.12+u*(.67+.24*sin(i*4)))*r,ang+.13*u,
                          h*4*u*(1-u)-min(p[2]*.68,.49)*u*u)
            s=max(.001,min(1,r)*(.61+.27*cos(i))*sin(pi*u)**.52)
            fx(o,t+j,pos,s,(u*2.6-.45,0,ang+pi/2))

def arremesso(t,mao,p):
    # A curvatura se desfaz quando a corrente estica e volta durante o puxão.
    v=p-mao
    folga=.052+.15*(1-suave((t-19)/9))+.18*sin(pi*max(0,t-34)/20)**2
    def elo(u):
        return mao+v*u+sin(pi*u)*min(1,v.length)*Q((.08*sin(u*4-t*.33),0,-folga))
    for j,o in enumerate(elos_z):
        entre(o,t,elo(j/7),elo((j+1)/7),min(1,.15+v.length*.72))

def trilha(t,l,impacto=1):
    # Um trecho da trilha nasce em cada amostra do pulso e depois é levado
    # pela inércia. A espuma afina da cabeça para a cauda.
    pos={j:ponto(t+j,l) for j in range(-7,1)}
    for j in range(-6,1):
        o=reutilizar('Água do punho',veio,t+j,t+j+7)
        for i in range(8):
            u=i/7
            def lugar(k):
                idade=(i+j-k)/8
                return pos[k]+Q(((-1 if l=='e' else 1)*idade*.065,-.18*idade,.16*idade-.23*idade**2))
            entre(o,t+j+i,lugar(j-1),lugar(j),(.39+.33*(j+6)/6)*(1-suave(u))*impacto)
    for s in (-1,1):
        o=reutilizar('Espuma do punho',risco,t-4,t+5)
        for j in range(-4,6):
            u=(j+4)/9
            A=pos[min(0,j-2)]+Q((.16*s,0,.14*s-.15*u*u))
            B=pos[min(0,j)]+Q((.09*s,-.32*u,.09*s))
            entre(o,t+j,A,B,max(.001,.81*impacto*sin(pi*u)))
    choque(t,pos[0],.75*impacto)
    return pos[0]
