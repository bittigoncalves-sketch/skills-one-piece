class_name NpcDaIlha
extends StaticBody3D
# ============================================================================
#  NPC DA ILHA — os personagens com loja do Modo História (03/10/2026).
#
#  Decisão do dono (pescador, 03/10): "personagem do elenco (Base)" com outra cor,
#  E para conversar. O domador e o vendedor de frutas seguem a mesma regra. O corpo é
#  o MESMO `PlayerRig` do jogador e do boneco de duelo (mesmo modelo, mesmo animador,
#  parado em idle), pintado com as cores da FICHA — as mesmas cores pintam o .glb da
#  loja do editor (`tools/importar_npcs_na_loja.gd`): fonte única em `tingir`.
#
#  NPC novo = uma ficha em `FICHAS` (nome, cores, item na mão, loja) + a classe da loja
#  dele (`LojaDeNpc`). Quem acha o NPC mais perto e abre a loja é o `NpcsDaIlha`.
# ============================================================================

## Comportamento no catálogo → ficha. `item` = o que segura na mão direita ("" = nada).
const FICHAS := {
 "npc_comida": {"nome": "Chef", "remaster": "pi_loja_padeiro_ref", "capa": Color(0.85, 0.65, 0.28), "calca": Color(0.22, 0.16, 0.12), "item": "", "loja": "res://src/historia/npcs/loja_de_comida.gd"},
 "npc_ferreiro": {"nome": "Ferreiro", "remaster": "pi_loja_ferreiro_ref", "capa": Color(0.3, 0.22, 0.18), "calca": Color(0.15, 0.17, 0.2), "item": "", "loja": "res://src/historia/npcs/loja_do_ferreiro.gd"},
	"npc_pescador": {
		"nome": "Pescador", "remaster": "pi_loja_pescador_ref",
		"capa": Color(0.95, 0.74, 0.18), "calca": Color(0.13, 0.22, 0.36),
		"item": "vara", "loja": "res://src/historia/npcs/loja_do_pescador.gd",
	},
	"npc_domador": {
		"nome": "Domador",
		"capa": Color(0.38, 0.52, 0.22), "calca": Color(0.42, 0.27, 0.14),
		"item": "", "loja": "res://src/historia/npcs/loja_do_domador.gd",
	},
	# Armeiro (26/11/2026): feira da vila da Ilha Inicial; vende mosquete, pólvora e balas (`loja_do_armeiro.gd`, itens em `itens_de_polvora.gd`). Referência do Codex: `art_src/references/polvora_codex/armeiro.png`.
	"npc_armeiro": {
		"nome": "Armeiro", "remaster": "pi_loja_armas_ref",
		"capa": Color(0.27, 0.3, 0.42), "calca": Color(0.36, 0.24, 0.16),
		"item": "", "loja": "res://src/historia/npcs/loja_do_armeiro.gd",
	},
	# Mestre ferreiro (16/12/2026, pedido do dono): vila da Ilha Inicial; vende picareta, machado, martelo e espada de FERRO (`loja_do_mestre_ferreiro.gd`).
	"npc_mestre_ferreiro": {
		"nome": "Mestre ferreiro", "remaster": "pi_loja_ferreiro_ref",
		"capa": Color(0.2, 0.2, 0.24), "calca": Color(0.3, 0.2, 0.14),
		"item": "", "loja": "res://src/historia/npcs/loja_do_mestre_ferreiro.gd",
	},
	# Vendedor de cartas (04/12/2026, pedido do dono): feira da Vila Inicial, ao lado do armeiro; vende as cartas de captura (`loja_de_cartas.gd`).
	"npc_vendedor_cartas": {
		"nome": "Vendedor de bolas", "remaster": "pi_loja_comerciante_ref",
		"capa": Color(0.55, 0.11, 0.09), "calca": Color(0.2, 0.16, 0.14),
		"item": "", "loja": "res://src/historia/npcs/loja_de_cartas.gd",
	},
	# Recrutador de companheiros (05/12/2026, jogadores de teste): vila da Ilha dos Macacos; vende piratas e marinheiros básicos (`loja_do_recrutador.gd`).
	"npc_recrutador": {
		"nome": "Recrutador",
		"capa": Color(0.18, 0.3, 0.5), "calca": Color(0.24, 0.2, 0.16),
		"item": "", "loja": "res://src/historia/npcs/loja_do_recrutador.gd",
	},
	"npc_vendedor_frutas": {
		"nome": "Vendedora de frutas", "remaster": "pi_loja_alimentos_ref",
		"capa": Color(0.56, 0.24, 0.62), "calca": Color(0.2, 0.18, 0.26),
		"item": "", "loja": "res://src/historia/npcs/loja_de_frutas.gd",
	},
	# Dio (23/12/2026, pedido do dono): vende a flecha do Stand em todo cais; modelo por `art_src/dio_brando/gerar_dio.py`.
	"npc_dio": {
		"nome": "Dio Brando", "remaster": "pi_dio_ref",
		"capa": Color(0.94, 0.69, 0.11), "calca": Color(0.94, 0.69, 0.11),
		"item": "", "loja": "res://src/historia/npcs/loja_do_dio.gd",
	},
	# Corrida de caranguejos (06/10/2026): inscreve na corrida; bandeira quadriculada ao lado.
	"npc_corrida": {
		"nome": "Organizador da corrida",
		"capa": Color(0.84, 0.2, 0.17), "calca": Color(0.93, 0.91, 0.86),
		"item": "bandeira", "loja": "res://src/historia/npcs/loja_da_corrida.gd",
	},
	# Vendedor de barcos (10/10/2026): 1 moeda cada; o barco atraca no cais ao lado.
	# Um remo fincado ao lado (como a bandeira do organizador da corrida).
	"npc_vendedor_barcos": {
		"nome": "Vendedor de barcos", "remaster": "pi_loja_navios_ref",
		"capa": Color(0.1, 0.52, 0.58), "calca": Color(0.12, 0.16, 0.3),
		"item": "remo", "loja": "res://src/historia/npcs/loja_de_barcos.gd",
	},
	# Barba Negra (15/10/2026): o MESMO personagem da arena (`rig`; o rig já o faz 1,5× maior — `escala` só ergue colisor e rótulo para os 2,25 m dele). Mais alto que os
	# demais. Retira a fruta e vende pulo no ar e dash no ar. As cores são só do
	# boneco-placeholder da loja do editor; no jogo vale o modelo de verdade.
	"npc_barba_negra": {
		"nome": "Barba Negra", "rig": "blackbeard", "escala": 1.25, "missao": "resgate_do_bau",
		"capa": Color(0.12, 0.1, 0.12), "calca": Color(0.2, 0.12, 0.1),
		"item": "", "loja": "res://src/historia/npcs/loja_do_barba_negra.gd",
	},
	# Dawn Island (03/12/2026): a Makino, atrás do balcão do Partys Bar — vende bebidas (`loja_do_bar.gd`) e dá a missão do Higuma.
	# O Higuma não fica no mapa: `MissaoDoHiguma` o cria na cena do duelo (sem loja, sem missão).
	"npc_makino": {
		"nome": "Makino", "missao": "o_bandido_higuma",
		"capa": Color(0.92, 0.55, 0.22), "calca": Color(0.86, 0.8, 0.66),
		"item": "", "loja": "res://src/historia/dawn/loja_do_bar.gd",
	},
	"npc_higuma": {"nome": "Higuma, o bandido da montanha", "capa": Color(0.42, 0.12, 0.1), "calca": Color(0.18, 0.15, 0.13), "item": ""},
	# Dawn — bloco 1 (04/12/2026, docs/DAWN_O_QUE_FALTA.md). O prefeito (cap. 1) e o bando da Curly Dadan (cap. 582) no esconderijo do Colubo.
	# `falas`: E perto de um NPC SEM loja = uma fala sorteada no balão (`NpcsDaIlha.interagir`). Dogra e Magra ganharam missões no bloco 2/3;
	# as falas ficam para quando a cadeia deles acabar (GATILHO: se o dono quiser as falas de volta depois das missões, sortear no `concluida`).
	"npc_woop_slap": {
		"nome": "Prefeito Woop Slap", "missao": "recado_do_prefeito",
		"capa": Color(0.26, 0.36, 0.24), "calca": Color(0.3, 0.26, 0.2),
		"item": "", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	# O vice-almirante Garp, avô do Luffy (cap. 582): de visita à Foosha, na praça (bloco 3, 04/12/2026).
	"npc_garp": {
		"nome": "Monkey D. Garp", "missao": "o_treino_do_garp",
		"capa": Color(0.9, 0.9, 0.92), "calca": Color(0.18, 0.2, 0.32),
		"item": "", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	"npc_dadan": {
		"nome": "Curly Dadan", "missao": "trabalho_da_dadan", "remaster": "pi_dadan_ref",
		"capa": Color(0.82, 0.78, 0.7), "calca": Color(0.3, 0.32, 0.4),
		"item": "", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	# Shells Town (04/12/2026): o arco do Capitão Morgan (`ArcoDoMorgan`).
	"npc_coby": {"nome": "Coby", "remaster": "pi_koby_ref", "missao": "o_cacador_preso", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.95, 0.95, 0.96), "calca": Color(0.2, 0.3, 0.55), "item": "",
		"falas": ["Eu quero ser marinheiro! Um marinheiro de verdade, que protege as pessoas.", "A-a Alvida nunca mais vai me fazer limpar o navio dela!",
			"Dizem que o Capitão Morgan manda prender quem não aplaude a estátua dele..."]},
	"npc_rika": {"nome": "Rika", "missao": "os_bolinhos_da_rika", "remaster": "pi_rika_ref", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.93, 0.55, 0.68), "calca": Color(0.93, 0.55, 0.68), "item": "",     # vestido rosa (calça da mesma cor)
		"falas": ["O moço da cruz não é mau! Ele me salvou do cachorro do Helmeppo!", "Minha mãe faz o melhor arroz da cidade!",
			"Quando eu crescer, quero ter uma espada também!"]},
	"npc_mae_da_rika": {"nome": "Mãe da Rika", "missao": "as_espadas_do_zoro", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.62, 0.17, 0.17), "calca": Color(0.55, 0.15, 0.15), "item": "",       # vestido vermelho (folha do Codex); o avental é acessório
		"falas": ["Fale baixo: os marinheiros do Morgan estão sempre de olho no restaurante.", "A Rika vive pulando aquele muro... ainda me mata do coração.",
			"Antes do Morgan, Shells Town era uma cidade alegre."]},
	# Orange Town (10/12/2026): o arco do Buggy (`ArcoDoBuggy`).
	"npc_nami_ot": {"nome": "Nami", "remaster": "pi_nami_ref", "missao": "a_ladra_do_mapa", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.2, 0.42, 0.75), "calca": Color(0.2, 0.2, 0.28), "item": "",
		"falas": ["Eu só roubo de piratas. Não confunda as coisas.", "O mapa da Grand Line está naquela tenda, eu tenho certeza.",
			"Um dia vou desenhar o mapa do mundo inteiro."]},
	"npc_boodle": {"nome": "Prefeito Boodle", "missao": "a_loja_do_chouchou", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.45, 0.3, 0.22), "calca": Color(0.55, 0.47, 0.33), "item": "",
		"falas": ["Quarenta anos para construir esta cidade... e um palhaço quer destruí-la numa tarde!", "O velho dono da loja de ração se foi. O Chouchou não aceita.",
			"Eu sou o prefeito! Se alguém vai defender Orange Town, sou eu!"]},
	"npc_usopp": {"nome": "Usopp", "remaster": "pi_usopp_ref", "missao": "o_mentiroso", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.45, 0.24, 0.15), "calca": Color(0.45, 0.24, 0.15), "item": "",
		"falas": ["Eu tenho oito mil seguidores. Eles estão... de folga.", "Um dia vou ser um bravo guerreiro do mar, como o meu pai!", "OS PIRATAS CHEGARAM! ...testando."]},
	"npc_kaya": {"nome": "Kaya", "missao": "o_capitao_kuro", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.85, 0.86, 0.95), "calca": Color(0.85, 0.86, 0.95), "item": "",
		"falas": ["Estou me sentindo melhor hoje.", "As mentiras dele são as mais divertidas do mundo.", "Quero estudar para ser médica."]},
	# O trio do Usopp (18/12/2026, corpos do Codex): sem mapa próprio, o `ArcoDoKuro` os põe ao lado do Usopp.
	"npc_ninjin": {"nome": "Ninjin", "capa": Color(0.9, 0.85, 0.75), "calca": Color(0.45, 0.3, 0.2), "item": "",
		"falas": ["Capitão Usopp! Piratas à vista!", "Os Piratas do Usopp nunca fogem. Quase nunca."]},
	"npc_piiman": {"nome": "Piiman", "capa": Color(0.3, 0.55, 0.25), "calca": Color(0.6, 0.42, 0.2), "item": "",
		"falas": ["Eu sou o segundo em comando!", "Quando eu crescer, vou ter um navio de verdade."]},
	"npc_tamanegi": {"nome": "Tamanegi", "capa": Color(0.95, 0.7, 0.2), "calca": Color(0.45, 0.3, 0.2), "item": "",
		"falas": ["Vai chover piratas! Eu li no vento.", "O capitão disse que tem oito mil homens."]},
	"npc_merry": {"nome": "Merry", "missao": "os_gatos_de_guarda", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.12, 0.1, 0.18), "calca": Color(0.1, 0.09, 0.14), "item": "",
		"falas": ["A senhorita precisa descansar.", "Eu desenho navios nas horas vagas.", "O mordomo é um homem muito... dedicado."]},
	"npc_nojiko": {"nome": "Nojiko", "missao": "a_vila_cocoyasi", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.55, 0.75, 0.9), "calca": Color(0.8, 0.7, 0.45), "item": "",
		"falas": ["As tangerinas da mãe continuam dando fruto.", "Minha irmã é teimosa feito a Bell-mère."]},
	"npc_genzo": {"nome": "Genzo", "missao": "os_oficiais_de_arlong", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.35, 0.4, 0.55), "calca": Color(0.2, 0.2, 0.25), "item": "",
		"falas": ["O cata-vento no quepe? Era para um bebê parar de chorar.", "Enquanto eu viver, esta vila não se ajoelha."]},
	"npc_nami_arlong": {"nome": "Nami", "remaster": "pi_nami_ref", "missao": "o_pedido_da_nami", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.2, 0.42, 0.75), "calca": Color(0.2, 0.2, 0.28), "item": "",
		"falas": ["Cem milhões. Falta pouco.", "Não confio em piratas."]},
	"npc_ipponmatsu": {"nome": "Ipponmatsu", "missao": "as_novas_espadas", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.45, 0.32, 0.2), "calca": Color(0.2, 0.18, 0.16), "item": "",
		"falas": ["Espada boa não se vende para qualquer um.", "Em Loguetown tudo começa e tudo termina."]},
	"npc_crocus": {"nome": "Crocus", "missao": "o_guardiao_do_farol", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.9, 0.55, 0.25), "calca": Color(0.3, 0.45, 0.35), "item": "",
		"falas": ["Sou médico. E faroleiro.", "Essa montanha só se desce uma vez."]},
	"npc_igaram": {"nome": "Mr. 8", "missao": "as_boas_vindas", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.25, 0.4, 0.25), "calca": Color(0.2, 0.18, 0.16), "item": "",
		"falas": ["Ma, ma, maaa!", "Whiskey Peak recebe bem os piratas."]},
	"npc_cricket": {"nome": "Montblanc Cricket", "missao": "a_cidade_de_mock", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.45, 0.4, 0.3), "calca": Color(0.2, 0.2, 0.18), "item": "",
		"falas": ["Sonhar não é crime.", "O ouro de Noland existe."]},
	"npc_vivi": {"nome": "Vivi", "missao": "os_agentes_da_ordem", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.9, 0.85, 0.75), "calca": Color(0.55, 0.3, 0.5), "item": "",
		"falas": ["Alabasta precisa de mim.", "Não posso confiar em qualquer um."]},
	"npc_zeff": {"nome": "Zeff", "missao": "a_defesa_do_baratie", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.9, 0.9, 0.88), "calca": Color(0.2, 0.22, 0.3), "item": "",
		"falas": ["Desperdiçar comida no meu navio é pedir um chute.", "Já fui pirata. Cozinhar é mais difícil.", "Esse moleque ainda acha que me deve alguma coisa."]},
	"npc_sanji_baratie": {"nome": "Sanji", "remaster": "pi_sanji_ref", "missao": "um_prato_de_comida", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.06, 0.06, 0.08), "calca": Color(0.06, 0.06, 0.08), "item": "",
		"falas": ["Já ouviu falar do All Blue?", "Minhas mãos são para cozinhar. Chuto com as pernas.", "Se a dama pedir, o prato sai em um minuto."]},
	"npc_dogra": {"nome": "Dogra", "missao": "o_tesouro_dos_irmaos", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.45, 0.4, 0.3), "calca": Color(0.22, 0.2, 0.18), "item": "",
		"falas": ["A chefe parece brava, mas tem um coração mole... não conte que eu disse isso!", "Cuidado com os ursos do Colubo. E com a chefe.",
			"Dizem que no Gray Terminal tem de tudo. Até tesouro."]},
	"npc_magra": {"nome": "Magra", "missao": "os_copos_de_sake", "loja": "res://src/historia/missoes/loja_de_missao.gd",
		"capa": Color(0.55, 0.3, 0.22), "calca": Color(0.2, 0.2, 0.24), "item": "",
		"falas": ["O jantar só sai quando alguém trouxer carne.", "A chefe disse que não é babá de ninguém. Disse isso três vezes hoje.",
			"Lá de cima da casa na árvore dá para ver o mar inteiro."]},
	# Ilha dos Macacos v2 (22/11/2026): moradores que dão as 5 missões (`missoes.gd`). Corpos reaproveitados do manequim, pintados em tons de macaco.
	"npc_macaco_cozinheira": {
		"nome": "Cozinheira da vila", "missao": "cesto_de_bananas",
		"capa": Color(0.7, 0.45, 0.2), "calca": Color(0.4, 0.28, 0.14),
		"item": "", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	"npc_macaco_pescador": {
		"nome": "Pescador do cais", "missao": "pesca_do_cais",
		"capa": Color(0.22, 0.5, 0.62), "calca": Color(0.45, 0.32, 0.18),
		"item": "vara", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	"npc_macaco_vigia": {
		"nome": "Vigia da torre", "missao": "os_saqueadores", "fixo": true,          # de vigia na torre: não vaga (`VagarDoNpc`)
		"capa": Color(0.45, 0.22, 0.16), "calca": Color(0.3, 0.25, 0.2),
		"item": "", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	"npc_macaco_curandeiro": {
		"nome": "Curandeiro", "missao": "os_quatro_totens",
		"capa": Color(0.32, 0.55, 0.3), "calca": Color(0.52, 0.4, 0.22),
		"item": "", "loja": "res://src/historia/missoes/loja_de_missao.gd",
	},
	# Instrutor do campo de treino (20/11/2026): dá a primeira missão e inicia o minigame de treino (`treino_de_soco.gd`). Placeholder de cores até o design do Codex
	# (art_src/references/treino/).
	"npc_treinador": {
		"nome": "Instrutor",
		"capa": Color(0.2, 0.2, 0.42), "calca": Color(0.27, 0.19, 0.17),
		"item": "", "loja": "res://src/historia/npcs/loja_do_treinador.gd", "missao": "treino",
		"vestir": "res://src/historia/treino/visual_do_instrutor.gd",
		"corpo": "masculino", "tom": "medio", "tamanho": 1.13,       # quadrado como um personagem do Minecraft (21/11/2026)
	},
	# Guarda da vila (era o NPC das missões dos bandidos, retiradas em 20/11/2026): fica parado, sem missão.
	# Missão dos bandidos (08/10/2026): "?" amarela acima da cabeça, dá a missão no E.
	"npc_missao_bandidos": {
		"nome": "Guarda da vila", "fixo": true,           # guarda no posto: não vaga (`VagarDoNpc`)
		"capa": Color(0.2, 0.32, 0.56), "calca": Color(0.26, 0.21, 0.15),
		"item": "",
	},
}
## A marca de missão: "!" VERMELHA = tem missão para dar (23/12/2026, pedido do dono); "?" amarela = pronta, venha receber; "?" cinza = aceita, em
## andamento; some depois de entregue.
const COR_MISSAO_DISPONIVEL := Color(1.0, 0.13, 0.1)
const COR_MISSAO := Color(1.0, 0.84, 0.12)
const COR_MISSAO_EM_ANDAMENTO := Color(0.62, 0.62, 0.62)
const COR_PELE := Color(0.86, 0.68, 0.52)
## Pedaços do manequim por nome da malha (substring). O que não casa vira capa.
const PARTES_CALCA := ["Thigh", "Shin", "Knee", "Ankle", "Foot", "Toe", "Heel", "Pelvis"]
const PARTES_PELE := ["Head", "Neck", "Palm", "Index", "Middle", "Ring", "Little", "Thumb", "Wrist"]
const RAIO := 0.45
const ALTURA := 1.8
## O `PlayerRig` assenta os pés a meia altura do colisor do jogador ABAIXO da origem
## do dono (no Player e no boneco, a origem é o centro do corpo). A origem do NPC é o
## chão; o corpo fica num nó a esta altura (`Player.COLISOR_BASE.y / 2`).
const CENTRO_DO_CORPO := 0.8
const PES_DO_CORPO := 0.83         # distância do centro do corpo à sola (medida: pés em y −0,03 com o centro em 0,8)
const FALA_DURA := 4.0

## Comportamento do catálogo (chave de `FICHAS`). Antes do `add_child`.
var tipo := "npc_pescador"
var biblioteca: BibliotecaDeModelos
## Cópia de loja posta no cais de cada ilha (16/12/2026, `NpcsDoCais`): só atende a loja. A missão da ficha (baú do Barba Negra, Alvida do vendedor) continua só no NPC original —
## sem "?" na cabeça e sem a conversa de missão. Antes do `add_child`.
var sem_missao := false
## Até quantos metros `assentar_no_chao` corrige os pés. O padrão serve a quem foi posto no chão medido; a cópia do cais nasce numa altura ESTIMADA do píer e usa uma faixa maior.
var tolerancia_do_chao := TOLERANCIA_DO_CHAO

var _rig: PlayerRig
var _corpo: Node3D
## Corpo do REMASTER (ficha `remaster`, 16/12/2026: Dadan e Rika do Codex): o modelo animado por clipes no lugar do boneco de caixas; `_rig` fica nulo.
var _anim_remaster: AnimationPlayer
var _vara: VaraDePescaVisual = null
var _fala: Label3D
var _fala_ate := 0.0
var _relogio := 0.0
## CORRIDA (21/11/2026, desafio do Buggy): o morador vai até `destino` em linha reta, colado ao chão, correndo (o animador recebe a velocidade) e ao chegar olha para `_olhar_para`.
## GATILHO: se o teste achar morador preso em parede, trocar a linha reta por `NavigationAgent3D`.
const VELOCIDADE_DA_CORRIDA := 7.0          # corrida de verdade (o jogador anda ~5): 150 m em ~21 s
var _destino := Vector3.INF
## O LAR (05/12/2026, pedido do dono: terminado o desafio do Buggy, os moradores voltam aos seus lugares): onde o morador estava e para
## onde olhava antes da 1ª ordem de correr/posicionar. `voltar_para_casa` corre até lá e esquece o lar (a próxima ordem guarda de novo).
var _lar := Vector3.INF
var _giro_do_lar := 0.0
var _voltando := false
var piso_minimo := -INF           # a corrida nunca afunda abaixo disto (o píer não tem colisão: o chão sob ele é o fundo do mar)
var _olhar_para := Vector3.INF
var _correndo := false
var _visual_animado = null      # o script de visual com `pose_animada` (instrutor); null = pose fixa
var _loja: LojaDeNpc = null
var _marca: Label3D = null      # a "?" de missão (só NPC com `missao` na ficha)
var _vagar: VagarDoNpc = null   # o morador anda por perto do lar quando ninguém o chama (09/12/2026; `vagar_do_npc.gd`)


static func ficha(t: String) -> Dictionary:
	return FICHAS.get(t, {})


## Pinta o manequim Base com as cores da ficha. Vale para o rig do jogo e para a cena
## exportada para a loja (nos dois as malhas do corpo se chamam `Geo_*`).
static func tingir(raiz: Node, f: Dictionary) -> void:
	# Só o corpo (`Geo_*`): o rig também pendura as armas escondidas (pistolas, Buki).
	if raiz is MeshInstance3D and String(raiz.name).begins_with("Geo_"):
		var mi := raiz as MeshInstance3D
		var cor: Color = f.get("capa", Color.WHITE)
		for parte in PARTES_CALCA:
			if parte in String(mi.name):
				cor = f.get("calca", cor)
		for parte in PARTES_PELE:
			if parte in String(mi.name):
				cor = COR_PELE
		if mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var original := mi.get_active_material(s)
				var mat: StandardMaterial3D = original.duplicate() if original is StandardMaterial3D else StandardMaterial3D.new()
				# As juntas do manequim são um tom mais escuras: mantém a proporção.
				var escuro: float = (original as StandardMaterial3D).albedo_color.v / 0.735 if original is StandardMaterial3D else 1.0
				mat.albedo_color = Color(cor.r * escuro, cor.g * escuro, cor.b * escuro)
				mi.set_surface_override_material(s, mat)
	for filho in raiz.get_children():
		tingir(filho, f)


## 26/11/2026 (bug do dono: "os inimigos/NPCs ainda estão menores que o jogador"): no Modo História o JOGADOR é escalado para `EscalaDoJogador.ALTURA_NO_MODO_HISTORIA` (2,05 m; ×1,367 sobre o corpo de 1,5 m),
## mas o corpo do NPC ficava no 1,5 m antigo. Agora ele cresce na mesma escala (os de `rig` próprio, como o Barba Negra, seguem com a ficha dele).
var _k_modo := 1.0
var _barraca: Node3D = null
var _altura := ALTURA               # m: altura do corpo (colisor; com `tamanho`, o corpo escalado) — enquadra a câmera da conversa
var _assentado := false             # já conferiu o chão (uma vez, ao chegar perto da câmera: o relevo em seções nasce depois do NPC)
## A barraca de cada vendedor (18/12/2026, modelos do Codex): filha do NPC, vai com ele a qualquer ilha. O armeiro usa a `vila_banca_armeiro` do mapa.
## Sem colisão de propósito: a conversa teleporta o jogador para a frente do vendedor e o balcão poderia prendê-lo.
const BARRACAS := {"npc_comida": "barraca_padeiro", "npc_ferreiro": "barraca_ferreiro", "npc_mestre_ferreiro": "barraca_ferreiro",
	"npc_pescador": "barraca_pescador", "npc_vendedor_frutas": "barraca_alimentos", "npc_vendedor_barcos": "barraca_navios",
	"npc_vendedor_cartas": "barraca_comerciante"}
const ESCALA_DA_BARRACA := 1.1       # os modelos estão em metros para gente de 1,79 m; o NPC aqui tem ~2,05
const BARRACA_A_FRENTE := 0.12       # o NPC fica atrás do balcão (a frente do NPC é −Z; a do modelo, +Z)
const TOLERANCIA_DO_CHAO := 0.6     # m: só corrige até isto — píer sem colisão não pode mandar o NPC para o fundo do mar


## Facho amarelo que sobe do chef: "aqui se compra comida", visível de longe (18/12/2026).
func _facho_de_comida() -> void:
	var facho := MeshInstance3D.new()
	facho.name = "FachoDeComida"
	var tubo := CylinderMesh.new()
	tubo.top_radius = 0.18
	tubo.bottom_radius = 0.32
	tubo.height = 40.0
	tubo.radial_segments = 10
	tubo.cap_top = false
	tubo.cap_bottom = false
	facho.mesh = tubo
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(1.0, 0.85, 0.15, 0.32)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.8, 0.1)
	facho.material_override = m
	facho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	facho.position.y = 2.6 + tubo.height * 0.5      # começa acima da cabeça, para não tapar a conversa
	add_child(facho)


func _ready() -> void:
	add_to_group("npc")
	if tipo == "npc_comida":
		_facho_de_comida()
	var f := ficha(tipo)
	var remaster := str(f.get("remaster", VariantesDeHumanoide.SUBSTITUTOS.get(tipo, "")))
	if remaster != "" and not ResourceLoader.exists("res://mapas/modelos/%s.glb" % remaster):
		remaster = ""                                   # outra máquina, sem o .glb: volta ao boneco de caixas
	_k_modo = 1.0 if f.has("rig") or remaster != "" else EscalaDoJogador.escala()
	var col := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = RAIO
	var altura := ALTURA * _k_modo * float(f.get("escala", 1.0))
	if remaster != "":
		altura = PersonagemMinePiece.altura_natural_do_modelo(remaster) * VariantesDeHumanoide.escala_do_remaster()
	_altura = altura * (float(f["tamanho"]) if f.has("tamanho") else 1.0)
	forma.height = altura
	col.shape = forma
	col.position = Vector3.UP * altura * 0.5
	add_child(col)
	_corpo = Node3D.new()
	_corpo.name = "Corpo"
	_corpo.position = Vector3.UP * CENTRO_DO_CORPO * _k_modo
	_corpo.scale = Vector3.ONE * _k_modo
	add_child(_corpo)
	# Corpo em CAIXAS do Minecraft (o mesmo do jogador); o `PlayerRig` o lê da meta do dono. Ficha com `corpo` (instrutor) usa o dela; os moradores vêm do `VisualDeMorador`.
	var morador := remaster == "" and not f.has("rig") and not f.has("corpo") and VisualDeMorador.tem(tipo)
	if f.has("corpo") or morador:
		_corpo.set_meta("corpo_historia", str(f["corpo"]) if f.has("corpo") else VisualDeMorador.corpo(tipo))
		_corpo.set_meta("tom_de_pele", str(f["tom"]) if f.has("tom") else VisualDeMorador.tom(tipo))
		if morador:
			_corpo.set_meta("aparencia_historia", VisualDeMorador.aparencia(tipo))
	var barraca := ItensDoRemaster.cena(str(BARRACAS.get(tipo, ""))) if BARRACAS.has(tipo) else null
	if barraca != null:
		var b := barraca.instantiate() as Node3D
		b.name = "Barraca"
		add_child(b)
		b.top_level = true           # fica no lugar quando o vendedor vira para o jogador
		b.global_transform = global_transform * Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * ESCALA_DA_BARRACA),
			Vector3(0.0, 0.0, -BARRACA_A_FRENTE))
		_barraca = b
	if remaster != "":
		_montar_remaster(remaster)
	else:
		_rig = PlayerRig.new()
		_rig.name = "Rig"
		_corpo.add_child(_rig)
		_rig.montar_em(_corpo)
		_rig.montar(str(f.get("rig", "base")))
		_rig.dessincronizar()
		_relogio = randf() * 20.0       # gestos próprios (`pose_animada`) fora de uníssono
	if remaster == "":
		if morador:
			VisualDeMorador.vestir(_rig.modelo(), f, VisualDeMorador.aparencia(tipo))
		elif _rig.modelo() != null and not f.has("rig"):
			tingir(_rig.modelo(), f)       # personagem do elenco com modelo próprio não se pinta
	if f.has("vestir") and _rig != null:
		var visual = load(str(f["vestir"]))
		visual.vestir(_rig.modelo())      # roupa/acessórios próprios do NPC (o instrutor: `visual_do_instrutor.gd`)
		if visual.has_method("pose"):
			_corpo.set_meta("pose_de_skill", visual.pose())      # pose fixa do NPC (o instrutor aponta para o boneco)
		if visual.has_method("pose_animada"):
			_visual_animado = visual          # o instrutor se mexe: `pose_animada(t, falando)` a cada quadro (21/11/2026)
	if f.has("tamanho"):
		# Mais alto que o jogador (1,5 m de corpo): escala o corpo em volta dos PÉS (o modelo mede ~0,83 m do centro do corpo até a sola) — colisor e rótulos seguem `escala`.
		var k := float(f["tamanho"]) * _k_modo
		_corpo.scale = Vector3.ONE * k
		_corpo.position = Vector3.UP * (PES_DO_CORPO * k)
	_apoiar_os_pes()
	if str(f.get("item", "")) == "vara":
		_vara = VaraDePescaVisual.new()
		_vara.name = "Vara"
		_vara.biblioteca = biblioteca
		add_child(_vara)
		# Braço da vara na pose da pesca do jogador (o animador lê a meta do dono).
		_corpo.set_meta("pesca_pose", "segura")
	if str(f.get("item", "")) == "bandeira":
		add_child(_bandeira())
	if str(f.get("item", "")) == "remo":
		add_child(_remo())
	var rotulo := Label3D.new()
	rotulo.name = "Nome"
	rotulo.text = nome()
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font_size = 40
	rotulo.pixel_size = 0.0035
	rotulo.outline_size = 10
	rotulo.modulate = EstiloDaHistoria.DOURADO
	rotulo.position = Vector3.UP * (altura + 0.35)
	add_child(rotulo)
	_fala = Label3D.new()
	_fala.name = "Fala"
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.font_size = 34
	_fala.pixel_size = 0.0035
	_fala.outline_size = 10
	_fala.width = 520
	_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fala.position = Vector3.UP * (altura + 0.8)
	_fala.visible = false
	add_child(_fala)
	if f.has("missao") and not sem_missao:
		_marca = Label3D.new()
		_marca.name = "MarcaDeMissao"
		_marca.text = "!"
		_marca.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_marca.font_size = 150
		_marca.pixel_size = 0.0042
		_marca.outline_size = 22
		_marca.outline_modulate = Color(0.25, 0.16, 0.0)
		_marca.modulate = COR_MISSAO_DISPONIVEL
		_marca.position = Vector3.UP * (ALTURA * _k_modo + 0.85)
		add_child(_marca)
		_fala.position = Vector3.UP * (ALTURA * _k_modo + 1.45)       # a fala acima da "?"


## Bandeira quadriculada de chegada num mastro fincado ao lado (o organizador da corrida).
static func _bandeira() -> Node3D:
	var b := Node3D.new()
	b.name = "Bandeira"
	b.position = Vector3(0.75, 0, 0.15)
	var mastro := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 0.03
	cil.bottom_radius = 0.04
	cil.height = 2.6
	mastro.mesh = cil
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.75, 0.76, 0.8)
	metal.metallic = 0.7
	metal.roughness = 0.35
	mastro.material_override = metal
	mastro.position.y = 1.3
	b.add_child(mastro)
	var quadro := BoxMesh.new()
	quadro.size = Vector3(0.2, 0.2, 0.02)
	var preto := StandardMaterial3D.new()
	preto.albedo_color = Color(0.07, 0.07, 0.07)
	var branco := StandardMaterial3D.new()
	branco.albedo_color = Color(0.95, 0.95, 0.95)
	for i in 5:
		for j in 3:
			var q := MeshInstance3D.new()
			q.mesh = quadro
			q.material_override = preto if (i + j) % 2 == 0 else branco
			q.position = Vector3(0.14 + i * 0.2, 2.42 - j * 0.2, 0)
			b.add_child(q)
	return b


## Remo de madeira fincado ao lado, inclinado (o vendedor de barcos).
static func _remo() -> Node3D:
	var r := Node3D.new()
	r.name = "Remo"
	r.position = Vector3(0.7, 0, 0.2)
	r.rotation = Vector3(deg_to_rad(-6.0), deg_to_rad(20.0), deg_to_rad(-9.0))
	var madeira := StandardMaterial3D.new()
	madeira.albedo_color = Color(0.55, 0.36, 0.2)
	madeira.roughness = 0.8
	var cabo := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 0.03
	cil.bottom_radius = 0.035
	cil.height = 1.7
	cabo.mesh = cil
	cabo.material_override = madeira
	cabo.position.y = 1.35
	r.add_child(cabo)
	var pa := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.2, 0.62, 0.035)
	pa.mesh = caixa
	pa.material_override = madeira
	pa.position.y = 0.31
	r.add_child(pa)
	var punho := MeshInstance3D.new()
	var anel := CylinderMesh.new()
	anel.top_radius = 0.045
	anel.bottom_radius = 0.045
	anel.height = 0.16
	punho.mesh = anel
	var escuro := StandardMaterial3D.new()
	escuro.albedo_color = Color(0.2, 0.13, 0.08)
	punho.material_override = escuro
	punho.position.y = 2.12
	r.add_child(punho)
	return r


## O corpo do remaster no `_corpo`: origem nos PÉS (o `_corpo` fica no chão, sem o desvio do centro do boneco), na altura do jogador, parado no `idle`.
func _montar_remaster(id: String) -> void:
	_corpo.position = Vector3.ZERO
	_corpo.scale = Vector3.ONE * VariantesDeHumanoide.escala_do_remaster()
	var cena := load("res://mapas/modelos/%s.glb" % id) as PackedScene
	var modelo := cena.instantiate() as Node3D
	modelo.name = "Modelo"
	_corpo.add_child(modelo)
	_anim_remaster = modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim_remaster != null:
		for nome in ["idle", "walk", "sprint"]:            # o importador tira o "_loop" do nome (idle_loop → idle) e já liga o laço
			if _anim_remaster.has_animation(nome):
				_anim_remaster.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
		_anim_remaster.play("idle")
		VidaDoNpc.instalar(self, modelo)


## Parado ou andando (vagar, corrida): o clipe acompanha a velocidade.
func _animar_remaster(vel: Vector3) -> void:
	var clipe := "walk" if vel.length() > 0.1 else "idle"
	if vel.length() > (3.4 if _anim_remaster.current_animation == "sprint" else 4.0) and _anim_remaster.has_animation("sprint"):
		clipe = "sprint"
	if _anim_remaster.has_animation(clipe) and _anim_remaster.current_animation != clipe:
		_anim_remaster.play(clipe, 0.2)


## Sola do modelo na origem do NPC (04/12/2026: o Barba Negra, rig próprio 1,5×, nascia com os pés 49 cm DENTRO do chão — medido em
## `test_conversa_com_npc`). Mede o ponto mais baixo visível do corpo e sobe/desce o `_corpo`; desvios até DESVIO_ACEITO ficam (os moradores
## afundam 3 cm de propósito, ver PES_DO_CORPO).
const DESVIO_ACEITO := 0.05

func _apoiar_os_pes() -> void:
	var sola := NpcDaIlha.mais_baixo(_corpo, global_transform.affine_inverse())
	if sola != INF and absf(sola) > DESVIO_ACEITO:
		_corpo.position.y -= sola


## Ponto mais baixo (y) das malhas VISÍVEIS sob `raiz`, no espaço dado por `para_local` (o rig pendura armas escondidas nas mãos).
## 04/12/2026 (print do dono: NPCs flutuando 1–3,5 m): o rig tem uma malha VAZIA (AABB zero) sob um `Node` simples — sem herdar a
## posição do corpo, ela fica na origem do mundo e passava por "sola". Malha sem volume não conta, e só se desce por filhos `Node3D`.
static func mais_baixo(raiz: Node, para_local: Transform3D) -> float:
	var y := INF
	if raiz is MeshInstance3D and (raiz as MeshInstance3D).is_visible_in_tree() and (raiz as MeshInstance3D).mesh != null:
		var mi := raiz as MeshInstance3D
		var caixa := mi.get_aabb()
		if caixa.size.length_squared() > 1e-8:
			y = (para_local * mi.global_transform * caixa).position.y
	for filho in raiz.get_children():
		if filho is Node3D:
			y = minf(y, mais_baixo(filho, para_local))
	return y


## Altura do corpo (m) acima dos pés — a câmera da conversa (`ConversaComNpc.plano`) mira a cabeça.
func altura_da_cabeca() -> float:
	return _altura


## Põe os pés no chão sob o NPC (raio do peito para baixo, sem o próprio corpo). Corrige até TOLERANCIA_DO_CHAO para cima ou para baixo;
## sem chão nessa faixa (píer sem colisão, relevo ainda não carregado), não mexe. Devolve a correção aplicada (m).
func assentar_no_chao() -> float:
	if not is_inside_tree() or _correndo:
		return 0.0
	var p := global_position
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.0, p + Vector3.DOWN * tolerancia_do_chao)
	var excluir: Array[RID] = [get_rid()]
	for no in get_tree().get_nodes_in_group("player"):
		if no is CollisionObject3D:
			excluir.append((no as CollisionObject3D).get_rid())      # o jogador ao lado não é chão
	q.exclude = excluir
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty():
		return 0.0
	var y := maxf(float((r["position"] as Vector3).y), piso_minimo)
	var correcao := y - p.y
	if absf(correcao) > tolerancia_do_chao or absf(correcao) < 0.005:
		return 0.0
	global_position.y = y
	if _barraca != null:
		_barraca.global_position.y = y
	_assentado = true
	return correcao


func nome() -> String:
	return str(ficha(tipo).get("nome", tipo))


## A missão que este NPC dá ("" = nenhuma). Com o progresso, a DA VEZ na cadeia dele
## ("" quando todas foram entregues).
func missao(prog: ProgressaoDoPersonagem = null) -> String:
	if sem_missao or not ficha(tipo).has("missao"):
		return ""
	if prog == null:
		return str(ficha(tipo)["missao"])
	return preload("res://src/historia/missoes/missoes.gd").atual_do_npc(tipo, prog)


## A marca conforme o estado da missão: "!" vermelha (disponível), "?" cinza (aceita), "?" amarela (pronta).
func marcar_missao(estado: String) -> void:
	if _marca == null:
		return
	_marca.visible = estado != "entregue"
	_marca.text = "!" if estado == "disponivel" else "?"
	_marca.modulate = COR_MISSAO_DISPONIVEL if estado == "disponivel" else (COR_MISSAO_EM_ANDAMENTO if estado == "aceita" else COR_MISSAO)


## A loja deste NPC (criada na primeira conversa).
func loja() -> LojaDeNpc:
	if _loja == null:
		var caminho := str(ficha(tipo).get("loja", ""))
		if not caminho.is_empty():
			_loja = load(caminho).new()
			if ficha(tipo).has("missao") and not sem_missao:
				_loja.set("missao", str(ficha(tipo)["missao"]))
				_loja.set("npc", tipo)              # cadeia: a missão da vez
	return _loja


## Balão sobre a cabeça por alguns segundos.
func falar(texto: String) -> void:
	_fala.text = texto
	_fala.visible = not texto.is_empty()
	_fala_ate = _relogio + FALA_DURA


func falando() -> bool:
	return _fala.visible


## O animador de idle custava 1,98 ms por quadro com 12 NPCs (165 µs cada, medido 04/11/2026) e é só visual: fora do campo de
## visão da câmera não é calculado. Perto (< RAIO_SEMPRE_ANIMA) sempre anima: corpo parcialmente visível e sombra projetada.
## O idle é periódico: ao voltar à vista continua do mesmo ponto, sem salto. Desligar só nas medições.
static var economia_fora_da_tela := true
const RAIO_SEMPRE_ANIMA := 6.0


func _perto_da_camera() -> bool:
	var cam := get_viewport().get_camera_3d()
	return cam != null and cam.global_position.distance_squared_to(global_position) < RAIO_SEMPRE_ANIMA * RAIO_SEMPRE_ANIMA * 4.0


func _fora_da_vista() -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return false
	var centro := global_position + Vector3.UP * 1.0
	if cam.global_position.distance_squared_to(centro) < RAIO_SEMPRE_ANIMA * RAIO_SEMPRE_ANIMA:
		return false
	var lado := cam.global_basis.x
	for ponto in [centro, centro + lado, centro - lado, centro + Vector3.UP * 0.9, centro - Vector3.UP * 0.9]:
		if cam.is_position_in_frustum(ponto):
			return false
	return true


func _process(delta: float) -> void:
	var t := Cronometro.ini()
	_process_corpo(delta)
	Cronometro.fim(&"NpcDaIlha.process", t)


## Manda o morador correr até `destino` (chão), e ao chegar olhar para `olhar_para`. Nova ordem substitui a anterior.
func correr_para(destino: Vector3, olhar_para := Vector3.INF) -> void:
	_guardar_lar()
	_destino = destino
	_olhar_para = olhar_para
	_correndo = true
	_fala.visible = false


## Põe o morador JÁ no lugar (sem correr): carregou o jogo no meio do desafio.
func posicionar_em(destino: Vector3, olhar_para := Vector3.INF) -> void:
	_guardar_lar()
	_voltando = false
	global_position = destino
	_destino = destino
	_olhar_para = olhar_para
	_correndo = false
	if olhar_para != Vector3.INF:
		_virar_para(olhar_para)


func _guardar_lar() -> void:
	if _lar == Vector3.INF and not _voltando:
		_lar = global_position
		_giro_do_lar = global_rotation.y


## Corre de volta ao lar (onde estava antes de ser chamado). false = não saiu de casa. Ao chegar, vira para onde olhava e volta ao normal.
func voltar_para_casa() -> bool:
	if _lar == Vector3.INF:
		return false
	var lar := _lar
	correr_para(lar, lar + Vector3(-sin(_giro_do_lar), 0.0, -cos(_giro_do_lar)))     # a frente do NPC é −Z
	_voltando = true
	return true


func fora_de_casa() -> bool:
	return _lar != Vector3.INF


func correndo() -> bool:
	return _correndo


func chegou() -> bool:
	return not _correndo and _destino != Vector3.INF


func _passo_da_corrida(delta: float) -> Vector3:
	var daqui := global_position
	var falta := Vector3(_destino.x - daqui.x, 0.0, _destino.z - daqui.z)
	var passo := VELOCIDADE_DA_CORRIDA * delta
	if falta.length() <= passo:
		global_position = Vector3(_destino.x, _destino.y, _destino.z)
		_correndo = false
		if _olhar_para != Vector3.INF:
			_virar_para(_olhar_para)
		if _voltando:                      # em casa: mesmo giro de antes, sem piso do cais, sem destino pendente
			_voltando = false
			global_rotation.y = _giro_do_lar
			_lar = Vector3.INF
			_destino = Vector3.INF
			piso_minimo = -INF
		return Vector3.ZERO
	var dir := falta.normalized()
	var nova := daqui + dir * passo
	nova.y = _chao_em(nova, daqui.y)
	global_position = nova
	_virar_para(nova + dir)
	return dir * VELOCIDADE_DA_CORRIDA


## A ficha deste NPC (o `VagarDoNpc` lê item/vestir/fixo por aqui).
func ficha_propria() -> Dictionary:
	return ficha(tipo)


## Passo do vagar (só depois de assentado no chão: o relevo em seções nasce depois do NPC). ZERO = parado.
func _passo_do_vagar(delta: float) -> Vector3:
	if not VagarDoNpc.ligado or not _assentado or _barraca != null:      # vendedor de barraca não sai do balcão
		return Vector3.ZERO
	if _vagar == null:
		_vagar = VagarDoNpc.new()
	return _vagar.passo(self, delta)


func _virar_para(ponto: Vector3) -> void:
	var v := Vector3(ponto.x - global_position.x, 0.0, ponto.z - global_position.z)
	if v.length() > 0.01:
		global_rotation.y = atan2(-v.x, -v.z)          # a frente do NPC é −Z


## Altura do chão sob `p` (raio de cima para baixo; sem chão, mantém `padrao`). O corpo do próprio NPC não conta (é um corpo estático com raio de vara).
func _chao_em(p: Vector3, padrao: float) -> float:
	var espaco := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 4.0, p + Vector3.DOWN * 6.0)
	q.exclude = [get_rid()]
	var r := espaco.intersect_ray(q)
	return maxf(float((r["position"] as Vector3).y) if not r.is_empty() else padrao, piso_minimo)


func _process_corpo(delta: float) -> void:
	delta *= TempoLocal.fator_de(self)      # vida baixa do jogador: o NPC também passa mais devagar
	_relogio += delta
	if _fala.visible and _relogio >= _fala_ate:
		_fala.visible = false
	if _marca != null:
		_marca.position.y = ALTURA * _k_modo + 0.85 + 0.07 * sin(_relogio * 2.6)    # flutua
	if not _assentado and not _correndo and not bool(get_meta("em_cena", false)) and _perto_da_camera():
		_assentado = true
		assentar_no_chao()
	var vel := _passo_da_corrida(delta) if _correndo else _passo_do_vagar(delta)      # anda MESMO fora da vista (a economia só pula o animador)
	animar_corpo(vel, delta)


func usa_clipes() -> bool:
	return _anim_remaster != null


## A barraca não é levada pelo corpo (`top_level`): acompanha só a altura do chão.
func acertar_barraca() -> void:
	if _barraca != null:
		_barraca.global_position.y = global_position.y


## Só a imagem do quadro: parado ou andando a `vel`. O convidado do co-op chama direto, sem o `_process` (`fantoches_do_coop.gd`).
func animar_corpo(vel: Vector3, delta: float) -> void:
	# Idle de verdade (o mesmo animador do jogador, parado).
	if _anim_remaster != null and not (economia_fora_da_tela and _fora_da_vista()):
		_animar_remaster(vel)
	var animador := _rig.procedural() if _rig != null else null
	if animador != null:
		if economia_fora_da_tela and _fora_da_vista():
			Cronometro.contar(&"NPC.animador_pulado")
		else:
			var t_a := Cronometro.ini()
			if _visual_animado != null and not bool(get_meta("em_cena", false)):      # numa cutscene (`CenaDeMissao`) o gesto é da cena
				_corpo.set_meta("pose_de_skill", _visual_animado.pose_animada(_relogio, _fala.visible))
			animador.update(vel, true, false, delta, 0.0)
			Cronometro.fim(&"NPC.animador", t_a)
	if _vara != null:
		# A vara na mão direita, apontada para a frente e para cima, como quem espera.
		_vara.segurar_em(_rig.item_handle if _rig != null else null)
		var corpo := global_basis.orthonormalized()
		_vara.orientar(-corpo.z * cos(deg_to_rad(40.0)) + Vector3.UP * sin(deg_to_rad(40.0)), corpo.x)
