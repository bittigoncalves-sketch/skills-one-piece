"""Direção das tomadas e tempo de perda de controle do alvo de ensaio.
Os tempos são locais ao clipe e incluem os dois extremos.
"""
def direcao(c):
    nome=c['acao']
    tecla=nome.split('_')[0]
    h=alt
    if tecla=='Pose':
        c.update(paralisia=[],tomadas=[])
        return
    planos=[]
    def plano(t,titulo,*chaves):
        # Cada plano começa em um quadro inteiro. O anterior termina um quadro antes.
        planos.append((t,titulo,chaves))
    if tecla=='X':
        travas=[[33,38],[45,50],[57,64]]
        plano(0,'Bateria',(-12,8,7.96+h*1.6,-1.58,1.61+h*.48),(-20,10,7.96+h*1.8,-1.6,1.81+h*.5))
        plano(23,'Linha de tiro',(-133,19,8.12+h,-2.51,1.27+h*.6),(-123,15,7.77+h,-2.58,1.34+h*.48))
        plano(42,'Impactos e marca',(-77,11,5.04,-3.78,1.17),(-68,6,4.94,-4.22,1.13))
    elif tecla=='Z':
        erro='Impacto' in nome
        extra='Ancora' in nome
        travas=[] if erro else [[29,62 if extra else 54]]
        plano(0,'Arremesso',(-31,8,6.05,-.54,1.53+h),(-43,13,6.6,-1.04,1.46+h))
        plano(18,'Trajeto',(-87,20,8.39+h,-2.12,1.36+h*.55),(-80,18,7.94+h,-2.25,1.29+h*.51))
        if erro:
            plano(27,'Impacto no piso',(-118,31,4.66,-3.45,.54),(-134,46,5.17,-3.75,.32))
        else:
            plano(27,'Captura',(-77,9,4.88,-4.25,1.18),(-75,12,5.21,-3.46,1.26+h*.24))
            plano(44,'Soco automático' if extra else 'Recolhimento',(-106,13,5.96,-1.96,1.29+h*.76),(-83,7,6.3,-1.45,1.34+h))
    elif tecla=='Clique':
        travas=[[10,55]]
        plano(0,'Guarda',(-36,10,6.28,-.99,1.37+h),(-50,11,5.94,-1.05,1.35+h))
        plano(17,'Punhos',(-107,5,4.05,-1.36,1.44+h),(-94,6,3.97,-1.45,1.48+h))
        plano(42,'Queda' if h else 'Repulsão',(-74,25 if h else 12,7.92+h,-1.46,1.27+h*.52),(-62,26 if h else 13,8.1+h,-1.68,1.31+h*.55))
    elif tecla=='C':
        travas=[[7,19],[31,90]]
        plano(0,'Rosa dos ventos',(-38,46,8.68+h,-1.79,1.13+h*.38),(-53,59,9.27+h,-1.94,.94+h*.33))
        plano(17,'Mergulho',(-95,15,7.35+h*1.5,-2.25,1.43+h*.45),(-86,10,6.18,-2.36,1.27))
        plano(35,'Prisão',(-88,22,6.11,-3.16,1.08),(-67,12,5.92,-3.28,1.11))
        plano(82,'Libertação',(-56,23,8.14+h*1.65,-1.95,1.28+h*.46),(-45,16,8.1+h*1.6,-1.81,1.3+h*.46))
    elif tecla=='V':
        travas=[[24,122]]
        plano(0,'Comando e leme',(14,7,5.02,-.2,1.58),(-6,9,5.13,-.15,1.71))
        plano(20,'Alcance',(-49,49,12.23,-3.04,.78),(-68,62,13.42,-3.21,.8))
        plano(47,'Arrasto',(-117,17,9.53,-3.6,1.03),(-85,21,9.78,-3.63,1.25))
        plano(76,'Preparação',(-31,7,12.43,-3.44,2.83),(-41,8,12.73,-3.52,2.96))
        plano(104,'Impacto',(-81,13,8.95,-3.66,1.31),(-83,15,9.7,-3.76,1.26))
        plano(118,'Onda circular',(-58,23,13.99,-3.8,1.28),(-51,15,11.85,-3.62,1.16))
    elif tecla=='F':
        travas=[[19,25]]
        d=.69 if h else 0
        plano(0,'Partida',(-44,14,6.68,-.85,1.4+h),(-57,12,6.59,-1.39,1.35+h))
        plano(13,'Travessia',(-67,8,6.99,-1.37,1.52+h+d*.24),(-57,10,7.09,-3.71,1.46+h+d*.79))
        plano(31,'Retomada',(-41,9,7.04,-4.13,1.49+h+d),(-27,5,6.94,-4.39,1.51+h+d))
    elif tecla=='G':
        return planos_onda(c,plano,planos)
    else:
        raise ValueError(nome)
    gravar_planos(c,planos,travas)

def gravar_planos(c,planos,travas):
    c.update(paralisia=travas,tomadas=[])
    for i,(t,titulo,chaves) in enumerate(planos):
        fim=planos[i+1][0]-1 if i+1<len(planos) else N
        c['tomadas'].append(dict(quadro=t,nome=titulo))
        for j,ch in enumerate(chaves):
            f=t+round(j*(fim-t)/(len(chaves)-1))
            camera(f,*ch)

def painel_controle():
    # Elementos fixos no enquadramento ortográfico, em unidades de largura da tela.
    aviso=obj('Estado • paralisia',col=FILMAGEM,pai=cam)
    curva=bpy.data.curves.new('Leitura de controle','FONT')
    curva.body='ALVO PARALISADO'
    curva.align_x='LEFT'
    curva.align_y='CENTER'
    curva.size=.021
    curva.space_character=1.06
    texto=obj('Alvo paralisado',curva,aviso,FILMAGEM)
    curva.materials.append(sol)
    texto.location=(-.459,.241,.003)
    def tarja(n,x,y,w,h,m,z):
        o=malha_obj(n,[(0,0,0),(w,0,0),(w,h,0),(0,h,0)],[(0,1,2,3)],FILMAGEM,[m],suave=False)
        o.parent=aviso
        o.location=(x,y,z)
        return o
    tarja('Fundo da indicação',-.482,.221,.229,.039,fundo,0)
    for k in range(2):
        tarja('Pausa',-.474+k*.0054,.235,.0032,.012,agua,.002)
    tarja('Tempo total',-.482,.221,.229,.0024,mar,.001)
    barra=tarja('Controle bloqueado',-.482,.221,.229,.0024,agua,.002)
    # A largura da câmera muda durante travellings. Replicar suas chaves sem
    # uma dependência de driver deixa o arquivo independente de scripts externos.
    texto_guia=bpy.data.texts.new('LEIA • Onda Final e paralisia')
    texto_guia.write('「OCEAN MAN」   /   Capitão das Marés\n\n'
        'Enquanto a habilidade controla o inimigo, ele fica paralisado para que a animação se complete. '
        'Ele não anda, ataca nem esquiva por conta própria. O golpe ainda pode puxar, derrubar ou transportar o alvo. '
        'A barra turquesa mostra o tempo restante. A Marca da Maré sozinha não paralisa.\n\n'
        'G • Onda Final\nO capitão surfa na prancha de água. O Stand impulsiona a crista por trás. '
        'A onda recolhe o inimigo, carrega-o na dianteira e o solta quando quebra.\n\n'
        'Intervalos da cena a 30 fps, com os dois extremos incluídos\n')
    key(aviso,1,(0,0,-1),.0001)
    for c in clips:
        if not c['paralisia']:continue
        texto_guia.write('\n'+c['acao']+'   ')
        for a,b in c['paralisia']:
            i,j=c['inicio']+a,c['inicio']+b
            texto_guia.write(f'  {i}–{j}')
            key(aviso,i-1,esc=.0001)
            key(aviso,j+1,esc=.0001)
            for f in range(i,j+1):
                cena.frame_set(f)
                key(aviso,f,esc=cam.data.ortho_scale)
            key(barra,i,esc=1)
            key(barra,j,esc=(1/(j-i+1),1,1))
    cena['Paralisia']='O inimigo perde o controle até o fim do efeito. Apenas o ataque pode movê-lo.'
