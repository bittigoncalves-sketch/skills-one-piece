"""Geometria animada no espaço do treino. Executado por animar.py após criar o rig."""
indigo=material('Cauda fria','15529e',.45)
mint=material('Borda de espuma','76fff2',1.8)
amber=material('Faísca âmbar','ef6d13',1.1)
lilac=material('Descarga lilás','f4bcff',2.2)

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
    factor=1.4 if forte else .68 if i==5 else .88
    if f in (102,274,338):
        for dt,h in [(-1,0),(3,.173),(7,0)]:key(target,f+dt,(0,-dist,h))
    accent=violet if i==7 else gold if i==6 else mint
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
    tamanho=1.21 if c else .84 if z else [.46,.51,.43,.63][j]
    nome=('Z • Maré' if z else 'C • Crista' if c else 'X • Onda %d'%(j+1))
    par=empty(nome)
    p,d,edge=poses[start]
    origem=p+d*.72
    dur=end-start
    for t in range(start-1,end+4):
        u=sat((t-start)/dur)
        voo=u*(.86+.14*u)
        v=(origem.lerp(V((0,-3.32,.93 if c else .86)),voo))
        v.x+=sign*(.04 if c else .095)*sin(pi*u)
        v.z+=(.08 if z else .024 if c else sign*.14)*sin(pi*u)
        roll=8+7*sin(pi*u) if c else 68-19*sin(pi*u) if z else sign*(42-24*u)+8*sin(pi*u+j)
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
        largura=.36 if c else .24 if z else .27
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
        trecho(white,-1,1,-.007,.048,0,0)
        # Dois filetes destacados correm ao longo da onda. A borda nunca fica estática.
        for lado in [-1,1]:
            h=.48*sin(fase+lado*1.56)
            trecho(gold if c else mint,h-.46,h+.46,.11,.031,lado*.115,.08,.04)
            trecho(amber if c else blue,-1.03,1.03,.28+.07*cos(fase),.03,lado*.17,.23,.052)
        if c:
            trecho(gold,-.96,.94,-.035,.018,.018,.025)
            trecho(mint,-.94,.78,.45,.07,-.14,.2,.05)
        # Centelhas se desprendem da cauda em fases desencontradas.
        for m in range(9):
            a=(m*.618+u*2.25)%1
            h=.52*sin(m*2.32+u*1.8)
            p=V((.14*cos(m),.26+h*h+a*.89,h))
            w=.016*sin(pi*a)
            faixa(vs,fs,cols,gold if c and m%2 else aqua,[(p-Z*w,p+Z*w),(p+Y*(.20*sin(pi*a)),p+Y*(.2*sin(pi*a))+Z*.0001)])
    animada(nome+' • Fio pulsante',list(range(start,end+1,2))+([] if dur%2==0 else [end]),forma,par)

def rastro(t,i,j):
    # A cabeça nasce no dorso real, 36,4 mm atrás do eixo. A cauda usa só posições passadas.
    # Cada reversão tem malha própria, sem ligar um corte ao outro.
    pre=3 if i in [5,7] else 5
    pos=2 if i in [5,7] else 4
    life=2.0 if i in [5,7] else 2.9 if i in [2,6] else 2.5
    ini=t-pre;fim=t+pos
    accent=violet if i==7 else gold if i==6 else blue if i!=5 or j%2==0 else indigo
    def amostra(f):
        n=int(f);u=f-n
        a,b,c=poses[n];d,e,h=poses[n+1]
        grip=a.lerp(d,u)
        eixo=b.slerp(e,u)
        dorso=c.lerp(h,u).normalized()
        if i==7:grip-=Y*(2.10*ease(f,vstart+14,vstart+18))
        return grip-dorso*.0364,eixo,dorso.cross(eixo).normalized()
    def forma(frame,vs,fs,cols):
        h=min(fim,frame)
        a=max(ini,frame-life)
        fade=1-ease(frame,fim,fim+life)
        outer=.73
        # Um filete branco junto à ponta, uma faixa central e uma linha secundária discreta.
        for col,v,w in [(accent,.31,.49),(aqua,.49,.85),(white,.85,1),(accent,.09,.15)]:
            rows=[]
            for k in range(25):
                u=k/24
                p,d,normal=amostra(a+(h-a)*u)
                width=(.27 if i==6 else .22 if i==4 else .18)*u**.88*fade
                outer=.73-.06*(1-u)
                rows.append(tuple(p+d*(outer-width*(1-l)) for l in (v,w)))
            faixa(vs,fs,cols,col,rows)
        # Segunda superfície perpendicular, fina, para a leitura de perfil.
        # A altura vai a zero ao se juntar ao metal e ao fim do rastro.
        rows=[]
        for k in range(25):
            u=k/24
            p,d,normal=amostra(a+(h-a)*u)
            mid=p+d*(.73-.06*(1-u)-.027*u*fade)
            altura=.019*fade*(sin(pi*u)**.65)
            rows.append((mid-normal*altura,mid+normal*altura))
        faixa(vs,fs,cols,lilac if i==7 else mint,rows)
    animada('Sword Trail %03d'%t,list(range(ini+1,fim+math.ceil(life))),forma)

def arco_de_corte(t,i,j):
    """Slash VFX. A lâmina determina o plano e o fio determina o sentido do arco."""
    grip,frente,fio=poses[t]
    if i==7:grip-=Y*2.10
    normal=frente.cross(fio).normalized()
    pesado=i in (2,6) or (i==7 and j==3)
    rapido=i==5 or (i==7 and j<3)
    energia=1.21 if i==6 else 1.08 if pesado else .89 if rapido else 1.
    brilho=gold if i==6 else lilac if i==7 else mint
    cor=violet if i==7 else amber if i==6 else indigo if i==5 and j%2 else blue
    def forma(f,vs,fs,cols):
        # Ataque rápido, persistência curta e dissipação pelo lado de saída.
        u=(f-inicio)/(fim-inicio)
        fase=ease(u,0,.52)
        cauda=ease(u,.33,1)
        raio=(.95+.22*fase+.065*cauda)*energia
        centro=grip-frente*(.31 if not pesado else .40)
        espessura=(.151 if pesado else .102 if rapido else .134)*(.28+.72*ease(u,0,.26))*(1-.94*cauda)
        a0=-1.19+.09*j+1.80*cauda
        a1=-.43+1.55*fase+.24*cauda
        # O arco se propaga à frente do metal. Os filetes externos se partem na saída.
        def fita(mat,offset,width,lo,hi,torcao,onda=0,altura=0):
            linhas=[]
            for k in range(37):
                v=k/36
                x=lo+(hi-lo)*v
                a=a0+(a1-a0)*x
                radial=frente*cos(a)+fio*sin(a)
                envelope=sin(pi*v)**.82
                r=raio+offset+onda*sin(a*4+u*7)
                p=centro+radial*r+normal*(torcao*sin(2*a+u*3)+altura)
                # Manter o contorno acima do piso, inclusive no corte gigante.
                if p.z<.04:p.z=.04+.007*abs(a)
                w=(width*espessura*envelope+.00003)
                q=p-radial*w
                q.z=max(.028,q.z)
                linhas.append((p,q))
            faixa(vs,fs,cols,mat,linhas)
        fita(cor,-.015,1.32,0,1,.035)
        fita(aqua,.003,.82,.016,1,.035)
        fita(white,.012,.39,.04,.99,.035)
        fita(brilho,.046,.14,.08+.26*u,.98,.071,.016)
        fita(cor,-.204,.18,.04,.7+.19*u,-.092,.028)
        if pesado or i in (4,7):
            fita(brilho,.092,.11,.38*u,.77+.17*u,-.063,.013)
            fita(aqua,-.28,.12,.18,.93,-.105,.022)
    inicio=t-(2 if rapido else 3)
    fim=t+(4 if rapido else 7 if pesado else 6)
    animada('Slash VFX %03d'%t,list(range(inicio,fim+1)),forma)

for i,(_,_,start) in enumerate(tracks):
    for j,h in enumerate(clips[i][2]):
        f=start+h
        impacto(f,1.37 if i<4 else 3.46,i,j)
        t=start+strikes[i][j]
        if i in [4,5,6]:onda(t,f,i,j)
        rastro(t,i,j)
        arco_de_corte(t,i,j)
