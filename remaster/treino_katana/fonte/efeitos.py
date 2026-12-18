"""Geometria animada no espaço do treino. Executado por animar.py após criar o rig."""
# Núcleo incandescente, transição ciano e filamentos azuis na borda.
white=material('Corte • núcleo branco','e6fcff',8.6)
mint=material('Corte • gelo','52ecff',4.0)
aqua=material('Corte • ciano','00c7fd',2.95)
blue=material('Corte • azul','0069dd',1.45)
indigo=material('Corte • penumbra','113b90',.67)
def linear(owner):
    ad=owner.animation_data
    for fc in ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves:
        for pt in fc.keyframe_points:pt.interpolation='LINEAR'

def faixa(vs,faces,colors,mat,rows):
    # A mesma topologia dobra, afila e se desfaz entre amostras subquadro.
    b=len(vs)
    vs.extend(v for row in rows for v in row)
    for a in range(b,len(vs)-2,2):
        faces.append((a,a+1,a+3,a+2))
        colors.append(mat)

def animada(nome,quadros,geometria,parent=None):
    # Uma malha por efeito, com interpolação contínua entre formas relativas.
    for j,f in enumerate(quadros):
        vs,faces,colors=[],[],[]
        geometria(f,vs,faces,colors)
        if j==0:
            obj=mesh(nome,colors[0],vs,faces,parent)
            lookup={m:i for i,m in enumerate(dict.fromkeys(colors))}
            for m,index in lookup.items():
                if index:obj.data.materials.append(m)
            obj.data.polygons.foreach_set('material_index',[lookup[m] for m in colors])
            # UV longitudinal por tira. Cada par de vértices ocupa as duas bordas.
            # O Godot usa estas coordenadas para gerar tangentes nas formas animadas.
            uv=obj.data.uv_layers.new(name='UVMap')
            a=0
            while a<len(faces):
                b=a+1
                while b<len(faces) and faces[b][0]==faces[b-1][0]+2:b+=1
                for face in range(a,b):
                    for loop in obj.data.polygons[face].loop_indices:
                        index=obj.data.loops[loop].vertex_index-faces[a][0]
                        uv.data[loop].uv=(float(index%2),(index//2)/(b-a))
                a=b
            obj.shape_key_add(name='Base',from_mix=False)
        else:
            k=obj.shape_key_add(name='Quadro %03d'%f,from_mix=False)
            assert len(k.data)==len(vs)
            k.data.foreach_set('co',[x for v in vs for x in v])
            for frame,value in [(quadros[j-1],0),(f,1)]+([(quadros[j+1],0)] if j+1<len(quadros) else []):
                k.value=value
                k.keyframe_insert('value',frame=frame)
    # Estreitar localmente antes de ocultar. Assim o efeito nunca viaja até a
    # origem global no meio de um quadro de ativação/desativação.
    ultima=obj.data.shape_keys.key_blocks[-1]
    for primeiro in [True,False]:
        f=quadros[0] if primeiro else quadros[-1]
        vs,fs,cols=[],[],[]
        geometria(f,vs,fs,cols)
        if primeiro:
            k=obj.shape_key_add(name='Entrada',from_mix=False)
        else:
            anterior=ultima
            anterior.value=0
            anterior.keyframe_insert('value',frame=f+1)
            k=obj.shape_key_add(name='Saída',from_mix=False)
        k.data.foreach_set('co',[x for j in range(len(vs)) for x in vs[j-j%2]])
        for t,val in [(f,0),(f+(-1 if primeiro else 1),1)]:
            k.value=val
            k.keyframe_insert('value',frame=t)
    linear(obj.data.shape_keys)
    visible(obj,quadros[0]-1,quadros[-1]+1)
    linear(obj)
    return obj

def estilhaços(nome,f,centro,direcao,cores,forca=1):
    # Fragmentos independentes abrem em leque e conservam inércia depois da luz.
    dados=[]
    for j in range(17):
        a=j*2.4
        d=(V((rand.uniform(-.75,.75),cos(a),sin(a)))+.49*direcao).normalized()
        lado=d.cross(X).normalized()
        dados.append((d,lado,rand.uniform(.28,.78),rand.uniform(.012,.042),rand.choice(cores)))
    def forma(t,vs,fs,cols):
        u=(t-f)/8
        for j,(d,lado,raio,w,cor) in enumerate(dados):
            a=sat(u*(1+.17*(j%3)))
            p=centro+forca*(d*raio*(.16+1.09*a-.36*a*a)-Z*.24*a*a)
            length=(1-a)**1.25*forca*raio*(.58 if j%4 else .21)+.0002
            h=lado*w*(1-a)*forca
            faixa(vs,fs,cols,cor,[(p-d*length*.55-h*.02,p-d*length*.55+h*.02),(p-h,p+h),(p+d*length*.63-h*.02,p+d*length*.63+h*.02)])
    animada(nome,[f,f+1,f+2,f+4,f+6,f+8],forma)

def impacto(f,dist,i,j):
    forte=i==6 or (i==7 and j==3)
    factor=1.62 if forte else .79 if i==5 else 1.19
    if f in (30,232):
        for dt,h in [(-1,0),(3,.173),(7,0)]:key(target,f+dt,(0,-dist,h))
    accent=blue if i==7 else mint if i==6 else mint
    side=(-1)**(i+j)
    # A direção da reação muda conforme o plano do corte.
    for frame,angle in [(f-1,0),(f+2,22*factor),(f+4,11*factor),(f+6,0)]:
        key(body,frame,rot=(rad(angle),rad(angle*(.2 if i in (2,3,6) else .62)*side),rad(-angle*.37*side)))
    direction=(Z if i==3 or f==338 else -Z if i in [2,6] else X*side)-Y*.5
    estilhaços('Contato %03d'%f,f,V((.16,-dist+.145,.91)),direction,[white,aqua,accent,accent],factor)
    if forte or i==4:
        # Contorno incompleto, abre em torno do contato e se rompe.
        def forma(t,vs,fs,cols):
            u=(t-f)/7
            for j in range(3):
                rows=[]
                for m in range(17):
                    a=j*2*pi/3+u*1.6+m*.104
                    v=Z*cos(a)+X*sin(a)
                    p=V((.06,-dist+.16,.91))+(v+Y*cos(a)*.61)*(.15+.58*math.sqrt(u))
                    rows.append((p,p+v*(.048*(1-u)*sin(m*pi/16))))
                faixa(vs,fs,cols,[accent,white,aqua][j],rows)
        animada('Ruptura %03d'%f,[f,f+1,f+3,f+5,f+7],forma)

def onda(start,end,i,j):
    # Z abre uma lâmina oblíqua. X alterna inclinação e tamanho. C cresce desde o solo.
    z=i==4
    c=i==6
    sign=(-1)**j
    tamanho=1.73 if c else 1.16 if z else [.64,.71,.62,.75,1.15,1.19][j]
    nome=('Z • Maré' if z else 'C • Crista' if c else 'X • Onda %d'%(j+1))
    par=empty(nome)
    p,d,edge=poses[start]
    origem=p+d*.72
    dur=end-start
    for t in range(start-1,end+4):
        u=sat((t-start)/dur)
        voo=u*(.86+.14*u)
        v=(origem.lerp(V((0,-3.32,1.26 if c else .92)),voo))
        v.x+=sign*(.04 if c else .095)*sin(pi*u)
        v.z+=(.08 if z else .024 if c else sign*.14)*sin(pi*u)
        roll=8+7*sin(pi*u) if c else 75-12*sin(pi*u) if z else sign*(55-11*u)+8*sin(pi*u+j)
        g=(.35+.65*ease(u,0,.6 if c else .23))*(1+.07*sin(3*pi*u+j))
        if t<start:g=0
        if t>end:
            g*=1-ease(t,end,end+3)
            v.y-=.075*(t-end)
        key(par,t,v,(0,rad(roll),0),g*tamanho)
    linear(par)
    def forma(t,vs,fs,cols):
        u=(t-start)/dur
        fase=u*2*pi*(1.15 if c else 1.35 if z else 2.2)+j*1.7
        largura=.42 if c else .325 if z else .31
        def trecho(col,ini,fim,offset,w,dist,curva,ondula=0):
            rows=[]
            for m in range(25):
                q=m/24
                h=ini+(fim-ini)*q
                a=sin(pi*q)**.73
                profundidade=(.89 if c else .74 if z else .66)*h*h
                shift=ondula*sin(4*h+fase)
                mid=V((dist*(.8+.21*cos(5*h+fase)),profundidade+offset*(1-h*h)+curva*h*h+shift,h*(.67+.035*sin(fase))))
                rows.append((mid,mid+Y*(w*a*(1+.24*sin(4*h+fase)))))
            faixa(vs,fs,cols,col,rows)
        trecho(indigo,-1,1,largura*.7,largura*.43,0,.05,.015)
        trecho(aqua,-1,1,.025,largura*.72,0,0)
        trecho(white,-1,1,-.014,.082,0,0)
        # Dois filetes destacados correm ao longo da onda. A borda nunca fica estática.
        for lado in [-1,1]:
            h=.48*sin(fase+lado*1.56)
            trecho(mint,h-.46,h+.46,.11,.031,lado*.115,.08,.04)
            trecho(blue,-1.03,1.03,.28+.07*cos(fase),.03,lado*.17,.23,.052)
        if c:
            trecho(mint,-.96,.94,-.035,.018,.018,.025)
            trecho(mint,-.94,.78,.45,.07,-.14,.2,.05)
        # Centelhas se desprendem da cauda em fases desencontradas.
        for m in range(9):
            a=(m*.618+u*2.25)%1
            h=.52*sin(m*2.32+u*1.8)
            p=V((.14*cos(m),.26+h*h+a*.89,h))
            w=.016*sin(pi*a)
            faixa(vs,fs,cols,mint if c and m%2 else aqua,[(p-Z*w,p+Z*w),(p+Y*(.20*sin(pi*a)),p+Y*(.2*sin(pi*a))+Z*.0001)])
    animada(nome+' • Fio pulsante',list(range(start,end+1,2))+([] if dur%2==0 else [end]),forma,par)

def rastro(t,i,j):
    """Sword Trail preso ao centro da ponta curva, com memória curta em espaço global."""
    rapido=i in (5,7)
    ini=t-(3 if rapido else 5)
    fim=t+(2 if rapido else 4)
    vida=3 if rapido else 4
    def amostra(f):
        n=int(f);u=f-n
        a,b,c=poses[n];p,d,e=poses[n+1]
        eixo=b.slerp(d,u)
        g=a.lerp(p,u)
        if i==7:g+=desloca(f)
        fio=c.lerp(e,u).normalized()
        # Mesmo centro da seção final criada em figurino.katana().
        ponta=g+eixo*.778-fio*.061405
        return ponta,eixo,fio.cross(eixo).normalized()
    def forma(frame,vs,fs,cols):
        h=min(fim,frame)
        a=max(ini,frame-vida)
        fade=1-ease(frame,fim,fim+vida)
        trilha=[amostra(a+(h-a)*k/32) for k in range(33)]
        for col,lo,hi in [(white,0,.21),(mint,.21,.39),(aqua,.39,.69),(blue,.69,.89),(indigo,1.04,1.15)]:
            rows=[]
            for k,(p,d,n) in enumerate(trilha):
                u=k/32
                w=(.32 if rapido else .46)*fade*u**.78
                rows.append((p-d*(lo*w),p-d*(hi*w)))
            faixa(vs,fs,cols,col,rows)
        # Lombo luminoso para a câmera que observa o plano de perfil.
        for lado in [-1,1]:
            rows=[]
            for k,(p,d,n) in enumerate(trilha):
                u=k/32
                rows.append((p,p+lado*n*(.047*fade*sin(pi*u)**.58)-d*.018*u))
            faixa(vs,fs,cols,white,rows)
    o=animada('Sword Trail %03d'%t,list(range(ini+1,fim+vida)),forma)
    o['ultimo_quadro_da_lamina']=fim
    o['duracao_da_cauda']=vida

def arco_de_corte(t,i,j):
    """Slash VFX independente. As camadas contíguas mantêm branco e azul separados."""
    grip,frente,fio=poses[t]
    # Preservar a pose local para não duplicar a translação no rastro contínuo.
    if i==7:grip=grip+desloca(t)
    pesado=i in (2,6) or (i==7 and j==3)
    rapido=i==5 or (i==7 and j<3)
    plano=i in (0,4)
    # Direção da passagem central. A inclinação extra conserva o desenho de cada prancha.
    incl={0:-.085,2:-1.,3:.78,4:.12,5:[.80,-.82,.34,-.41,-.74,.79][j] if i==5 else 0,
          6:-.68,7:[.76,-.71,.78,-.23][j] if i==7 else 0}[i]
    lado=1 if fio.x>=0 else -1
    direcao=V((lado*math.sqrt(1-incl*incl),0,incl))
    tang=(direcao-frente*direcao.dot(frente)).normalized()
    normal=frente.cross(tang).normalized()
    inicio=t-(2 if rapido else 4)
    fim=t+(5 if rapido else 9 if pesado else 7)
    centro=grip-frente*(.57 if plano else .42)
    raio_max=1.83 if i==6 else 1.57 if plano else 1.46 if pesado else 1.30 if rapido else 1.53
    arco=2.31 if plano else 1.49 if pesado else 1.72
    def forma(f,vs,fs,cols):
        fase=ease(f,inicio,t+1)
        perda=ease(f,t+1,fim)
        u=(f-inicio)/(fim-inicio)
        raio=raio_max*(.74+.26*fase+.12*perda)
        largura=(.48 if pesado else .28 if rapido else .365)*(.12+.88*fase)*(1-.975*perda)
        a0=arco*(-1.04+1.98*perda)
        a1=arco*(-.56+1.61*fase+.16*perda)
        def ponto(x,desvio=0,altura=0):
            angle=a0+(a1-a0)*x
            radial=frente*cos(angle)+tang*sin(angle)
            espiral=(.20 if plano else .086)*sin(1.8*angle+u*2.2)
            p=centro+radial*(raio+desvio)+normal*(espiral+altura)
            p.z=max(.025,p.z)
            return p
        # Em vez de sobrepor planos coplanares, cada cor ocupa uma fração da seção.
        for cor,lo,hi in [(white,0,.19),(mint,.19,.37),(aqua,.37,.64),(blue,.64,.87),(indigo,.87,1)]:
            rows=[]
            for k in range(55):
                x=k/54
                w=largura*sin(pi*x)**.69*(.71+.44*x)
                rows.append(tuple(ponto(x,-w*d,w*d*.26) for d in (lo,hi)))
            faixa(vs,fs,cols,cor,rows)
        # Nervura e dois filetes de luz destacados, com torções opostas.
        for m,desvio,altura,lo,hi,w in [(white,0,0,0,1,.23),(aqua,.09,.043,.16+.22*u,1,.097),
                                         (mint,.145,-.085,.04,.71+.18*u,.047),(blue,-.44,-.09,.06,.88,.095)]:
            rows=[]
            for k in range(39):
                v=k/38;x=lo+(hi-lo)*v
                p=ponto(x,desvio,altura*sin(5*x+u*3))
                q=p+normal*(largura*w*sin(pi*v)**.69)
                q.z=max(.027,q.z)
                rows.append((p,q))
            faixa(vs,fs,cols,m,rows)
        # A cauda solta lascas quadradas e traços tangentes ao avanço.
        for k in range(19):
            x=(.618*k+.16*u)%1
            p=ponto(x,.035+.24*((k*7)%11)/10+.19*perda,.18*sin(3.1*u+k*4.1))
            v=ponto(x+.01)-ponto(x-.01)
            v.normalize()
            w=(.011+.006*(k%4))*sin(pi*u)**.68
            d=v*w*(3.7 if k%3==1 else 1)
            h=(normal+Z*.76).normalized()*w
            faixa(vs,fs,cols,[aqua,mint,white][k%3],[(p-d-h,p-d+h),(p+d-h,p+d+h)])
    animada('Slash VFX %03d'%t,list(range(inicio,fim+1)),forma)

for idx,(_,_,start) in enumerate(tracks[:5]):
    for j,h in enumerate(clips[idx][2]):
        i=[[0,3,2][j] if idx==0 else 0,4,5,6,7][idx]
        f=start+h;t=start+strikes[idx][j]
        impacto(f,1.32 if not idx else 3.46,i,j)
        if i in [4,5,6]:onda(t,f,i,j)
        if i==5 and j==5:onda(t,f,i,4)
        rastro(t,i,j)
        arco_de_corte(t,i,j)
