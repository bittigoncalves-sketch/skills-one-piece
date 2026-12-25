"""Direção dos dois atacantes. Em Z as doze batidas pertencem ao próprio gancho."""
percurso_base=percurso
def percurso(t):
    x,y,h=percurso_base(t)
    return x,y-AVANCO*suave((t-9)/45),h

def base_soco(golpe,i):
    return (-2.16 if golpe=='Clique' else -2.21)-.057*i

marujo_original=marujo
def marujo(modo='guarda',ar=False,k=0):
    p=marujo_original(modo,ar,k)
    if modo=='defesa':
        p.update(peito=orienta(-26,(-.24,.43,1)),cabeca=orienta(-32,(-.23,.43,1)))
        lado(p,'e',(-.54,-.65,-.31),(.37,-.12,1))
        lado(p,'d',(.71,-.19,-.51),(-.14,-.94,.46))
    return p

def rajada_longa(golpe):
    tempos=DIRETOS[golpe]
    contatos.update(tempos)
    if golpe=='Clique':
        # Primeira estocada do oponente, defesa e recuo do capitão.
        pirata(0,'guarda',-.41,k=.74)
        pirata(6,'prepara',-.46,k=-1)
        pirata(9,'defesa',-.33,k=.85)
        pirata(14,'prepara',0,k=-1)
        stand(0,'',x=.62,y=.18,z=.18,e=.001)
        stand(8,'comprime',-1,x=.61,y=.16,z=.1,e=.03)
        stand(14,'freia',-1,x=.64,y=.25,z=.29)
        stand(17,'comprime',-1,x=.5,y=-.19,z=.07)
        choque(8,(-.09,-.71,1.46),.43)
        maos(16,False);maos(17,True)
    for i,t in enumerate(tempos):
        s=-1 if i%2==0 else 1
        y=base_soco(golpe,i)
        ultimo=i==len(tempos)-1
        # Guarda curta entre os jabs, arco maior antes do último direto.
        if ultimo:
            stand(t-9,'comprime',s,x=.19,y=y+1.36,z=.015)
            pirata(t-7,'prepara',k=-.92)
        stand(t-(5 if ultimo or not i else 3),'arma',s,x=.1+s*(.22 if ultimo else .114),
              y=y+(1.77 if ultimo else 1.39),z=.18 if ultimo else .07,punho=1.24 if ultimo else 1)
        z=[.021,.11,-.015,.055][i%4]
        stand(t,'bate',s,x=.09-.038*s,y=y+(1.17 if ultimo else 1.068),z=z,punho=1.63 if ultimo else 1)
        stand(t+(2 if ultimo else 1),'bate',s,x=.083-.053*s,y=y+1.066,z=z+.026,punho=1.17 if ultimo else 1)
        pirata(t,'pose',k=s*.91)
    fim=tempos[-1]
    stand(fim+6,'freia',1,x=.42,y=-.81,z=.26)
    stand(fim+11,'chama',-.73,x=.68,y=.24,z=.37)
    stand(fim+15,'',.37,x=.69,y=.31,z=.155)
    pirata(fim+6,'chama',k=.97)
    maos(fim+2,True);maos(fim+3,False)
    for i,t in enumerate(tempos):
        l='d' if i%2 else 'e'
        p=trilha(t,l,impacto=1 if t==fim else .44)
        if t==fim:
            ondas(t,(.1,p.y-.42,.06),1.35)
    marolas(tempos[0]-5,fim+10,(0,-1.42,.022),1.36,.32,2,4.3)

def explosoes():
    # O choque no piso deixa fendas radiais e estilhaços balísticos.
    a=Forma()
    for i in range(9):
        v=i*2.4
        pts=[arco(r,v+.1*sin(i+j),.031) for j,r in enumerate([.05,.18,.33,.45,.58+.22*cos(i)])]
        a.tubo(pts,[.036,.025,.018,.012,.002],8,5)
        a.tubo([p+Q((.028,0,.003)) for p in pts],[.014,.009,.006,.003,.001],3,4)
    fenda=a.malha('Fratura')
    a=Forma()
    a.tubo([(0,0,-.073),(.013,0,0),(.044,.018,.07)],[.047,.11,.056],5,5)
    lasca=a.malha('Estilhaço')
    for i,xyz in enumerate(ALVOS_X):
        t=33+i*12
        p=Q(xyz)
        ondas(t,p,1.19)
        brota('X • Fratura',fenda,t,N-1,(p.x,p.y,0),1.2,i)
        for j in range(12):
            b=reutilizar('X • Estilhaços',lasca,t,t+21)
            for k in range(22):
                u=k/21
                r=(1.21+.54*cos(j*11))*u
                q=p+arco(r,j*2.4+i,(1.13+.62*sin(j*5))*4*u*(1-u))
                fx(b,t+k,q,max(.001,(1-u*u)*(.65+.33*cos(j))),(u*8,u*5,j*1.8))
        salpicos(t,p,1.36,9)

def etapa(tecla,titulo,duracao):
    global inicio,N,contatos,travas,aereo,alt
    inicio=INI[tecla];N=duracao-1
    aereo=False;alt=0
    iniciar_poses()
    contatos=set();travas=[]
    cena.timeline_markers.new(tecla+' • '+titulo,frame=inicio)
    print('Coreografia',tecla,inicio,N,flush=True)
    maos(0,False);pirata(0);stand(0,z=.21)
    if tecla!='V':fx(timao_obj,0,r=O);fx(timao_obj,N,r=O)
    if tecla!='G':
        pirata(N);stand(N,z=.21)
        maos(N,False)
    if tecla=='Clique':rajada_longa(tecla)
    if tecla=='Z':
        ancora_fantasma('marcado',lambda:rajada_longa('Z'))
    if tecla=='X':
        canhoes(ALVOS_X)
        explosoes()
    if tecla=='C':prisao_das_profundezas(CENTRO_C)
    if tecla=='V':
        stand(148,'',.28,x=.62,y=.24,z=.21)
        stand(169,'pose',-.41,x=.72,y=.51,z=.36)
        stand(188,'chama',.53,x=.59,y=.29,z=.24)
        pirata(144,'guarda',k=.8)
        pirata(165,'chama',k=-.31)
        pirata(187,'prepara',k=.47)
        maos(126,True);maos(127,False)
        dominio(CENTRO_V)
    if tecla=='G':onda_final(AVANCO)
    finalizar_poses()
