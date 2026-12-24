"""Ritmo dos golpes. Os contatos pertencem às poses, os arcos aos intervalos."""
from bisect import bisect_right

def iniciar_poses():
    global poses, finalizadas
    poses={'stand':{},'capitao':{}}
    finalizadas=False

def guardar_pose(t,b):
    assert not finalizadas, 'Defina as poses antes de amostrar os punhos'
    linha=poses['stand' if b==g else 'capitao']
    linha[t]=({n:b.j[n].rotation_quaternion.copy() for n in b.ordem},
              b.raiz.location.copy(),b.raiz.scale.copy(),b.raiz.rotation_euler.copy(),
              b.j['mao_d'].scale.copy())

def suave(x):
    x=max(0,min(1,x))
    return x*x*(3-2*x)

def caminho(ts,linha,ind,k,u):
    # Hermite monotônica por eixo. Evita uma parada entre poses de passagem
    # e zera a velocidade nas inversões, sem ultrapassar chão ou escala.
    a,b=ts[k:k+2]
    def velocidade(i,j):
        return (linha[ts[j]][ind]-linha[ts[i]][ind])/(ts[j]-ts[i])
    def tangente(i):
        if i<=0 or i==len(ts)-1:return Q(O)
        p=velocidade(i-1,i)
        q=velocidade(i,i+1)
        return Q([2*x*y/(x+y) if x*y>0 else 0 for x,y in zip(p,q)])
    return (linha[a][ind].lerp(linha[b][ind],suave(u))+
            (b-a)*u*(1-u)*((1-u)*tangente(k)-u*tangente(k+1)))

def finalizar_poses():
    global finalizadas
    if finalizadas:return
    finalizadas=True
    for b,linha in ((g,poses['stand']),(cap,poses['capitao'])):
        ts=sorted(linha)
        assert ts[0]==0 and ts[-1]==N
        anterior={}
        for t in range(N+1):
            f=inicio+t
            k=min(len(ts)-2,bisect_right(ts,t)-1)
            a,d=ts[k:k+2]
            u=(t-a)/(d-a)
            p,q=linha[a],linha[d]
            # O quadril puxa o arco. Os antebraços alcançam o peito no impacto.
            # Segura a preparação até o último terço do ataque.
            ataque=(b==g and d in contatos)
            pausa=b==g and any(i<=a and d<=j for i,j in travas)
            onda=sin(pi*u) if not pausa else 0
            fase=.5*u+.5*suave(u)
            if ataque:fase=.65*u**2+.35*suave(u)
            if b==g:
                pos=caminho(ts,linha,1,k,u)
                v=q[1]-p[1]
                if not pausa:
                    curva=min(1,(d-a)/7)*onda**2
                    pos.x+=curva*max(-.098,min(.098,-.15*v.y))
                    pos.z+=curva*min(.101,.073*v.length)
                giro=tuple(p[3][i]+(q[3][i]-p[3][i])*fase for i in range(3))
                key(g.raiz,f,pos,caminho(ts,linha,2,k,u),giro)
                key(g.j['mao_d'],f,esc=p[4].lerp(q[4],fase))
            for n in b.ordem:
                atraso={'quadril':-.09,'peito':-.052,'cabeca':.025,'braco':.03,
                        'antebraco':.08,'mao':.095,'coxa':.04,'canela':.09,'pe':.14,
                        'aba1':.074,'aba2':.14}.get(n.split('_')[0],0)
                # A cauda do casaco e as canelas descrevem o último arco.
                r=max(0,min(1,fase-atraso*onda))
                local=p[0][n].slerp(q[0][n],r)
                if n.startswith('aba'):
                    sinal=1 if n[-1]=='d' else -1
                    cauda=n[3]=='2'
                    brisa=.083*sin(.31*t-.86*cauda+sinal*.62)+.047*sin(.51*t-1.3*cauda)
                    local=Quaternion((1,0,0),brisa*min(1,t/4,(N-t)/4))@local
                elif n in ('peito','cabeca') and not pausa:
                    # Respiração defasada e compensação da cabeça nas poses longas.
                    v=onda**2*min(1,(d-a)/11)
                    x=.036*sin(t*.21)+.034
                    y=.049*sin(.17*t+.4)
                    local=Euler((x*v,y*v,.04*v*cos(.2*t))).to_quaternion()@local if n=='peito' else Euler((-.62*x*v,-.71*y*v,0)).to_quaternion()@local
                if n in anterior:local.make_compatible(anterior[n])
                anterior[n]=local.copy()
                b.j[n].rotation_quaternion=local
                b.j[n].keyframe_insert('rotation_quaternion',frame=f)
            if b==cap:tecido(f)
