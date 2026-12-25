"""Roteiro contínuo a 30 fps. Distâncias em metros, placar ilustrativo."""
CAPITULOS=[('Clique','Rajada do Capitão',111),('Z','Âncora Fantasma',126),('X','Maré de Canhões',85),
           ('C','Prisão das Profundezas',97),('V','Domínio dos Sete Mares',210),('G','Onda Final',189)]
INI={}
TOTAL=0
for tecla,titulo,duracao in CAPITULOS:
    INI[tecla]=TOTAL+1
    TOTAL+=duracao
DIRETOS={'Clique':[24,31,38,45,52,59,66,73,80,93],'Z':[56,63,70,77,84,98]}
# Os pulsos do esqueleto conservam os quadros de contato. Entre eles entram
# as manoplas projetadas, com dois golpes curtos antes do último direto.
REPLICAS={'Clique':[27,35,41,49,55,63,69,77,84,88],'Z':[59,67,73,81,88,92]}
BATIDAS={k:sorted(ts+REPLICAS[k]) for k,ts in DIRETOS.items()}
def ataque(k,t):
    if t in DIRETOS[k]:
        return 'ed'[DIRETOS[k].index(t)%2],'Head'
    i=REPLICAS[k].index(t)
    return 'de'[i%2],['Chest','Head','SpineMid','Head'][i%4]
DANOS=[]
def acerto(tecla,t,valor,tipo):
    DANOS.append(dict(quadro=INI[tecla]+t,tecla=tecla,valor=valor,tipo=tipo))
for golpe,tempos in BATIDAS.items():
    total=126 if golpe=='Clique' else 85
    n=len(tempos)-1
    for i,t in enumerate(tempos[:-1]):
        acerto(golpe,t,round(total*(i+1)/n)-round(total*i/n),'replica' if t in REPLICAS[golpe] else 'soco')
    acerto(golpe,tempos[-1],68 if golpe=='Clique' else 85,'pesado')
acerto('Z',29,38,'gancho')
for t,v in [(33,54),(45,66),(57,93)]:acerto('X',t,v,'bomba')
for t in [42,56,70]:acerto('C',t,35,'elo')
for t in [40,60,80]:acerto('V',t,41,'giro')
acerto('V',108,145,'ruptura')
for t in [54,74,94,114]:acerto('G',t,47,'onda')
acerto('G',123,250,'final')
DANOS.sort(key=lambda d:d['quadro'])
for d in DANOS:
    if d['tipo'] in ('soco','replica','pesado'):
        k=d['tecla']
        d['lado'],d['alvo']=ataque(k,d['quadro']-INI[k])
VIDA=sum(d['valor'] for d in DANOS)
ALVOS_X=[(-.34,-5.48,.092),(.56,-5.98,.084),(-.19,-6.54,.08)]
CENTRO_C=-6.05
CENTRO_V=-4.95
AVANCO=4.04
CONTROLE={'Clique':[(24,104)],'Z':[(29,110)],'X':[(33,35),(45,49),(57,78)],'C':[(7,19),(31,90)],'V':[(24,142)],'G':[(54,146)]}
