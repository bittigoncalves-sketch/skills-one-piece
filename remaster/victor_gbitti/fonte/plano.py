capitulos=[
 (1,'Victor × Gbitti','O último segundo'),
 (76,'Victor   /   Z','Banshita no Zamui'),
 (166,'Gbitti   /   TAB','Alvo automático'),
 (196,'Gbitti   /   Z','Sopro de Fogo'),
 (256,'Gbitti   /   F','Troca de Posição'),
 (307,'Victor   /   X','Tenshōgun'),
 (391,'Gbitti   /   X','Parada Temporal'),
 (541,'Victor   /   C','Ga-Suken Nidomai'),
 (637,'Victor   /   V','Campo Santo'),
 (733,'Gbitti   /   C','Kamehameha'),
 (841,'Gbitti   /   V','Domínio Temporal'),
 (991,'Victor   /   C','Ga-Suken Nidomai'),
 (1027,'Gbitti   /   G','Pó'),
 (1111,'Victor   /   V','Campo Santo'),
 (1164,'Victor × Gbitti','Empate')]
socos=list(range(433,500,6))
tiros=list(range(325,361,4))+[383,387,391]
raios=[581,598,615,1134]
fortes=[47,126,143,214,281,397,421,505,522,*raios,676,780,790,857,937,1051,1129,1164]
# Tempo da coreografia → quadros de exibição. Os cortes e contatos usam o mesmo mapa.
INICIO=-74
trocas=[(-43,0,'soco',1),(-30,1,'soco',-1),(-15,0,'chute',-1),(9,1,'soco',1),(22,1,'chute',1),(47,0,'chute',1),(705,0,'soco',-1),(719,1,'chute',-1),(937,1,'soco',1),(949,1,'chute',1)]
ritmo=[(-74,1),(-44,27),(-30,37),(-15,51),(-12,59),(9,75),(22,87),(46,103),(49,112),(76,132),
       (115,154),(126,159),(143,166),(147,174),(166,184),(196,204),(205,213),(218,231),(226,245),(231,256),(256,282),(280,295),(281,296),(307,310),
       (325,320),(369,344),(391,355),(397,360),(419,377),(420,378),(421,379),(433,392),(439,400),(487,436),(496,448),(499,457),(502,465),(505,467),(516,474),(522,482),(525,490),(541,506),(556,516),(568,525),(581,534),(615,561),(637,576),(660,587),(684,596),(695,607),(705,621),(719,636),(723,644),(733,659),(765,681),(780,689),(790,694),(794,704),(841,733),(868,750),(907,783),(937,808),(949,820),(953,830),(991,859),(1027,883),(1051,903),(1111,945),(1134,967),(1164,994),(1200,1020)]
# Intervalos extras para a perseguição, o rebote na parede e a leitura dos impactos.
expansao=[(-74,0),(-44,8),(-15,13),(22,22),(76,29),(196,32),(256,51),(281,51),(397,51),(421,51),(499,64),(541,79),(581,89),(637,94),(705,108),(733,122),(780,128),(841,137),(907,146),(949,152),(991,163),(1051,167),(1111,174),(1164,180),(1200,180)]
def interpolar(t,tabela):
    if t<=tabela[0][0]:return tabela[0][1]
    for (a,x),(b,y) in zip(tabela,tabela[1:]):
        if t<=b:return x+(y-x)*(t-a)/(b-a)
    return tabela[-1][1]
def quadro(t):return interpolar(t,ritmo)+interpolar(t,expansao)
def F(t):return round(quadro(t))
def instante(f):
    return interpolar(f,[(quadro(t),t) for t in sorted(set(t for t,_ in ritmo+expansao))])
capitulos[0]=(INICIO,'Victor × Gbitti','O último segundo')
capitulos.insert(9,(691,'Victor × Gbitti','Corpo a corpo'))
fortes=[*[h for h,_,_,_ in trocas],126,143,229,281,397,421,499,522,566,*raios,662,780,790,857,1051,1129,1164]
# Os atos ocupam setores distintos do pátio. Cortes contínuos na primeira
# recuperação, com o domínio entrando antes da revanche na galeria.
TOTAL=2700
tomadas=[(1,669,INICIO,636,0),(670,866,637,840,0),(867,1002,841,990,0),
         (1003,1189,76,306,1),(1190,1414,307,540,1),(1415,1500,541,636,1),(1501,2700,INICIO,1200,2)]
def posicao(t,c):
    ini,fim,a,b,ato=c
    return ini+(quadro(t)-quadro(a))*(fim-ini)/(quadro(b)-quadro(a))
def trecho(f):return next(c for c in tomadas if c[0]<=f<=c[1])
def origem(f):
    ini,fim,a,b,ato=trecho(f)
    return instante(quadro(a)+(f-ini)*(quadro(b)-quadro(a))/(fim-ini))
def eventos(t):
    return [round(posicao(t,c)) for c in tomadas if c[2]<=t<=c[3]]
partes=[]
for t,quem,acao in capitulos:
    for j,f in enumerate(eventos(t)):
        if f==1003:partes.append((f,quem,'Corte duplo'));continue
        if f==1501:acao='Último assalto'
        partes.append((f,quem,acao))
partes.sort()
impactos=[f for t in fortes for f in eventos(t)]
