extends RefCounted
# ============================================================================
#  MISSÕES DA ILHA (08/10/2026; reduzida ao TREINO em 20/11/2026) — a tabela. O estado de cada uma mora no progresso
#  (`ProgressaoDoPersonagem.missoes`); quem oferece é um NPC com "?" amarela.
#
#  Pedido do dono: "adicionar um npc na vila com uma interrogação amarela acima da
#  cabeça que dá a missão de matar os bandidos". Escolha dele: matar 5 bandidos,
#  300 XP + 50 de ouro, uma vez.
#
#  CADEIA DO GUARDA (08/10/2026, Ilha dos Macacos — docs/ILHA_DOS_MACACOS_PLANO.md):
#  pedido do dono, "completar todas as missões do guarda da vila ... facilita a busca"
#  da ilha; escolhas dele: conseguir um pet, uma Akuma no Mi, vencer a corrida dos
#  caranguejos e pescar 10 peixes; o prêmio da última é a BÚSSOLA. Uma por vez, na
#  ordem da tabela (`depois_de`); só conta o que acontece depois de aceitar.
#
#  Missão nova = uma entrada aqui (nome, NPC que dá, alvo, quantos, recompensa, falas,
#  `tarefa`/`contador` para a janela) e o NPC na ficha de `NpcDaIlha` com `"missao"`.
#  O alvo é o EVENTO que conta (`ProgressaoDoPersonagem.contar_abate(alvo)`): "bandido"
#  abatido, "pet" novo, "fruta" conseguida, "corrida" vencida, "peixe" pescado.
#  10/11/2026: as missões de cortar madeira ("cortar_arvores", "madeira") e o machado saíram do jogo
#  (pedido do dono); a facção vem logo depois da ferraria e os bandidos depois da facção.
#  18/10/2026: "provisao" comprada no vendedor, contada POR ITEM (`itens`; o item vai
#  como `parte` em `contar_abate`).
#  `marcar` (10/10/2026, marcador de missão na tela): onde a tarefa se faz enquanto a
#  missão está aceita — `{"inimigos": comportamento}` marca cada inimigo vivo daquele
#  comportamento (os bandidos); `{"npc": tipo}` marca o NPC (domador, vendedor…). Pronta,
#  o marcador vai para o `npc` que paga (`src/ui/marcador_de_missao.gd`).
# ============================================================================

const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
const CurvaDeXp := preload("res://src/historia/curva_de_xp.gd")

const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

## `ilha`: a missão só é OFERECIDA (rastreador "Próxima" e "?" do NPC) enquanto o jogador está nessa ilha; sem a chave vale em qualquer lugar.
## `entrega_vara`: aceitar a missão entrega a vara de pesca já na HOTBAR (Ilha dos Macacos, 22/11/2026).
const TABELA := {
	# 20/11/2026 (pedido do dono): a cadeia que começava na vara de pesca (vara → peixe raro → ferraria → facção → bandidos → pet/fruta/corrida/10 peixes →
	# bússola) SAIU; o treino é a primeira — e hoje a única — missão. A tabela antiga está em `aposentados/missoes_antigas/`. Missão nova = outra entrada aqui,
	# `depois_de: "treino"` se vier depois dele.
	# O treino é repetível (sem limite de nível desde 19/12/2026): a MISSÃO só é entregue uma vez, na primeira sessão; o XP de CADA sessão vem de `RegrasDoTreino` (500 por treino),
	# não da tabela (por isso `xp` = 0 aqui).
	# OURO DA ILHA INICIAL (17/12/2026, pedido do dono): as cinco missões somam 4000 — bote pirata pequeno (3000), pulo e dash (100) e parte do ferro.
	"treino": {
		"nome": "Primeiro treino",
		"npc": "npc_treinador",
		"alvo": "treino",
		"meta": 1,
		"xp": 0,
		"ouro": 100,
		"tarefa": "Treine com o instrutor no campo de treino",
		"contador": "Treinos feitos",
		"marcar": {
			"npc": "npc_treinador"
		},
		"oferta": "Fale com o instrutor no campo de treino. Cada treino rende até 500 de XP, conforme os acertos.",
		"andamento": "Fale com o instrutor e acerte as teclas no tempo para socar o boneco.",
		"pronta": "Bom trabalho! Seu primeiro treino está completo.",
		"concluida": "Treine de novo com o instrutor quando quiser."
	},
	# Desafio do Buggy (21/11/2026, docs/DESAFIO_DO_BUGGY_PLANO.md). `por_evento`: NÃO é oferecida por NPC com "?" — nasce de um evento (`RegrasDoDesafioBuggy`).
	# `nivel_minimo`: `aceitar_missao` recusa abaixo dele (sem uso hoje: a luta do Buggy ficou no nível 3 por `luta_disponivel`).
	"desafio_dos_copos": {
		"nome": "O desafio do Buggy",
		"npc": "npc_buggy",
		"alvo": "copos",
		"meta": 1,
		"xp": 4000,
		"ouro": 300,
		"por_evento": true,
		"tarefa": "Vá ao cais e aceite o desafio dos copos do Buggy",
		"contador": "Copos",
		"oferta": "O Buggy chegou ao cais.",
		"andamento": "Descubra em qual copo está a pedra. Você só tem uma tentativa.",
		"pronta": "Você achou a pedra!",
		"concluida": "O Buggy cumpriu a palavra: você venceu o jogo dos copos."
	},
	# Resgate do baú (21/11/2026, 3ª missão; `RegrasDoResgateDoBau`): o Barba Negra pede o "Baú misterioso" que um MÍMICO guarda; a bússola aponta o baú. Vem depois do desafio do Buggy.
	"resgate_do_bau": {
		"nome": "Resgate o baú",
		"npc": "npc_barba_negra",
		"alvo": "bau_misterioso",
		"meta": 1,
		"xp": 700,
		"ouro": 400,
		"fruta": "ushi_ushi_giraffe",       # recompensa EXTRA (21/11/2026): o Barba Negra entrega a Ushi Ushi no Mi (Modelo Girafa); vai para N › FRUTAS (`receber_fruta`)
		"tarefa": "Ache o baú com a bússola, acerte o mímico e pegue o Baú misterioso",
		"contador": "Baú misterioso",
		"oferta": "Gwahaha! Um baú meu sumiu. Dizem que virou mímico. Siga a bússola e traga o que ele guarda!",
		"andamento": "O baú é um mímico: acerte um ataque nele, pegue o Baú misterioso e volte aqui.",
		"pronta": "Gwahaha! É esse mesmo! O Baú misterioso está comigo, sua recompensa é sua.",
		"concluida": "O baú voltou para mim. Obrigado, pirata!"
	},
	# O barril da Alvida (22/11/2026, 5ª missão; `RegrasDaAlvida`, src/historia/alvida/): o vendedor de navios dá um barril a quem VENCEU OS COPOS do Buggy; o jogador é pescado pelo navio da Alvida e duela
	# com ela no pedra-papel-tesoura (7 vidas). Vitória = 2000 moedas + 8000 XP (esta tabela é a ÚNICA fonte do prêmio). `por_evento`: nasce depois do baú, não de um "?".
	"alvida_no_navio": {
		"nome": "O barril da Alvida",
		"npc": "npc_pescador",
		"alvo": "alvida",
		"meta": 1,
		"xp": 8000,
		"ouro": 2000,
		"por_evento": true,
		"marcar": {
			"npc": "npc_pescador"
		},
		"tarefa": "Pegue o barril com o Pescador e vença a Alvida no duelo de teclas",
		"contador": "Alvida vencida",
		"oferta": "O Pescador tem um barril para quem quiser ir ao mar.",
		"andamento": "Vença a Alvida no navio dela: Z/X/C atacam e F desvia da maça. Tire as 7 vidas dela antes de perder as suas.",
		"pronta": "A Alvida foi derrotada!",
		"concluida": "Você venceu a Alvida e voltou à Ilha dos Macacos."
	},
	# ===== Ilha dos Macacos v2 (22/11/2026, docs/ILHA_DOS_MACACOS_V2_PLANO.md) =====
	# OPCIONAL (05/12/2026, pedido do dono; antes era a principal e começava ao pisar na ilha): aparece quando o Gorila-rei vê o jogador de perto
	# (`ModoHistoria._ao_avistar_chefe`) e se entrega sozinha ao derrubá-lo. A história da ilha são as 5 missões da vila.
	# `paralela`: não conta como "em andamento" (não trava o marcador das outras, que são de NPC e seguem a regra de uma por vez).
	"rei_da_selva": {
		"icone": "res://assets/textures/ilha_macacos/icone_coroa_gorila.png",
		"nome": "O Rei da Selva",
		"npc": "npc_macaco_vigia",
		"alvo": "gorila_rei",
		"meta": 1,
		"xp": 6000,
		"ouro": 800,
		"por_evento": true,
		"paralela": true,
		"marcar": {"alvos_de_golpe": "gorila_rei"},
		"tarefa": "(Opcional) Derrote o Gorila-rei no Trono (estrada a nordeste da vila)",
		"contador": "Gorila-rei derrotado",
		"oferta": "Um gorila gigante reina no Trono. Enfrentá-lo é opcional.",
		"andamento": "Siga a estrada a nordeste da vila até o Trono. Todo golpe dele avisa em VERMELHO no chão: saia da área antes que ela feche.",
		"pronta": "O Gorila-rei caiu!",
		"concluida": "A ilha é dos macacos livres outra vez, graças a você."
	},
	"cesto_de_bananas": {
		"ilha": Ilhas.MACACOS,
		"icone": "res://assets/textures/ilha_macacos/missao_cesto_bananas.png",
		"nome": "Cesto de bananas",
		"npc": "npc_macaco_cozinheira",
		"alvo": "banana",
		"meta": 6,
		"xp": 500,
		"ouro": 100,
		"tarefa": "Colha 6 cachos de banana no Bananal (E perto de cada cacho)",
		"contador": "Cachos colhidos",
		"marcar": {"npc": "npc_macaco_cozinheira"},
		"oferta": "O Rei levou nossa comida! Colha 6 cachos de banana no Bananal, a noroeste da vila.",
		"andamento": "Os cachos ficam no Bananal, no fim da estrada a noroeste. Pegue com E.",
		"pronta": "Que cesto cheio! A vila vai comer hoje.",
		"concluida": "Obrigada pelas bananas, forasteiro."
	},
	"pesca_do_cais": {
		"ilha": Ilhas.MACACOS,
		"icone": "res://assets/textures/ilha_macacos/missao_pesca_cais.png",
		"nome": "Pesca do cais",
		"npc": "npc_macaco_pescador",
		"alvo": "peixe",
		"meta": 3,
		"xp": 450,
		"ouro": 80,
		"entrega_vara": true,
		# Pedido do dono (02/12/2026): ao entregar, o pescador dá um BOTE; ele nasce na água em frente ao cais, fora da ilha (`Comando.lancar`).
		"barco": "boat",
		"barco_npc": "npc_macaco_pescador",
		"tarefa": "Pesque 3 peixes (equipado com a vara, perto do cais)",
		"contador": "Peixes pescados",
		"marcar": {"npc": "npc_macaco_pescador"},
		"oferta": "Os macacos não pescam mais com o Rei por perto. Pesque 3 peixes no cais para a vila.",
		"andamento": "A vara já está na sua barra: equipe-a, mire a água perto do cais e lance. Só conta peixe pescado depois de aceitar.",
		"pronta": "Peixe fresco! Você pesca bem. Leve este bote: está atracado logo ali, fora da ilha.",
		"concluida": "O cais está mais animado com você por aqui."
	},
	"os_saqueadores": {
		"ilha": Ilhas.MACACOS,
		"icone": "res://assets/textures/ilha_macacos/missao_saqueadores.png",
		"nome": "Os saqueadores",
		"npc": "npc_macaco_vigia",
		"alvo": "macaco",
		"meta": 8,
		"xp": 800,
		"ouro": 150,
		"marcar": {"alvos_de_golpe": "macaco_humanoide"},
		"tarefa": "Derrote 8 macacos saqueadores do Rei na floresta",
		"contador": "Saqueadores derrotados",
		"oferta": "Do alto da torre eu os vejo: os macacos do Rei roubam a floresta. Derrote 8 deles.",
		"andamento": "Os bandos rondam a floresta nos quatro cantos da ilha.",
		"pronta": "Os bandos recuaram. Bom trabalho!",
		"concluida": "A floresta respira melhor."
	},
	"fruto_dourado": {
		"ilha": Ilhas.MACACOS,
		"icone": "res://assets/textures/ilha_macacos/missao_fruto_dourado.png",
		"nome": "O fruto dourado",
		"npc": "npc_macaco_vigia",
		"alvo": "fruto_dourado",
		"meta": 1,
		"xp": 1500,
		"ouro": 300,
		"depois_de": "os_saqueadores",
		"tarefa": "Suba com o Geppo pelas plataformas da árvore imensa e colha o fruto dourado (E)",
		"contador": "Fruto dourado",
		"oferta": "Dizem que há um fruto dourado no topo da árvore imensa. Só quem usa o Geppo chega lá.",
		"andamento": "As plataformas em espiral levam ao topo. O Barba Negra, no cais, ensina o Geppo.",
		"pronta": "Ele brilha mesmo! O baú do topo também é seu.",
		"concluida": "O fruto dourado voltou para a vila."
	},
	"os_quatro_totens": {
		"ilha": Ilhas.MACACOS,
		"icone": "res://assets/textures/ilha_macacos/missao_quatro_totens.png",
		"nome": "Os quatro totens",
		"npc": "npc_macaco_curandeiro",
		"alvo": "totem",
		"meta": 4,
		"xp": 700,
		"ouro": 120,
		"tarefa": "Desperte os 4 totens no sítio a sudeste (E perto de cada um)",
		"contador": "Totens despertos",
		"marcar": {"npc": "npc_macaco_curandeiro"},
		"oferta": "Os totens do sudeste protegem a ilha, mas dormem. Desperte os quatro.",
		"andamento": "Os quatro totens estão no sítio ao fim da estrada sudeste. Toque cada um com E.",
		"pronta": "Os totens brilham de novo! Eles vão nos proteger.",
		"concluida": "Os totens velam pela ilha outra vez."
	},
	"defender_a_vila": {
		"nome": "Defender a vila",
		"npc": "npc_buggy",
		"alvo": "buggy",
		"meta": 1,
		"xp": 6500,
		"ouro": 1200,
		"por_evento": true,
		"tarefa": "Treine com o instrutor até o nível 3 e desafie o Buggy no ringue do cais (11 acertos antes de perder as 11 vidas)",
		"contador": "Buggy derrotado",
		"oferta": "Treine até o nível 3 e volte para enfrentar o Buggy.",
		"andamento": "Fale com o instrutor e treine até o nível 3 (a bússola aponta ele). Depois volte ao cais e fale com o Buggy (E): a luta é num ringue; Z/X/C atacam, F defende.",
		"pronta": "O Buggy foi derrotado. A vila está a salvo.",
		"concluida": "A vila foi poupada."
	},
	# Dawn Island (03/12/2026, pedido do dono): o Higuma invade o Partys Bar; duelo de velho oeste (`MissaoDoHiguma`). Derrota = morte e a missão
	# volta ao começo (o registro é apagado). Prêmio inicial, a calibrar.
	"o_bandido_higuma": {
		"ilha": Ilhas.COMERCIO,
		"nome": "O bandido Higuma",
		"npc": "npc_makino",
		"alvo": "higuma",
		"meta": 1,
		"xp": 3000,
		"ouro": 300,
		"tarefa": "Espere o Higuma na rua em frente ao Partys Bar e vença o duelo (Z quando aparecer; depois, clique nele)",
		"contador": "Higuma derrotado",
		"oferta": "Um bandido chamado Higuma anda ameaçando a vila... Se ele aparecer aqui, nem sei o que fazer. Você me ajuda?",
		"andamento": "Fique na rua em frente ao bar. Quando o Higuma chegar, aperte Z até sacar e clique nele antes que ele atire.",
		"pronta": "Você venceu o Higuma! Obrigada... a próxima bebida é por conta da casa.",
		"concluida": "Sente-se, a casa é sua. O que vai beber?"
	},
	# DAWN — BLOCO 1 (04/12/2026, docs/DAWN_O_QUE_FALTA.md; pedido do dono: "verificar no anime, novel e mangá se existem mais coisas a fazer na
	# terceira ilha"). Cadeia depois do Higuma: o prefeito Woop Slap (cap. 1) manda um recado à Curly Dadan (cap. 582) → a Dadan põe o jogador para
	# caçar no Monte Colubo, como fazia com o Ace e o Luffy → a Makino se despede e, no píer, o Senhor dos Mares (cap. 1; ep. 4 e 504) surge — é a
	# PARTIDA da ilha: vencê-lo libera a bússola da 4ª ilha (`premio: ilha_quarta`). Prêmios iniciais, a calibrar como os outros da Dawn.
	# `falar_<npc>` é contado por `NpcsDaIlha.interagir` (E perto do NPC); `fera_do_colubo`, por `ModoHistoria._ao_abater_animal`;
	# `senhor_dos_mares`, por `SenhorDosMares` (src/historia/dawn/senhor_dos_mares.gd).
	"recado_do_prefeito": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "o_bandido_higuma",
		"nome": "O recado do prefeito",
		"npc": "npc_woop_slap",
		"alvo": "falar_npc_dadan",
		"meta": 1,
		"xp": 1500,
		"ouro": 150,
		"tarefa": "Leve o recado do prefeito à Curly Dadan, no esconderijo do Monte Colubo",
		"contador": "Recado entregue",
		"marcar": {"npc": "npc_dadan"},
		"oferta": "Você derrubou o Higuma? Hmpf. Ainda assim, quem anda armado só traz desgraça a esta vila. Já que está aqui, leve um recado à Curly Dadan, lá no Monte Colubo: o bando dela que fique longe da Foosha!",
		"andamento": "Suba a trilha do Monte Colubo até o esconderijo da Dadan e fale com ela.",
		"pronta": "Ela leu? E ainda reclamou, aposto. Bandidos! Tome, pelo trabalho — e não pense que isso faz de você um herói.",
		"concluida": "Esta é uma vila pacífica. Que continue assim."
	},
	"trabalho_da_dadan": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "recado_do_prefeito",
		"nome": "Ninguém come de graça",
		"npc": "npc_dadan",
		"alvo": "fera_do_colubo",
		"meta": 3,
		"xp": 2500,
		"ouro": 200,
		"tarefa": "Cace 3 feras do Monte Colubo (urso, tigre, javali, lobo ou crocodilo) para a mesa do bando",
		"contador": "Feras caçadas",
		"oferta": "Recado do prefeito? Aquele velho chato! ... E você, vai ficar parado aí? Aqui no Colubo ninguém come de graça: traga carne. Três feras da montanha, e não volte chorando!",
		"andamento": "Ursos, tigres, javalis, lobos, crocodilos... o Colubo está cheio deles. Três, e sem reclamar!",
		"pronta": "Hmph... nada mal. Dogra! Magra! Acendam o fogo! ...Toma, pirralho. E não conte para ninguém que eu fui boazinha.",
		"concluida": "Ainda por aqui? Vá caçar alguma coisa!"
	},
	# DAWN — BLOCO 2 (Gray Terminal, cap. 583–587) e BLOCO 3 (lembranças, cap. 1, 582, 585, 588), 04/12/2026. Contados por `GrayTerminal`
	# (bando do Bluejam, incêndio), `LugaresDeHistoria` (E num lugar → cena) e `TreinoDoGarp` (corrida contra o relógio). Prêmios iniciais, a calibrar.
	"o_bando_do_bluejam": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "trabalho_da_dadan",
		"nome": "O bando do Bluejam",
		"npc": "npc_dadan",
		"alvo": "bando_do_bluejam",
		"meta": 6,
		"xp": 4000,
		"ouro": 300,
		"tarefa": "Vá ao Gray Terminal e derrote o Porchemy e os piratas do Bluejam",
		"contador": "Piratas derrotados",
		"oferta": "O Porchemy, aquele capanga do Bluejam, anda rondando o Gray Terminal atrás de um tesouro que dizem estar escondido por aqui. Se ele subir o Colubo, sobra para nós. Vá lá e dê uma lição nele!",
		"andamento": "O Gray Terminal fica ao norte, depois da Floresta do Meio. O Porchemy e mais cinco piratas.",
		"pronta": "Derrubou o Porchemy? Hah! O Bluejam vai ficar furioso. ...Bom trabalho, pirralho.",
		"concluida": "O Bluejam ainda anda pelo Gray Terminal. Fique esperto."
	},
	"o_tesouro_dos_irmaos": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "o_bando_do_bluejam",
		"nome": "O tesouro dos irmãos",
		"npc": "npc_dogra",
		"alvo": "tesouro_dos_irmaos",
		"meta": 1,
		"xp": 2000,
		"ouro": 800,
		"tarefa": "Ache o tesouro escondido numa árvore oca da Floresta do Meio",
		"contador": "Tesouro encontrado",
		"oferta": "Psst! O tesouro que o Porchemy procurava... dizem que dois garotos o esconderam numa árvore oca da Floresta do Meio, guardando para um dia comprar um navio. Vai lá ver? Eu não conto para a chefe.",
		"andamento": "Uma árvore oca na Floresta do Meio, entre o Colubo e o Gray Terminal.",
		"pronta": "Achou?! Uau... guarde bem. Um dia isso vira um navio de verdade.",
		"concluida": "Shhh! A chefe não pode saber do tesouro."
	},
	"o_incendio": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "o_tesouro_dos_irmaos",
		"nome": "O incêndio do Gray Terminal",
		"npc": "npc_dadan",
		"alvo": "resgate_no_incendio",
		"meta": 5,
		"xp": 5000,
		"ouro": 400,
		"tarefa": "O Gray Terminal pegou fogo: tire 5 moradores do meio das chamas antes que o fogo tome tudo (E perto de cada um)",
		"contador": "Moradores resgatados",
		"oferta": "Está vendo essa fumaça? Goa mandou queimar o Gray Terminal inteiro, com gente dentro, para a visita dos nobres! ...Não fique aí parado! Corra e tire quem puder de lá!",
		"andamento": "Corra ao Gray Terminal. As chamas machucam: tire os moradores presos antes que o fogo tome tudo.",
		"pronta": "Você voltou inteiro... Seu idiota! Podia ter morrido! ...Ainda bem. Ainda bem.",
		"concluida": "Aquele reino podre... Nunca vou esquecer aquela noite."
	},
	"os_copos_de_sake": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "o_incendio",
		"nome": "Os copos de sakê",
		"npc": "npc_magra",
		"alvo": "copos_de_sake",
		"meta": 1,
		"xp": 1500,
		"ouro": 100,
		"tarefa": "Suba até a casa na árvore do Colubo e brinde com os copos de sakê dos irmãos",
		"contador": "Brinde",
		"oferta": "Lá na casa na árvore, três garotos trocaram copos de sakê e viraram irmãos. Os copos ainda estão lá em cima. Vai lá fazer o seu brinde — dá sorte para quem vai para o mar.",
		"andamento": "A casa na árvore fica no Colubo, a leste do esconderijo. Os copos estão na mesa lá de cima.",
		"pronta": "Brindou? Então agora você é da família. Não conte para a chefe que eu chorei.",
		"concluida": "Irmãos de copo são irmãos para sempre."
	},
	"o_barco_do_sabo": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "os_copos_de_sake",
		"nome": "A bandeira do Sabo",
		"npc": "npc_dadan",
		"alvo": "barco_do_sabo",
		"meta": 1,
		"xp": 1500,
		"ouro": 100,
		"tarefa": "Vá à costa do Reino de Goa, atrás do muro, e olhe o mar de onde o barco do Sabo partiu",
		"contador": "Lembrança",
		"oferta": "Tinha um garoto, o Sabo... nobre de Goa que fugiu para viver com os outros dois. Um dia ele zarpou sozinho, com a bandeira pirata dele, e um nobre o afundou a tiros. Vá à costa de Goa. Diga adeus por eles.",
		"andamento": "A costa fica atrás do muro de Goa, depois de Edge Town. Olhe o mar de lá.",
		"pronta": "...Obrigada por ir. Agora vá. Viva livre, como ele queria.",
		"concluida": "Viva sem arrependimentos, pirralho."
	},
	"o_treino_do_garp": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "o_barco_do_sabo",
		"nome": "O treino do Garp",
		"npc": "npc_garp",
		"alvo": "treino_do_garp",
		"meta": 1,
		"xp": 3000,
		"ouro": 200,
		"tarefa": "Corra da praça da Foosha até o topo do Monte Colubo antes do tempo acabar",
		"contador": "Topo alcançado",
		"oferta": "Gwahahaha! Então quer ir para o mar? Fraco desse jeito? Prove! Do meu lado até o topo do Colubo, em menos de 90 segundos. Se perder, PUNHO DO AMOR!",
		"andamento": "Saia da praça e suba ao topo do Colubo antes do tempo acabar. Falhou? Fale comigo e tente de novo.",
		"pronta": "Hmph! Nada mal! Mas pirata não... ah, deixa. Gwahahaha!",
		"concluida": "Treine todo dia! E coma bastante!"
	},
	"os_piratas_do_ruivo": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "o_treino_do_garp",
		"nome": "Os piratas do Ruivo",
		"npc": "npc_makino",
		"alvo": "piratas_do_ruivo",
		"meta": 1,
		"xp": 2000,
		"ouro": 200,
		"tarefa": "Sente-se à mesa do canto do Partys Bar, onde o bando do Shanks bebia, e escute a história",
		"contador": "História ouvida",
		"oferta": "Aquela mesa do canto... era do Shanks e do bando dele. Foi ali que tudo começou: a fruta, o Higuma, o chapéu de palha. Sente-se lá um pouco. Eu conto.",
		"andamento": "A mesa do canto, dentro do bar.",
		"pronta": "Ele disse que voltaria para buscar o chapéu quando o garoto virasse um grande pirata. Acho que agora é a sua vez de ir.",
		"concluida": "A mesa do canto sempre fica livre para os piratas."
	},
	"a_partida": {
		"ilha": Ilhas.COMERCIO,
		"depois_de": "os_piratas_do_ruivo",
		"nome": "A partida",
		"npc": "npc_makino",
		"alvo": "senhor_dos_mares",
		"meta": 1,
		"xp": 6000,
		"ouro": 500,
		"premio": "ilha_quarta",
		"tarefa": "Vá até a ponta do píer da Foosha e vença o Senhor dos Mares",
		"contador": "Senhor dos Mares derrotado",
		"oferta": "Então você vai mesmo partir... A vila inteira vai ao píer se despedir. Só tome cuidado: o Senhor dos Mares vive bem ali na costa. Foi ele que levou o braço do Shanks.",
		"andamento": "Na ponta do píer, o Senhor dos Mares vai aparecer. Seja forte!",
		"pronta": "Você venceu o Senhor dos Mares! Agora o mar está aberto. A bússola vai mostrar o caminho... Boa viagem — e volte para contar as histórias!",
		"concluida": "Boa viagem! O Partys Bar estará sempre aberto para você."
	},
	# ---------------------------------------------------------------- SHELLS TOWN, a 4ª ilha (04/12/2026, docs/SHELLS_TOWN_PLANO.md)
	# O arco do Capitão Morgan (mangá cap. 2–7), em cadeia depois da partida da Dawn. Os momentos ficam em `ArcoDoMorgan`.
	"o_cacador_preso": {
		"ilha": Ilhas.QUARTA,
		"depois_de": "a_partida",
		"nome": "O caçador preso",
		"npc": "npc_coby",
		"alvo": "ver_o_zoro",
		"meta": 1,
		"xp": 2500,
		"ouro": 200,
		"tarefa": "Entre no pátio da base da Marinha e veja o homem amarrado na cruz",
		"contador": "Zoro encontrado",
		"oferta": "D-dizem que o Roronoa Zoro, o caçador de piratas, está preso na base da Marinha daqui... Amarrado numa cruz, no pátio. Você teria coragem de ir ver?",
		"andamento": "O pátio fica dentro do muro da base, à esquerda do portão.",
		"pronta": "Ele falou com você?! E não te atacou? Talvez ele não seja o monstro que todo mundo diz...",
		"concluida": "Ainda não acredito que você falou com o Zoro."
	},
	"os_bolinhos_da_rika": {
		"ilha": Ilhas.QUARTA,
		"depois_de": "o_cacador_preso",
		"nome": "Os bolinhos da Rika",
		"npc": "npc_rika",
		"alvo": "bolinhos_ao_zoro",
		"meta": 1,
		"xp": 3000,
		"ouro": 150,
		"tarefa": "Leve os bolinhos de arroz da Rika até o Zoro, no pátio da base",
		"contador": "Bolinhos entregues",
		"oferta": "O moço da cruz está com fome há dias... Eu fiz bolinhos de arroz! Mas sozinha eu tenho medo de pular o muro. Leva pra ele?",
		"andamento": "Os bolinhos estão quentinhos! O moço fica no pátio, perto do muro.",
		"pronta": "Ele comeu?! Mesmo depois que o Helmeppo pisou? ...Eu sabia que ele não era mau!",
		"concluida": "Obrigada por levar os bolinhos!"
	},
	"as_espadas_do_zoro": {
		"ilha": Ilhas.QUARTA,
		"depois_de": "os_bolinhos_da_rika",
		"nome": "As espadas do Zoro",
		"npc": "npc_mae_da_rika",
		"alvo": "espadas_do_zoro",
		"meta": 1,
		"xp": 5000,
		"ouro": 600,
		"tarefa": "Invada a base da Marinha e derrote o Helmeppo, que guarda as três espadas do Zoro",
		"contador": "Helmeppo derrotado",
		"oferta": "O filho do Capitão Morgan, o Helmeppo, mandou executar o Zoro amanhã — apostou e não vai cumprir a palavra! As três espadas dele estão com o Helmeppo, lá no quartel. Por favor, ajude.",
		"andamento": "O Helmeppo fica no pátio diante do quartel, cercado de marinheiros.",
		"pronta": "Você recuperou as espadas! Agora corra, leve-as ao Zoro antes que o Morgan descubra!",
		"concluida": "A cidade inteira está falando de você."
	},
	"o_capitao_morgan": {
		"ilha": Ilhas.QUARTA,
		"depois_de": "as_espadas_do_zoro",
		"nome": "O Capitão Morgan",
		"npc": "npc_coby",
		"alvo": "capitao_morgan",
		"meta": 1,
		"xp": 8000,
		"ouro": 1500,
		"tarefa": "Solte o Zoro, devolva as espadas e derrote o Capitão Morgan \"Mão de Machado\"",
		"contador": "Capitão Morgan derrotado",
		"oferta": "O Morgan vai descobrir tudo! Se você soltar o Zoro e devolver as espadas, vocês dois juntos podem enfrentá-lo. É agora ou nunca!",
		"andamento": "Primeiro solte o Zoro na cruz. Depois o Morgan vai aparecer no pátio do quartel.",
		"pronta": "Vocês venceram o Morgan! Os marinheiros estão comemorando... A cidade está livre!",
		"concluida": "Shells Town nunca vai esquecer o dia em que o Morgan caiu."
	},
	"a_despedida_do_coby": {
		"ilha": Ilhas.QUARTA,
		"depois_de": "o_capitao_morgan",
		"nome": "A despedida do Coby",
		"npc": "npc_mae_da_rika",
		"alvo": "despedida_do_coby",
		"meta": 1,
		"xp": 4000,
		"ouro": 500,
		"premio": "ilha_quinta",
		"tarefa": "Vá até a ponta do píer e despeça-se do Coby",
		"contador": "Despedida",
		"oferta": "O Coby quer falar com você no píer antes de vocês partirem. Ele decidiu ficar e entrar para a Marinha. Vá lá, ele está esperando.",
		"andamento": "Na ponta do píer, o Coby e os marinheiros estão esperando.",
		"pronta": "Que despedida bonita... Boa viagem! Que o mar seja gentil com você e com o seu espadachim.",
		"concluida": "Shells Town sempre vai receber você bem."
	},
	# ---------------------------------------------------------------- ORANGE TOWN, a 5ª ilha (10/12/2026, docs/ORANGE_TOWN_PLANO.md)
	# O arco do Buggy (mangá cap. 8–21), em cadeia depois da despedida do Coby. Os momentos ficam em `ArcoDoBuggy`.
	"a_ladra_do_mapa": {
		"ilha": Ilhas.QUINTA,
		"depois_de": "a_despedida_do_coby",
		"nome": "A ladra do mapa",
		"npc": "npc_nami_ot",
		"alvo": "espiar_o_circo",
		"meta": 1,
		"xp": 3000,
		"ouro": 300,
		"tarefa": "Vá até o circo do Buggy, ao norte da cidade, e espie o picadeiro",
		"contador": "Circo espiado",
		"oferta": "Psiu! Você também odeia piratas? Eu preciso do mapa da Grand Line, e ele está com o Buggy. Vá até o circo, no norte, e veja quantos são. Eu não vou entrar lá sozinha.",
		"andamento": "O circo fica no fim da rua, ao norte. Não deixe que te vejam.",
		"pronta": "Um bando inteiro, um canhão... e o mapa pendurado no palhaço. Vai dar trabalho.",
		"concluida": "Você tem coragem. Ou é muito bobo."
	},
	"a_loja_do_chouchou": {
		"ilha": Ilhas.QUINTA,
		"depois_de": "a_ladra_do_mapa",
		"nome": "A loja do Chouchou",
		"npc": "npc_boodle",
		"alvo": "mohji",
		"meta": 1,
		"xp": 5000,
		"ouro": 500,
		"tarefa": "Defenda a loja de ração: derrote Mohji, o domador, e o leão Richie",
		"contador": "Mohji derrotado",
		"oferta": "Está vendo aquele cachorro? O dono morreu há três meses e ele continua guardando a loja. Agora o domador do Buggy quer queimar tudo com o leão dele. Não deixe!",
		"andamento": "A loja fica a oeste da praça. O Mohji já está a caminho.",
		"pronta": "A loja está de pé! Olhe o Chouchou... até parece que está agradecendo.",
		"concluida": "O Chouchou nunca deixou aquela porta, e agora não precisa se preocupar."
	},
	"o_canhao_do_buggy": {
		"ilha": Ilhas.QUINTA,
		"depois_de": "a_loja_do_chouchou",
		"nome": "O canhão do Buggy",
		"npc": "npc_boodle",
		"alvo": "cabaji",
		"meta": 1,
		"xp": 7000,
		"ouro": 800,
		"tarefa": "Tome o canhão da Buggy Ball: derrote Cabaji, desviando das balas",
		"contador": "Cabaji derrotado",
		"oferta": "Eles trouxeram o canhão! Uma só daquelas balas vermelhas apaga uma rua inteira. Quando o chão ficar marcado, SAIA de cima! Vença o espadachim acrobata que o guarda.",
		"andamento": "O canhão está a leste do circo. Fique atento às marcas no chão.",
		"pronta": "O canhão calou! Minha cidade ainda tem chance.",
		"concluida": "Nunca mais quero ouvir o barulho daquele canhão."
	},
	"o_palhaco": {
		"ilha": Ilhas.QUINTA,
		"depois_de": "o_canhao_do_buggy",
		"nome": "O palhaço",
		"npc": "npc_nami_ot",
		"alvo": "buggy_de_orange",
		"meta": 1,
		"xp": 12000,
		"ouro": 2500,
		"tarefa": "Entre no picadeiro e derrote Buggy, o Palhaço",
		"contador": "Buggy derrotado",
		"oferta": "É agora. O Buggy está no picadeiro, rindo da própria piada. Tire o mapa dele — e, se der, esse nariz do caminho.",
		"andamento": "O picadeiro, no meio do circo. Cuidado: ele se separa em pedaços.",
		"pronta": "Você conseguiu! O mapa é nosso... digo, MEU. Mas eu aceito ir junto no seu barco.",
		"concluida": "Navegadora a bordo. Por enquanto."
	},
	"rumo_a_syrup": {
		"ilha": Ilhas.QUINTA,
		"depois_de": "o_palhaco",
		"nome": "Rumo à Vila Syrup",
		"npc": "npc_boodle",
		"alvo": "partida_de_orange",
		"premio": "ilha_sexta",
		"meta": 1,
		"xp": 4000,
		"ouro": 600,
		"tarefa": "Vá até a ponta do píer e parta de Orange Town",
		"contador": "Partida",
		"oferta": "Vocês precisam de um navio de verdade para a Grand Line. Ouvi falar de uma vila ao sul, a Vila Syrup. O barco de vocês já está no píer.",
		"andamento": "A ponta do píer, ao sul.",
		"pronta": "Obrigado! Orange Town vai se reerguer. Boa viagem!",
		"concluida": "Voltem quando a cidade estiver reconstruída."
	},
	# ---------------------------------------------------------------- VILA SYRUP, a 6ª ilha (10/12/2026, docs/SYRUP_VILLAGE_PLANO.md)
	# O arco do Kuro (mangá cap. 23–41), em cadeia depois da partida de Orange Town. Os momentos ficam em `ArcoDoKuro`.
	"o_mentiroso": {
		"ilha": Ilhas.SEXTA,
		"depois_de": "rumo_a_syrup",
		"nome": "O mentiroso",
		"npc": "npc_usopp",
		"alvo": "ouvir_a_historia",
		"meta": 1,
		"xp": 5000,
		"ouro": 500,
		"tarefa": "Vá com o Usopp até o portão da mansão",
		"contador": "História ouvida",
		"oferta": "OS PIRATAS CHEGARAM! ...brincadeira. Eu sou o Capitão Usopp! Quer um navio? Então venha ver quem mora na mansão.",
		"andamento": "O portão da mansão, a oeste.",
		"pronta": "Viu só? A Kaya sorri quando eu minto. Isso não é mentira, é remédio.",
		"concluida": "Capitão Usopp, às suas ordens... depois do almoço."
	},
	"o_plano_do_mordomo": {
		"ilha": Ilhas.SEXTA,
		"depois_de": "o_mentiroso",
		"nome": "O plano do mordomo",
		"npc": "npc_usopp",
		"alvo": "ouvir_o_plano",
		"meta": 1,
		"xp": 6000,
		"ouro": 600,
		"tarefa": "Suba até o alto da ladeira, ao norte, e escute",
		"contador": "Plano ouvido",
		"oferta": "O mordomo, o Klahadore, anda sumindo para os lados da praia norte. Vamos escutar. Em silêncio. EU sou ótimo em silêncio.",
		"andamento": "O alto da ladeira, ao norte.",
		"pronta": "Ele vai atacar ao amanhecer... e ninguém vai acreditar em mim. Você acredita?",
		"concluida": "Pela primeira vez eu queria estar mentindo."
	},
	"a_ladeira": {
		"ilha": Ilhas.SEXTA,
		"depois_de": "o_plano_do_mordomo",
		"nome": "A ladeira",
		"npc": "npc_usopp",
		"alvo": "jango",
		"meta": 1,
		"xp": 9000,
		"ouro": 1000,
		"tarefa": "Segure a ladeira contra três levas e derrote Jango",
		"contador": "Jango derrotado",
		"oferta": "Eles sobem pela ladeira da praia norte. Se passarem daqui, a vila acaba. Ninguém passa, ouviu?",
		"andamento": "A ladeira, ao norte. São três levas.",
		"pronta": "A gente segurou! Os Gatos Negros caíram na ladeira.",
		"concluida": "Oito mil homens meus ajudaram. Você não viu porque são muito discretos."
	},
	"os_gatos_de_guarda": {
		"ilha": Ilhas.SEXTA,
		"exige": ["a_ladeira"],
		"depois_de": "a_ladeira",
		"nome": "Os gatos de guarda",
		"npc": "npc_merry",
		"alvo": "gatos_negros",
		"meta": 2,
		"xp": 10000,
		"ouro": 1200,
		"tarefa": "Derrote os irmãos Sham e Buchi na estrada da mansão",
		"contador": "Gatos derrotados",
		"oferta": "Aqueles dois gatos fecharam a estrada. A senhorita está sozinha na mansão com... ele.",
		"andamento": "A estrada da mansão.",
		"pronta": "A estrada está livre. Depressa, vá até a senhorita!",
		"concluida": "Três anos servindo ao lado daquele homem, e eu não percebi nada."
	},
	"o_capitao_kuro": {
		"ilha": Ilhas.SEXTA,
		"exige": ["os_gatos_de_guarda"],
		"depois_de": "os_gatos_de_guarda",
		"nome": "O Capitão Kuro",
		"npc": "npc_kaya",
		"alvo": "kuro",
		"meta": 1,
		"xp": 16000,
		"ouro": 3500,
		"tarefa": "Derrote Kuro no jardim da mansão",
		"contador": "Kuro derrotado",
		"oferta": "Ele disse que três anos de gentileza eram teatro. Por favor... não deixe que ele machuque a vila.",
		"andamento": "O jardim da mansão.",
		"pronta": "Acabou. Obrigada por protegerem a todos nós.",
		"concluida": "Quero um dia ver o mar com os meus próprios olhos."
	},
	"a_vinganca_de_merry": {
		"ilha": Ilhas.SEXTA,
		"exige": ["os_gatos_de_guarda"],
		"depois_de": "o_capitao_kuro",
		"so_apos_perder": "o_capitao_kuro",      # só existe para quem deixou a Kaya morrer (docs/PLANO_CONSEQUENCIAS.md)
		"nome": "A vingança de Merry",
		"npc": "npc_merry",
		"alvo": "kuro_vingado",
		"meta": 1,
		"xp": 16000,
		"ouro": 1750,
		"tarefa": "Derrote Kuro, que ficou com a mansão",
		"contador": "Kuro derrotado",
		"oferta": "Ele está no jardim dela, com os óculos dela na mão. Servi ao lado dele por três anos. Faça-o pagar.",
		"andamento": "O jardim da mansão. Ele não tem mais motivo para fingir.",
		"pronta": "Acabou, então. Não a traz de volta. Mas acabou.",
		"concluida": "Vou cuidar do jardim. Ela gostava das flores."
	},
	"o_going_merry": {
		"ilha": Ilhas.SEXTA,
		"exige": ["o_capitao_kuro", "a_vinganca_de_merry"],
		"depois_de": "o_capitao_kuro",
		"nome": "O Going Merry",
		"npc": "npc_merry",
		"alvo": "partida_de_syrup",
		"premio": "ilha_setima",
		"barco": "navio_going_merry",
		"meta": 1,
		"xp": 5000,
		"ouro": 700,
		"tarefa": "Vá até a ponta do píer: o navio está esperando",
		"contador": "Partida",
		"oferta": "A senhorita quer que vocês levem o Going Merry. Fui eu quem desenhou. Cuidem bem dele, sim?",
		"andamento": "A ponta do píer, ao sul.",
		"pronta": "Bons ventos! E tragam-no de volta inteiro... ou quase.",
		"concluida": "O Merry está em boas mãos."
	},
	"um_prato_de_comida": {
		"ilha": Ilhas.SETIMA,
		"nome": "Um prato de comida",
		"npc": "npc_sanji_baratie",
		"alvo": "gin_alimentado",
		"meta": 1,
		"xp": 2500,
		"ouro": 300,
		"tarefa": "Veja o homem caído no convés de proa",
		"contador": "Prato servido",
		"oferta": "Tem um sujeito desmaiado de fome no convés. O velho vai gritar, mas vem comigo.",
		"andamento": "No convés de proa, diante da porta.",
		"pronta": "Comida não se nega. Nem a pirata.",
		"concluida": "Ele comeu três pratos."
	},
	"a_defesa_do_baratie": {
		"ilha": Ilhas.SETIMA,
		"depois_de": "um_prato_de_comida",
		"nome": "A defesa do Baratie",
		"npc": "npc_zeff",
		"alvo": "pearl",
		"meta": 1,
		"xp": 6000,
		"ouro": 800,
		"tarefa": "Segure o convés contra os homens do Krieg",
		"contador": "Pearl",
		"oferta": "Piratas na proa! Meu restaurante não é porto de saque. Tire-os do meu convés, pirralho.",
		"andamento": "Eles estão abordando pela proa.",
		"pronta": "Nada mau. A louça sobreviveu.",
		"concluida": "Aquele escudo de ferro não adiantou muito."
	},
	"o_comandante_gin": {
		"ilha": Ilhas.SETIMA,
		"depois_de": "a_defesa_do_baratie",
		"nome": "O comandante Gin",
		"npc": "npc_zeff",
		"alvo": "gin",
		"meta": 1,
		"xp": 7000,
		"ouro": 900,
		"tarefa": "Enfrente o Gin na plataforma de leste",
		"contador": "Gin",
		"oferta": "O faminto de ontem é o braço direito do Krieg. Ele está na plataforma de leste, esperando.",
		"andamento": "A plataforma-nadadeira de leste.",
		"pronta": "Ele pagou o prato do jeito dele.",
		"concluida": "O Gin conhece a dívida que tem."
	},
	"o_don_krieg": {
		"ilha": Ilhas.SETIMA,
		"depois_de": "o_comandante_gin",
		"nome": "Don Krieg",
		"npc": "npc_sanji_baratie",
		"alvo": "don_krieg",
		"meta": 1,
		"xp": 9000,
		"ouro": 1500,
		"tarefa": "Derrote o Don Krieg na plataforma de oeste",
		"contador": "Don Krieg",
		"oferta": "O tal Don Krieg quer o navio. Armadura, veneno, o arsenal inteiro. Quebra ele.",
		"andamento": "Plataforma de oeste.",
		"pronta": "Você é mais teimoso que o velho.",
		"concluida": "Ninguém mais vai tocar neste restaurante."
	},
	"rumo_ao_all_blue": {
		"ilha": Ilhas.SETIMA,
		"depois_de": "o_don_krieg",
		"nome": "Rumo ao All Blue",
		"npc": "npc_zeff",
		"alvo": "partida_do_baratie",
		"premio": "ilha_oitava",
		"meta": 1,
		"xp": 5000,
		"ouro": 700,
		"tarefa": "Vá à ponta do píer com o Sanji",
		"contador": "Partida",
		"oferta": "Aquele idiota sonha com o All Blue e não vai porque acha que me deve. Leve ele daqui.",
		"andamento": "O píer, a boreste.",
		"pronta": "Cuide dele. E que ele cozinhe bem.",
		"concluida": "O restaurante ficou silencioso demais."
	},
	"a_vila_cocoyasi": {
		"ilha": Ilhas.OITAVA,
		"nome": "A Vila Cocoyasi",
		"npc": "npc_nojiko",
		"alvo": "ouvir_cocoyasi",
		"meta": 1,
		"xp": 3000,
		"ouro": 400,
		"tarefa": "Ouça a história da vila no caminho do cais",
		"contador": "História",
		"oferta": "Você veio atrás da Nami? Então precisa saber o que ela carrega. Venha.",
		"andamento": "No caminho, logo adiante.",
		"pronta": "Agora você sabe.",
		"concluida": "Ela nunca pediu ajuda a ninguém."
	},
	"o_pedido_da_nami": {
		"ilha": Ilhas.OITAVA,
		"depois_de": "a_vila_cocoyasi",
		"nome": "Me ajude",
		"npc": "npc_nami_arlong",
		"alvo": "prometer_a_nami",
		"meta": 1,
		"xp": 4000,
		"ouro": 500,
		"tarefa": "Encontre a Nami no portão do Arlong Park",
		"contador": "Nami",
		"oferta": "Fique longe daqui... isto não é problema seu.",
		"andamento": "Eu estarei no portão do parque.",
		"pronta": "...Obrigada.",
		"concluida": "Eu nunca vou esquecer."
	},
	"os_oficiais_de_arlong": {
		"ilha": Ilhas.OITAVA,
		"depois_de": "o_pedido_da_nami",
		"nome": "Os oficiais",
		"npc": "npc_genzo",
		"alvo": "oficiais_de_arlong",
		"meta": 2,
		"xp": 9000,
		"ouro": 1200,
		"tarefa": "Derrote Hatchan e Chu no Arlong Park",
		"contador": "Oficiais",
		"oferta": "A vila inteira vai lutar. Mas contra os oficiais dele, só vocês têm chance.",
		"andamento": "Na praça do parque.",
		"pronta": "Dois a menos!",
		"concluida": "Cocoyasi não esquece."
	},
	"o_karate_dos_peixes": {
		"ilha": Ilhas.OITAVA,
		"depois_de": "os_oficiais_de_arlong",
		"nome": "O karatê dos homens-peixe",
		"npc": "npc_genzo",
		"alvo": "kuroobi",
		"meta": 1,
		"xp": 9000,
		"ouro": 1200,
		"tarefa": "Derrote o Kuroobi junto à piscina",
		"contador": "Kuroobi",
		"oferta": "Falta o carateca. Dizem que o golpe dele quebra o casco de um navio.",
		"andamento": "Perto da piscina do parque.",
		"pronta": "Até ele caiu...",
		"concluida": "Falta só o Arlong."
	},
	"a_queda_de_arlong": {
		"ilha": Ilhas.OITAVA,
		"depois_de": "o_karate_dos_peixes",
		"nome": "A queda de Arlong",
		"npc": "npc_nami_arlong",
		"alvo": "arlong",
		"meta": 1,
		"xp": 14000,
		"ouro": 2500,
		"tarefa": "Derrote o Arlong diante do forte",
		"contador": "Arlong",
		"oferta": "Aquela sala... são oito anos de mapas que ele me obrigou a desenhar. Acabe com isso.",
		"andamento": "Diante do forte.",
		"pronta": "Acabou. Acabou de verdade!",
		"concluida": "O sinal no braço não existe mais."
	},
	"a_navegadora": {
		"ilha": Ilhas.OITAVA,
		"depois_de": "a_queda_de_arlong",
		"nome": "A navegadora",
		"npc": "npc_nojiko",
		"alvo": "partida_de_cocoyasi",
		"premio": "ilha_nona",
		"meta": 1,
		"xp": 5000,
		"ouro": 800,
		"tarefa": "Vá à ponta do píer com a Nami",
		"contador": "Partida",
		"oferta": "Leve a minha irmã. Ela nasceu para desenhar o mundo, não para esta vila.",
		"andamento": "O píer, a oeste.",
		"pronta": "Cuide dela.",
		"concluida": "A casa ficou grande para mim."
	},
	"as_novas_espadas": {
		"ilha": Ilhas.NONA,
		"nome": "As novas espadas",
		"npc": "npc_ipponmatsu",
		"alvo": "escolher_espadas",
		"meta": 1,
		"xp": 5000,
		"ouro": 600,
		"tarefa": "Escolha as espadas na loja",
		"contador": "Espadas",
		"oferta": "Perdeu duas espadas? Venha, vou mostrar o que tenho.",
		"andamento": "As lâminas estão lá dentro.",
		"pronta": "Elas escolheram você.",
		"concluida": "Cuide delas."
	},
	"onde_o_rei_morreu": {
		"ilha": Ilhas.NONA,
		"depois_de": "as_novas_espadas",
		"nome": "Onde o Rei morreu",
		"npc": "npc_ipponmatsu",
		"alvo": "ver_o_cadafalso",
		"meta": 1,
		"xp": 5000,
		"ouro": 600,
		"tarefa": "Vá até o cadafalso na praça",
		"contador": "Cadafalso",
		"oferta": "Todo pirata que passa aqui quer ver. É logo na praça.",
		"andamento": "A praça, a leste daqui.",
		"pronta": "Sentiu o peso daquele lugar?",
		"concluida": "Dizem que ele sorriu até o fim."
	},
	"a_vinganca_do_buggy": {
		"ilha": Ilhas.NONA,
		"depois_de": "onde_o_rei_morreu",
		"nome": "A vingança do palhaço",
		"npc": "npc_ipponmatsu",
		"alvo": "vinganca_do_buggy",
		"meta": 2,
		"xp": 15000,
		"ouro": 2600,
		"tarefa": "Derrote Buggy e Alvida na praça",
		"contador": "Vingança",
		"oferta": "Um palhaço e uma mulher de maça estão procurando por você na praça!",
		"andamento": "Na praça do cadafalso.",
		"pronta": "Os dois no chão!",
		"concluida": "A praça é sua."
	},
	"a_espadachim_da_marinha": {
		"ilha": Ilhas.NONA,
		"depois_de": "a_vinganca_do_buggy",
		"nome": "A espadachim da Marinha",
		"npc": "npc_ipponmatsu",
		"alvo": "tashigi",
		"meta": 1,
		"xp": 12000,
		"ouro": 1800,
		"tarefa": "Derrote a Tashigi perto da loja",
		"contador": "Tashigi",
		"oferta": "Uma sargento da Marinha diz que essas espadas não podem ficar com um pirata.",
		"andamento": "Logo ali no beco.",
		"pronta": "Ela vai se lembrar de você.",
		"concluida": "Ela não desiste fácil."
	},
	"a_tempestade": {
		"ilha": Ilhas.NONA,
		"depois_de": "a_espadachim_da_marinha",
		"nome": "A tempestade",
		"npc": "npc_ipponmatsu",
		"alvo": "fugir_de_loguetown",
		"premio": "ilha_decima",
		"meta": 1,
		"xp": 16000,
		"ouro": 3000,
		"tarefa": "Fuja do Smoker até a ponta do píer",
		"contador": "Fuga",
		"oferta": "O capitão Smoker saiu da base. Não tente vencer a fumaça: corra para o navio!",
		"andamento": "O píer fica ao sul.",
		"pronta": "Zarparam!",
		"concluida": "Nunca vi um vento daqueles."
	},
	"o_guardiao_do_farol": {
		"ilha": Ilhas.DECIMA,
		"nome": "O guardião do farol",
		"npc": "npc_crocus",
		"alvo": "ouvir_crocus",
		"meta": 1,
		"xp": 6000,
		"ouro": 700,
		"tarefa": "Ouça o Crocus ao pé do farol",
		"contador": "Farol",
		"oferta": "Vocês desceram a montanha vivos? Venham, antes de falarem da baleia.",
		"andamento": "Sentem-se ao pé do farol.",
		"pronta": "Agora vocês sabem.",
		"concluida": "Cinquenta anos é muito tempo."
	},
	"os_cacadores_de_baleia": {
		"ilha": Ilhas.DECIMA,
		"depois_de": "o_guardiao_do_farol",
		"nome": "Os caçadores de baleia",
		"npc": "npc_crocus",
		"alvo": "cacadores_de_baleia",
		"meta": 3,
		"xp": 16000,
		"ouro": 2800,
		"tarefa": "Expulse os caçadores na costa leste",
		"contador": "Caçadores",
		"oferta": "Aqueles dois querem a carne dela para a cidade deles. Não deixem.",
		"andamento": "Na costa leste.",
		"pronta": "Ela está salva, por hoje.",
		"concluida": "Obrigado."
	},
	"a_promessa_a_laboon": {
		"ilha": Ilhas.DECIMA,
		"depois_de": "os_cacadores_de_baleia",
		"nome": "A promessa",
		"npc": "npc_crocus",
		"alvo": "prometer_a_laboon",
		"meta": 1,
		"xp": 8000,
		"ouro": 900,
		"tarefa": "Vá até a Laboon na costa leste",
		"contador": "Laboon",
		"oferta": "Ela só para de se machucar quando tiver alguém para esperar.",
		"andamento": "Ela está na costa leste.",
		"pronta": "Ela se acalmou...",
		"concluida": "Ninguém tinha conseguido isso."
	},
	"o_log_pose": {
		"ilha": Ilhas.DECIMA,
		"depois_de": "a_promessa_a_laboon",
		"nome": "O Log Pose",
		"npc": "npc_crocus",
		"alvo": "partida_do_cabo",
		"premio": "ilha_decima_primeira",
		"meta": 1,
		"xp": 8000,
		"ouro": 1500,
		"tarefa": "Vá até a ponta do píer",
		"contador": "Partida",
		"oferta": "Levem este Log Pose. Sem ele ninguém atravessa duas ilhas neste mar.",
		"andamento": "O píer, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Que o mar seja gentil."
	},
	"as_boas_vindas": {
		"ilha": Ilhas.DECIMA_PRIMEIRA,
		"nome": "As boas-vindas",
		"npc": "npc_igaram",
		"alvo": "entrar_na_festa",
		"meta": 1,
		"xp": 6000,
		"ouro": 800,
		"tarefa": "Entre na festa no meio da rua",
		"contador": "Festa",
		"oferta": "Heróis do mar! A cidade preparou um banquete para vocês!",
		"andamento": "É logo ali na rua.",
		"pronta": "Comam à vontade...",
		"concluida": "Bons sonhos."
	},
	"os_cacadores_da_madrugada": {
		"ilha": Ilhas.DECIMA_PRIMEIRA,
		"depois_de": "as_boas_vindas",
		"nome": "Cem contra um",
		"npc": "npc_igaram",
		"alvo": "cacadores_da_madrugada",
		"meta": 11,
		"xp": 20000,
		"ouro": 3500,
		"tarefa": "Derrote os caçadores de recompensa na rua",
		"contador": "Caçadores",
		"oferta": "Ma-maa... Perdão, mas a recompensa de vocês paga um ano de contas. PEGUEM-NOS!",
		"andamento": "Na rua principal.",
		"pronta": "A cidade inteira no chão...",
		"concluida": "Vocês são monstros."
	},
	"os_agentes_da_ordem": {
		"ilha": Ilhas.DECIMA_PRIMEIRA,
		"depois_de": "os_cacadores_da_madrugada",
		"nome": "Os agentes",
		"npc": "npc_vivi",
		"alvo": "mr_5",
		"meta": 1,
		"xp": 18000,
		"ouro": 3000,
		"tarefa": "Derrote o Mr. 5",
		"contador": "Mr. 5",
		"oferta": "Descobriram quem eu sou. O Mr. 5 veio me eliminar. Por favor!",
		"andamento": "Ele vem pela rua.",
		"pronta": "Você me salvou.",
		"concluida": "Preciso contar a verdade."
	},
	"o_pedido_da_princesa": {
		"ilha": Ilhas.DECIMA_PRIMEIRA,
		"depois_de": "os_agentes_da_ordem",
		"nome": "O pedido da princesa",
		"npc": "npc_vivi",
		"alvo": "ouvir_vivi",
		"meta": 1,
		"xp": 6000,
		"ouro": 800,
		"tarefa": "Ouça a Vivi",
		"contador": "Vivi",
		"oferta": "Escutem. É sobre o meu país.",
		"andamento": "Estou aqui.",
		"pronta": "Obrigada.",
		"concluida": "Eu confio em vocês."
	},
	"rumo_a_alabasta": {
		"ilha": Ilhas.DECIMA_PRIMEIRA,
		"depois_de": "o_pedido_da_princesa",
		"nome": "Rumo a Alabasta",
		"npc": "npc_igaram",
		"alvo": "partida_de_whiskey_peak",
		"premio": "ilha_decima_segunda",
		"meta": 1,
		"xp": 8000,
		"ouro": 1500,
		"tarefa": "Vá até a ponta do píer",
		"contador": "Partida",
		"oferta": "Levem a princesa. Eu faço o chamariz.",
		"andamento": "O píer, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Deus guarde a princesa."
	},
	"o_banquete_pre_historico": {
		"ilha": Ilhas.DECIMA_SEGUNDA,
		"depois_de": "rumo_a_alabasta",
		"nome": "O banquete pré-histórico",
		"npc": "npc_vivi",
		"alvo": "banquete",
		"meta": 1,
		"xp": 7000,
		"ouro": 900,
		"tarefa": "Coma com os gigantes no acampamento",
		"contador": "Banquete",
		"oferta": "Esta ilha é de outra era. Vamos comer com os gigantes?",
		"andamento": "Vamos ao acampamento.",
		"pronta": "Que carne...",
		"concluida": "Estou satisfeita."
	},
	"o_duelo_de_elbaf": {
		"ilha": Ilhas.DECIMA_SEGUNDA,
		"depois_de": "o_banquete_pre_historico",
		"nome": "O duelo de Elbaf",
		"npc": "npc_vivi",
		"alvo": "duelo_de_elbaf",
		"meta": 2,
		"xp": 24000,
		"ouro": 4000,
		"tarefa": "Derrote Dorry e Brogy no vale",
		"contador": "Gigantes",
		"oferta": "Dois gigantes duelam há cem anos. Eles não vão deixar ninguém passar.",
		"andamento": "No vale, ao norte.",
		"pronta": "Eles caíram...",
		"concluida": "Que força."
	},
	"a_cera_do_mr_3": {
		"ilha": Ilhas.DECIMA_SEGUNDA,
		"depois_de": "o_duelo_de_elbaf",
		"nome": "A cera do Mr. 3",
		"npc": "npc_vivi",
		"alvo": "mr_3",
		"meta": 1,
		"xp": 22000,
		"ouro": 3800,
		"tarefa": "Derrote o Mr. 3 no pântano",
		"contador": "Mr. 3",
		"oferta": "O Mr. 3 prendeu a gente com cera! Acabe com ele!",
		"andamento": "No pântano, a leste.",
		"pronta": "Derretido.",
		"concluida": "Chega de velas."
	},
	"a_paz_dos_gigantes": {
		"ilha": Ilhas.DECIMA_SEGUNDA,
		"depois_de": "a_cera_do_mr_3",
		"nome": "A paz dos gigantes",
		"npc": "npc_vivi",
		"alvo": "paz_dos_gigantes",
		"meta": 1,
		"xp": 8000,
		"ouro": 1000,
		"tarefa": "Brinde com os gigantes",
		"contador": "Brinde",
		"oferta": "Os gigantes querem brindar com vocês.",
		"andamento": "No acampamento.",
		"pronta": "Saúde!",
		"concluida": "Que dia."
	},
	"rumo_a_drum": {
		"ilha": Ilhas.DECIMA_SEGUNDA,
		"depois_de": "a_paz_dos_gigantes",
		"nome": "Rumo a Drum",
		"npc": "npc_vivi",
		"alvo": "partida_de_little_garden",
		"premio": "ilha_decima_terceira",
		"meta": 1,
		"xp": 10000,
		"ouro": 2000,
		"tarefa": "Vá até a ponta do píer",
		"contador": "Partida",
		"oferta": "A Nami piorou. Precisamos zarpar!",
		"andamento": "O píer, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Rápido!"
	},
	"o_reino_do_inverno": {
		"ilha": Ilhas.DECIMA_TERCEIRA,
		"depois_de": "rumo_a_drum",
		"nome": "O reino do inverno",
		"npc": "npc_vivi",
		"alvo": "soldados_do_wapol",
		"meta": 6,
		"xp": 26000,
		"ouro": 4200,
		"tarefa": "Derrote os soldados do Wapol na vila",
		"contador": "Soldados",
		"oferta": "O rei Wapol fugiu, mas os soldados dele ainda aterrorizam a vila. Ajude!",
		"andamento": "Na vila.",
		"pronta": "A vila respira.",
		"concluida": "Obrigada."
	},
	"a_subida_da_montanha": {
		"ilha": Ilhas.DECIMA_TERCEIRA,
		"depois_de": "o_reino_do_inverno",
		"nome": "A subida da montanha",
		"npc": "npc_vivi",
		"alvo": "chegar_ao_castelo",
		"meta": 1,
		"xp": 9000,
		"ouro": 1100,
		"tarefa": "Suba até a porta do Castelo de Drum",
		"contador": "Castelo",
		"oferta": "A única médica mora no castelo, no topo. Vamos subir.",
		"andamento": "A montanha, ao norte.",
		"pronta": "Chegamos.",
		"concluida": "É alto."
	},
	"o_rei_sem_reino": {
		"ilha": Ilhas.DECIMA_TERCEIRA,
		"depois_de": "a_subida_da_montanha",
		"nome": "O rei sem reino",
		"npc": "npc_vivi",
		"alvo": "wapol",
		"meta": 1,
		"xp": 28000,
		"ouro": 4600,
		"tarefa": "Derrote o Wapol no castelo",
		"contador": "Wapol",
		"oferta": "O Wapol voltou para retomar o castelo! Não deixe!",
		"andamento": "No castelo.",
		"pronta": "Ele caiu.",
		"concluida": "Meu reino..."
	},
	"a_flor_do_hiriluk": {
		"ilha": Ilhas.DECIMA_TERCEIRA,
		"depois_de": "o_rei_sem_reino",
		"nome": "A flor do Hiriluk",
		"npc": "npc_vivi",
		"alvo": "cerejeira",
		"meta": 1,
		"xp": 10000,
		"ouro": 1500,
		"tarefa": "Visite a cerejeira do Hiriluk",
		"contador": "Cerejeira",
		"oferta": "A Dra. Kureha quer mostrar uma coisa a vocês.",
		"andamento": "A oeste da vila.",
		"pronta": "Que linda.",
		"concluida": "Neve em flor."
	},
	"rumo_a_alabasta_de_novo": {
		"ilha": Ilhas.DECIMA_TERCEIRA,
		"depois_de": "a_flor_do_hiriluk",
		"nome": "Rumo ao deserto",
		"npc": "npc_vivi",
		"alvo": "partida_de_drum",
		"premio": "ilha_decima_quarta",
		"meta": 1,
		"xp": 12000,
		"ouro": 2500,
		"tarefa": "Vá até a ponta do píer",
		"contador": "Partida",
		"oferta": "A Nami está curada. Alabasta nos espera.",
		"andamento": "O píer, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Rápido!"
	},
	"a_terra_seca": {
		"ilha": Ilhas.DECIMA_QUARTA,
		"depois_de": "rumo_a_alabasta_de_novo",
		"nome": "A terra seca",
		"npc": "npc_vivi",
		"alvo": "terra_seca",
		"meta": 1,
		"xp": 12000,
		"ouro": 1800,
		"tarefa": "Ouça os moradores de Nanohana",
		"contador": "Seca",
		"oferta": "Chegamos. Venha ver o que fizeram com o meu povo.",
		"andamento": "Na cidade.",
		"pronta": "Eu sei.",
		"concluida": "Vamos ajudar."
	},
	"o_palhaco_do_deserto": {
		"ilha": Ilhas.DECIMA_QUARTA,
		"depois_de": "a_terra_seca",
		"nome": "O palhaço do deserto",
		"npc": "npc_vivi",
		"alvo": "bon_clay",
		"meta": 1,
		"xp": 30000,
		"ouro": 5000,
		"tarefa": "Derrote o Mr. 2 Bon Clay",
		"contador": "Mr. 2",
		"oferta": "Aquele de saia é o Mr. 2. Ele copia o rosto de quem toca!",
		"andamento": "Na cidade.",
		"pronta": "Okama-way!",
		"concluida": "Que luta bizarra."
	},
	"a_lamina_do_deserto": {
		"ilha": Ilhas.DECIMA_QUARTA,
		"depois_de": "o_palhaco_do_deserto",
		"nome": "A lâmina do deserto",
		"npc": "npc_vivi",
		"alvo": "mr_1",
		"meta": 1,
		"xp": 32000,
		"ouro": 5400,
		"tarefa": "Derrote o Mr. 1 no deserto",
		"contador": "Mr. 1",
		"oferta": "O Mr. 1 corta tudo com o corpo de aço. Cuidado!",
		"andamento": "No deserto, a oeste.",
		"pronta": "Cortado.",
		"concluida": "Aço contra aço."
	},
	"o_cassino_do_crocodile": {
		"ilha": Ilhas.DECIMA_QUARTA,
		"depois_de": "a_lamina_do_deserto",
		"nome": "O cassino do Crocodile",
		"npc": "npc_vivi",
		"alvo": "cassino",
		"meta": 1,
		"xp": 12000,
		"ouro": 2000,
		"tarefa": "Entre no Rain Dinner",
		"contador": "Cassino",
		"oferta": "O cassino é a base do Crocodile. Vamos entrar.",
		"andamento": "A leste.",
		"pronta": "Que luxo.",
		"concluida": "Cuidado."
	},
	"o_homem_da_areia": {
		"ilha": Ilhas.DECIMA_QUARTA,
		"depois_de": "o_cassino_do_crocodile",
		"nome": "O homem da areia",
		"npc": "npc_vivi",
		"alvo": "crocodile",
		"meta": 1,
		"xp": 60000,
		"ouro": 12000,
		"tarefa": "Derrote o Crocodile",
		"contador": "Crocodile",
		"oferta": "Ele é um Logia de areia. Só a água o machuca!",
		"andamento": "No cassino.",
		"pronta": "Ele caiu.",
		"concluida": "Impossível..."
	},
	"a_liberdade_de_alabasta": {
		"ilha": Ilhas.DECIMA_QUARTA,
		"depois_de": "o_homem_da_areia",
		"nome": "A liberdade de Alabasta",
		"npc": "npc_vivi",
		"alvo": "liberdade",
		"premio": "ilha_decima_quinta",
		"meta": 1,
		"xp": 20000,
		"ouro": 4000,
		"tarefa": "Vá ao palácio de Alubarna",
		"contador": "Palácio",
		"oferta": "Acabou. Vamos ao palácio.",
		"andamento": "Ao norte.",
		"pronta": "A chuva voltou.",
		"concluida": "Obrigada, para sempre."
	},
	"a_cidade_de_mock": {
		"ilha": Ilhas.DECIMA_QUINTA,
		"depois_de": "a_liberdade_de_alabasta",
		"nome": "A cidade de Mock",
		"npc": "npc_cricket",
		"alvo": "mock_town",
		"meta": 1,
		"xp": 14000,
		"ouro": 2200,
		"tarefa": "Entre no bar de Mock Town",
		"contador": "Bar",
		"oferta": "Bem-vindos a Jaya, cidade onde piratas riem de quem sonha. Vamos entrar no bar.",
		"andamento": "No centro da cidade.",
		"pronta": "Que lugar.",
		"concluida": "Cuidado."
	},
	"o_cacador_de_sonhos": {
		"ilha": Ilhas.DECIMA_QUINTA,
		"depois_de": "a_cidade_de_mock",
		"nome": "O caçador de sonhos",
		"npc": "npc_cricket",
		"alvo": "bellamy",
		"meta": 1,
		"xp": 36000,
		"ouro": 6000,
		"tarefa": "Derrote o Bellamy e o bando dele",
		"contador": "Bellamy",
		"oferta": "Bellamy, o Hiena, odeia quem sonha. Hoje ele vai ouvir os seus.",
		"andamento": "Na cidade.",
		"pronta": "Ele caiu.",
		"concluida": "Sonhos não são piada."
	},
	"a_historia_de_noland": {
		"ilha": Ilhas.DECIMA_QUINTA,
		"depois_de": "o_cacador_de_sonhos",
		"nome": "A história de Noland",
		"npc": "npc_cricket",
		"alvo": "noland",
		"meta": 1,
		"xp": 14000,
		"ouro": 2200,
		"tarefa": "Visite a ruína da cidade de ouro",
		"contador": "Ruína",
		"oferta": "Eu conto a história de Noland, o explorador que ninguém quis ouvir.",
		"andamento": "A oeste.",
		"pronta": "Noland não mentiu.",
		"concluida": "Faz sentido."
	},
	"o_sino_dourado": {
		"ilha": Ilhas.DECIMA_QUINTA,
		"depois_de": "a_historia_de_noland",
		"nome": "O sino dourado",
		"npc": "npc_cricket",
		"alvo": "sino",
		"meta": 1,
		"xp": 15000,
		"ouro": 2500,
		"tarefa": "Toque o sino no penhasco",
		"contador": "Sino",
		"oferta": "O sino de Noland espera. Toque-o!",
		"andamento": "No penhasco, a leste.",
		"pronta": "DONG...",
		"concluida": "O céu ouviu."
	},
	"rumo_ao_ceu": {
		"ilha": Ilhas.DECIMA_QUINTA,
		"depois_de": "o_sino_dourado",
		"nome": "Rumo ao céu",
		"npc": "npc_cricket",
		"alvo": "partida_de_jaya",
		"premio": "ilha_decima_sexta",
		"meta": 1,
		"xp": 18000,
		"ouro": 3500,
		"tarefa": "Vá até a ponta do píer",
		"contador": "Partida",
		"oferta": "Vamos para o Knock Up Stream!",
		"andamento": "O píer, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Rumo às nuvens!"
	},
	"a_subida_pelo_vento": {
		"ilha": Ilhas.DECIMA_SEXTA,
		"depois_de": "rumo_ao_ceu",
		"nome": "A subida pelo vento",
		"npc": "npc_comida",
		"alvo": "subida",
		"meta": 1,
		"xp": 18000,
		"ouro": 3000,
		"tarefa": "Pise na praia de nuvem",
		"contador": "Praia",
		"oferta": "Vocês subiram numa coluna d'água. Bem-vindos ao céu.",
		"andamento": "Na praia.",
		"pronta": "Nuvem firme sob os pés.",
		"concluida": "Aqui o mar é de nuvem."
	},
	"a_guarda_do_ceu": {
		"ilha": Ilhas.DECIMA_SEXTA,
		"depois_de": "a_subida_pelo_vento",
		"nome": "A guarda do céu",
		"npc": "npc_comida",
		"alvo": "guarda_do_ceu",
		"meta": 1,
		"xp": 40000,
		"ouro": 7000,
		"tarefa": "Derrote o capitão da guarda e os soldados",
		"contador": "Capitão",
		"oferta": "A guarda não deixa forasteiros passarem. Mostrem do que são capazes.",
		"andamento": "Na vila.",
		"pronta": "A guarda caiu.",
		"concluida": "O céu tem novos nomes."
	},
	"o_feijoeiro_gigante": {
		"ilha": Ilhas.DECIMA_SEXTA,
		"depois_de": "a_guarda_do_ceu",
		"nome": "O feijoeiro gigante",
		"npc": "npc_comida",
		"alvo": "feijoeiro",
		"meta": 1,
		"xp": 16000,
		"ouro": 2600,
		"tarefa": "Suba o feijoeiro gigante",
		"contador": "Feijoeiro",
		"oferta": "O caminho até a cidade de ouro é o feijoeiro. Suba.",
		"andamento": "A oeste.",
		"pronta": "O alto do feijoeiro.",
		"concluida": "A vista é de outro mundo."
	},
	"o_sino_de_shandora": {
		"ilha": Ilhas.DECIMA_SEXTA,
		"depois_de": "o_feijoeiro_gigante",
		"nome": "O sino de Shandora",
		"npc": "npc_comida",
		"alvo": "sino_shandora",
		"meta": 1,
		"xp": 20000,
		"ouro": 3200,
		"tarefa": "Toque o sino dourado no altar",
		"contador": "Sino",
		"oferta": "O sino de ouro espera no altar, a leste.",
		"andamento": "A leste.",
		"pronta": "DONG!",
		"concluida": "Ouviram em toda parte."
	},
	"rumo_ao_mar_azul": {
		"ilha": Ilhas.DECIMA_SEXTA,
		"depois_de": "o_sino_de_shandora",
		"nome": "Rumo ao mar azul",
		"npc": "npc_comida",
		"alvo": "descida",
		"premio": "ilha_decima_setima",
		"meta": 1,
		"xp": 20000,
		"ouro": 3500,
		"tarefa": "Vá até a borda de nuvem ao sul",
		"contador": "Borda",
		"oferta": "Hora de descer. O céu fica, a viagem segue.",
		"andamento": "A borda, ao sul.",
		"pronta": "Boa descida.",
		"concluida": "Até a próxima."
	},
	"a_cidade_dos_canais": {
		"ilha": Ilhas.DECIMA_SETIMA,
		"depois_de": "rumo_ao_mar_azul",
		"nome": "A cidade dos canais",
		"npc": "npc_comida",
		"alvo": "canais",
		"meta": 1,
		"xp": 20000,
		"ouro": 3500,
		"tarefa": "Chegue à praça central",
		"contador": "Praça",
		"oferta": "Bem-vindos a Water 7, a cidade onde a água é rua.",
		"andamento": "No centro.",
		"pronta": "Que cidade.",
		"concluida": "Tudo é ponte."
	},
	"a_noite_dos_bandidos": {
		"ilha": Ilhas.DECIMA_SETIMA,
		"depois_de": "a_cidade_dos_canais",
		"nome": "A noite dos bandidos",
		"npc": "npc_comida",
		"alvo": "bandidos",
		"meta": 1,
		"xp": 44000,
		"ouro": 8000,
		"tarefa": "Derrote o chefe do bando e os capangas",
		"contador": "Chefe",
		"oferta": "Um bando assalta a cidade à noite. Detenha-os.",
		"andamento": "Nas ruas.",
		"pronta": "O bando caiu.",
		"concluida": "A cidade dorme em paz."
	},
	"o_estaleiro": {
		"ilha": Ilhas.DECIMA_SETIMA,
		"depois_de": "a_noite_dos_bandidos",
		"nome": "O estaleiro",
		"npc": "npc_comida",
		"alvo": "estaleiro",
		"meta": 1,
		"xp": 18000,
		"ouro": 3000,
		"tarefa": "Visite o estaleiro",
		"contador": "Estaleiro",
		"oferta": "O estaleiro é o orgulho da cidade. Vá ver.",
		"andamento": "A oeste.",
		"pronta": "Navios de sonho.",
		"concluida": "Que obra."
	},
	"o_trem_do_mar": {
		"ilha": Ilhas.DECIMA_SETIMA,
		"depois_de": "o_estaleiro",
		"nome": "O trem do mar",
		"npc": "npc_comida",
		"alvo": "trem",
		"meta": 1,
		"xp": 20000,
		"ouro": 3200,
		"tarefa": "Embarque no trem sobre a água",
		"contador": "Trem",
		"oferta": "Um trilho sobre as ondas liga a cidade às ilhas.",
		"andamento": "A leste.",
		"pronta": "Tchuu-tchuu.",
		"concluida": "Viagem suave."
	},
	"rumo_a_nova_aventura": {
		"ilha": Ilhas.DECIMA_SETIMA,
		"depois_de": "o_trem_do_mar",
		"nome": "Rumo à nova aventura",
		"npc": "npc_comida",
		"alvo": "partida_water7",
		"premio": "ilha_decima_oitava",
		"meta": 1,
		"xp": 22000,
		"ouro": 4000,
		"tarefa": "Vá até a doca sul",
		"contador": "Doca",
		"oferta": "Água calma. Hora de zarpar.",
		"andamento": "A doca, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Adiante!"
	},
	"a_ilha_da_justica": {
		"ilha": Ilhas.DECIMA_OITAVA,
		"depois_de": "rumo_a_nova_aventura",
		"nome": "A ilha da justiça",
		"npc": "npc_comida",
		"alvo": "chegada_ilha",
		"meta": 1,
		"xp": 22000,
		"ouro": 4000,
		"tarefa": "Chegue ao portão da ilha-fortaleza",
		"contador": "Portão",
		"oferta": "Uma fortaleza cercada por uma cachoeira circular. Só há um caminho: a ponte.",
		"andamento": "Ao sul.",
		"pronta": "O portão.",
		"concluida": "Sem volta."
	},
	"a_travessia_da_ponte": {
		"ilha": Ilhas.DECIMA_OITAVA,
		"depois_de": "a_ilha_da_justica",
		"nome": "A travessia da ponte",
		"npc": "npc_comida",
		"alvo": "guardas",
		"meta": 1,
		"xp": 48000,
		"ouro": 9000,
		"tarefa": "Derrote o capitão e os guardas da ponte",
		"contador": "Capitão",
		"oferta": "Guardas vigiam a ponte. Passe por eles.",
		"andamento": "Na ponte.",
		"pronta": "A ponte está livre.",
		"concluida": "Avancem."
	},
	"o_tribunal": {
		"ilha": Ilhas.DECIMA_OITAVA,
		"depois_de": "a_travessia_da_ponte",
		"nome": "O tribunal",
		"npc": "npc_comida",
		"alvo": "tribunal",
		"meta": 1,
		"xp": 22000,
		"ouro": 4000,
		"tarefa": "Entre no tribunal",
		"contador": "Tribunal",
		"oferta": "O tribunal fica no pátio central.",
		"andamento": "No pátio.",
		"pronta": "Que silêncio.",
		"concluida": "Sem veredito."
	},
	"a_torre_da_justica": {
		"ilha": Ilhas.DECIMA_OITAVA,
		"depois_de": "o_tribunal",
		"nome": "A torre da justiça",
		"npc": "npc_comida",
		"alvo": "torre",
		"meta": 1,
		"xp": 24000,
		"ouro": 4500,
		"tarefa": "Suba até o pé da torre",
		"contador": "Torre",
		"oferta": "A torre é o coração da fortaleza. Vamos.",
		"andamento": "Ao norte.",
		"pronta": "Alto demais.",
		"concluida": "Tudo ruiu."
	},
	"rumo_ao_mar_livre": {
		"ilha": Ilhas.DECIMA_OITAVA,
		"depois_de": "a_torre_da_justica",
		"nome": "Rumo ao mar livre",
		"npc": "npc_comida",
		"alvo": "partida_enies",
		"premio": "ilha_decima_nona",
		"meta": 1,
		"xp": 26000,
		"ouro": 5000,
		"tarefa": "Vá até o cais",
		"contador": "Cais",
		"oferta": "Terminou. Hora de partir.",
		"andamento": "O cais, ao sul.",
		"pronta": "Boa viagem.",
		"concluida": "Mar aberto!"
	},
	"a_nevoa_sobre_o_mar": {
		"ilha": Ilhas.DECIMA_NONA,
		"depois_de": "rumo_ao_mar_livre",
		"nome": "A névoa sobre o mar",
		"npc": "npc_comida",
		"alvo": "chegada_ilha",
		"meta": 1,
		"xp": 28000,
		"ouro": 5500,
		"tarefa": "Chegue à proa do navio-ilha",
		"contador": "Proa",
		"oferta": "Um navio do tamanho de uma ilha, coberto de névoa. Só há um jeito de saber o que há a bordo.",
		"andamento": "Siga a névoa.",
		"pronta": "A proa.",
		"concluida": "Silêncio demais."
	},
	"o_cemiterio_inquieto": {
		"ilha": Ilhas.DECIMA_NONA,
		"depois_de": "a_nevoa_sobre_o_mar",
		"nome": "O cemitério inquieto",
		"npc": "npc_comida",
		"alvo": "guardas",
		"meta": 1,
		"xp": 52000,
		"ouro": 10000,
		"tarefa": "Derrote o capitão e os guardas do cemitério",
		"contador": "Capitão",
		"oferta": "Algo vigia as lápides. Passe por eles.",
		"andamento": "No cemitério.",
		"pronta": "O cemitério se aquietou.",
		"concluida": "Descansem."
	},
	"a_mansao_gotica": {
		"ilha": Ilhas.DECIMA_NONA,
		"depois_de": "o_cemiterio_inquieto",
		"nome": "A mansão gótica",
		"npc": "npc_comida",
		"alvo": "mansao",
		"meta": 1,
		"xp": 28000,
		"ouro": 5500,
		"tarefa": "Entre na mansão",
		"contador": "Mansão",
		"oferta": "A mansão fica no alto do navio. Suba.",
		"andamento": "Ao norte.",
		"pronta": "Portas rangendo.",
		"concluida": "Ninguém em casa."
	},
	"o_salao_das_sombras": {
		"ilha": Ilhas.DECIMA_NONA,
		"depois_de": "a_mansao_gotica",
		"nome": "O salão das sombras",
		"npc": "npc_comida",
		"alvo": "salao",
		"meta": 1,
		"xp": 30000,
		"ouro": 6000,
		"tarefa": "Chegue ao salão central",
		"contador": "Salão",
		"oferta": "As sombras se movem. Siga em frente.",
		"andamento": "No salão.",
		"pronta": "As sombras recuaram.",
		"concluida": "Luz, enfim."
	},
	"rumo_a_luz_do_sol": {
		"ilha": Ilhas.DECIMA_NONA,
		"depois_de": "o_salao_das_sombras",
		"nome": "Rumo à luz do sol",
		"npc": "npc_comida",
		"alvo": "partida_thriller",
		"premio": "ilha_vigesima",
		"meta": 1,
		"xp": 32000,
		"ouro": 6500,
		"tarefa": "Vá até o cais",
		"contador": "Cais",
		"oferta": "Acabou a escuridão. Hora de partir.",
		"andamento": "O cais, ao sul.",
		"pronta": "Sol no horizonte.",
		"concluida": "Mar aberto!"
	},
	"a_floresta_de_bolhas": {
		"ilha": Ilhas.VIGESIMA,
		"depois_de": "rumo_a_luz_do_sol",
		"nome": "A floresta de bolhas",
		"npc": "npc_comida",
		"alvo": "chegada_ilha",
		"meta": 1,
		"xp": 34000,
		"ouro": 7000,
		"tarefa": "Chegue ao manguezal gigante",
		"contador": "Manguezal",
		"oferta": "Árvores do tamanho de torres, e bolhas que sobem das raízes. Siga-as.",
		"andamento": "Entre as raízes.",
		"pronta": "O manguezal.",
		"concluida": "Bolhas por todo lado."
	},
	"os_cacadores_do_arquipelago": {
		"ilha": Ilhas.VIGESIMA,
		"depois_de": "a_floresta_de_bolhas",
		"nome": "Os caçadores do arquipélago",
		"npc": "npc_comida",
		"alvo": "guardas",
		"meta": 1,
		"xp": 56000,
		"ouro": 11500,
		"tarefa": "Derrote o capitão e os caçadores",
		"contador": "Capitão",
		"oferta": "Caçadores rondam as raízes. Passe por eles.",
		"andamento": "Nas raízes.",
		"pronta": "O caminho está livre.",
		"concluida": "Siga."
	},
	"a_casa_de_leilao": {
		"ilha": Ilhas.VIGESIMA,
		"depois_de": "os_cacadores_do_arquipelago",
		"nome": "A casa de leilão",
		"npc": "npc_comida",
		"alvo": "leilao",
		"meta": 1,
		"xp": 34000,
		"ouro": 7000,
		"tarefa": "Chegue à casa de leilão",
		"contador": "Leilão",
		"oferta": "A maior casa de leilão do mundo fica no bairro alto.",
		"andamento": "No bairro alto.",
		"pronta": "Muita gente rica.",
		"concluida": "Sem lances."
	},
	"o_cais_dos_navios_cobertos": {
		"ilha": Ilhas.VIGESIMA,
		"depois_de": "a_casa_de_leilao",
		"nome": "O cais dos navios cobertos",
		"npc": "npc_comida",
		"alvo": "cais_coberto",
		"meta": 1,
		"xp": 36000,
		"ouro": 7500,
		"tarefa": "Chegue ao cais dos navios cobertos",
		"contador": "Cais coberto",
		"oferta": "Navios envolvidos em bolhas: é assim que se cruza o fundo do mar.",
		"andamento": "No cais.",
		"pronta": "Bolhas prontas.",
		"concluida": "Pronto."
	},
	"rumo_ao_fundo_do_mar": {
		"ilha": Ilhas.VIGESIMA,
		"depois_de": "o_cais_dos_navios_cobertos",
		"nome": "Rumo ao fundo do mar",
		"npc": "npc_comida",
		"alvo": "partida_sabaody",
		"premio": "ilha_vigesima_primeira",
		"meta": 1,
		"xp": 38000,
		"ouro": 8000,
		"tarefa": "Vá até o cais",
		"contador": "Cais",
		"oferta": "Hora de mergulhar.",
		"andamento": "O cais, ao sul.",
		"pronta": "Mar profundo.",
		"concluida": "Mergulhem!"
	},
	"a_ilha_da_selva": {
		"ilha": Ilhas.VIGESIMA_PRIMEIRA,
		"depois_de": "rumo_ao_fundo_do_mar",
		"nome": "A ilha da selva",
		"npc": "npc_comida",
		"alvo": "chegada_ilha",
		"meta": 1,
		"xp": 40000,
		"ouro": 8000,
		"tarefa": "Chegue à beira da selva",
		"contador": "Selva",
		"oferta": "Uma ilha fechada em folhas gigantes. Dizem que só mulheres vivem nela.",
		"andamento": "Entre as folhas.",
		"pronta": "A selva.",
		"concluida": "Folhas altas demais."
	},
	"as_guardas_da_selva": {
		"ilha": Ilhas.VIGESIMA_PRIMEIRA,
		"depois_de": "a_ilha_da_selva",
		"nome": "As guardas da selva",
		"npc": "npc_comida",
		"alvo": "guardas",
		"meta": 1,
		"xp": 60000,
		"ouro": 12500,
		"tarefa": "Derrote a capitã e as guardas da selva",
		"contador": "Capitã",
		"oferta": "Guardas vigiam a trilha. Passe por elas.",
		"andamento": "Na trilha.",
		"pronta": "A trilha está livre.",
		"concluida": "Siga."
	},
	"a_vila_nas_arvores": {
		"ilha": Ilhas.VIGESIMA_PRIMEIRA,
		"depois_de": "as_guardas_da_selva",
		"nome": "A vila nas árvores",
		"npc": "npc_comida",
		"alvo": "vila_arvores",
		"meta": 1,
		"xp": 40000,
		"ouro": 8000,
		"tarefa": "Chegue à vila nas árvores",
		"contador": "Vila",
		"oferta": "Cabanas em árvores gigantes, ligadas por pontes de corda.",
		"andamento": "Nas copas.",
		"pronta": "Pontes balançando.",
		"concluida": "Sem visita."
	},
	"a_arena_da_ilha": {
		"ilha": Ilhas.VIGESIMA_PRIMEIRA,
		"depois_de": "a_vila_nas_arvores",
		"nome": "A arena da ilha",
		"npc": "npc_comida",
		"alvo": "arena",
		"meta": 1,
		"xp": 42000,
		"ouro": 8500,
		"tarefa": "Chegue à arena",
		"contador": "Arena",
		"oferta": "A arena fica no centro, entre estátuas de serpente.",
		"andamento": "No centro.",
		"pronta": "Bancadas vazias.",
		"concluida": "Silêncio."
	},
	"rumo_ao_mar_aberto": {
		"ilha": Ilhas.VIGESIMA_PRIMEIRA,
		"depois_de": "a_arena_da_ilha",
		"nome": "Rumo ao mar aberto",
		"npc": "npc_comida",
		"alvo": "partida_amazon",
		"premio": "ilha_vigesima_segunda",
		"meta": 1,
		"xp": 44000,
		"ouro": 9000,
		"tarefa": "Vá até o cais",
		"contador": "Cais",
		"oferta": "Hora de partir.",
		"andamento": "O cais, ao sul.",
		"pronta": "Maré boa.",
		"concluida": "Zarpem!"
	},
	"a_baia_da_marinha": {
		"ilha": Ilhas.VIGESIMA_SEGUNDA,
		"depois_de": "rumo_ao_mar_aberto",
		"nome": "A baía da Marinha",
		"npc": "npc_comida",
		"alvo": "chegada_ilha",
		"meta": 1,
		"xp": 46000,
		"ouro": 9500,
		"tarefa": "Chegue à baía da base",
		"contador": "Baía",
		"oferta": "Uma base naval enorme cerca a baía. Navios de guerra em todo canto.",
		"andamento": "Entre as muralhas.",
		"pronta": "A baía.",
		"concluida": "Muralhas altas demais."
	},
	"os_soldados_do_cais": {
		"ilha": Ilhas.VIGESIMA_SEGUNDA,
		"depois_de": "a_baia_da_marinha",
		"nome": "Os soldados do cais",
		"npc": "npc_comida",
		"alvo": "guardas",
		"meta": 1,
		"xp": 64000,
		"ouro": 13500,
		"tarefa": "Derrote o capitão e os soldados do cais",
		"contador": "Capitão",
		"oferta": "Soldados vigiam o cais. Passe por eles.",
		"andamento": "No cais.",
		"pronta": "O cais está livre.",
		"concluida": "Siga."
	},
	"a_praca_da_execucao": {
		"ilha": Ilhas.VIGESIMA_SEGUNDA,
		"depois_de": "os_soldados_do_cais",
		"nome": "A praça da execução",
		"npc": "npc_comida",
		"alvo": "praca",
		"meta": 1,
		"xp": 44000,
		"ouro": 9000,
		"tarefa": "Chegue à praça central",
		"contador": "Praça",
		"oferta": "A grande praça tem uma plataforma elevada no centro.",
		"andamento": "No centro.",
		"pronta": "Praça vazia.",
		"concluida": "Silêncio."
	},
	"o_quartel_general": {
		"ilha": Ilhas.VIGESIMA_SEGUNDA,
		"depois_de": "a_praca_da_execucao",
		"nome": "O quartel-general",
		"npc": "npc_comida",
		"alvo": "quartel",
		"meta": 1,
		"xp": 46000,
		"ouro": 9500,
		"tarefa": "Chegue ao quartel-general",
		"contador": "Quartel",
		"oferta": "O prédio principal domina a base, com escadaria larga.",
		"andamento": "Na escadaria.",
		"pronta": "Portas fechadas.",
		"concluida": "Guardas por toda parte."
	},
	"rumo_ao_novo_mundo": {
		"ilha": Ilhas.VIGESIMA_SEGUNDA,
		"depois_de": "o_quartel_general",
		"nome": "Rumo ao Novo Mundo",
		"npc": "npc_comida",
		"alvo": "partida_marineford",
		"meta": 1,
		"xp": 48000,
		"ouro": 10000,
		"tarefa": "Vá até o cais",
		"contador": "Cais",
		"oferta": "Hora de partir.",
		"andamento": "O cais, ao sul.",
		"pronta": "Maré boa.",
		"concluida": "Zarpem!"
	},
}

const DISPONIVEL := "disponivel"
const ACEITA := "aceita"
const PRONTA := "pronta"
const ENTREGUE := "entregue"
## Perdida para sempre (21/11/2026, Alvida: quem perde o duelo não repete a missão; ela some). Não é oferecida, não conta e não bloqueia a cadeia por andamento.
const FALHOU := "falhou"


## O `xp` da tabela só diz SE a missão dá XP (0 = não); quanto dá sai da ilha dela (17/12/2026): `NIVEIS_POR_MISSAO` níveis a partir do nível
## mínimo da ilha (opcional: 1). Sem `ilha`, vale a inicial.
const NIVEIS_POR_MISSAO := 3
const OPCIONAIS: Array[String] = ["rei_da_selva"]


static func dados(id: String) -> Dictionary:
	if not TABELA.has(id):
		return {}
	var d: Dictionary = TABELA[id].duplicate()
	if int(d.get("xp", 0)) > 0:
		var ilha := str(d.get("ilha", Ilhas.MACACOS if id == "rei_da_selva" else Ilhas.INICIAL))
		d["xp"] = CurvaDeXp.de_missao(Ilhas.niveis(ilha).x, 1 if OPCIONAIS.has(id) else NIVEIS_POR_MISSAO)
	return d


static func existe(id: String) -> bool:
	return TABELA.has(id)


## "7 / 10" — ou, com `itens`, um por item: "Pão 3 / 5 · Água potável 4 / 5".
static func contagem(id: String, prog: Object) -> String:
	var d := dados(id)
	if not d.has("itens"):
		return "%d / %d" % [prog.call("abates_da_missao", id), int(d.get("meta", 1))]
	var feitos: Dictionary = (prog.get("missoes") as Dictionary).get(id, {}).get("itens", {})
	var partes: PackedStringArray = []
	for item in d.itens:
		var nome := str(Provisoes.ITENS.get(item, {}).get("nome", item))
		partes.append("%s %d / %d" % [nome, int(feitos.get(item, 0)), int(d.itens[item])])
	return " · ".join(partes)


## A cadeia só prende missões do MESMO NPC (19/12/2026, pedido do dono: "é possível pegar as missões dele mesmo sem ter feito as anteriores").
## Fonte única: progresso, janela do NPC, Barba Negra e marcador "?" perguntam aqui.
## `tabela`: só os testes passam outra (a cadeia de uma missão perdida ainda não existe no jogo).
static func falta_a_anterior(id: String, prog: Object, tabela: Dictionary = TABELA) -> bool:
	var d: Dictionary = tabela.get(id, {})
	if _substituta_sem_perda(d, prog):
		return true
	if not exigida_que_falta(id, prog, tabela).is_empty():
		return true
	var antes := str(d.get("depois_de", ""))
	if antes.is_empty() or str(tabela.get(antes, {}).get("npc", "")) != str(d.get("npc", "")):
		return false
	return not resolvida(antes, prog)


## A missão de OUTRO NPC que ainda prende esta ("" = nenhuma). Ordem entre NPCs diferentes (23/12/2026); a substituta só conta para quem perdeu.
static func exigida_que_falta(id: String, prog: Object, tabela: Dictionary = TABELA) -> String:
	for outra: String in tabela.get(id, {}).get("exige", []):
		if not _substituta_sem_perda(tabela.get(outra, {}), prog) and not resolvida(outra, prog):
			return outra
	return ""


## Entregue ou perdida para sempre: nos dois casos a cadeia segue (23/12/2026, docs/PLANO_CONSEQUENCIAS.md §2.4). Sem isto, uma missão perdida
## travaria o NPC e a rota para a próxima ilha.
static func resolvida(id: String, prog: Object) -> bool:
	return prog.call("estado_da_missao", id) in [ENTREGUE, FALHOU]


## `so_apos_perder` = id da missão que esta substitui: só existe para quem perdeu aquela.
static func _substituta_sem_perda(d: Dictionary, prog: Object) -> bool:
	var perdida := str(d.get("so_apos_perder", ""))
	return not perdida.is_empty() and prog.call("estado_da_missao", perdida) != FALHOU


## A missão da vez do NPC `npc` (tipo da ficha): a primeira da cadeia dele ainda não
## resolvida. "" = nenhuma. `prog` = o progresso (`estado_da_missao`). Vale a ordem da tabela: a substituta fica logo depois da que se perdeu.
static func atual_do_npc(npc: String, prog: Object, tabela: Dictionary = TABELA) -> String:
	for id in tabela:
		var d: Dictionary = tabela[id]
		if d["npc"] == npc and not bool(d.get("por_evento", false)) and not resolvida(id, prog) and not _substituta_sem_perda(d, prog):
			return id
	return ""


## A última missão da cadeia do NPC (para mostrar "Concluída" no fim).
static func ultima_do_npc(npc: String, tabela: Dictionary = TABELA) -> String:
	var ultima := ""
	for id in tabela:
		if tabela[id]["npc"] == npc and not tabela[id].has("so_apos_perder"):
			ultima = id
	return ultima


## Alguma missão aceita ou pronta (cumprida, mas ainda sem entregar)?
static func ha_em_andamento(prog: Object) -> bool:
	for id in TABELA:
		if bool(TABELA[id].get("paralela", false)):
			continue
		var e: String = prog.call("estado_da_missao", id)
		if e == ACEITA or e == PRONTA:
			return true
	return false


## As missões que o jogador já pode COMEÇAR: ainda não aceitas e com a anterior da
## cadeia entregue (17/10/2026: o marcador e o rastreador apontam o NPC quando uma
## missão acaba). Vazio enquanto houver uma em andamento — uma por vez.
static func proximas(prog: Object) -> Array[String]:
	var saida: Array[String] = []
	if ha_em_andamento(prog):
		return saida
	for id in TABELA:
		if prog.call("estado_da_missao", id) != DISPONIVEL or bool(TABELA[id].get("por_evento", false)):
			continue
		var onde := str(TABELA[id].get("ilha", ""))
		if not onde.is_empty() and str(prog.get("ilha")) != onde:
			continue                          # missão de outra ilha: não aparece aqui
		if atual_do_npc(str(TABELA[id]["npc"]), prog) == id:      # só a da vez: é a que a janela do NPC mostra
			saida.append(id)
	return saida
