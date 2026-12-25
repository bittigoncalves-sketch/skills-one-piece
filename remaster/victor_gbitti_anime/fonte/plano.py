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
# O trecho novo é encenado em coordenadas do pátio. O número local n começa em zero.
BASE=1201
tomadas=[(1,669,INICIO,636,0),(670,2169,BASE,2700,1),(2170,2700,637,1200,2)]
def trecho(f):return next(c for c in tomadas if c[0]<=f<=c[1])
def origem(f):
    ini,fim,a,b,ato=trecho(f)
    if ato==1:return BASE+f-ini
    return instante(quadro(a)+(f-ini)*(quadro(b)-quadro(a))/(fim-ini))
def eventos(t):
    for ini,fim,a,b,ato in tomadas:
        if a<=t<=b:
            if ato==1:return [ini+t-BASE]
            return [round(ini+(quadro(t)-quadro(a))*(fim-ini)/(quadro(b)-quadro(a)))]
    return []
# n, autor, membro, lado. Cada contato tem carga, arco, impacto e recuo.
combos=[
 (44,1,'soco',1),(58,0,'soco',-1),(74,1,'chute',-1),(97,0,'soco',1),
 (211,1,'soco',-1),(229,0,'chute',1),(253,0,'soco',-1),(276,1,'chute',1),
 (436,0,'chute',-1),(451,1,'soco',1),(466,0,'soco',-1),(491,1,'chute',-1),
 (613,1,'soco',1),(625,1,'soco',-1),(643,0,'chute',1),(664,0,'soco',1),
 (791,0,'soco',-1),(812,1,'chute',1),(837,1,'soco',-1),
 (946,0,'chute',1),(968,1,'soco',1),(993,0,'soco',-1),
 (1156,1,'chute',-1),(1177,0,'soco',1),(1191,0,'soco',-1),(1213,1,'soco',1),
 (1404,0,'chute',-1),(1421,1,'soco',1),(1436,1,'soco',-1),(1453,0,'soco',1),(1469,1,'chute',1)]
trocas.extend((BASE+n,i,k,l) for n,i,k,l in combos)
salvas=[140,147,155,163,171,178,254,259,368,373,380,391,398,459,467,644,653,667,877,885,895,908,1178,1192,1282,1291,1301,1314,1330,1341,1355,1365,1373]
cortes_ar=[103,224,430,793,985,1262,1401,1454]
faiscas=[45,74,212,277,438,491,614,626,812,838,946,969,1156,1214,1405,1422,1437,1469]
sopros=[(313,358),(555,594),(1027,1067),(1315,1351)]
feixes=[(699,759),(1084,1133)]
capitulos.extend((BASE+n,quem,nome) for n,quem,nome in [
 (0,'Victor × Gbitti','Guarda quebrada'),(83,'Victor   /   Z','Corte de retorno'),
 (128,'Victor   /   X','Rajada em fuga'),(193,'Gbitti   /   TAB','Interceptação'),
 (239,'Victor × Gbitti','Disparo à queima-roupa'),(296,'Gbitti   /   Z','Parede de fogo'),
 (362,'Victor   /   X','Tiro na subida'),(418,'Victor   /   Z','Queda rubra'),
 (482,'Gbitti   /   F','Inversão no salto'),(538,'Gbitti   /   Z','Rastro de brasas'),
 (602,'Victor × Gbitti','Chute de ruptura'),(681,'Gbitti   /   C','Feixe rasante'),
 (764,'Victor   /   Z','Espada contra o tempo'),(852,'Victor   /   X','Fogo cruzado'),
 (927,'Victor × Gbitti','Disputa aérea'),(1005,'Gbitti   /   TAB + Z','Caçada vertical'),
 (1076,'Gbitti   /   C','Canhão da muralha'),(1140,'Victor × Gbitti','Choque no pouso'),
 (1234,'Victor   /   Z','Corte ascendente'),(1274,'Victor   /   X','Entre duas paredes'),
 (1310,'Gbitti   /   Z','Fogo contra mana'),(1380,'Victor × Gbitti','Última descida')])
fortes+=[BASE+n for n in [*[h for h,*_ in combos],*cortes_ar,516,721,1108,1369]]
partes=sorted((f,quem,a) for t,quem,a in capitulos for f in eventos(t))
impactos=[f for t in fortes for f in eventos(t)]
