"""Manoplas da barragem com os mesmos dados de malha e materiais do Stand."""
def partes(origem,pai,id_):
    for original in origem.children:
        if original.type!='MESH':continue
        nova_peca=original.copy()
        nova_peca.name=id_+' • '+original.name
        nova_peca.animation_data_clear()
        EFEITOS.objects.link(nova_peca)
        nova_peca.parent=pai
        assert nova_peca.data==original.data

def fluxos():
    # Fios finos atrás da pulseira, sem encobrir os dedos e o metal.
    a=Forma()
    for i in range(4):
        pts=[]
        for u in np.linspace(0,1,19):
            ang=i*pi*.5+.71*u
            pts.append(arco(.078+.04*sin(u*pi),ang,.026+.39*u))
        a.tubo(pts,[.0001+.0051*sin(pi*u)**.71 for u in np.linspace(0,1,19)],1 if i%2 else 2,5)
    return a.malha('Fios atrás da manopla')

def ecos_diretos(tomadas,fios):
    # A pose intermediária fica visível por mais alguns quadros na linha
    # de outro golpe. Só há um contato contabilizado por direto.
    pool={}
    for tecla,tempos in DIRETOS.items():
        for i,t in enumerate(tempos):
            l='ed'[i%2]
            faixa=i%4
            if faixa not in pool:
                nome=f'Borrão {faixa}'
                o=obj(nome)
                o.rotation_mode='QUATERNION'
                partes(g.j['mao_'+l],o,nome)
                b=obj(nome+' • antebraço',pai=o)
                b.matrix_basis=tomadas[l][0]
                partes(g.j['antebraco_'+l],b,nome)
                obj(nome+' • correnteza',fios,o)
                key(o,1,esc=.0001)
                pool[faixa]=o
            o=pool[faixa]
            # Quatro arcos sobrepostos em leque. A mão alcança a borda
            # da silhueta do rival e recolhe no tempo da próxima investida.
            f=INI[tecla]+t
            alto=faixa in (0,2)
            lateral=-1 if faixa in (0,3) else 1
            eixo=Q((-.18*lateral,-1,-.34 if alto else .18)).normalized()
            q=quat_mao(eixo,(lateral*.61,-.34,1))
            alvo=Q((.11+lateral*.19,base_soco(tecla,i)+.54,[1.97,1.22,1.8,1.24][faixa]))
            for j in range(-9,9):
                u=(j+9)/17
                avanco=suave((j+9)/9) if j<=0 else 1-suave(j/8)
                r=1-avanco
                p=alvo+Q(((.46+.13*lateral if alto else r*lateral*.37),r*.62,(.41 if alto else -.32)*r+.09*sin(u*tau)))
                escala=suave((j+9)/4)*suave((8-j)/4)
                key(o,f+j,p,max(.0001,tomadas[l][1]*escala*(.89+.17*avanco)))
                o.rotation_quaternion=q@Quaternion(Z,lateral*(u-.5)*.97)
                o.keyframe_insert('rotation_quaternion',frame=f+j)

def replicar():
    global inicio,N
    fios=fluxos()
    tomadas={}
    for lado,t in [('e',24),('d',31)]:
        cena.frame_set(INI['Clique']+t)
        pulso=g.j['mao_'+lado].matrix_world.copy()
        cotovelo=g.j['antebraco_'+lado].matrix_world.copy()
        tomadas[lado]=(pulso.inverted()@cotovelo,pulso.to_scale().x)
    ecos_diretos(tomadas,fios)
    for tecla,tempos in REPLICAS.items():
        inicio=INI[tecla]
        N=next(d for k,_,d in CAPITULOS if k==tecla)-1
        for i,t in enumerate(tempos):
            lado,regiao=ataque(tecla,t)
            sinal=-1 if lado=='e' else 1
            nome=f'Rajada {tecla} {t:02}'
            mao=obj(nome)
            mao.rotation_mode='QUATERNION'
            partes(g.j['mao_'+lado],mao,nome)
            braco=obj(nome+' • antebraço',pai=mao)
            rel,esc=tomadas[lado]
            braco.matrix_basis=rel
            partes(g.j['antebraco_'+lado],braco,nome)
            filetes=obj(nome+' • correnteza',fios,mao)
            filetes.rotation_euler=(0,0,.54*i)
            # Alterna cruzados altos, ganchos de baixo e diretos no peito.
            cab=regiao=='Head'
            altura=[-.46,.61,-.23,.51,-.33,.72][i%6]
            eixo=Q((-.26*sinal,-1,-.62*altura)).normalized()
            q=quat_mao(eixo,(sinal*.37,-.35,1))
            alvo_m=encaixes[inicio+t]
            raio=.1875 if cab else .09375
            nivel={'Head':.181,'Chest':.091,'SpineMid':.02}[regiao]
            tamanho=esc*(1.18 if cab else 1.15)
            contato=alvo_m@Q((.055*sinal,-raio,nivel))
            # Encostar o ponto mais avançado da luva na face do volume atingido.
            original=bpy.data.objects['Stand mao punho '+lado]
            inv=alvo_m.inverted().to_3x3()
            ponta=max((inv@(q@(original.matrix_local@v.co)*tamanho)).y for v in original.data.vertices)
            pulso=contato-alvo_m.to_3x3()@Q((0,ponta-.005,0))
            origem=pulso+Q((.42*sinal,.79,altura))
            saida=pulso+Q((.47*sinal,.78,.89*altura))
            for j in (1,inicio+t-12,inicio+t+10):key(mao,j,esc=.0001)
            anterior=None
            for j in range(-11,10):
                if j<=0:
                    u=(j+11)/11
                    k=.73*u+.27*u*u
                    p=origem.lerp(pulso,k)+Q((.09*sinal,0,altura*.28))*sin(pi*u)
                    fator=suave((j+11)/4)
                    giro=(1-u)*.68
                else:
                    u=j/9
                    p=pulso.lerp(saida,suave(u))+Q((sinal*.16,.08,altura*.63))*sin(pi*u)
                    fator=1-suave((j-4)/5)
                    giro=-.53*u
                if cab:p.x+=.64*suave((p.z-1.68)/.36)
                rot=Quaternion((1,0,0),giro*altura)@q@Quaternion(Z,giro*sinal)
                if anterior is not None:rot.make_compatible(anterior)
                anterior=rot.copy()
                key(mao,inicio+t+j,p,max(.0001,tamanho*fator))
                mao.rotation_quaternion=rot
                mao.keyframe_insert('rotation_quaternion',frame=inicio+t+j)
            # O estampido é curto para revelar o próximo punho no mesmo plano.
            centelha=reutilizar('Toque • manopla',clar,t,t+3)
            for j,k in enumerate([.27,.43,.22,.001]):
                fx(centelha,t+j,contato,k,(0,.17*j,-1.14))
            salpicos(t,contato,.47,3)
replicar()
