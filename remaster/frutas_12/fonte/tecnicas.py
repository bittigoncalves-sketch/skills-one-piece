"""Roteiros editoriais das pranchas. A chave é a prévia, pois na Shiro duas ações usam F.
Cada entrada reúne intenção, animação observada, proposta de integração e teste manual.
Os quadros citados no roteiro são locais e começam em zero.
"""
tecnicas = {
'atsu': {
'Z': (
'Expulsar uma onda de calor pela mão para queimar e empurrar os inimigos à frente. O golpe abre espaço na direção da mira.',
'O jogador recua o ombro e estende o braço. De 15 a 28, o feixe alcança o ponto frontal. Cinco anéis saem em sequência e aumentam de tamanho ao avançar. O clarão na ponta começa no 25 e termina no 48. A mão baixa na recuperação.',
'Varrer o trecho que a onda acabou de percorrer. No primeiro contato com cada inimigo, aplicar o impacto, empurrar para longe do emissor e iniciar a queimadura. Tratar o dano posterior da queimadura separadamente do empurrão. Os cinco anéis representam a expansão de um disparo.',
'Alinhar dois alvos à frente e outro atrás. Os dois da frente devem recuar na direção do disparo. O de trás fica intacto. Conferir que os pulsos de queimadura não repetem o empurrão.'),
'X': (
'Concentrar o calor num corte arqueado de alta temperatura. A lâmina deve cobrir a faixa varrida pelo braço e permitir acertar inimigos lado a lado.',
'O tronco arma o golpe de lado e gira com o ombro. Seis faixas curvas surgem a partir do 12, formam um único fio entre 23 e 29 e se apagam até 46. O brilho concentrado marca a passagem da borda dianteira. A espessura varia ao longo do arco. Sete línguas de fogo se projetam para dentro da curva.',
'Usar a posição anterior e a atual do fio para testar o arco ao longo da varredura. Registrar um corte por alvo e por execução. A prancha não define queimadura persistente para X, por isso ela fica em aberto.',
'Colocar inimigos nos dois extremos do arco e um fora da curva. Conferir que o contato acompanha a passagem do fio e que a sobreposição das seis faixas não multiplica o dano.'),
'C': (
'Criar uma zona de calor extremo ao redor do usuário. Inimigos que permanecerem sobre o piso aquecido devem receber dano contínuo.',
'O usuário baixa o centro de gravidade e abre os braços. A partir de 13, três frentes se expandem pelo chão. Os círculos de fogo e as labaredas giram em torno do ponto de lançamento e se dissipam durante a recuperação.',
'Fixar o centro no chão onde o golpe começou. Ativar o dano quando a borda aquecida chegar ao alvo. Avaliar a permanência em intervalos regulares e interromper os pulsos ao sair ou quando o campo apagar. A altura das faíscas é decorativa.',
'Comparar quem cruza rapidamente com quem permanece. O segundo deve receber mais pulsos. Sair e voltar ao campo não deve criar duas contagens simultâneas.'),
'F': (
'Converter o corpo em calor puro e aumentar velocidade, resistência e dano enquanto a forma estiver ativa.',
'As placas incandescentes acompanham cabeça, tronco e membros entre 11 e 23. O usuário acelera e deixa rastros de calor que crescem até 28. A corrida atinge a maior distância perto de 69. O corpo retorna à guarda para encerrar a demonstração.',
'Separar ativação, manutenção e saída. Aplicar os três modificadores uma única vez quando o revestimento se completar. Fazer a trilha seguir o movimento real. Na saída, desfazer apenas os bônus dessa forma, sem puxar o jogador à origem do clipe.',
'Medir corrida, dano causado e dano recebido com o mesmo equipamento antes, durante e depois. Repetir F e interromper a forma por morte para detectar acúmulo ou brilho residual.')
},
'bara': {
'Z': (
'Separar os segmentos do corpo e soltar lâminas em leque. A prancha mostra várias trajetórias frontais em alturas diferentes.',
'O tronco se divide em faixas, as extremidades se afastam e os cortes brilham. Sete gumes partem em sequência a partir de 14. As últimas pontas terminam o percurso perto de 50. As partes se juntam novamente ao final. Cada gume descreve uma curva lateral e leva duas faixas de luz que afinam nas pontas.',
'Distribuir as trajetórias em torno da mira e testar cada percurso entre quadros. Definir o limite de acertos por vítima na salva para que o encontro das pontas na origem não concentre todo o dano. Preservar o controle do personagem no centro.',
'Usar alvos baixo, alto e lateral. Conferir a abertura do leque e as lacunas entre trajetórias. Após cancelar, cabeça, mãos e pernas devem voltar ao corpo sem deslocar a colisão do jogador.'),
'X': (
'Fazer os membros separados girarem ao redor do eixo do usuário para atingir adversários que o cercam.',
'As partes se afastam durante a preparação. O corpo executa duas voltas entre 10 e 49. Seis rastros em alturas diferentes acompanham a órbita e se fecham antes da recomposição. Cada órbita combina uma faixa larga, um rastro interno e uma borda clara.',
'Detectar contato nas faixas varridas ao redor do eixo, inclusive atrás. Se o giro puder acertar novamente, renovar o contato por volta completa. Os rastros seguem uma mesma rotação e não justificam seis danos simultâneos.',
'Distribuir alvos em quatro direções e manter um além da órbita. Verificar a ordem dos contatos, a cadência por volta e a recomposição mesmo se a segunda volta for interrompida.'),
'C': (
'Lançar duas lâminas diagonais em sentidos opostos para formar um X à frente. A região central concentra o encontro dos cortes.',
'Os braços se cruzam enquanto o tronco flutua dividido. As duas lâminas avançam de 15 a 45 com inclinações opostas. De 27 a 47 há um estouro de fragmentos no cruzamento. O quadro 32 mostra bem as duas diagonais. As lâminas têm uma borda curva, um núcleo branco e dois rastros que se estreitam nas extremidades.',
'Calcular os dois segmentos móveis e resolver o encontro com a mesma identificação de ataque. Uma vítima que toque as duas diagonais no mesmo instante recebe um único impacto central, salvo decisão explícita de dano duplo.',
'Posicionar um alvo em cada diagonal e outro na interseção. Confirmar o acerto nas pontas, a ausência de dano entre as faixas e a contagem de um evento no centro.'),
'V': (
'Elevar o corpo fragmentado e lançar uma chuva de lâminas para todos os lados. A ação cobre o entorno do usuário.',
'Os membros sobem e se separam. Vinte e cinco retalhos saem em quatro grupos a partir de 17, 20, 23 e 26. As trajetórias vão do centro para fora e perdem altura. Anéis no chão mostram a propagação antes de o corpo descer. Os retalhos têm uma face larga inclinada e variam em altura ao longo do percurso.',
'Disparar do centro elevado nas direções radiais e encerrar cada trajetória no primeiro obstáculo válido. Tratar os anéis como indicação da propagação. Definir o máximo de contatos de uma salva por alvo, sobretudo perto do centro.',
'Testar à frente, atrás e nos flancos, com uma parede cobrindo parte do círculo. Conferir que uma lâmina bloqueada não aparece do outro lado e que o usuário termina recomposto.')
},
'batto': {
'Z': (
'Executar uma mordida rápida de curta distância com as presas. A referência mostra contato direto com a vítima, sem indicar recuperação de vida.',
'As presas e os olhos surgem entre 6 e 13. O corpo avança com a cabeça inclinada e os braços para trás. A aproximação chega ao máximo no 21. Três rasgos e um clarão junto à boca marcam o contato entre 18 e 42. Os três rasgos surgem com um quadro de intervalo e deixam pontas de luz avermelhada.',
'Limitar a investida à superfície livre diante do jogador. Testar um volume curto à frente da boca quando a cabeça alcançar a vítima. Resolver uma mordida por avanço. Manter cura e drenagem como decisões de balanceamento ainda abertas.',
'Comparar uma vítima ao alcance, outra atrás e um avanço sem alvo. Conferir que a boca coincide com o impacto, que a investida para na parede e que errar não causa dano.'),
'X': (
'Disparar energia negra em linha frontal. É a opção de alcance direto da fruta.',
'O braço se estende e o núcleo escuro parte da mão. Seis caudas negras e magenta se abrem entre 15 e 26. A ponta se concentra no ponto de destino e produz um clarão entre 24 e 46. Três vórtices em arcos descontínuos partem em sequência e acompanham o disparo.',
'Orientar o eixo pela mira no disparo. Colocar a ponta e o clarão no primeiro contato válido ou no fim do alcance. Resolver o impacto uma vez, mesmo com várias caudas visuais. Definir se existe perfuração antes de permitir que continue.',
'Testar alvo próximo, alvo no limite e parede intermediária. O clarão deve acompanhar o contato real. Uma cauda que ainda se dissipa não deve causar outro golpe.'),
'C': (
'Invocar uma revoada de morcegos que avança sobre o inimigo. O volume do bando aumenta durante o percurso e se fecha no destino.',
'O usuário levanta os braços. Quatorze morcegos surgem em grupos entre 14 e 26, com duas asas articuladas por animal. Cada voo dura 33 quadros e descreve uma curva própria. No 36, a revoada está aberta. Um filete vermelho acompanha a borda superior das duas faces de cada asa.',
'Escolher uma direção ou alvo na liberação. Distribuir os contatos ao longo da passagem do bando. Controlar o dano pela sequência, sem gerar um acerto para cada asa. A prancha não especifica perseguição automática.',
'Mover a vítima transversalmente e observar quais partes do bando realmente passam por ela. Cancelar durante o voo e verificar que as asas e os corpos são removidos juntos.'),
'F': (
'Assumir a aparência de um vampiro alado, com presas, casaca e asas abertas. Voo livre, cura e bônus numéricos não estão definidos na prancha.',
'O corpo escurece e o colete e as abas da casaca acompanham o tronco. As asas se desdobram entre 15 e 32, batem durante a suspensão e se recolhem entre 67 e 81. O personagem desce e recupera a postura.',
'Manter a raiz de cada asa presa às costas enquanto a forma estiver ativa. Separar a batida contínua da animação de entrada. Se houver voo controlável, tratar decolagem e aterrissagem como estados próprios, sem presumir que a suspensão do clipe já os implementa.',
'Ativar de frente, de perfil e perto de uma parede. Verificar simetria, encaixe durante o giro e remoção da casaca, olhos, asas e presas ao encerrar ou trocar de fruta.')
},
'gasu': {
'Z': (
'Lançar uma nuvem de gás venenoso que causa dano contínuo aos inimigos expostos.',
'Doze volumes de vapor violeta se desprendem da mão em sequência desde 14 e crescem à frente. A caveira aparece de 29 a 37, permanece sobre a massa e desaparece até 56. A névoa se desfaz ao final.',
'Criar uma região de exposição acompanhando a nuvem. Contabilizar o tempo dentro do gás por vítima e aplicar pulsos de veneno. Encerrar a exposição na saída. A duração de eventual veneno residual precisa de definição própria.',
'Manter um alvo no centro e fazer outro atravessar a borda. A exposição longa deve causar mais dano. Sobrepor duas partículas da mesma nuvem não deve duplicar os pulsos.'),
'X': (
'Comprimir o gás e detoná-lo em uma área à frente. O principal impacto ocorre no momento em que o volume se expande.',
'Um fio claro sai da mão. Nove bolsas se condensam junto ao ponto de destino e se afastam entre 23 e 34. Um anel e estilhaços azuis aparecem no 25. A massa se dissipa até 49.',
'Fixar o centro no ponto atingido e avisar durante a condensação. Liberar um único impacto radial quando a frente de expansão alcançar cada vítima. A fase de preparação permite sair da área antes da detonação.',
'Fazer um alvo sair na preparação e outro entrar antes da expansão. Conferir qual foi atingido e verificar que o efeito não continua causando pulsos tóxicos depois do estouro.'),
'C': (
'Envolver um inimigo em gás denso para reduzir movimento e capacidade de ataque. A descrição da prancha indica redução, sem exigir paralisia total.',
'Os braços fecham o gesto de contenção. Quatro camadas de gás sobem em sequência a partir de 14. As cintas luminosas delimitam o corpo da vítima. A coluna gira no ponto frontal e depois se desfaz.',
'Associar as cintas à vítima escolhida. Aplicar redução de deslocamento e definir o aspecto afetado do ataque, como a cadência. Manter os dois modificadores vinculados à mesma fonte e removê-los ao encerrar a asfixia.',
'Comparar tempo para percorrer o mesmo trecho e frequência de ataque antes, durante e depois. Se a vítima desaparecer, a coluna deve sumir sem prender o próximo alvo.'),
'F': (
'Converter o usuário em gás, aumentar a mobilidade e permitir que atravesse alvos e ataques por tempo limitado.',
'O revestimento violeta acompanha as articulações. O corpo flutua, nove rolos de fumaça orbitam em alturas diferentes e duas espirais percorrem a silhueta. O corpo volta a assentar quando a fumaça se retrai.',
'Ativar mobilidade e intangibilidade apenas na fase gasosa. Separar as colisões com personagens e ataques das colisões com o cenário. Ao sair, resolver sobreposições em uma posição livre antes de restaurar a colisão normal.',
'Atravessar um oponente durante a forma e receber um golpe antes e depois da saída. Verificar que o fim do efeito restaura a vulnerabilidade e não deixa o jogador dentro de uma parede.')
},
'mochi': {
'Z': (
'Esticar o braço de mochi para acertar um soco pesado à distância e arremessar o alvo na direção do golpe.',
'O ombro avança e a massa cresce na mão. O punho se projeta entre 14 e 26, permanece estendido até 35 e retorna até 47. O clarão de 24 a 42 está na face dianteira do punho.',
'Varrer o espaço percorrido pelos nós dos dedos durante a extensão. Adaptar o comprimento do braço à distância real de contato e aplicar o impulso no sentido do soco. Recolher o braço sem causar outro impacto no caminho de volta.',
'Testar a curta e a longa distância, inclusive contra uma parede. O alvo deve sair na direção do punho e a massa deve permanecer ligada ao pulso até se retrair.'),
'X': (
'Fazer lanças de mochi emergirem do solo em sequência. Os alvos alcançados pela erupção devem sofrer dano em área e ser derrubados.',
'O jogador golpeia para baixo. Um manto rosa cobre a faixa à frente. Dezessete estacas começam a nascer entre 12 e 28 e atingem a altura máxima entre 19 e 35. A fileira progride para longe do lançador.',
'Projetar cada base sobre o terreno e testar a subida das pontas, respeitando o desnível do piso. Aplicar a derrubada na primeira lança que alcançar a vítima. Evitar reiniciar a queda a cada estaca vizinha.',
'Dispor vítimas perto e longe na mesma faixa. A mais próxima deve reagir primeiro. Conferir que uma vítima ao lado da faixa permanece de pé e que as estacas não atravessam outro andar.'),
'C': (
'Espalhar uma superfície pegajosa que desacelera inimigos e os deixa vulneráveis a ataques enquanto permanecem na área.',
'O personagem abre os braços sobre uma poça larga. Seis colunas com gotas se elevam em volta do centro a partir de 15. Laços helicoidais sobem de 21 a 32 e giram até a dissolução do domínio.',
'Usar a superfície da poça para detectar permanência. Aplicar a redução de mobilidade e associar a vulnerabilidade à mesma fonte. O tipo de vulnerabilidade, como aumento de dano recebido, é uma escolha pendente. Ancorar os laços às vítimas se elas se moverem.',
'Entrar por uma borda, atravessar o centro e sair pelo outro lado. Conferir recuperação do movimento e da defesa sem empilhar penalidades ao passar entre colunas.'),
'V': (
'Bombardear um alvo com socos de várias direções e, no fim da sequência, envolvê-lo em mochi para prendê-lo por alguns segundos.',
'Os ombros se alternam. Dezoito punhos partem em tempos diferentes a partir do 13 e convergem sobre o mesmo ponto. A amarra final cresce entre 42 e 57, acompanha os últimos socos e se recolhe de 77 a 87.',
'Separar a cadência dos acertos da prisão final. Atualizar o ponto de convergência durante a sequência. Confirmar o último contato válido antes de prender a vítima. A duração jogável da prisão é independente do tempo em que o laço aparece na prévia.',
'Interromper a sequência antes do fechamento e confirmar que não sobra prisão. Na execução completa, contar vários impactos e uma única aplicação da amarra, com liberação ao expirar.'),
'F': (
'Assumir o Corpo de Mochi mostrado na prancha. O volume dos braços, do peito e dos punhos cresce e comunica a elasticidade da massa. A prancha deixa os bônus dessa forma em aberto.',
'O revestimento acompanha os membros entre 11 e 23. Três camadas de massa em cada lado do peito e duas manoplas aumentam a silhueta. O personagem sustenta os braços abertos e o volume se recolhe no fim.',
'Conservar uma postura de manutenção depois da entrada. Fazer as manoplas acompanharem os punhos ao usar Z ou V e evitar duplicar a mão na transição para o ataque. Não deduzir redução de dano ou resistência apenas pelo tamanho do modelo.',
'Ativar F, atacar, voltar à postura e desfazer a forma. Verificar as duas mãos, a ligação entre braço e punho estendido e a restauração do corpo base sem manoplas extras.')
},
'noro': {
'Z': (
'Disparar um feixe de lentidão para atingir um inimigo à distância e reduzir sua velocidade.',
'A mão aponta para a frente. Uma espiral gira na palma desde 13. O feixe se estende de 15 a 28 e a ampulheta cresce entre 24 e 33 sobre o ponto de contato. O clarão termina no 45. Três espirais viajam ao longo do feixe com cinco quadros de intervalo.',
'Traçar o disparo da mão até a primeira vítima válida. Aplicar a lentidão no contato e acompanhar o alvo com a ampulheta. Ao errar, deixar o feixe se dissipar sem criar um estado em outra vítima.',
'Comparar uma vítima em movimento com outra fora da linha. A primeira deve perder velocidade no contato e voltar ao ritmo inicial quando a ampulheta desaparecer.'),
'X': (
'Expandir anéis de energia ao redor do usuário, desacelerando os inimigos que a frente circular alcançar.',
'O jogador abre os dois braços. Quatro ondas começam nos quadros 12, 16, 20 e 24 e se expandem rente ao solo. As ampulhetas nos quatro lados ilustram alvos possíveis, sem impor um limite de quatro vítimas.',
'Medir a distância ao centro entre o raio anterior e o atual de cada onda. Reconhecer a passagem da borda mesmo em alta velocidade. Renovar a lentidão da mesma execução sem multiplicar a penalidade a cada anel.',
'Colocar um inimigo perto e outro na periferia. O próximo deve ser afetado primeiro. Fazer um terceiro entrar atrás da última onda e confirmar que o piso não continua ativo.'),
'C': (
'Marcar uma vítima específica com lentidão intensa por alguns segundos. A marca deve continuar identificando o mesmo inimigo enquanto ele se move.',
'A mão permanece apontada. A ampulheta grande se forma de 18 a 26. Quatro ecos percorrem o ponto marcado e os círculos no chão ajudam a localizar a vítima. A demonstração usa um ponto fixo no espaço. O selo fica inclinado em direção ao lançador para exibir o desenho da ampulheta.',
'Validar o alvo na aplicação e guardar sua identidade. Prender o indicador acima da cabeça e aplicar a penalidade somente nele. A marca é mais intensa que o disparo comum, mas a proporção entre as duas intensidades ainda precisa de ajuste.',
'Fazer duas vítimas trocarem de posição após a marcação. A ampulheta e a lentidão devem permanecer na vítima inicial. Destruir o alvo deve encerrar a marca.'),
'V': (
'Liberar uma explosão temporal ampla que causa forte lentidão em vários adversários na região atingida.',
'O usuário ergue os braços e surge um mostrador gigante. Os dois ponteiros percorrem arcos de tamanhos diferentes entre 14 e 43. O clarão de 28 a 49 e as ondas no piso indicam a descarga diante do usuário.',
'Resolver o centro da explosão na direção escolhida e avaliar os inimigos dentro da área durante a descarga. Aplicar uma lentidão forte por vítima. Congelar completamente o tempo ou pausar o mundo extrapolaria a descrição da prancha.',
'Verificar a reação simultânea de alvos no centro e nas bordas. Um personagem distante deve continuar em velocidade normal. Conferir que o relógio não altera o tempo global da cena.')
},
'numa': {
'Z': (
'Criar uma poça de pântano sob o inimigo e conter seu deslocamento com lama que sobe ao redor do corpo.',
'O braço conduz a lama ao ponto frontal. A poça se abre e quatro laços grossos começam a subir entre 13 e 19. Cada volta atinge uma altura diferente e as gotas se desfazem quando a lama baixa.',
'Validar a posição no solo e selecionar quem ocupa a poça no fechamento. Conter a translação horizontal da vítima presa até a lama ceder. Definir separadamente se ela ainda pode atacar. Evitar afundar fisicamente o corpo através do piso.',
'Entrar antes e depois do fechamento. O alvo contido deve recuperar o movimento ao sair do estado. Conferir que a poça vazia não prende alguém fora dos limites.'),
'X': (
'Projetar uma rajada de lama em linha frontal. A força visual vem da massa concentrada lançada pela mão.',
'O jogador avança o ombro. Sete filamentos grossos se esticam entre 15 e 27. Vinte e quatro respingos saem em momentos diferentes, seguem trajetórias curvas e desaparecem além da ponta do jato.',
'Testar o volume central da rajada entre a palma e o ponto de colisão. Fazer os respingos se espalharem no impacto. A descrição não especifica prisão, cegueira ou lentidão para este disparo.',
'Comparar contato com o centro e passagem sob respingos laterais. O primeiro deve produzir impacto. Uma parede deve encurtar o jato e impedir dano atrás dela.'),
'C': (
'Afundar o próprio corpo na lama, deslocar-se pelo pântano e emergir no destino. É um recurso de mobilidade.',
'O usuário abaixa o tronco e submerge entre 11 e 23. A cabeça e os olhos ficam próximos da superfície. Cinco marolas acompanham o percurso. O corpo sobe entre 66 e 80. A prévia usa um piso opaco para ocultar a parte submersa.',
'Manter a colisão de navegação sobre o terreno e baixar apenas a representação visual. Guiar a trilha pela direção real. Validar o ponto livre de saída e manter o jogador no destino, sem reproduzir a volta da demonstração. Invulnerabilidade não foi especificada.',
'Mergulhar em terreno plano e junto a uma quina. Bloquear a passagem por paredes. Cancelar no meio e confirmar que o corpo reaparece acima do chão, com câmera e controle restaurados.'),
'V': (
'Erguer uma criatura de lama de grande porte e usar os braços pesados para atacar a região à sua frente.',
'A base se espalha no piso. O colosso cresce entre 14 e 32 e as duas garras se armam entre 21 e 37. Os golpes são defasados, com os braços atingindo a maior inclinação perto de 47 e 59. A massa desaba até 84.',
'Orientar a criatura para a região escolhida. Usar volumes separados para as duas garras durante a descida. Cada braço pode produzir um contato próprio. Os dedos e o lodo pendente pertencem à mesma mão. Encerrar a invocação ao terminar a sequência.',
'Dispor vítimas sob cada mão e uma atrás da criatura. Conferir a ordem dos ataques e a ausência de colisão ofensiva durante o surgimento e após o colapso.')
},
'ori': {
'Z': (
'Lançar algemas negras e imobilizar um inimigo. As correntes fazem a ligação visual entre a mão do usuário e a vítima capturada.',
'O braço se estende e duas correntes se desenrolam. A algema viaja da mão ao ponto de captura entre 14 e 28. Um pulso violeta de 24 a 41 assinala o fechamento do aro. Dois arcos giram ao redor da algema no ponto de captura entre 21 e 45.',
'Verificar a trajetória antes de prender. Fechar a algema sobre a vítima atingida, bloquear o deslocamento e atualizar as duas extremidades da corrente se o lançador se mover. Liberar o vínculo ao término da contenção.',
'Acertar uma vítima em corrida e depois errar o disparo. Confirmar que a primeira para no fechamento e que o erro não deixa ninguém preso. Trocar de cena com o vínculo ativo e conferir a limpeza.'),
'X': (
'Erguer uma gaiola de ferro ao redor do alvo para limitar o espaço em que ele pode se mover.',
'O jogador baixa o gesto em direção ao solo. Os pilares se estendem entre 17 e 30. As barras, os aros horizontais e as pontas fecham uma cela quadrada, acompanhada por partículas e ondas no piso.',
'Assentar a base em terreno válido. Ativar a barreira no fechamento e permitir movimento dentro da cela. Resolver sobreposição de personagens com as barras antes de criar a colisão. Liberar a passagem quando a gaiola recolher.',
'Testar uma vítima dentro, outra junto à borda e uma fora. A de dentro pode mudar de posição sem atravessar as grades. Ao terminar, verificar que nenhuma parede invisível permanece.'),
'C': (
'Prender vários inimigos com correntes independentes e trazê-los para perto do usuário.',
'Três destinos ilustrativos recebem dois cabos e uma algema cada. Os aros fecham por volta de 28. O corpo recua os braços e, entre 36 e 51, os pontos presos se aproximam da mão enquanto os cabos encurtam. Filetes de luz nos elos acompanham o movimento de cada corrente.',
'Criar um vínculo por vítima válida e iniciar a tração apenas após o fechamento. Aproximar cada alvo até uma distância livre de colisão. Se um caminho estiver bloqueado, interromper aquela tração sem soltar os outros alvos.',
'Usar três vítimas, uma atrás de um obstáculo. Comparar o comprimento dos cabos e confirmar que as vítimas livres se aproximam, sem atravessar o usuário ou amontoar os corpos no mesmo ponto.'),
'V': (
'Fechar uma prisão reforçada em uma região maior, retendo em conjunto os inimigos capturados durante o fechamento.',
'A cela se ergue de 17 a 30. Duas correntes diagonais se cruzam de 26 a 34 e a fechadura aparece de 31 a 37. O cadeado central marca o fim da montagem. A prévia mostra a estrutura completa no 41.',
'Delimitar a área antes de subir a grade. Resolver quais vítimas estão dentro ao selar e manter uma única prisão compartilhada. Desativar a colisão no momento da abertura e remover correntes e cadeado junto com as barras.',
'Prender várias vítimas e remover uma delas antes do fim. A cela deve continuar para as demais. No encerramento, todas devem sair sem restrição e sem nova captura pelo efeito que se dissipa.')
},
'oto': {
'Z': (
'Emitir ondas sonoras concêntricas que avançam a partir da mão e atingem os inimigos no caminho.',
'O ombro gira e a mão aponta para a frente. Oito aros de diâmetro crescente aparecem em sequência desde 13. Cada aro oscila em profundidade. O brilho entre 27 e 43 representa o contato na extremidade do feixe.',
'Calcular a progressão da frente sonora a partir do emissor. Usar uma seção transversal que se alarga com a distância. Definir a cadência de acerto pelo pulso sonoro em vez de contar cada aro como um projétil.',
'Alinhar uma vítima perto e outra longe. O contato deve chegar à primeira antes da segunda. Um alvo lateral pode entrar na parte mais larga da frente sem tocar a parte estreita.'),
'X': (
'Produzir um estrondo concentrado num ponto à frente e liberar uma explosão sônica de alta intensidade na área.',
'O tronco acompanha o golpe para baixo. Quatro anéis verticais começam entre 19 e 25. Um feixe de estilhaços se abre de 21 a 43 sobre o ponto de impacto. Ondas horizontais percorrem o chão.',
'Usar o ponto indicado pela mira para centralizar a explosão. Avaliar os alvos em torno desse centro e aplicar um impacto concentrado. O lançamento de vítimas para cima aparece na ilustração e pode ser testado como reação complementar.',
'Colocar um alvo perto do lançador, outro no centro do estrondo e um terceiro fora do raio. Conferir a origem do impacto e a ausência de acertos extras pelas linhas luminosas.'),
'C': (
'Enviar projéteis em forma de notas musicais que perseguem inimigos e explodem ao contato.',
'O pulso conduz a melodia. Sete notas saem com intervalo de quatro quadros a partir do 12. Cada uma segue uma curva de 23 quadros e produz um pequeno clarão. O arquivo usa destinos fixos para demonstrar o percurso. As colcheias têm hastes com relevo e descrevem arcos de alturas e aberturas diferentes.',
'Selecionar um alvo válido por nota e atualizar a direção durante o voo, com limite de curva. Encerrar cada nota no primeiro impacto e gerar a explosão ali. Se o alvo desaparecer, manter a última direção até expirar ou atingir um obstáculo.',
'Fazer o alvo mudar de direção, esconder-se atrás de uma parede e desaparecer durante a salva. Verificar que as notas acompanham o movimento possível e que cada uma explode no máximo uma vez.'),
'V': (
'Varrer uma faixa ampla à frente com uma onda sonora colossal, causando dano elevado e empurrando os inimigos alcançados.',
'O usuário abre os braços. Oito arcos com marcas radiais aumentam de largura e altura desde 12. O último atinge a abertura máxima no 35. Os anéis no piso reforçam a direção da varredura. Os arcos se apagam em sequência.',
'Deslocar a frente de pressão para longe do lançador. Testar a faixa já percorrida a cada atualização e aplicar impulso no sentido de avanço. Controlar um contato por vítima nessa passagem para evitar que a mesma onda a empurre repetidamente.',
'Testar um grupo espalhado na largura da onda e um inimigo atrás. Verificar o alcance lateral crescente e o sentido do recuo mesmo quando a câmera gira depois do disparo.')
},
'shiro': {
'F_etapa_1': (
'Primeiro estágio de F. Transformar o corpo em Castelo Humano, aumentando defesa, porte e força. Na prancha original essa forma aparece em Z.',
'A partir de 10 surgem as couraças de braços e pernas. Duas torres laterais, peito com brasão e coroa de ameias atingem o tamanho completo no 26. O conjunto acompanha os ossos durante a postura fortificada e se recolhe de 70 a 83.',
'Registrar a forma humana fortificada como estágio 1. Aplicar uma vez os modificadores de força e defesa. Em uma nova ativação válida de F, substituir este conjunto pelo estágio gigante. Os dois clipes começam na base cinza, por isso a passagem direta entre formas exige transição no jogo.',
'Ativar F a partir do corpo base, andar e usar os canhões. Conferir o porte e os bônus. Ativar F novamente e verificar que as torres do primeiro estágio não ficam duplicadas dentro do gigante.'),
'X': (
'Erguer uma muralha larga com torres para proteger a área atrás do usuário e bloquear ataques que venham de frente.',
'O jogador levanta os braços. A parede cresce do piso entre 12 e 29. Os dois bastiões com bandeiras delimitam as extremidades. Nove nuvens de poeira acompanham a subida. A estrutura fica erguida até 42 e baixa até 56 na demonstração.',
'Orientar a parede transversalmente à ameaça e ajustar a base ao chão. Validar espaço livre antes de erguer. Ativar a barreira física de acordo com a altura alcançada. Definir a duração e a resistência da muralha no sistema de combate.',
'Disparar contra o centro e ao lado de cada torre. O centro deve proteger quem está atrás e os flancos devem continuar acessíveis. Ao baixar a parede, testar a passagem pelo local.'),
'C': (
'Abrir os canhões da fortaleza e disparar uma salva de longa distância. Cada boca de fogo tem seu próprio recuo e sua própria bala.',
'Os quatro canhões aparecem entre 13 e 22. As saídas ocorrem nos quadros locais 24, 32, 40 e 48, nos dois superiores e depois nos dois inferiores. Cada bala faz um arco de 17 quadros. O tubo recua, a fumaça cresce e a peça volta à posição.',
'Criar cada projétil na boca correspondente no instante de saída. Acompanhar a trajetória até atingir algo ou esgotar o alcance. Distinguir o clarão junto ao cano do impacto à distância. A prancha não especifica se o uso exige uma forma já ativa.',
'Observar a salva de perfil e contar quatro saídas. Posicionar uma barreira diante de apenas um canhão e conferir que o bloqueio afeta a trajetória correta. Interromper antes do terceiro tiro para testar o cancelamento.'),
'F_etapa_2': (
'Segundo estágio de F. Assumir o Castelo Gigante e avançar com massa suficiente para esmagar inimigos no caminho. A prancha coloca essa transformação em V.',
'O conjunto cresce entre 10 e 26. A prévia usa escala visual de 1,88 em relação às peças da forma humana e acrescenta duas torres nas costas. Os passos deslocam o corpo para a frente e dezenove fragmentos acompanham a marcha. As peças se recolhem de 70 a 83.',
'Substituir o estágio 1 pelo estágio 2 e validar altura e largura disponíveis antes de crescer. Varrer o espaço da investida conforme o gigante avança. Separar o impacto nos inimigos da destruição de objetos permitidos pelo cenário. O fator visual de escala não é um multiplicador de dano.',
'Executar a sequência de dois F em campo livre e perto de um teto baixo. Conferir os contatos durante a marcha, a parada em barreiras sólidas e a restauração de porte, câmera e colisão ao encerrar. O comando de saída ainda precisa ser definido.')
},
'susu': {
'Z': (
'Disparar uma massa de fuligem que empurra o inimigo e prejudica temporariamente sua visão.',
'O braço projeta filamentos escuros. Doze massas de cinza saem em sequência desde 14, se acumulam à frente e cobrem a região de contato. As partículas se desfazem até 59.',
'Resolver o primeiro contato da frente de fuligem com cada vítima. Aplicar um empurrão e associar a perda de visibilidade a quem foi atingido. Limitar a obstrução à visão da vítima e restaurá-la quando a cinza se dissipar.',
'Comparar a visão de quem lançou, de quem foi atingido e de um observador. Apenas o atingido deve sofrer a obstrução. Verificar que o recuo não se repete por partícula.'),
'X': (
'Formar corvos de fuligem que perseguem a vítima e atacam em sequência.',
'O personagem levanta os braços e seis corvos se destacam do bando. Os primeiros saem no 14 e os últimos no 26. As duas asas de cada ave batem separadamente. As curvas abrem espaço entre os corvos e convergem sobre o alvo de demonstração. As bordas violetas seguem a articulação das asas e destacam as penas mesmo sobre a fuligem.',
'Manter uma trajetória por ave, ajustada à posição da vítima. Detectar o contato com o corpo do corvo e desfazê-lo depois da investida. As asas acompanham a curva. A perseguição de um alvo móvel precisa ser calculada pelo jogo.',
'Fazer a vítima correr lateralmente e trocar de altura. Conferir que as aves ainda em voo acompanham o alvo e que as já consumidas não voltam para outro ataque.'),
'C': (
'Formar uma cúpula de fuligem densa que reduz a visão e a velocidade dos inimigos dentro dela.',
'Quatro camadas de fumaça surgem de baixo para cima a partir de 14. O raio diminui no topo para fechar a abóbada. Aros violetas mostram os limites enquanto a fuligem gira e se dispersa.',
'Usar uma região com base e altura coerentes com a cúpula. Aplicar a redução de visão e movimento na entrada e removê-la na saída. Manter o limite legível para quem se aproxima. O nome da técnica não determina dano por asfixia.',
'Atravessar a borda, o centro e o topo em alturas diferentes. Confirmar que a penalidade só se mantém dentro da região e que sair de uma cúpula não cancela outra ainda ativa.'),
'F': (
'Converter o corpo em fuligem, melhorar mobilidade e resistência e aumentar o controle da fumaça.',
'O revestimento escuro se forma entre 11 e 23. Volumes compactos engrossam os membros. Olhos e faixas violetas mantêm a silhueta legível. Nove nuvens giram ao redor do corpo de 12 a 85 e se dispersam na saída.',
'Manter a fumaça ligada ao corpo durante a locomoção. Aplicar os bônus uma vez e definir qual aspecto do controle será ampliado, como alcance ou condução das nuvens. A referência não concede a intangibilidade descrita para a Gasu.',
'Comparar deslocamento, resistência e comportamento da fumaça nas duas formas. Usar Z e C durante F e confirmar que os efeitos lançados se distinguem da fumaça que segue o jogador.')
},
'yuki': {
'Z': (
'Lançar uma rajada de neve gelada que causa dano e reduz a velocidade dos inimigos alcançados.',
'O personagem avança o ombro. O jato claro se alonga entre 15 e 28. Trinta e oito agulhas saem em tempos diferentes entre 13 e 31 e se espalham ao redor do eixo por 20 quadros de voo cada.',
'Testar a faixa da rajada enquanto avança. Associar dano e lentidão à exposição ao golpe. Controlar a frequência de aplicação por vítima para que a quantidade de agulhas visuais não determine o dano.',
'Comparar inimigos no eixo, na borda e atrás do lançador. Conferir a perda de velocidade, sua recuperação e a diferença em relação ao congelamento completo de X.'),
'X': (
'Fazer pilares de gelo crescerem ao redor do alvo para prendê-lo e congelá-lo.',
'O gesto vai em direção ao piso. Dezesseis cristais se elevam num círculo. A subida começa entre 14 e 19 e termina entre 24 e 33. As pontas ficam inclinadas para fora e os anéis marcam o chão.',
'Escolher o centro no solo e avisar a área de formação. Confirmar quem permaneceu dentro ao fechar o anel. Aplicar o congelamento uma vez por vítima e sincronizar a liberação com a retirada da prisão. Evitar empurrar o alvo para baixo do terreno.',
'Comparar quem escapou durante a subida com quem ficou no centro. Conferir que o segundo perde movimento e volta a agir depois do degelo, sem uma colisão invisível entre os pilares.'),
'C': (
'Criar uma nevasca ao redor do usuário para reduzir a visão e a velocidade dos adversários e causar dano contínuo aos que permanecerem na tempestade.',
'O corpo gira durante a conjuração. Sete faixas helicoidais com pequenos cristais aparecem em alturas e velocidades diferentes. O redemoinho se abre de 13 a 23 e enfraquece de 55 a 65 antes da volta à guarda.',
'Centralizar o efeito no usuário e decidir se o centro acompanha seus passos após a conjuração. Calcular o dano por tempo de exposição e reduzir a visão e a velocidade de quem está dentro. Usar as hélices para sinalizar a borda e deixar legível a posição do lançador.',
'Manter uma vítima dentro e fazer outra atravessar rapidamente. Comparar o dano e verificar se a visão e a velocidade voltam ao normal na saída. Verificar a limpeza se o lançador for interrompido.'),
'F': (
'Assumir a Forma de Neve para aumentar mobilidade e resistência e liberar ataques congelantes.',
'A cobertura azul-clara acompanha cabeça, peito e membros entre 11 e 23. Cristais se abrem sobre os dois ombros e uma coroa se forma na cabeça. Olhos azuis e partículas ressaltam a forma. As peças retornam ao repouso na saída.',
'Aplicar os atributos da forma durante a manutenção. Definir quais técnicas passam a congelar e o que acontece com alvos já congelados. Preservar a diferença entre uma rajada que desacelera e um pilar que prende. A animação de entrada, sozinha, não decide essas regras.',
'Ativar F e testar os mesmos ataques antes e durante a forma. Conferir a política de congelamento escolhida, a posição dos cristais durante a corrida e a remoção dos bônus na saída.')
}}
