"""Geometria em metros. O eixo negativo Y aponta para o alvo."""
from math import pi, sin, cos, radians, tau
from mathutils import Euler
O=(0,0,0)
Z=(0,0,1)
Y=(0,1,0)
Q=Vector
def pigmento(nome,h,brilho=1,volume=0,alpha=1):
    m=material(nome,tinta=cor(h),volume=volume)
    next(n for n in m.node_tree.nodes if n.type=='EMISSION').inputs[1].default_value=brilho
    if alpha<1:m['alpha']=alpha
    return m
mar= pigmento('Talassa','037498',volume=.44)
agua=pigmento('Água viva','12ebd7',1.48)
espuma=pigmento('Aresta de espuma','cefffa',2.8)
ouro=pigmento('Latão','ffc354',volume=.76)
sol=pigmento('Sol','fff2b2',1.55)
ferro=pigmento('Ferro naval','14374c',volume=.76)
azul=pigmento('Marca • azul','2087ff',2)
vidro=pigmento('Lâmina de água','0bded2',1.1,alpha=.145)
fundo=pigmento('Índigo','071b34')
pal=[mar,agua,espuma,ouro,sol,ferro,azul,vidro,fundo]
def obj(n,me=None,pai=None,col=None):
    o=bpy.data.objects.new(n,me)
    (col or EFEITOS).objects.link(o)
    o.parent=pai
    if not me:o.empty_display_size=.06
    return o
def key(o,f,loc=None,esc=None,rot=None):
    for attr,x in [('location',loc),('scale',esc),('rotation_euler',rot)]:
        if x is None:continue
        if attr=='scale' and isinstance(x,(float,int)):x=(max(.0001,x),)*3
        setattr(o,attr,x)
        o.keyframe_insert(attr,frame=f)
def arco(r,a,z=0):return Q((r*cos(a),r*sin(a),z))
class Forma:
    def __init__(self):self.b=nova()
    def tubo(self,pts,r,i,l=9):
        tubo(self.b,list(map(Q,pts)),[r]*len(pts) if isinstance(r,(int,float)) else r,l,i)
    def bola(self,p,r,i):
        bola(self.b,Q(p),*[x/S for x in (r if isinstance(r,tuple) else (r,)*3)],mat=i)
    def aro(self,p,R,r,i,e=Z,n=48):
        aro(self.b,Q(p),R/S,r/S,e,i,n,6)
    def fita(self,pts,w,i):
        # Fita afilada, com espessura e linha de espuma na crista.
        u=np.linspace(0,1,len(pts))
        rs=[max(.0003,w*sin(t*pi)**.76) for t in u]
        for j,k in [(i,0),(2,.89)]:
            self.tubo([Q(p)+Q(Z)*r*k for p,r in zip(pts,rs)],[r*(.19 if k else 1) for r in rs],j,7)
    def malha(self,n):
        bmesh.ops.recalc_face_normals(self.b,faces=self.b.faces[:])
        m=bpy.data.meshes.new(n)
        self.b.to_mesh(m)
        self.b.free()
        for a in pal:m.materials.append(a)
        m.polygons.foreach_set('use_smooth',np.ones(len(m.polygons),bool))
        m.set_sharp_from_angle(angle=.86)
        return m

def ancora():
    a=Forma()
    a.aro((0,0,.43),.104,.031,3,Y,24)
    a.tubo([(0,0,z) for z in (-.46,-.39,.22,.35)],[.012,.077,.046,.036],0,12)
    a.tubo([(-.24,0,.19),(.24,0,.19)],.031,3)
    for s in [-1,1]:
        a.bola((s*.235,0,.19),.044,4)
        a.tubo([(s*.042,0,-.38),(s*.032,0,.17)],.015,1)
        pts=[Q((s*.37*sin(t),0,-.06-.34*cos(t))) for t in np.linspace(0,1.32,16)]
        a.tubo(pts,.046,3)
        a.tubo([v+Q((0,-.037,0)) for v in pts],.013,2)
        a.tubo([pts[-3],pts[-1],(s*.415,0,.044)],[.024,.102,.001],1,5)
    a.aro((0,0,0),.098,.015,3,Y)
    a.bola(O,.075,6)
    return a.malha('Âncora • garras de espuma')
def canhao():
    a=Forma()
    a.tubo([(0,y,0) for y in (-.64,-.57,-.51,.05,.22,.29)],[.205,.214,.169,.229,.211,.12],5,20)
    for y,r in [(-.64,.203),(-.535,.179),(-.22,.199),(.095,.232),(.21,.21)]:
        a.aro((0,y,0),r,.024,3,Y,28)
    a.aro((0,-.656,0),.164,.019,1,Y)
    a.tubo([(0,-.649,0),(0,-.655,0)],.147,8,24)
    a.bola((0,.316,0),.077,3)
    for k in range(10):
        t=k*tau/10
        a.tubo([(r*sin(t),y,r*cos(t)) for y,r in [(-.5,.171),(-.23,.203),(.07,.226)]],[.004,.014,.008],1)
        a.bola((.229*sin(t),.03,.229*cos(t)),.024,3)
    for s in [-1,1]:
        a.tubo([(s*.21,0,0),(s*.27,0,0)],.1,3,12)
        a.aro((s*.27,0,0),.07,.014,1,(1,0,0),16)
    return a.malha('Canhão • colubrina')
def espiral(n,altura=0,raio=1,delta=0,w=.05,voltas=.44,corpo=1):
    a=Forma()
    for k in range(n):
        def p(t):
            return arco(raio+delta*t,k*tau/n+t*tau*voltas, altura*t+.06*sin(9*t+2*k))
        a.fita([p(t) for t in np.linspace(0,1,56)],w,corpo if k%2==0 else 0)
        for j in range(12):
            t=.32+.059*j
            a.bola(p(t)*(1.04+.034*sin(j*8))+Q(Z)*(.05+.12*cos(k*25+j)),w*(.24+.32*abs(cos(j*4))),2)
    return a.malha('Espiral')
def rosa():
    a=Forma()
    for r,i,w in [(1,1,.011),(.964,3,.007),(.73,3,.005),(.25,1,.007),(.13,4,.012)]:
        a.aro(O,r,w,i,n=96)
    for k in range(64):
        t=k*tau/64
        a.tubo([arco(.82 if k%4==0 else .89,t),arco(.94,t)],.006,4 if k%4==0 else 3,5)
        if k%8==0:
            for s in [-1,1]:
                a.tubo([arco(.175,t+s*.4),arco(.29,t+s*.12),arco(.88 if k%16==0 else .62,t)],[.019,.035,.002],3 if s==1 else 4,4)
    return a.malha('Rosa dos ventos')
def impacto():
    a=Forma()
    for k in range(19):
        t=k*2.4
        d=Q((cos(t),.4*cos(k*12),sin(t)))
        a.tubo([d*.06,d*.19,d*(.39+.41*abs(sin(4*k)))],[.007,.041,.0006],(4,2,1)[k%3],5)
        a.bola(d*.53,.022,2)
    a.aro(O,.32,.022,1,Y)
    a.bola(O,.154,4)
    return a.malha('Clarão radial')
def corrente(n,voltas,h,r,i):
    a=Forma()
    for j in range(n):
        t=j/n
        p=arco(r,t*voltas*tau,h*t)
        d=arco(r*voltas*tau,t*voltas*tau+pi/2,h)
        q=Q(Z).rotation_difference(d.normalized())@Quaternion(Z,pi/2*(j%2))
        s=d.length/n
        a.tubo([p+q@Q((.39*s*cos(u),0,.71*s*sin(u))) for u in np.linspace(0,tau,15)],.115*s,3 if i==6 and j%3 else i,6)
    return a.malha('Corrente')
def coluna():
    a=Forma()
    for j in range(10):
        r=j*tau/10
        z=1.51+.14*sin(j*1.9)
        pts=[arco(1-.11*sin(t*pi),r+.98*t,z*t) for t in np.linspace(0,1,18)]
        a.tubo(pts,[.123-.077*t for t in np.linspace(0,1,18)],7,7)
        a.tubo(pts[-6:],[.036,.031,.025,.026,.026,.015],2,6)
        a.bola(pts[-1]+Q((.04,0,.123)),.041,2)
        a.bola(pts[-1]+Q((.09,0,.184)),.026,1)
    return a.malha('Cortina de água')
anc=ancora()
can=canhao()
selo=rosa()
clar=impacto()
onda=espiral(5,.1,.82,.24,.058,.24)
funil=espiral(3,.8,.27,.77,.052,1.12)
fio=espiral(2,1,.15,-.09,.024,.86)
prisao=corrente(42,.65,1.98,1.04,6)
grilhao=corrente(38,.45,.37,1.8,3)
cortina=coluna()
a=Forma()
a.bola(O,.158,0)
a.aro(O,.169,.021,1,Y,18)
a.aro(O,.173,.013,4,Z,18)
bala=a.malha('Bala de maré')
a=Forma()
for i in range(3):
    a.aro(O,.34+i*.029,.012,6 if i!=1 else 2,Y,40)
for k in range(8):
    t=k*pi/4
    a.tubo([(r*cos(t),0,r*sin(t)) for r in (.365,.438,.476)],[.01,.023,.001],1)
marca=a.malha('Marca da Maré')
a=Forma()
a.tubo([O,Z],.017,1)
for j in range(28):
    t=j/28
    a.tubo([(.042*cos(u)*(j%2),.042*cos(u)*(1-j%2),t+.029*sin(u)) for u in np.linspace(0,tau,15)],.009,3,6)
cabo=a.malha('Espia • corrente de arremesso')
a=Forma()
a.tubo([O,(0,0,.61),Z],[.0001,.021,.0001],2,6)
risco=a.malha('Agulha de espuma')

portal=espiral(4,.83,.21,.79,.069,.92,7)
