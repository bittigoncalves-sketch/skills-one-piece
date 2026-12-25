"""Gráficos de combate presos à câmera. As perdas de vida são ilustrativas."""
print('Interface e danos',flush=True)
TELA=colecao('06  ·  Placar e dano')
notas=bpy.data.texts.new('LEIA • Combate contínuo')
notas.write('OCEAN MAN   /   オーシャン・マン\nCapitão das Marés\n\nO corpo básico representa o adversário. Durante a paralisia ele não controla os próprios movimentos. A reação, o arrasto e o lançamento continuam. Os danos são ilustrativos.\n\n')
azul_noite=pigmento('Placar • fundo','071622')
gelo=pigmento('Placar • prata','d8eef1')
vermelho=pigmento('Placar • carmim','ff5d53')
dourado=pigmento('Placar • ouro','ffd285')
turquesa=pigmento('Placar • mar','47e6d6')
barra_inativa=pigmento('Placar • trilho','344359')
def carregar(p):
    f=bpy.data.fonts.load(p)
    f.pack()
    return f
tipo=carregar('/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf')
italico=carregar('/usr/share/fonts/truetype/noto/NotoSans-BoldItalic.ttf')
jp=carregar('/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc')
tela=obj('HUD • escala',pai=cam,col=TELA)
for f,(_,_,w) in lentes.items():key(tela,f,(0,0,-1.8),w)
def texto(s,x,y,tam,mat,fonte=tipo,pai=tela,alinha='LEFT',z=.003):
    c=bpy.data.curves.new(s,'FONT')
    c.body=s;c.align_x=alinha;c.align_y='CENTER';c.font=fonte;c.size=tam
    c.materials.append(mat)
    o=obj(s,c,pai,TELA)
    o.location=(x,y,z)
    return o
def faixa(x,y,w,h,m,pai=tela,z=.001,ponta=0):
    o=malha_obj('Faixa',[(0,0,0),(w,0,0),(w+ponta,h,0),(ponta,h,0)],[(0,1,2,3)],TELA,[m],suave=False)
    o.parent=pai;o.location=(x,y,z)
    return o
def aparece(o,a,b):
    for f,e in [(1,.00001),(a-1,.00001),(a,1),(b,1),(b+1,.00001)]:
        if f>=1:key(o,f,esc=e)
def titulo_jp(x,y,n,txt,pai,fnt=jp,cor=turquesa):
    texto(txt,x+.002,y-.003,n,azul_noite,fnt,pai,'CENTER',.001)
    texto(txt,x,y,n,cor,fnt,pai,'CENTER',.003)
# Nome, vida e indicador de controle
faixa(-.48,.222,.254,.041,azul_noite,ponta=.014)
faixa(-.48,.219,.252,.003,turquesa)
texto('OCEAN MAN',-.468,.244,.023,gelo,italico)
texto('オーシャン・マン',-.329,.244,.034,turquesa,jp)
faixa(.218,.223,.26,.04,azul_noite,ponta=.012)
texto('RIVAL',.237,.246,.018,gelo,italico)
faixa(.233,.226,.235,.005,barra_inativa)
vida=faixa(.233,.226,.235,.005,vermelho,z=.002)
saldo=VIDA
for i,d in enumerate(DANOS):
    f=d['quadro']
    key(vida,f-1,esc=(saldo/VIDA,1,1));saldo-=d['valor']
    key(vida,min(f+3,DANOS[i+1]['quadro']-1 if i+1<len(DANOS) else TOTAL),esc=(max(.00001,saldo/VIDA),1,1))
    pontos=texto(str(saldo)+' / '+str(VIDA),.465,.247,.0136,gelo,alinha='RIGHT')
    aparece(pontos,f,(DANOS[i+1]['quadro']-1 if i+1<len(DANOS) else TOTAL))
    contador=texto(('%02d  HITS'%(i+1) if i else '01  HIT'),.46,.192,.029,dourado,italico,alinha='RIGHT')
    aparece(contador,f,min(f+23,DANOS[i+1]['quadro']-1 if i+1<len(DANOS) else TOTAL))
aparece(texto(str(VIDA)+' / '+str(VIDA),.465,.247,.0136,gelo,alinha='RIGHT'),1,DANOS[0]['quadro']-1)
for i,(tecla,titulo,dur) in enumerate(CAPITULOS):
    ini=INI[tecla]
    notas.write(f'{ini:04d}   {tecla}  •  {titulo}\n')
    pai=obj(tecla+' • '+titulo,pai=tela,col=TELA)
    aparece(pai,ini,ini+dur-1)
    faixa(-.481,-.259,.326,.045,azul_noite,pai,ponta=.014)
    faixa(-.481,-.259,.058,.045,dourado if tecla=='G' else turquesa,pai,.002,.011)
    texto(tecla.upper(),-.448,-.237,.0151 if i==0 else .024,azul_noite,italico,pai,'CENTER')
    texto(titulo,-.397,-.237,.021,gelo,italico,pai)
    for a,b in CONTROLE[tecla]:
        alerta=obj('Controle bloqueado',pai=tela,col=TELA)
        aparece(alerta,ini+a,ini+b)
        faixa(.23,.196,.133,.023,azul_noite,alerta)
        texto('PARALISADO',.24,.208,.013,turquesa,tipo,alerta)
    for j,(nome,_,_) in enumerate(CAPITULOS):
        x=.145+.054*j
        m=dourado if j==i==5 else turquesa if j==i else azul_noite
        faixa(x,-.258,.048,.033,m,pai,ponta=.006)
        texto('M1' if j==0 else nome,x+.026,-.241,.016,azul_noite if j==i else gelo,italico,pai,'CENTER')
# Dano flutuante projetado perto do rival. Alterna de lado a cada acerto.
for i,d in enumerate(DANOS):
    f=d['quadro'];valor=d['valor']
    n=obj('Dano • '+str(valor),pai=tela,col=TELA)
    grande=valor>=65
    tam=.052 if grande else .043
    titulo_jp(0,0,tam,'-'+str(valor),n,italico,dourado if grande else gelo)
    key(n,1,esc=.00001);key(n,f-1,esc=.00001)
    curto=d['tipo'] in ('replica','soco')
    dur=9 if curto else 17
    for j in range(dur+1):
        c,q,w=lentes[f+j]
        v=q.inverted()@(pontos_r[f+j][0]-c)/w
        u=j/dur
        s=1 if i%2 else -1
        x=max(-.418,min(.418,v.x+s*(.067+.051*u)))
        y=max(-.146,min(.158,v.y+.065+.084*u+.014*sin(pi*u)))
        if curto:
            x=min(.431,v.x+.089+.079*u+.033*(i%2))
            y=min(.158,v.y+.01+.105*u+.061*(i%2))
        amp=(.66+.54*sin(pi*min(1,j/5))+.31*suave(j/4))*(1-suave((u-.64)/.36))
        key(n,f+j,(x,y,.007),max(.00001,amp),(0,0,.11*s*(1-u)))
# Primeiro impacto do rival contra a guarda do capitão.
n=obj('Impacto na guarda',pai=tela,col=TELA)
titulo_jp(0,0,.041,'-9',n,italico,vermelho)
aparece(n,9,22)
for j in range(14):
    key(n,9+j,(-.138-j*.004,.074+j*.005,.008),.85+.14*sin(j*.62))
# Cartela japonesa na invocação, nas rajadas e no ápice da onda.
for a,b,frase,x,y,tamanho in [(16,36,'オーシャン・マン',-.265,.141,.076),(44,71,'オラオラオラッ！',-.307,.114,.068),
        (INI['Z']+60,INI['Z']+87,'オラオラッ！',-.352,.132,.071),(INI['G']+15,INI['G']+42,'オーシャン・マン',-.307,.17,.067)]:
    n=obj(frase,pai=tela,col=TELA)
    titulo_jp(0,0,tamanho,frase,n)
    aparece(n,a,b)
    for f,s in [(a,.35),(a+3,1.13),(a+6,1),(b-3,1),(b,.09)]:key(n,f,(x,y,.004),s,(0,0,.135))
fim=obj('Cartela • Onda Final',pai=tela,col=TELA)
aparece(fim,INI['G']+162,TOTAL)
titulo_jp(.286,.037,.085,'オーシャン・マン',fim)
titulo_jp(.286,-.022,.043,'OCEAN MAN',fim,italico,dourado)
for a,b in [(INI['Clique']+93,INI['Z']+55),(INI['X']+57,INI['C']+27)]:
    sinal=obj('Marca da Maré',marca,col=EFEITOS)
    ins=obj('Marca • âncora',anc,sinal);ins.scale=(.61,)*3
    aparece(sinal,a,b)
    for f in range(a,b+1):
        key(sinal,f,pontos_r[f][0]+Q((0,0,.93+.05*sin(f*.32))),.45,(0,0,lentes[f][1].to_euler().z))
