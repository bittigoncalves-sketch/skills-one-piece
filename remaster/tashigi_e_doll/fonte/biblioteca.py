"""Ações complementares da Doll. O primeiro quadro de um ciclo coincide com o último no espaço da raiz."""
fichas=[
# identificador, título, intervalos, destaque, contatos
('idle','Repouso',54,18,[]),('walk','Caminhada',32,2,[]),('run','Corrida',22,2,[]),('sprint','Disparada',18,2,[]),
('backpedal','Recuo',28,7,[]),('strafe_l','Passo à esquerda',26,6,[]),('strafe_r','Passo à direita',26,6,[]),
('turn','Meia-volta',20,11,[]),('crouch','Agachar',20,17,[]),('crouch_walk','Passo furtivo',32,8,[]),
('jump','Saltar',18,12,[]),('fall','Queda livre',24,14,[]),('land','Amortecer pouso',19,6,[]),
('slide','Deslize',29,14,[]),('roll','Rolamento',28,13,[]),
('dodge_l','Esquiva à esquerda',20,11,[]),('dodge_r','Esquiva à direita',20,11,[]),
('kick','Chute frontal',27,12,[12]),('kick_air','Chute aéreo',30,14,[14]),('sweep','Rasteira',29,14,[14]),
('uppercut','Gancho ascendente',26,13,[13]),('combo','Direto, cruzado e joelhada',42,30,[9,18,30]),
('guard','Guarda alta',30,16,[]),('block','Bloqueio',21,8,[8]),('parry','Desvio de punho',20,9,[9]),
('hit_light','Impacto leve',16,5,[4]),('hit_heavy','Impacto pesado',24,9,[5]),('stun','Atordoamento',36,14,[]),
('knockdown','Derrubada',28,20,[5,21]),('get_up','Levantar',33,18,[]),('ko','Derrota',39,33,[7,28]),
('soru','Soru',26,13,[]),('geppo','Geppo',32,16,[]),('dash_air','Arranque no ar',23,11,[]),
('swim_idle','Flutuar',36,12,[]),('swim','Nado',32,10,[]),('dive','Mergulho',34,21,[]),
('climb','Escalada',36,12,[]),('hang','Suspensão na borda',36,16,[]),('mantle','Subir na borda',35,20,[]),
('wall_run','Corrida na parede',34,14,[]),('vault','Salto sobre obstáculo',31,14,[]),
('interact','Interagir',26,11,[]),('carry','Transportar caixa',34,9,[]),('pick_up','Pegar objeto',29,15,[]),('salute','Continência',41,23,[])]
ciclos='idle walk run sprint backpedal strafe_l strafe_r crouch_walk guard stun swim_idle swim climb hang carry'.split()
andar='walk run sprint backpedal strafe_l strafe_r crouch_walk carry'.split()
agua='swim_idle swim dive'.split()
parede='climb hang mantle'.split()
# Amostras do volume real para assentar o tronco no chão nas quedas.
volumes={}
for obj in rig.children:
    if obj.type=='MESH':
        grupo=obj['junta']
        for vertice in obj.data.vertices:
            volumes.setdefault(grupo,[]).append((*vertice.co,1))
volumes={n:np.array(v) for n,v in volumes.items()}
peso_barra=np.array([1-e(v[2]/.00295,260,367) for v in volumes['Capa']])
run('movimento.py')
for i,(acao,titulo,N,pico,hits) in enumerate(fichas,7):
    key='%02d'%i
    col=collection(key+' | '+titulo)
    marker(0,key+' | '+titulo)
    for h in hits:marker(h,'Contato '+str(h))
    choques=[(h,.025 if acao=='hit_light' else .061) for h in hits]
    olhos={}
    poses=[movimento(t) for t in range(N+1)]
    clip=dict(tecla=key,titulo=titulo,acao=acao,inicio=start,quadros=N,fps=30,contatos=hits,previas=[pico],
              ciclo=acao in ciclos,raiz=[[round(x,5) for x in p['Raiz']] for p in poses])
    clips.append(clip)
    run('direcao.py')
    start+=N+1
