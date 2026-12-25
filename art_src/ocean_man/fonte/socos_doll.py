"""23/12/2026, pedido do dono: Rajada refeita sobre a metralhadora da Doll (tashigi_e_doll, `metralhadora_solo`): dez socos alternados, um a cada
três quadros (12 a 39), réplicas do punho em volta e um 11º soco pesado (48) que marca e empurra. O Stand soca à ESQUERDA do capitão (+X)."""
from math import atan2,degrees
RAPIDOS=list(range(12,40,3))
FINAL_EM=48
espectro=pigmento('Punho espectral','5ff4ea',1.25,alpha=.62,volume=.6)
no_dourado=pigmento('Nós do punho espectral','ffe39a',1.5)

def punho_solto(l):
    # Punho e manopla do próprio Stand, com o pulso na origem.
    b=nova()
    for nome in ('Stand mao punho '+l,'Manopla '+l):
        o=next((x for x in bpy.data.objects if x.name==nome or x.name.endswith(nome)),None)
        if o is None:
            print('SEM',nome,flush=True);continue
        m=o.data.copy()
        for f in m.polygons:f.material_index=int(nome.startswith('Manopla') and f.material_index>0)
        m.transform(Matrix.Translation(o.location))
        b.from_mesh(m)
        bpy.data.meshes.remove(m)
    m=bpy.data.meshes.new('Punho espectral '+l)
    b.to_mesh(m);b.free()
    m.materials.clear();m.materials.append(espectro);m.materials.append(no_dourado)
    print('Punho espectral',l,len(m.polygons),flush=True)
    return m
FANTASMA={l:punho_solto(l) for l in 'ed'}

def soco_doll(t,s,x,y,z,mira,punho=1,arma=False):
    """`s`: -1 = punho 'e', 1 = 'd'. O tronco gira para o alvo e o ombro que soca avança."""
    f=inicio+t
    p=postura('bate',s)
    giro=-degrees(atan2(x-mira.x,y-mira.y))
    p['quadril']=orienta(giro*.6-s*9)
    p['peito']=orienta(giro-s*(26 if not arma else -30),(-.1,-.3 if not arma else -.05,1))
    p['cabeca']=orienta(giro,(0,-.16,1))
    a=radians(giro-s*(26 if not arma else -30))
    for l,k in [('e',-1),('d',1)]:
        ombro=Q((x+k*.35*cos(a),y+k*.35*sin(a)-.12,z+1.66))
        d=(mira-ombro).normalized()
        fora=Q((k*cos(a),k*sin(a),0))
        if k==s and not arma:
            lado(p,l,d+fora*.1+Q((0,0,-.05)),d)
        else:                                        # cotovelo atrás, punho na linha do queixo
            lado(p,l,-d*.75+fora*.45+Q((0,0,-.5)),d*.9-fora*.25+Q((0,0,.35)))
    aplica(g,rg,p,f,antg)
    key(g.raiz,f,(x,y,z),ESCALA_STAND,O)
    key(g.j['mao_d'],f,esc=1.32*punho)
    guardar_pose(t,g)

def replica(t,l,centro,rumo,desvio,forca):
    # Nasce atrás, passa pelo contato e some logo depois: prolonga o soco sem esconder o alvo.
    M=g.j['mao_'+l].matrix_world.to_quaternion()
    o=reutilizar('Punho espectral',FANTASMA[l],t-3,t+3)
    r=reutilizar('Risco da rajada',risco,t-3,t+3)
    for j in range(-3,4):
        pos=centro+desvio*(1-.35*(j+3)/6)+rumo*(-1.05+1.05*suave((j+3)/3)-.2*max(0,j)/3)
        e=ESCALA_STAND*forca*(.7,1,1,1,.95,.7,.2)[j+3]
        fx(o,t+j,pos,e,M.to_euler('XYZ',o.rotation_euler))
        entre(r,t+j,pos-rumo*(.35+.6*(j+3)/6),pos-rumo*.1,3.2*sin(pi*(j+3.5)/7))

def rajada():socos(RAPIDOS,FINAL_EM)

def metralhadora():
    # C (23/12/2026): 24 socos, um a cada dois quadros, leque largo de punhos e o último abre uma coluna de água.
    socos(list(range(14,62,2)),72,forte=True)
    y=-2.42
    brota('C • Boca do vórtice',portal,8,70,(.1,-1.75,alt+1.2),.62,giro=-11,rx=pi/2)
    for t in range(18,62,8):ondas(t,(.1,y,alt+.05),.85)
    choque(72,(.1,y,alt+1.2),1.7)
    ondas(73,(.1,y-.3,.06),2.1)
    brota('Ruptura',cortina,72,90,(.1,y-.35,.05),1.05,giro=1.4)

def socos(rapidos,final,forte=False):
    h=alt
    F=final-48          # o fecho inteiro anda junto com o soco pesado
    ini=rapidos[0]
    desce=.006 if forte else .014
    recua=.005 if forte else .012
    contatos.update([*rapidos,final])
    alvo_x=.1
    def mira(i):return Q((alvo_x+.05*(-1)**i,-2.16,h+(1.28,1.08,1.36,1.14)[i%4]))
    X,YS=.94,-1.51
    # A água abre à esquerda e o Stand entra no lugar.
    stand(0,'comprime',-1,x=.9,y=.2,z=h+.24)
    stand(4,'comprime',-1,x=1.02,y=-.4,z=h+.1)
    soco_doll(ini-3,-1,X+.06,YS+.2,h+.12,mira(0),arma=True)
    alvo(0,-2.16,h)
    maos(5,False);maos(6,True);maos(52+F,True);maos(53+F,False)
    pirata(5,'prepara',z=h,k=-1)
    for i,t in enumerate(rapidos):
        s=-1 if i%2==0 else 1
        soco_doll(t,s,X-.03*s,YS-desce*i,h+.08+.02*(-1)**(i//2),mira(i))
        alvo(t,-2.16-recua*i,h,2)
        alvo(t+1,-2.185-recua*i,h,6 if i%2 else 4)
        if i%(6 if forte else 3)==0:pirata(t,'pose',z=h,k=.6*(-1)**(i//(6 if forte else 3)))
    # Recolhe tudo e solta o soco pesado.
    stand(42+F,'comprime',1,x=X+.12,y=YS+.34,z=h+.02)
    soco_doll(45+F,1,X+.1,YS+.36,h+.1,mira(0),punho=1.35,arma=True)
    pirata(43+F,'prepara',z=h,k=-1)
    pirata(final,'pose',z=h,k=1)
    alvo(43+F,-2.27,h)
    fim=Q((alvo_x,-2.27,h+1.2))
    alvo(final,-2.29,h)
    for t in (final,final+2):soco_doll(t,1,X-.06,YS-.09,h+.04,fim,punho=1.6)
    stand(54+F,'freia',1,x=.95,y=-.9,z=h+.24)
    stand(60+F,'chama',-.7,x=.88,y=-.3,z=h+.33)
    stand(65+F,'',.5,x=.68,y=.2,z=h+.18)
    pirata(56+F,'chama',z=h,k=-.8)
    alvo(57+F,-3.3 if not h else -2.8,0 if h else .23,16)
    alvo(N,-3.48 if not h else -2.88,0)
    piores=[]
    for i,t in enumerate([*rapidos,final]):
        ultimo=t==final
        l='d' if ultimo or i%2 else 'e'
        p=ponto(t,l)
        alvo_c=boneco.matrix_world.translation
        dist=Q((p.x-alvo_c.x,p.y-alvo_c.y,0)).length
        piores.append(round(dist,2))
        rumo=(Q((alvo_c.x,alvo_c.y,p.z))-p).normalized()
        if ultimo:
            trilha(t,l,1.35)
            for k in range(4):replica(t,l,p,rumo,Q((.42*cos(k*pi/2+.6),0,.4*sin(k*pi/2+.6))),1.8)
            continue
        ang=i*2.4
        lateral=rumo.cross(Q(Z))
        for k in range(3):
            a=ang+k*tau/3
            r=(.42+.3*((i+k)%2)) if forte else .3+.13*((i+k)%2)
            replica(t+k,'ed'[(i+k)%2],p,rumo,lateral*r*cos(a)+Q((0,0,.85*r*sin(a)+.06)),1.45)
        c=reutilizar('Contato da rajada',clar,t,t+3)
        for j,e in enumerate((.62,.8,.45,.05)):fx(c,t+j,p+rumo*.05,e*.62,(0,i*.7,-1.04))
    print('Distância punho–eixo do alvo (m)',piores,flush=True)
    marolas(4,62+F,(0,-.86,h+.014),1.47,.46,2,2.42)
    ondas(final+1,(.1,-2.75,.07),1.06)
    marca_alvo(final,N-1,[(final,-2.45,h),(57+F,-2.8 if h else -3.3,0 if h else .23),(N,-2.88 if h else -3.48,0)])

direcao_original=direcao
def direcao(c):
    """Clique: a câmera passa por trás do ombro para o lado esquerdo aparecer; os outros golpes não mudam."""
    h=alt
    if c['acao'].startswith('C_'):
        gravar_planos(c,[(0,'Entrada à esquerda',((-150,16,6.2,-1.1,1.35+h),(-146,15,5.6,-1.2,1.3+h))),
            (13,'Metralhadora',((-131,12,4.9,-1.35,1.32+h),(-104,8,4.5,-1.5,1.3+h))),
            (66,'Ruptura',((-104,14,7.2+h,-1.7,1.35+h*.5),(-80,16,8.4+h,-2,1.45+h*.5)))],[[4,80]])
        return
    if c['acao'].startswith('V_'):          # o vórtice cresceu e foi para mais longe: a câmera abre junto
        global camera
        original=camera
        def camera(t,a,el,w,y,z,x=0):original(t,a,el,w*1.55 if t>=20 else w,y-2.67*(t>=20),z,x)
        try:direcao_original(c)
        finally:camera=original
        return
    if not c['acao'].startswith('Clique'):return direcao_original(c)
    c.update(contatos=[*RAPIDOS,FINAL_EM])
    gravar_planos(c,[(0,'Entrada à esquerda',((-150,16,5.6,-1.1,1.35+h),(-146,15,5.2,-1.2,1.3+h))),
        (11,'Metralhadora',((-128,12,4.5,-1.35,1.32+h),(-112,9,4.2,-1.45,1.3+h))),
        (43,'Queda' if h else 'Repulsão',((-104,12 if not h else 22,6.6+h,-1.6,1.27+h*.52),(-84,14 if not h else 24,7.6+h,-1.8,1.31+h*.55)))],[[10,56]])
