"""O caminho de cada lutador é independente. As habilidades leem os ossos já posados."""
# n, Victor XYZ, Gbitti XYZ. Entradas e saídas de cada aproximação.
trilha=[
(0,6.27,-12.11,0,-1.25,-12.11,0),(18,5.8,-14,0,.1,-11,0),
(43,3.7,-13.2,0,2.95,-12.95,0),(59,3.45,-14.1,0,2.68,-14.22,0),
(74,3.18,-15.55,0,2.4,-15.87,0),(84,4.51,-16.7,.35,2.35,-16.8,0),
(97,3.58,-17.3,0,2.82,-17.34,0),(117,4.35,-18.3,0,-2,-16,.22),
(142,7,-20,1.48,-5.2,-14.8,0),(169,8.95,-17,.27,-3.7,-12,.82),
(187,7.2,-15,0,1.6,-12.1,0),(210,5.1,-14.45,0,4.34,-14.3,0),
(230,4.4,-13.1,.77,3.65,-13.37,.74),(241,4.4,-13.6,.42,2.67,-14.5,.36),
(253,3.55,-14.8,0,2.8,-15.08,0),(264,3.3,-15.8,0,1.9,-16.5,0),
(276,3.18,-17,0,2.42,-17.17,0),(297,8.7,-17.9,1.6,.83,-17,0),
(316,10.92,-16.8,2.5,-.3,-18.7,0),(336,10.92,-18.4,3.28,1,-21,0),
(363,10.92,-21.3,4.11,2,-22,.6),(388,10.92,-24.9,4.83,-.28,-25,0),
(402,8.9,-25.65,5.16,-.47,-24,0),(417,5.71,-25.5,3.96,.4,-23.3,0),
(436,2.06,-23.72,0,1.27,-23.72,0),(451,1.34,-22.6,0,.57,-22.85,0),
(466,1.44,-21.5,0,.7,-21.2,0),(478,2.18,-21.7,0,.57,-20.9,0),
(491,2.75,-22.1,0,2.04,-21.67,0),(515,6.52,-23.82,2,-.2,-20.5,.72),
(516,-.2,-20.5,.72,6.52,-23.82,2),(536,-2.21,-19,0,7.62,-25,0),
(562,-5.8,-21,0,4.85,-26,0),(578,-7.5,-24,1.8,1.9,-24,0),
(593,-6.67,-25.8,.49,-1.23,-24.1,0),(612,-4.8,-25,0,-4.09,-24.61,0),
(625,-5.14,-26.24,0,-4.36,-26.23,0),(643,-5.48,-27.18,.53,-4.7,-27.2,.52),
(664,-4.95,-28.4,0,-4.16,-28.6,0),(684,-5.6,-30,0,.35,-32.7,0),
(708,-7.15,-32,.34,2.43,-35,1.22),(731,-9.55,-35,1.43,2,-36,.53),
(754,-8.55,-37,2.17,-.64,-34.7,0),(774,-4.53,-37.5,.97,-1.3,-35,0),
(791,-2.78,-36.5,0,-2,-36.47,0),(812,-2.3,-35,0,-1.54,-34.8,0),
(825,-3.53,-34.4,.31,-1.58,-33,0),(837,-3.25,-33.6,0,-2.58,-33.17,0),
(856,-6,-31,.62,0,-31.5,0),(877,-8.67,-30,1.95,2.48,-32,.28),
(903,-10.9,-33.51,3.7,1.22,-34,1.3),(916,-10.9,-35,4.05,.76,-36,2.37),
(936,-5.1,-37,4.63,-2,-37.73,3.6),(946,-3.6,-37.45,3.81,-2.84,-37.5,3.78),
(958,-3.64,-38.12,3.18,-2.12,-37.65,3.33),(968,-2.71,-38.69,2.72,-1.94,-38.56,2.73),
(993,-1.55,-39.71,.06,-.8,-39.59,.06),(1011,-3.7,-40.9,0,5.57,-38,1.47),
(1035,-5.63,-38,0,10.94,-36.9,2.71),(1061,-5,-34.49,.37,10.94,-33.72,4.02),
(1086,-1.42,-34.23,0,10.94,-31.53,4.87),(1104,1.75,-34.35,1.62,10.94,-31.26,4.47),
(1127,3.4,-36.81,2.7,8.81,-32.75,3.31),(1141,4.22,-37.46,1.9,6.22,-36,1.97),
(1156,4.41,-38.39,0,5.16,-38.08,0),(1166,3.2,-38.85,0,5.04,-38.61,0),
(1177,3.74,-39.65,0,4.49,-39.61,0),(1191,4.63,-40.85,0,5.36,-41.15,0),
(1213,5.03,-42.7,0,5.8,-42.51,0),(1235,1.75,-43.4,.64,6.64,-42.18,0),
(1262,.2,-44.5,1.04,4.14,-42,1.54),(1285,-5,-43.8,2.76,8.54,-41.1,3.17),
(1303,-10.92,-41.2,3.95,10.92,-41.35,3.86),(1323,-10.92,-43.59,4.8,10.92,-43.41,4.99),
(1344,-10.92,-46.19,5.18,10.92,-46.42,4.58),(1363,-6.31,-47.5,5.68,6.01,-48.8,5.35),
(1385,-2.37,-47.7,3.49,2.38,-48.1,3.36),(1404,-.47,-47,0,.31,-47,0),
(1421,-.67,-46,0,.05,-45.78,0),(1436,-.55,-45.28,0,.21,-45.25,0),
(1453,-.12,-44.4,0,.59,-44.6,0),(1469,.6,-43.72,0,1.34,-43.79,0),
(1484,2.77,-42.41,1.16,-.72,-44.1,.84),(1499,4.87,-43.17,0,-2.65,-43.17,0)]
# O último chute cruza as trajetórias em alturas diferentes.
trilha.insert(-2,(1475,1.21,-43,1.22,.83,-44.38,.38))
def caminho(i,n):
    for a,b in zip(trilha,trilha[1:]):
        if n<=b[0]:
            k=1+3*i
            v=u(n,a[0],b[0])
            return V(a[k:k+3]).lerp(V(b[k:k+3]),.49*v+.51*v*v*(3-2*v))
    return V(trilha[-1][1+3*i:4+3*i])
paredes=[(0,1,316,388),(0,-1,903,916),(1,1,1035,1104),(0,-1,1303,1344),(1,1,1303,1344)]
def apoio(i,n):
    return sum(lado*janela(n,a-13,a,b,b+13) for j,lado,a,b in paredes if i==j)
def direcao(i,n):
    d=caminho(1-i,n)-caminho(i,n)
    return unit(P(d.x,d.y))
def ponta(i,n):
    return max([pul(n,h-9,h,h+11) for h,j,_,_ in combos if i==j]+[0])
def corpo_ar(i,n):
    a=apoio(i,n)
    d=direcao(i,n)
    yaw=math.degrees(math.atan2(d.x,-d.y))
    # Pés na alvenaria, cabeça voltada para a arena. Alternar o impulso ao sair.
    q=rot(0,0,yaw)
    if a:
        tangente=-1 if 1010<n<1121 else 1
        parede=rot(0,-90*(1 if a>0 else -1),0)@rot(0,0,0 if tangente>0 else 180)
        q=q.slerp(parede,abs(a))
    for inicio,fim,j,giro in [(389,432,0,360),(745,789,0,-360),(1107,1154,1,360),(1348,1402,0,360)]:
        if i==j and inicio<n<fim:q=q@rot(giro*e(n,inicio,fim))
    return q
def passo_ar(i,n):
    vel=(caminho(i,n+1)-caminho(i,n-1)).length*.5
    return min(1,vel*6)*(1-ponta(i,n))*(1-.69*min(1,caminho(i,n).z)*(1-abs(apoio(i,n))))
# Medir a alvenaria de fato, inclusive relevos e pilares. A transição ocorre no salto.
from mathutils.bvhtree import BVHTree
bvs=[BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get()) for o in stage.objects if o.type=='MESH']
def durante_parede(i,n):
    return any(i==j and a<=n<=b for j,_,a,b in paredes)
def raiz_ar(i,n):
    p=caminho(i,n)
    peso=abs(apoio(i,n))
    if peso>.01:
        lado=1 if p.x>0 else -1
        limites=[]
        for dy in [-.32,0,.32]:
            for dz in [-.19,.19]:
                for bv in bvs:
                    hit=bv.ray_cast(P(lado*9.9,p.y+dy,p.z+dz),lado*X,2.3)[0]
                    if hit is not None:limites.append(abs(hit.x))
        p.x+=lado*(min(limites,default=11.2)-abs(p.x)-.025)*peso**3
    return p
def animacao_extra(i,n,maos,gesto,ambos):
    # Tensão antes do salto, guarda no ar e torção após cada descarga.
    ad=abs(apoio(i,n))
    h=caminho(i,n).z
    ar=min(1,h*2)*(1-ad)
    peito=9*ad+8*ar
    giro=12*sin(n*.19)*ar
    baixo=0
    for f in ([316,436,612,791,903,993,1156,1303,1404] if not i else [230,536,946,1035,1156,1303,1404]):
        baixo+=.116*pul(n,f-4,f+3,f+12)
        peito+=22*pul(n,f-6,f+2,f+12)
    if i==0:
        for k,h in enumerate(salvas):
            mira=janela(n,h-7,h-2,h,h+6)
            lado=(-1)**k
            gesto(lado,mira,-.14*lado,-.37,.082)
            giro+=lado*17*pul(n,h-4,h,h+5)
            peito-=8*pul(n,h,h+2,h+6)
        for h in cortes_ar:
            pre=pul(n,h-15,h-6,h)
            atk=pul(n,h-5,h,h+13)
            gesto(1,pre,.25,.03,.29)
            gesto(1,atk,-.24,-.34,-.075)
            gesto(-1,atk,-.16,.081,-.23)
            giro+=-41*pre+39*atk
            peito+=13*atk
        for a,b in feixes:
            defesa=janela(n,a+6,a+16,b-7,b+4)
            ambos(defesa,-.19,-.26,.183)
            peito-=(21+6*sin(n*.8))*defesa
    else:
        for a,b in sopros:
            abrir=janela(n,a-6,a+3,b-4,b+9)
            peito+=18*abrir-26*pul(n,a-16,a-7,a)
            ambos(abrir,.18,.135,-.19)
        for a,b in feixes:
            carga=pul(n,a-15,a-4,a+8)
            soltar=janela(n,a-4,a+5,b-8,b+8)
            ambos(carga,-.116,-.23,-.19)
            ambos(soltar,-.192,-.395,.074)
            giro+=42*carga+8*soltar
            peito+=16*soltar-25*pul(n,a,a+7,a+21)
            baixo+=.08*carga
        gesto(1,janela(n,496,505,517,527),.102,-.33,.24)
    # Ao correr pela parede a mão interna aponta para o ponto previsto de encontro.
    if ad:
        k=1 if apoio(i,n)>0 else -1
        gesto(k,ad,.16*k,-.05,.346)
        gesto(-k,.67*ad,-.23*k,-.29,.054)
    return peito,giro,baixo
