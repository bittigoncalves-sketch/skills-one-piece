extends Node3D
# ============================================================================
#  MODO HISTÓRIA — orquestrador da cena (fino, como o `Main` da arena).
#
#  Etapa 1 do plano (docs/MODO_HISTORIA.md): SÓ a baseplate e o jogador andando.
#  Tudo o que o mundo tem sai do arquivo de mapa — nada de chão escrito aqui —
#  porque a etapa 2 é o editor de mapa, e ele vai editar esse mesmo arquivo.
#
#  O QUE ESTA CENA NÃO TEM, DE PROPÓSITO (é o que a arena tem e a história não):
#  placar, enchente, bonecos, árvores com fruta, chefe. O jogador nasce como
#  Civil (`CapacidadesDoJogador.civil()`): anda, pula e olha. A progressão libera o
#  resto — e desde 30/09/2026 a campanha começa com Combate 1, então o clique (o
#  corpo a corpo direcional) já funciona no nível 1 (decisão do dono).
#
#  INIMIGOS (16/09/2026): peça do mapa cujo modelo está na categoria "inimigos" da
#  loja ganha vida e some ao ser derrotada (`InimigoDoMapa`); derrotar dá XP. Desde
#  30/09/2026 renasce em 1 minuto no mesmo lugar.
#
#  INIMIGO QUE LUTA (30/09/2026): o "Boneco de duelo" da aba "inimigos" da loja
#  vira um `NinhoDeInimigo`: o boneco com o executor do jogador, perseguindo e
#  lutando numa zona de 20 m (`CerebroDeInimigo`), renascendo em 1 minuto. Sem XP.
#
#  BONECO DE DUELO (21/09/2026): o painel de teste (F8, antes a seção TESTE da
#  janela M) invoca um parceiro de treino com o mesmo executor do jogador
#  (`invocar_boneco`). Só em desenvolvimento, um por vez, e não dá XP — é
#  ferramenta de playtest.
#
#  Rede: singleplayer puro, servidor local offline (`GameFlow.start_story`). O
#  jogador é criado direto, sem `MultiplayerSpawner` — não há ninguém para quem
#  replicar. Se a história ganhar cooperativo, o nascimento passa a ser o do
#  `Main._spawn_player_data`, com spawner e synchronizer.
# ============================================================================

const MAPA_INICIAL := "res://mapas/historia/baseplate.json"
## Quando preenchido, abre este mapa no lugar do `MAPA_INICIAL`. Existe para os
## testes: o mapa do projeto é VIVO (o dono edita no editor), e um teste que medisse
## "a baseplate tem 1 peça" nele quebraria a cada peça nova — aconteceu em 14/09/2026.
static var mapa_forcado := ""
## Onde o progresso do personagem (nível, XP, atributos) é salvo. Teste troca.
const PROGRESSO_PADRAO := "user://historia/progresso.json"
static var progresso_forcado := ""
## Lançador de teste (`jogar_teste_ilha.sh`, 18/10/2026): nasce e renasce nesta ilha.
static var ilha_de_teste := ""
var raid: Node

## COMBATE DIRECIONAL (docs/PLANO_COMBATE_HISTORIA.md) — o clique inspirado em
## Chivalry 2. É o corpo a corpo do Modo História desde o fim da Fase 3 do plano
## (16/09/2026), quando o golpe novo passou a ter contato, dano e reação; a chave
## que o mantinha desligado foi apagada, como o gatilho mandava.
const ESTILO_CORPO_A_CORPO := "res://src/combat/direcional/estilos/boxe.tres"

## AKUMA NO MI DO MODO HISTÓRIA (22/09/2026). Cada fruta tem um perfil com os números
## DESTE modo (custo de energia, recarga, dano); a arena continua com `Balance.gd`. A
## fruta comida fica no progresso (`ProgressaoDoPersonagem.fruta`).
const PERFIS_DE_FRUTA := {"rocket": "res://src/historia/frutas/rocket.tres"}

## Chave pedida pelo painel F8 (`FerramentasDeTeste.MODOS_DO_BONECO`) → modo do cérebro.
const MODOS_DO_BONECO := {
	&"parado": CerebroDeTreino.Modo.PARADO,
	&"guarda": CerebroDeTreino.Modo.GUARDA_SEMPRE,
	&"ataca": CerebroDeTreino.Modo.ATACA_EM_CICLO,
	&"apara": CerebroDeTreino.Modo.APARA_E_RIPOSTA,
}
## Onde o boneco aparece: à frente do jogador, um passo além do alcance do jab
## (efetor 0,54 m; erra a 1,6 m) — quem começa a luta é o jogador, chegando perto.
const DISTANCIA_DO_BONECO := 1.8
## De quanto em quanto tempo o boneco "Ataca" solta um golpe. Dá tempo de ler a carga,
## defender e voltar ao neutro antes do próximo.
const INTERVALO_DO_BONECO := 1.5

## O status do personagem (tecla M). Aplicado ao corpo a cada mudança e gravado.
var progressao: ProgressaoDoPersonagem
var itens_no_chao: ItensNoChao

var _hud: HistoriaHud
var _jogadores: Node3D
var _prontos_coop: Array[int] = []                 # convidados cuja cena já abriu (só estes recebem os spawns)
var _spawner_coop: MultiplayerSpawner          # só na sala de rede do Modo História (co-op): replica os jogadores
var _boneco: BonecoDeDuelo = null
var _companhia: Node3D
## Os bichos das áreas de animais do mapa (docs/ANIMAIS_CHECKPOINT.md).
var _animais: PopulacaoDeAnimais
## Baús de chefe (18/11/2026): cada chefe derrotado solta um com uma fruta (`src/historia/baus/baus_de_chefe.gd`).
const BausDeChefe := preload("res://src/historia/baus/baus_de_chefe.gd")
var baus_de_chefe: Node3D
## Baús espalhados pela ilha inicial: equipamento (uma vez) e moedas (voltam). `src/historia/baus/baus_da_ilha.gd`.
const BausDaIlha := preload("res://src/historia/baus/baus_da_ilha.gd")
var baus_da_ilha: Node3D
var props_dos_macacos: Node3D
const DetectorDeIlha := preload("res://src/historia/ilhas/detector_de_ilha.gd")
var _ilhas: DetectorDeIlha
const LodDasIlhas := preload("res://src/historia/ilhas/lod_das_ilhas.gd")
const RelevoDasIlhas := preload("res://src/historia/ilhas/relevo_das_ilhas.gd")
var _lod: LodDasIlhas
var _zona_de_combate: ZonaDeCombate
var _nivel_dos_inimigos: NivelDosInimigos
## Modo Economia dos gráficos (bateria ou escolha do jogador): sombra mais leve e objetos minúsculos escondidos.
var _perfil: PerfilGrafico
## Spawn natural dos personagens do Mine Piece em todas as ilhas (23/10/2026).
var _streaming: StreamingDeIlhas
var _ia_inimigos: IaDosInimigos
var _ia_animais: IaDosAnimais
var _raiz_do_mapa: Node3D
var vila: VilaDestruida
var _destruicao: DestruicaoDeEstruturas
var _relevo_marinho: RelevoMarinho
var _coleta: Node
var spawn_natural: SpawnNaturalMinePiece
var _spawn_do_mapa := Vector3.INF        # onde se renasce na ilha inicial (ver `_atualizar_renascimento`)
## Frutas penduradas nas árvores frutíferas, a queda e a coleta (docs/FRUTAS_E_DOMA_CHECKPOINT.md).
var _pomar: PomarDaIlha
## A fruta do pomar na mão do jogador (Y tenta domar).
var _mao: FrutaNaMao
## O jogador na água (rasa, nado, mergulho).
var _na_agua: JogadorNaAgua
var _montarias: Node
var _navegacao: Node
## Pesca (03/10/2026): o minigame da vara e os NPCs postos pela loja (o pescador).
var _pesca: Pescaria
var _npcs: NpcsDaIlha
var desafio_buggy: DesafioDoBuggy
## Portas, janelas, cadeiras e camas das casas da vila.
var casas: CasasInterativas
var resgate_do_bau: ResgateDoBau
## Cutscenes de TODAS as missões (03/12/2026): oferta ao aceitar, entrega ao entregar (o Baú tem a sua própria em `resgate_do_bau`).
var cenas_de_missao: CenasDeMissao
var missao_da_alvida: MissaoDaAlvida
var missao_do_higuma: MissaoDoHiguma
var cavalo_da_makino: CavaloDaMakino
var senhor_dos_mares: SenhorDosMares
var lugares_de_historia: LugaresDeHistoria
var gray_terminal: GrayTerminal
var treino_do_garp: TreinoDoGarp
var arco_do_morgan: ArcoDoMorgan
var arco_do_buggy: ArcoDoBuggy
var arco_do_kuro: ArcoDoKuro
var arco_do_krieg: ArcoDoKrieg
var arco_do_arlong: ArcoDoArlong
var arco_de_loguetown: ArcoDeLoguetown
var arco_do_cabo_gemeo: ArcoDoCaboGemeo
var arco_de_whiskey_peak: ArcoDeWhiskeyPeak
var arco_de_little_garden: ArcoDeLittleGarden
var arco_de_drum: ArcoDeDrum
var arco_de_alabasta: ArcoDeAlabasta
var arco_de_jaya: ArcoDeJaya
var arco_de_skypiea: ArcoDeSkypiea
var arco_de_water7: ArcoDeWater7
var arco_de_enies_lobby: ArcoDeEniesLobby
var arco_de_thriller_bark: ArcoDeThrillerBark
var arco_de_sabaody: ArcoDeSabaody
var arco_de_amazon_lily: ArcoDeAmazonLily
var arco_de_marineford: ArcoDeMarineford
var eventos_da_dawn: EventosDaDawn
## Agendas de eventos da 1ª e da 2ª ilha (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4): ilha → EventosDaDawn configurado.
var eventos_das_ilhas := {}
var coleta_da_dawn: ColetaDaDawn
var moradores_da_dawn: MoradoresDaDawn
var cartazes_de_procurado: CartazesDeProcurado
var ciclo_dia_noite: CicloDiaNoite
## Corrida de caranguejos (06/10/2026): o NPC da corrida e o F8 começam.
var corrida: CorridaDeCaranguejos
var _reiniciando_campanha := false


## Cena herdada pelo `ModoHistoriaConvidado` (co-op, 24/12/2026): o que o anfitrião governa não nasce aqui.
var convidado := false


func _ready() -> void:
	# Quem muda só na campanha pergunta por este grupo (10/10/2026: Z da Hie, V da Hie).
	add_to_group("modo_historia")
	DanoDaHistoria.ligar_para(progresso_forcado.is_empty())      # só a campanha de verdade; teste que força o save fica com o dano bruto
	# Carga em etapas com a tela de carregamento (MonitorDeCarga): enquanto carrega, a cena não processa nada.
	if MonitorDeCarga.vai_aguardar():
		process_mode = Node.PROCESS_MODE_DISABLED
	await MonitorDeCarga.etapa("Ambiente, luz e ciclo de dia e noite")
	WorldEnv.apply(self)
	# Dia e noite (10/10/2026): 24 min reais por dia, noite azul e legível.
	var clima := VentoDoMar.new()
	clima.name = "VentoDoMar"
	add_child(clima)
	add_child(DanoFlutuante.new())              # números de dano nos inimigos (17/12/2026)
	var ciclo := CicloDiaNoite.new()
	add_child(ciclo)
	ciclo.ligar(self)
	ciclo_dia_noite = ciclo

	await MonitorDeCarga.etapa("Progresso do personagem", "lendo o save")
	perfil_ativo = ""       # a escolha de personagem é refeita a cada entrada
	progressao = ProgressaoDoPersonagem.carregar(caminho_do_progresso())
	if not await _escolher_corpo():
		return
	progressao.mudou.connect(_ao_mudar_progresso)
	progressao.itens_do_mod_mudaram.connect(_salvar_itens_adiado)

	await MonitorDeCarga.etapa("Interface do modo história (HUD)")
	_hud = HistoriaHud.new()
	_hud.name = "HistoriaHud"
	add_child(_hud)
	_hud.ligar_progressao(progressao)
	if not Mc.SEM_MOD.presente:
		push_warning(Mc.SEM_MOD.AVISO)
		_hud.avisar(Mc.SEM_MOD.AVISO)
	_dar_frutas_de_teste()
	_dar_espada_de_teste()
	await MonitorDeCarga.etapa("Recrutamento, companhia e fruta na mão")
	var recrutamento := preload("res://src/historia/tripulantes/recrutamento.gd").new()
	recrutamento.name = "Recrutamento"
	recrutamento.progressao = progressao
	recrutamento.jogador_de = jogador_local
	recrutamento.biblioteca = MapaMontador.biblioteca_em_uso()
	recrutamento.hud = _hud
	add_child(recrutamento)
	# Pokébola (30/10/2026): cubo na mão + arremesso; captura inimigo de vida vermelha e substitui o F.
	var captura := CapturaDeInimigos.new()
	captura.name = "CapturaDeInimigos"
	captura.progressao = progressao
	captura.jogador_de = jogador_local
	captura.recrutamento = recrutamento
	captura.hud = _hud
	add_child(captura)
	_hud.ligar_captura(captura)
	_hud.janela_de_status().pediu_reset_total.connect(reiniciar_campanha)
	_companhia = load("res://src/historia/pets/companhia.gd").new()
	_companhia.name = "Companhia"
	_companhia.alvo_de = jogador_local
	add_child(_companhia)
	# Pets (30/09/2026): moram no inventário (N) e mudam de comportamento pelo menu B.
	_companhia.progressao = progressao
	_mao = FrutaNaMao.new()
	_mao.name = "FrutaNaMao"
	_mao.progressao = progressao
	_mao.biblioteca = MapaMontador.biblioteca_em_uso()
	_mao.jogador_de = jogador_local
	add_child(_mao)
	_mao.pediu_doma.connect(_tentar_domar)
	_companhia.pet_morreu.connect(func(nome: String): _hud.avisar("%s morreu  ·  saiu do inventário para sempre" % nome))
	_hud.ligar_pets(_companhia, progressao, _mao)
	await MonitorDeCarga.etapa("Montarias e corrida de caranguejos")
	_montarias = preload("res://src/historia/pets/montaria.gd").new()
	_montarias.name = "Montarias"
	_montarias.jogador_de = jogador_local
	_montarias.biblioteca = MapaMontador.biblioteca_em_uso()
	add_child(_montarias)
	_hud.ligar_montaria(_montarias)
	corrida = CorridaDeCaranguejos.new()
	corrida.name = "CorridaDeCaranguejos"
	corrida.progressao = progressao
	corrida.companhia = _companhia
	corrida.montarias = _montarias
	corrida.jogador_de = jogador_local
	corrida.terminou.connect(_ao_terminar_corrida)
	add_child(corrida)
	# Treino de socos (20/11/2026): o instrutor do campo de treino inicia; câmera lateral, teclas no tempo, soco no boneco (`treino_de_soco.gd`).
	var treino := TreinoDeSoco.new()
	treino.name = "TreinoDeSoco"
	treino.progressao = progressao
	treino.jogador_de = jogador_local
	treino.aviso.connect(_hud.avisar)
	add_child(treino)
	# As ferramentas de teste (F8) só existem em build de desenvolvimento.
	var ferramentas := _hud.ferramentas_de_teste()
	if ferramentas != null:
		ferramentas.pediu_boneco.connect(invocar_boneco)
		ferramentas.pediu_remover_boneco.connect(remover_boneco)
		ferramentas.pediu_fruta.connect(dar_fruta)
		ferramentas.pediu_tirar_fruta.connect(tirar_fruta)
		ferramentas.pediu_corrida.connect(_correr_pelo_f8)
		ferramentas.pediu_ilha_dos_macacos.connect(_ir_a_ilha_dos_macacos)

	await MonitorDeCarga.etapa("Procedures do mod", "carregadas agora para não engasgar no meio da partida")
	Mc.aquecer()

	await MonitorDeCarga.etapa("Lendo o arquivo do mapa")
	var caminho := mapa_forcado if not mapa_forcado.is_empty() else MAPA_INICIAL
	var lido := MapaArquivo.carregar(caminho)
	if not lido["ok"]:
		var motivo := "Mapa do Modo História inválido (%s):\n- %s" \
			% [caminho, "\n- ".join(lido["erros"])]
		push_error(motivo)
		_hud.mostrar_erro(motivo)
		_terminar_carga()
		return

	var mapa: Dictionary = lido["mapa"]
	# CARGA POR DISTÂNCIA (28/10/2026, `StreamingDeIlhas`): a raiz do mapa nasce vazia; o relevo das ilhas, o oceano e o fundo do mar
	# (baratos) ficam sempre; as peças e tudo que nasce delas entram ilha por ilha, perto do jogador.
	var bib := MapaMontador.biblioteca_em_uso()
	MapaMontador.sem_geometria_do_terreno = not RelevoDasIlhas.desligado       # o relevo em blocos já faz o terreno
	await MonitorDeCarga.etapa("Preparando o mapa", "%d peças reunidas por ilha; só a ilha do jogador é montada agora" % (mapa["pecas"] as Array).size())
	var raiz_do_mapa := MapaMontador.criar_raiz(self)
	_raiz_do_mapa = raiz_do_mapa
	var selvagens := preload("res://src/historia/captura/personagens_selvagens.gd").new()      # Dadan, Rika, Zoro, Nami e Helmeppo soltos no mapa
	selvagens.name = "PersonagensSelvagens"
	selvagens.progressao = progressao
	selvagens.jogador_de = jogador_local
	selvagens.mapa = mapa
	add_child(selvagens)
	var caixas_das_ilhas: Dictionary = DetectorDeIlha.Ilhas.caixas(mapa)
	_streaming = StreamingDeIlhas.new()
	_streaming.name = "StreamingDeIlhas"
	add_child(_streaming)
	_streaming.configurar(raiz_do_mapa, mapa, bib, caixas_das_ilhas)
	_streaming.jogador_de = jogador_local
	_streaming.ao_ligar = _ligar_ilha
	_streaming.ao_desligar = _desligar_ilha
	vila = VilaDestruida.new()                       # sair sem vencer o Buggy destrói a vila inicial (17/12/2026)
	vila.name = "VilaDestruida"
	vila.progressao = progressao
	vila.streaming = _streaming
	add_child(vila)
	vila.aplicar()
	_streaming.descarrega = not _carregar_tudo()
	# Relevo em blocos (22/10/2026, docs/RELEVO_EM_BLOCOS_PLANO.md): um corpo por ilha no
	# lugar da malha lisa das peças `terreno`. Sempre carregado: de longe a ilha é terra.
	await MonitorDeCarga.etapa("Relevo das ilhas (blocos)")
	var carga_adiada := CargaAdiada.new()      # o que é de ilha distante fica para depois de o jogador nascer
	carga_adiada.name = CargaAdiada.NOME
	raiz_do_mapa.add_child(carga_adiada)
	carga_adiada.olho = func() -> Variant:
		var j := jogador_local()
		return j.global_position if j != null and j.is_inside_tree() else null
	var partida: Array[Vector3] = [mapa["spawn"]["posicao"]]
	var salvo: Dictionary = progressao.local_salvo
	if not salvo.is_empty():
		partida.append(Vector3(float(salvo["x"]), float(salvo["y"]), float(salvo["z"])))
	var adiar: CargaAdiada = null if _carregar_tudo() else carga_adiada
	var relevos := RelevoDasIlhas.montar(raiz_do_mapa, mapa, adiar, partida)
	# O gelo do V da Hie pinta só o cenário (10/10/2026): marcado antes de as peças virarem
	# NPC, inimigo ou bicho. As texturas do gelo saem agora, no carregamento.
	await MonitorDeCarga.etapa("Cenário, gelo e oceano")
	MapaMontador.marcar_cenario(raiz_do_mapa)
	var oceano := preload("res://src/world/oceano_historia.gd").new()
	oceano.name = "Oceano"
	add_child(oceano)
	oceano.configurar(mapa)
	AguaDoMundo.registrar(mapa, oceano)
	# Chão embaixo do mar, para nadar e mergulhar (docs/AGUA_PLANO.md, A5): um por ilha;
	# relevo marinho desde 14/10/2026 (docs/MAR_HISTORIA_PLANO.md, E1).
	# O que entra no desenho por distância por ilha (fundos, inimigos, ninhos, NPCs).
	var por_ilha: Array = []
	por_ilha.append_array(relevos)
	await MonitorDeCarga.etapa("Fundo do mar de cada ilha")
	var montagem_do_fundo := FundoDoMar.preparar_por_ilha(self, mapa, oceano.get("bases"), oceano.get("nivel"))
	montagem_do_fundo.adiada = adiar
	montagem_do_fundo.perto = partida
	while montagem_do_fundo.passo():
		var prog := montagem_do_fundo.andamento()
		MonitorDeCarga.andamento(prog[0], prog[1], prog[2])
		await MonitorDeCarga.passo()
	var fundos := montagem_do_fundo.fundos
	_relevo_marinho = fundos[0].relevo if not fundos.is_empty() else null
	por_ilha.append_array(fundos)
	# O que vive no mar (recifes, naufrágios, encontros, peixes, visão submersa) liga num
	# ponto só: docs/MAR_HISTORIA_PLANO.md.
	await MonitorDeCarga.etapa("Mar: recifes, naufrágios e peixes")
	if not fundos.is_empty():
		var mar := preload("res://src/historia/mar/mar.gd").new()
		mar.name = "Mar"
		add_child(mar)
		mar.montar(fundos[0].relevo, jogador_local, {"raiz": raiz_do_mapa, "mapa": mapa,
			"bib": bib, "progressao": progressao, "hud": _hud,
			"navegacao": func() -> Node: return _navegacao, "ao_abater_besta": _ao_abater_besta})
		var f8 := _hud.ferramentas_de_teste()
		if f8 != null:
			f8.pediu_encontro_no_mar.connect(mar.forcar_encontro)
	await MonitorDeCarga.etapa("Sistemas do mundo (navegação, pesca, NPCs, animais, pomar...)")
	_navegacao = preload("res://src/historia/navios/comando.gd").new()
	_navegacao.name = "Navegacao"
	_navegacao.jogador_de = jogador_local
	add_child(_navegacao)
	_hud.ligar_navegacao(_navegacao)
	var porao := preload("res://src/historia/navios/porao_do_navio.gd").new()      # o navio é a base: itens e companheiros
	porao.name = "PoraoDoNavio"
	porao.progressao = progressao
	porao.jogador_de = jogador_local
	porao.navegacao = _navegacao
	porao.hud = _hud
	add_child(porao)
	_hud.ligar_porao(porao)
	# "Navegar?" e a tripulação (15/10/2026): o Y no barco pergunta antes de assumir o leme.
	_navegacao.ilhas_de = func() -> Dictionary: return _ilhas.caixas if _ilhas != null else {}
	_navegacao.ligar_tripulacao(_hud.ligar_tripulacao(progressao, bib), _companhia)
	_pesca = Pescaria.new()
	_pesca.name = "Pescaria"
	_pesca.progressao = progressao
	_pesca.biblioteca = bib
	_pesca.jogador_de = jogador_local
	add_child(_pesca)
	_hud.ligar_pesca(_pesca)
	# Construções destrutíveis em blocos, só em volta do jogador (08/11/2026).
	_destruicao = DestruicaoDeEstruturas.new()
	_destruicao.name = "DestruicaoDeEstruturas"
	_destruicao.jogador_de = jogador_local
	add_child(_destruicao)
	_npcs = NpcsDaIlha.new()
	_npcs.name = "Npcs"
	_npcs.progressao = progressao
	_npcs.jogador_de = jogador_local
	add_child(_npcs)
	# Descarte de verdade (16/12/2026): o item largado cai no chão e quem passar perto pega (o mesmo no co-op).
	itens_no_chao = ItensNoChao.new()
	itens_no_chao.name = "ItensNoChao"
	itens_no_chao.jogador_de = jogador_local
	itens_no_chao.avisar = _hud.avisar
	itens_no_chao.jogador_do_peer = func(peer: int) -> Node3D: return _jogadores.get_node_or_null(str(peer)) as Node3D if _jogadores != null else null
	add_child(itens_no_chao)
	itens_no_chao.ligar(progressao)
	# Localizador (04/12/2026): bússola dos vendedores, item da mochila.
	var localizador := LocalizadorDeVendedores.new()
	localizador.progressao = progressao
	localizador.npcs = _npcs
	localizador.jogador_de = jogador_local
	localizador.hud = _hud
	localizador.ilha_de = Ilhas_ilha_em
	add_child(localizador)
	_hud.ligar_localizador(localizador)
	_hud.ligar_npcs(_npcs, progressao, bib)
	# Casas da vila (27/11/2026): portas e janelas abrem por proximidade; cadeiras e camas respondem ao E (`src/historia/casas/`).
	casas = CasasInterativas.new()
	casas.name = "CasasInterativas"
	casas.jogador_de = jogador_local
	var assentos := AssentosDasCasas.new()
	assentos.name = "AssentosDasCasas"
	assentos.jogador_de = jogador_local
	assentos.hud = _hud
	casas.assentos = assentos
	casas.add_child(assentos)
	var objetos_casas := ObjetosDasCasas.new()
	objetos_casas.name = "ObjetosDasCasas"
	objetos_casas.jogador_de = jogador_local
	casas.objetos = objetos_casas
	casas.add_child(objetos_casas)
	add_child(casas)
	_hud.ligar_interagivel(assentos)
	_hud.ligar_interagivel(objetos_casas)
	assentos.aviso.connect(_hud.avisar)
	objetos_casas.aviso.connect(_hud.avisar)
	desafio_buggy = DesafioDoBuggy.new()          # o Buggy chega ao cais depois do treino (21/11/2026, docs/DESAFIO_DO_BUGGY_PLANO.md)
	desafio_buggy.progressao = progressao
	desafio_buggy.hud = _hud
	desafio_buggy.npcs = _npcs
	desafio_buggy.jogador_de = jogador_local
	desafio_buggy.biblioteca = bib
	add_child(desafio_buggy)
	resgate_do_bau = ResgateDoBau.new()           # 3ª missão (21/11/2026): o mímico e o Baú misterioso
	resgate_do_bau.progressao = progressao
	resgate_do_bau.hud = _hud
	resgate_do_bau.jogador_de = jogador_local
	add_child(resgate_do_bau)
	cenas_de_missao = CenasDeMissao.new()
	cenas_de_missao.progressao = progressao
	cenas_de_missao.hud = _hud
	cenas_de_missao.jogador_de = jogador_local
	add_child(cenas_de_missao)
	missao_da_alvida = MissaoDaAlvida.new()       # 5ª missão (22/11/2026): barril do vendedor de navios + duelo com a Alvida
	missao_da_alvida.progressao = progressao
	missao_da_alvida.hud = _hud
	missao_da_alvida.npcs = _npcs
	missao_da_alvida.jogador_de = jogador_local
	missao_da_alvida.biblioteca = bib
	missao_da_alvida.ir_a_ilha = ir_a_ilha
	missao_da_alvida.vila = vila
	missao_da_alvida.navegacao = _navegacao
	missao_da_alvida.garantir_ilha = _streaming.garantir
	missao_da_alvida.ilha_de = Ilhas_ilha_em
	add_child(missao_da_alvida)
	missao_do_higuma = MissaoDoHiguma.new()       # Dawn Island (03/12/2026): o Higuma invade o Partys Bar; duelo de velho oeste
	missao_do_higuma.progressao = progressao
	missao_do_higuma.hud = _hud
	missao_do_higuma.npcs = _npcs
	missao_do_higuma.jogador_de = jogador_local
	missao_do_higuma.biblioteca = bib
	add_child(missao_do_higuma)
	cavalo_da_makino = CavaloDaMakino.new()       # Dawn Island (03/12/2026): prêmio do Higuma; cavalo enquanto estiver na ilha
	cavalo_da_makino.name = "CavaloDaMakino"
	cavalo_da_makino.progressao = progressao
	cavalo_da_makino.hud = _hud
	cavalo_da_makino.jogador_de = jogador_local
	cavalo_da_makino.ilha_de = Ilhas_ilha_em
	cavalo_da_makino.ligar_no_mapa(mapa["pecas"], bib)
	add_child(cavalo_da_makino)
	senhor_dos_mares = SenhorDosMares.new()        # Dawn Island (04/12/2026): a partida — a fera da costa no píer da Foosha
	senhor_dos_mares.progressao = progressao
	senhor_dos_mares.hud = _hud
	senhor_dos_mares.jogador_de = jogador_local
	senhor_dos_mares.ao_abater = _ao_abater_besta
	senhor_dos_mares.ligar_no_mapa(mapa["pecas"], bib)
	add_child(senhor_dos_mares)
	lugares_de_historia = LugaresDeHistoria.new()    # Dawn (04/12/2026): tesouro, copos de sakê, bandeira do Sabo, mesa do Ruivo (E → cena)
	lugares_de_historia.progressao = progressao
	lugares_de_historia.hud = _hud
	lugares_de_historia.jogador_de = jogador_local
	lugares_de_historia.ligar_no_mapa(mapa["pecas"], bib)
	add_child(lugares_de_historia)
	_hud.ligar_interagivel(lugares_de_historia)
	gray_terminal = GrayTerminal.new()                # Dawn (04/12/2026): o bando do Bluejam e o incêndio
	gray_terminal.progressao = progressao
	gray_terminal.hud = _hud
	gray_terminal.jogador_de = jogador_local
	gray_terminal.ao_derrotar = _ao_derrotar_personagem_east_blue
	add_child(gray_terminal)
	_hud.ligar_interagivel(gray_terminal)
	treino_do_garp = TreinoDoGarp.new()               # Dawn (04/12/2026): corrida até o topo do Colubo
	treino_do_garp.progressao = progressao
	treino_do_garp.hud = _hud
	treino_do_garp.jogador_de = jogador_local
	treino_do_garp.npcs = _npcs
	add_child(treino_do_garp)
	arco_do_morgan = ArcoDoMorgan.new()               # Shells Town (04/12/2026): Zoro na cruz, Rika, Helmeppo, Morgan, despedida do Coby
	arco_do_morgan.progressao = progressao
	arco_do_morgan.hud = _hud
	arco_do_morgan.jogador_de = jogador_local
	arco_do_morgan.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_do_morgan.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_do_morgan)
	_hud.ligar_interagivel(arco_do_morgan)
	arco_do_buggy = ArcoDoBuggy.new()                   # Orange Town (10/12/2026): Nami, Chouchou, o canhão e o Buggy
	arco_do_buggy.progressao = progressao
	arco_do_buggy.hud = _hud
	arco_do_buggy.jogador_de = jogador_local
	arco_do_buggy.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_do_buggy.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_do_buggy)
	_hud.ligar_interagivel(arco_do_buggy)
	arco_do_kuro = ArcoDoKuro.new()                     # Vila Syrup (10/12/2026): o plano do mordomo, a ladeira e o Kuro
	arco_do_kuro.progressao = progressao
	arco_do_kuro.hud = _hud
	arco_do_kuro.jogador_de = jogador_local
	arco_do_kuro.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_do_kuro.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_do_kuro)
	_hud.ligar_interagivel(arco_do_kuro)
	arco_do_krieg = ArcoDoKrieg.new()                   # Baratie (10/12/2026): o prato do Gin, os homens do Krieg, o Sanji
	arco_do_krieg.progressao = progressao
	arco_do_krieg.hud = _hud
	arco_do_krieg.jogador_de = jogador_local
	arco_do_krieg.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_do_krieg.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_do_krieg)
	_hud.ligar_interagivel(arco_do_krieg)
	arco_do_arlong = ArcoDoArlong.new()                 # Arlong Park (10/12/2026): Cocoyasi, os oficiais, o Arlong, a Nami
	arco_do_arlong.progressao = progressao
	arco_do_arlong.hud = _hud
	arco_do_arlong.jogador_de = jogador_local
	arco_do_arlong.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_do_arlong.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_do_arlong)
	_hud.ligar_interagivel(arco_do_arlong)
	arco_de_loguetown = ArcoDeLoguetown.new()           # Loguetown (11/12/2026): as espadas, o cadafalso, Buggy, Tashigi, Smoker
	arco_de_loguetown.progressao = progressao
	arco_de_loguetown.hud = _hud
	arco_de_loguetown.jogador_de = jogador_local
	arco_de_loguetown.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_loguetown.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_loguetown)
	_hud.ligar_interagivel(arco_de_loguetown)
	arco_do_cabo_gemeo = ArcoDoCaboGemeo.new()          # Cabo Gêmeo (11/12/2026): Crocus, Mr. 9, a Laboon
	arco_do_cabo_gemeo.progressao = progressao
	arco_do_cabo_gemeo.hud = _hud
	arco_do_cabo_gemeo.jogador_de = jogador_local
	arco_do_cabo_gemeo.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_do_cabo_gemeo.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_do_cabo_gemeo)
	_hud.ligar_interagivel(arco_do_cabo_gemeo)
	arco_de_whiskey_peak = ArcoDeWhiskeyPeak.new()      # Whiskey Peak (11/12/2026): a festa, os caçadores, Mr. 5, Vivi
	arco_de_whiskey_peak.progressao = progressao
	arco_de_whiskey_peak.hud = _hud
	arco_de_whiskey_peak.jogador_de = jogador_local
	arco_de_whiskey_peak.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_whiskey_peak.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_whiskey_peak)
	_hud.ligar_interagivel(arco_de_whiskey_peak)
	arco_de_little_garden = ArcoDeLittleGarden.new()      # Little Garden (11/12/2026): gigantes, Mr. 3
	arco_de_little_garden.progressao = progressao
	arco_de_little_garden.hud = _hud
	arco_de_little_garden.jogador_de = jogador_local
	arco_de_little_garden.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_little_garden.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_little_garden)
	_hud.ligar_interagivel(arco_de_little_garden)
	arco_de_drum = ArcoDeDrum.new()      # Drum Island (11/12/2026): Wapol, castelo, cerejeira
	arco_de_drum.progressao = progressao
	arco_de_drum.hud = _hud
	arco_de_drum.jogador_de = jogador_local
	arco_de_drum.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_drum.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_drum)
	_hud.ligar_interagivel(arco_de_drum)
	arco_de_alabasta = ArcoDeAlabasta.new()      # Alabasta (11/12/2026): Bon Clay, Mr. 1, Crocodile
	arco_de_alabasta.progressao = progressao
	arco_de_alabasta.hud = _hud
	arco_de_alabasta.jogador_de = jogador_local
	arco_de_alabasta.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_alabasta.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_alabasta)
	_hud.ligar_interagivel(arco_de_alabasta)
	arco_de_jaya = ArcoDeJaya.new()      # Jaya (11/12/2026): Mock Town, Bellamy, sino de Noland
	arco_de_jaya.progressao = progressao
	arco_de_jaya.hud = _hud
	arco_de_jaya.jogador_de = jogador_local
	arco_de_jaya.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_jaya.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_jaya)
	_hud.ligar_interagivel(arco_de_jaya)
	arco_de_skypiea = ArcoDeSkypiea.new()      # Skypiea (11/12/2026): ilha de nuvem, feijoeiro, sino de Shandora
	arco_de_skypiea.progressao = progressao
	arco_de_skypiea.hud = _hud
	arco_de_skypiea.jogador_de = jogador_local
	arco_de_skypiea.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_skypiea.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_skypiea)
	_hud.ligar_interagivel(arco_de_skypiea)
	arco_de_water7 = ArcoDeWater7.new()      # Water 7 (11/12/2026): cidade dos canais, estaleiro, trem do mar
	arco_de_water7.progressao = progressao
	arco_de_water7.hud = _hud
	arco_de_water7.jogador_de = jogador_local
	arco_de_water7.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_water7.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_water7)
	_hud.ligar_interagivel(arco_de_water7)
	arco_de_enies_lobby = ArcoDeEniesLobby.new()      # Enies Lobby (11/12/2026): ilha-fortaleza, ponte, tribunal, torre
	arco_de_enies_lobby.progressao = progressao
	arco_de_enies_lobby.hud = _hud
	arco_de_enies_lobby.jogador_de = jogador_local
	arco_de_enies_lobby.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_enies_lobby.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_enies_lobby)
	_hud.ligar_interagivel(arco_de_enies_lobby)
	arco_de_thriller_bark = ArcoDeThrillerBark.new()      # Thriller Bark (11/12/2026): ilha-navio nublada, cemitério, mansão
	arco_de_thriller_bark.progressao = progressao
	arco_de_thriller_bark.hud = _hud
	arco_de_thriller_bark.jogador_de = jogador_local
	arco_de_thriller_bark.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_thriller_bark.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_thriller_bark)
	_hud.ligar_interagivel(arco_de_thriller_bark)
	arco_de_sabaody = ArcoDeSabaody.new()      # Arquipélago Sabaody (11/12/2026): manguezais, casas-bolha, leilão
	arco_de_sabaody.progressao = progressao
	arco_de_sabaody.hud = _hud
	arco_de_sabaody.jogador_de = jogador_local
	arco_de_sabaody.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_sabaody.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_sabaody)
	_hud.ligar_interagivel(arco_de_sabaody)
	arco_de_amazon_lily = ArcoDeAmazonLily.new()      # Amazon Lily (11/12/2026): ilha-selva, palácio, vila nas árvores, arena
	arco_de_amazon_lily.progressao = progressao
	arco_de_amazon_lily.hud = _hud
	arco_de_amazon_lily.jogador_de = jogador_local
	arco_de_amazon_lily.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_amazon_lily.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_amazon_lily)
	_hud.ligar_interagivel(arco_de_amazon_lily)
	arco_de_marineford = ArcoDeMarineford.new()      # Marineford (11/12/2026): base naval, praça, quartel-general
	arco_de_marineford.progressao = progressao
	arco_de_marineford.hud = _hud
	arco_de_marineford.jogador_de = jogador_local
	arco_de_marineford.ao_derrotar = _ao_derrotar_personagem_east_blue
	arco_de_marineford.ligar_no_mapa(mapa["pecas"], bib)
	add_child(arco_de_marineford)
	_hud.ligar_interagivel(arco_de_marineford)
	eventos_da_dawn = EventosDaDawn.new()         # Dawn Island (04/12/2026): Javali-Rei, Estouro da Fazenda, Matilha da Lua
	eventos_da_dawn.name = "EventosDaDawn"
	# `populacao` chega logo depois, quando `_animais` é criado (abaixo)
	eventos_da_dawn.biblioteca = bib
	eventos_da_dawn.hud = _hud
	eventos_da_dawn.progressao = progressao
	eventos_da_dawn.ciclo = ciclo_dia_noite
	eventos_da_dawn.jogador_de = jogador_local
	eventos_da_dawn.ilha_de = Ilhas_ilha_em
	add_child(eventos_da_dawn)
	_hud.ligar_interagivel(eventos_da_dawn)
	for ilha_ev: String in [EventosDasIlhas.ILHA_INICIAL, EventosDasIlhas.ILHA_MACACOS]:    # Debandada/Harpia; Ladrão/Tambores
		var ag := EventosDasIlhas.nova_agenda(ilha_ev)
		ag.biblioteca = bib
		ag.hud = _hud
		ag.progressao = progressao
		ag.ciclo = ciclo_dia_noite
		ag.jogador_de = jogador_local
		ag.ilha_de = Ilhas_ilha_em
		add_child(ag)
		_hud.ligar_interagivel(ag)
		eventos_das_ilhas[ilha_ev] = ag
	moradores_da_dawn = MoradoresDaDawn.new()       # 26 civis da Vila Foosha: passeiam, conversam, podem ser roubados/capturados (04/12/2026)
	moradores_da_dawn.name = "MoradoresDaDawn"
	moradores_da_dawn.biblioteca = bib
	moradores_da_dawn.hud = _hud
	moradores_da_dawn.progressao = progressao
	moradores_da_dawn.jogador_de = jogador_local
	moradores_da_dawn.ilha_de = Ilhas_ilha_em
	moradores_da_dawn.ao_ato = registrar_ato
	add_child(moradores_da_dawn)
	_hud.ligar_interagivel(moradores_da_dawn)
	coleta_da_dawn = ColetaDaDawn.new()           # Dawn Island (04/12/2026): coletáveis da vegetação (docs/DAWN_VEGETACAO_PLANO.md)
	coleta_da_dawn.name = "ColetaDaDawn"
	coleta_da_dawn.biblioteca = bib
	coleta_da_dawn.hud = _hud
	coleta_da_dawn.progressao = progressao
	coleta_da_dawn.ciclo = ciclo_dia_noite
	coleta_da_dawn.jogador_de = jogador_local
	coleta_da_dawn.ilha_de = Ilhas_ilha_em
	add_child(coleta_da_dawn)
	_hud.ligar_interagivel(coleta_da_dawn)
	# Spawn natural (23/10/2026, pedido do dono: "permitir spawn em todas as ilhas"): os
	# personagens do mod nascem pelas regras do próprio mod em qualquer ilha.
	spawn_natural = SpawnNaturalMinePiece.new()
	spawn_natural.name = "SpawnNaturalMinePiece"
	add_child(spawn_natural)
	if not convidado:
		spawn_natural.ligar(raiz_do_mapa, mapa)
	spawn_natural.nasceu.connect(_ao_nascer_personagem_natural)
	_animais = PopulacaoDeAnimais.new()
	_animais.name = "Animais"
	add_child(_animais)
	_animais.animal_abatido.connect(_ao_abater_animal)
	_animais.chefe_avistado.connect(_ao_avistar_chefe)          # o Gorila-rei é OPCIONAL: a missão dele aparece no encontro (05/12/2026)
	eventos_da_dawn.populacao = _animais
	for ag: EventosDaDawn in eventos_das_ilhas.values():
		ag.populacao = _animais
	_ia_inimigos = IaDosInimigos.new()
	_ia_inimigos.name = "IaDosInimigos"
	add_child(_ia_inimigos)
	_ia_animais = IaDosAnimais.new()
	_ia_animais.name = "IaDosAnimais"
	add_child(_ia_animais)
	_pomar = PomarDaIlha.new()
	_pomar.name = "Pomar"
	add_child(_pomar)
	_pomar.fruta_coletada.connect(_ao_coletar_fruta)
	_coleta = preload("res://src/historia/coleta/coleta_de_madeira.gd").new()
	_coleta.name = "ColetaDeMadeira"
	add_child(_coleta)
	_coleta.madeira_coletada.connect(func(qtd: int): _hud.avisar("+%d madeira · inventário N → MATERIAIS" % qtd))
	# Água: rasa deixa lento; funda, nado (docs/AGUA_PLANO.md).
	_na_agua = JogadorNaAgua.new()
	_na_agua.name = "JogadorNaAgua"
	_na_agua.jogador_de = jogador_local
	_na_agua.progressao = progressao
	add_child(_na_agua)
	_hud.ligar_agua(_na_agua)
	var luz_mergulho := preload("res://src/historia/agua/luz_de_mergulho.gd").new()
	luz_mergulho.name = "LuzDeMergulho"
	luz_mergulho.jogador_de = jogador_local
	add_child(luz_mergulho)
	# Em qual ilha o jogador está: teto de nível e aviso de chegada (Ilha dos Macacos).
	_ilhas = DetectorDeIlha.new()
	_ilhas.name = "DetectorDeIlha"
	_ilhas.progressao = progressao
	_ilhas.jogador_de = jogador_local
	add_child(_ilhas)
	_ilhas.ligar(mapa)
	_ilhas.chegou.connect(_ao_chegar_na_ilha)
	_ilhas.ilha_atual.connect(trocar_povoada)
	_ilhas.ilha_atual.connect(_atualizar_renascimento)
	_ilhas.ilha_atual.connect(vila.ao_chegar)
	var vigia := preload("res://src/historia/consequencias/vigia_de_crises.gd").new()      # missões que, não cumpridas, mudam o mundo (23/12/2026)
	vigia.name = "VigiaDeCrises"
	vigia.progressao = progressao
	vigia.jogador_de = jogador_local
	vigia.caixas = _ilhas.caixas
	vigia.avisar = _avisar_crise
	vigia.pausado = _hud.pausa_aberta
	vigia.armada.connect(_avisar_crise_ao_convidado)
	if not convidado:                      # as crises são do mundo do anfitrião
		add_child(vigia)
	vigia.perdida.connect(func() -> void:
		if _hud.loja_aberta():
			_hud.fechar_loja()                       # podia ser a conversa com quem acabou de morrer
		var e := get_node_or_null("EspelhoDeEntidades")
		if e != null and multiplayer.has_multiplayer_peer() and multiplayer.is_server():
			e._difundir(&"crises_perdidas", [ProgressaoDoPersonagem.Consequencias.perdidas(progressao)]))
	# Raid do Mine Piece (18/10/2026; desde 04/12/2026 começa só pelos cartazes de procurado, `CartazesDeProcurado`).
	raid = preload("res://src/historia/raid/raid.gd").new()
	raid.name = "Raid"
	raid.progressao = progressao
	raid.jogador_de = jogador_local
	raid.hud = _hud
	raid.raiz = raiz_do_mapa
	raid.caixas = _ilhas.caixas
	raid.ao_derrotar = _ao_derrotar_personagem_east_blue
	add_child(raid)
	cartazes_de_procurado = CartazesDeProcurado.new()      # a única porta das raids: 1000 de honra/recompensa, E no cartaz (04/12/2026)
	cartazes_de_procurado.name = "CartazesDeProcurado"
	cartazes_de_procurado.progressao = progressao
	cartazes_de_procurado.raid = raid
	cartazes_de_procurado.hud = _hud
	cartazes_de_procurado.biblioteca = bib
	cartazes_de_procurado.jogador_de = jogador_local
	cartazes_de_procurado.ilha_de = Ilhas_ilha_em
	cartazes_de_procurado.caixas = _ilhas.caixas
	cartazes_de_procurado.raiz = raiz_do_mapa
	add_child(cartazes_de_procurado)
	_hud.ligar_interagivel(cartazes_de_procurado)
	baus_de_chefe = BausDeChefe.new()
	baus_de_chefe.name = "BausDeChefe"
	add_child(baus_de_chefe)
	baus_de_chefe.ligar(progressao, _hud, jogador_local)
	_espalhar_baus_da_ilha(mapa)
	# Baú do topo das plataformas do Geppo (Ilha dos Macacos, 18/11/2026): fixo, uma vez por personagem, com a força de um chefe forte.
	for peca: Dictionary in mapa.get("pecas", []):
		if String(peca.get("id", "")) == "macacos_floresta_marca_do_bau_topo":
			baus_de_chefe.garantir_fixo(BausDeChefe.ID_DO_BAU_FIXO_DO_TOPO, (peca["posicao"] as Vector3) + Vector3.UP * 0.4, 150000.0)
	# Ilha dos Macacos v2 (22/11/2026): cachos de banana, totens e o fruto dourado das missões da ilha (E).
	props_dos_macacos = preload("res://src/historia/ilhas/macacos/props_de_missao.gd").new()
	props_dos_macacos.name = "PropsDosMacacos"
	add_child(props_dos_macacos)
	props_dos_macacos.ligar({"progressao": progressao, "hud": _hud}, jogador_local)
	if _ilhas.caixas.has(DetectorDeIlha.Ilhas.MACACOS):
		var bussola: Control = _hud.ligar_bussola(progressao, _ilhas.caixas[DetectorDeIlha.Ilhas.MACACOS], jogador_local)
		bussola.set("caixas", _ilhas.caixas)
		if _ilhas.caixas.has(DetectorDeIlha.Ilhas.COMERCIO):
			bussola.set("caixa_comercio", _ilhas.caixas[DetectorDeIlha.Ilhas.COMERCIO])
		if _ilhas.caixas.has(DetectorDeIlha.Ilhas.QUARTA):
			var destinos: Array = [["ilha_quarta", DetectorDeIlha.Ilhas.QUARTA, _ilhas.caixas[DetectorDeIlha.Ilhas.QUARTA]]]
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.QUINTA):
				destinos.append(["ilha_quinta", DetectorDeIlha.Ilhas.QUINTA, _ilhas.caixas[DetectorDeIlha.Ilhas.QUINTA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.SEXTA):
				destinos.append(["ilha_sexta", DetectorDeIlha.Ilhas.SEXTA, _ilhas.caixas[DetectorDeIlha.Ilhas.SEXTA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.SETIMA):
				destinos.append(["ilha_setima", DetectorDeIlha.Ilhas.SETIMA, _ilhas.caixas[DetectorDeIlha.Ilhas.SETIMA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.OITAVA):
				destinos.append(["ilha_oitava", DetectorDeIlha.Ilhas.OITAVA, _ilhas.caixas[DetectorDeIlha.Ilhas.OITAVA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.NONA):
				destinos.append(["ilha_nona", DetectorDeIlha.Ilhas.NONA, _ilhas.caixas[DetectorDeIlha.Ilhas.NONA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA):
				destinos.append(["ilha_decima", DetectorDeIlha.Ilhas.DECIMA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_PRIMEIRA):
				destinos.append(["ilha_decima_primeira", DetectorDeIlha.Ilhas.DECIMA_PRIMEIRA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_PRIMEIRA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_SEGUNDA):
				destinos.append(["ilha_decima_segunda", DetectorDeIlha.Ilhas.DECIMA_SEGUNDA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_SEGUNDA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_TERCEIRA):
				destinos.append(["ilha_decima_terceira", DetectorDeIlha.Ilhas.DECIMA_TERCEIRA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_TERCEIRA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_QUARTA):
				destinos.append(["ilha_decima_quarta", DetectorDeIlha.Ilhas.DECIMA_QUARTA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_QUARTA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_QUINTA):
				destinos.append(["ilha_decima_quinta", DetectorDeIlha.Ilhas.DECIMA_QUINTA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_QUINTA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_SEXTA):
				destinos.append(["ilha_decima_sexta", DetectorDeIlha.Ilhas.DECIMA_SEXTA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_SEXTA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_SETIMA):
				destinos.append(["ilha_decima_setima", DetectorDeIlha.Ilhas.DECIMA_SETIMA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_SETIMA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_OITAVA):
				destinos.append(["ilha_decima_oitava", DetectorDeIlha.Ilhas.DECIMA_OITAVA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_OITAVA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.DECIMA_NONA):
				destinos.append(["ilha_decima_nona", DetectorDeIlha.Ilhas.DECIMA_NONA, _ilhas.caixas[DetectorDeIlha.Ilhas.DECIMA_NONA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.VIGESIMA):
				destinos.append(["ilha_vigesima", DetectorDeIlha.Ilhas.VIGESIMA, _ilhas.caixas[DetectorDeIlha.Ilhas.VIGESIMA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.VIGESIMA_PRIMEIRA):
				destinos.append(["ilha_vigesima_primeira", DetectorDeIlha.Ilhas.VIGESIMA_PRIMEIRA, _ilhas.caixas[DetectorDeIlha.Ilhas.VIGESIMA_PRIMEIRA]])
			if _ilhas.caixas.has(DetectorDeIlha.Ilhas.VIGESIMA_SEGUNDA):
				destinos.append(["ilha_vigesima_segunda", DetectorDeIlha.Ilhas.VIGESIMA_SEGUNDA, _ilhas.caixas[DetectorDeIlha.Ilhas.VIGESIMA_SEGUNDA]])
			bussola.set("destinos", destinos)
	# Desenho por distância das ilhas JÁ montadas: longe = blocos + copas; fora de vista, nada. O chão (relevo, fundo) é de todas.
	_lod = LodDasIlhas.new()
	_lod.name = "LodDasIlhas"
	_lod.jogador_de = jogador_local
	add_child(_lod)
	_lod.preparar(_ilhas.caixas)
	_lod.registrar(por_ilha)
	_zona_de_combate = ZonaDeCombate.new()          # em combate: desenho curto e criaturas fora da zona latentes (10/11/2026)
	_zona_de_combate.name = "ZonaDeCombate"
	_zona_de_combate.jogador_de = jogador_local
	_zona_de_combate.raid = raid
	_zona_de_combate.lod = _lod
	add_child(_zona_de_combate)
	_nivel_dos_inimigos = NivelDosInimigos.new()      # inimigos comuns do mapa nunca ficam abaixo do jogador (10/11/2026)
	_nivel_dos_inimigos.name = "NivelDosInimigos"
	add_child(_nivel_dos_inimigos)
	_nivel_dos_inimigos.ligar(progressao, _ilhas.caixas)
	_perfil = PerfilGrafico.new()
	_perfil.name = "PerfilGrafico"
	_perfil.raiz_do_mapa = raiz_do_mapa
	_perfil.streaming = _streaming
	add_child(_perfil)
	# AGORA as peças: o que não é de ilha nenhuma e a ilha do spawn (e, em testes, todas).
	_spawn_do_mapa = mapa["spawn"]["posicao"]
	var onde_nascer := _onde_nascer(mapa["spawn"]["posicao"])
	await _streaming.carregar_inicial(onde_nascer, _carregar_tudo())
	# Barcos comprados no vendedor (10/10/2026) atracam no cais dele — depois que os NPCs
	# e o cenário entram na física (a frota espera um quadro).
	_navegacao.ligar_frota(progressao)

	await MonitorDeCarga.etapa("Nascimento do jogador")
	_jogadores = Node3D.new()
	_jogadores.name = "Players"
	add_child(_jogadores)
	if _e_sala_de_historia():
		_ligar_coop()
	# Adiado pelo mesmo motivo do `Main`: criar o corpo no meio do `_ready` da
	# cena deixa a árvore "busy" para o que o Player monta no próprio `_ready`.
	preload("res://src/historia/missoes/inicio_da_jornada.gd").ligar(self)
	_nascer_jogador.call_deferred(onde_nascer)


## Frutas que o dono quer à mão para TESTAR (30/10/2026): em build de desenvolvimento COM janela, o inventário já traz `frutas_de_teste()`
## (idempotente: só completa até a quantidade, não acumula a cada abertura). Fora do jogo de verdade (exportado) e fora dos testes headless, que
## partem de inventário vazio. Desde 18/11/2026 só com `SOP_FRUTAS_DE_TESTE=1` (antes, ligado por padrão). Grava no save do jogador, como qualquer ganho de item.
## 08/11/2026 (pedido do dono): 10 de CADA fruta importada do Mine Piece — as traduções nativas, a Goro e as que rodam pelo fluxo do mod.
const QUANTIDADE_DE_TESTE := 10

## Vida e energia regeneram nesta vez a velocidade da regra original (08/11/2026, pedido do dono). Ver `HealthController.fator_de_regeneracao`.
const REGENERACAO_DA_HISTORIA := 3.0


static func frutas_de_teste() -> Dictionary:
	var saida := {}
	var ids: Array[String] = CatalogoFrutasMinePiece.ids()
	ids.append(PerfilDeFrutas.GORO_MINE_PIECE)
	ids.append_array(PerfilDeFrutas.frutas_so_do_mod())
	for id in ids:
		saida[id] = QUANTIDADE_DE_TESTE
	return saida


## O que o jogo DAVA ao entrar entre 24/11 e 19/12/2026 (até 3 de cada). Retirado a pedido do dono: agora compra-se
## na loja. A lista fica para limpar os saves que já as receberam (`retirar_frutas_dadas`).
static func frutas_refatoradas_de_teste() -> Dictionary:
	var saida := {}
	for id: String in CatalogoFrutasMinePiece.REFATORADAS:
		saida[id] = 3
	for id: String in FRUTAS_DA_IDENTIDADE_VISUAL:
		saida[id] = 3
	return saida


## Frutas do Mine Piece que ganharam identidade visual própria (missão de 12/12/2026: kits nativos Z/X/C/V e pele visual) e ficam no inventário
## de teste do dono para playtest. Só entram as que a loja vende (`dar_fruta_de_teste` ignora o resto).
const FRUTAS_DA_IDENTIDADE_VISUAL: Array[String] = [
	"neko_neko_leopard", "neko_neko_sabertiger", "uo_uo_seiryu", "ryu_ryu_brachiosaurus", "ryu_ryu_pachycephalosaurus", "ryu_ryu_pteranodon",
	"aro_aro", "supa_supa", "batto_batto", "imu", "kiro_kiro", "horo_horo", "soru_soru", "hito_hito_daibutsu", "bisu_bisu", "kage_kage", "uta_uta", "zushi_zushi"]


## A espada da esgrima no inventário do dono para testar (17/12/2026). Só em build de desenvolvimento com janela; dada uma vez por save.
## GATILHO: antes de publicar o jogo ou quando a espada ganhar um jeito de ser obtida, tirar esta entrega.
func _dar_espada_de_teste() -> void:
	if OS.is_debug_build() and DisplayServer.get_name() != "headless":
		dar_espada_de_teste(progressao)


static func dar_espada_de_teste(prog: ProgressaoDoPersonagem) -> void:
	var id := ItensDoRemaster.ESPADA_DE_TESTE
	if prog.espadas_compradas.has(id):
		return
	prog.espadas_compradas.append(id)
	prog.equipamentos["espada"] = true
	prog.espada_modelo = id
	prog.equipar_espada(true)
	prog.mudou.emit()


## Tira UMA vez por personagem as frutas que o login entregava. A fruta já comida fica. Devolve true se limpou agora.
static func retirar_frutas_dadas(prog: ProgressaoDoPersonagem) -> bool:
	var marca := prog.dados_de("limpeza")
	if bool(marca.get("v2", false)):
		return false
	marca["v2"] = true
	prog.sistemas["limpeza"] = marca
	var dadas := frutas_refatoradas_de_teste()
	for id: String in dadas:
		prog.remover_akuma(id, int(dadas[id]))
	prog.mudou.emit()
	return true


func _dar_frutas_de_teste() -> void:
	if OS.is_debug_build() and DisplayServer.get_name() != "headless":
		retirar_frutas_dadas(progressao)
	# 18/11/2026 (pedido do dono): ninguém começa com frutas dadas. Só com `SOP_FRUTAS_DE_TESTE=1` (e build de desenvolvimento) para quem precisa testar.
	if not OS.is_debug_build() or DisplayServer.get_name() == "headless" or OS.get_environment("SOP_FRUTAS_DE_TESTE") != "1":
		return
	var frutas := frutas_de_teste()
	for id: String in frutas:
		progressao.dar_fruta_de_teste(id, int(frutas[id]))


## Testes e o modo `SOP_CARREGAR_TUDO=1` montam TODAS as ilhas na entrada (como antes da carga por distância, 28/10/2026). Sem janela
## (headless) o padrão é carregar tudo, para os testes antigos não dependerem de onde o jogador está; `carregar_tudo_forcado` = 0
## liga a carga por distância num teste.
static var carregar_tudo_forcado := -1


static func _carregar_tudo() -> bool:
	if carregar_tudo_forcado >= 0:
		return carregar_tudo_forcado == 1
	return OS.get_environment("SOP_CARREGAR_TUDO") == "1" or DisplayServer.get_name() == "headless"


## Liga os sistemas a UMA ilha recém-montada (`StreamingDeIlhas`): cada um recebe só as peças dela. Corrotina.
func _ligar_ilha(id: String, sub: Dictionary) -> void:
	var bib := MapaMontador.biblioteca_em_uso()
	var raiz := _raiz_do_mapa
	var entidades: Array = []
	var criaturas: Array = []      # povoamento por ilha (10/11/2026): só a ilha do jogador tem criaturas ativas
	_subs_de_ilha[id] = sub
	await MonitorDeCarga.etapa("Companhia e navegação (navios)")
	_companhia.ligar_no_mapa(raiz, sub, bib)
	_navegacao.ligar_no_mapa(raiz, sub, bib)
	await MonitorDeCarga.etapa("NPCs")
	var n0 := _npcs.npcs.size()
	_npcs.ligar_no_mapa(raiz, sub, bib)
	entidades.append_array(_npcs.npcs.slice(n0))
	if casas != null:
		casas.ligar_no_mapa(raiz, sub, bib)
	if props_dos_macacos != null:
		props_dos_macacos.ligar_no_mapa(raiz, sub)      # cachos, totens e fruto dourado das missões da Ilha dos Macacos
	await MonitorDeCarga.etapa("Inimigos do mapa")
	for inimigo in InimigoDoMapa.ligar_no_mapa(raiz, sub, bib):
		inimigo.derrotado.connect(_ao_derrotar_inimigo)
		entidades.append(inimigo)
		criaturas.append(inimigo)
	# Bestas colocadas pelo editor ganham rotina/combate, preservando o mapa salvo.
	await MonitorDeCarga.etapa("Bestas do mar")
	for besta in preload("res://src/historia/bestas_mar/populacao.gd").ligar(raiz, sub, bib, jogador_local, _relevo_marinho):
		besta.connect("morreu", _ao_abater_besta)
		criaturas.append(besta)
	# O boneco de duelo posto pela loja (aba "inimigos") luta de verdade e renasce.
	await MonitorDeCarga.etapa("Bonecos de duelo e bandidos")
	for ninho in NinhoDeInimigo.ligar_no_mapa(raiz, sub, bib, jogador_local):
		ninho.derrotado.connect(_ao_derrotar_lutador)
		entidades.append(ninho)
		criaturas.append(ninho)
	# Personagens do East Blue (Mine Piece, 17/10/2026): peças da loja com o comportamento
	# "mine_piece" viram personagens com a IA do mod (docs/EAST_BLUE_PLANO.md).
	await MonitorDeCarga.etapa("Personagens do Mine Piece (East Blue)", "modelos 3D e a IA do mod de cada um")
	for pers in PersonagensEastBlue.ligar_no_mapa(raiz, sub, bib):
		pers.derrotado.connect(_ao_derrotar_personagem_east_blue)
		entidades.append(pers)
		criaturas.append(pers)
	await MonitorDeCarga.etapa("Animais, pomar e coleta de madeira")
	if _deve_povoar(id):
		_animais.ligar(raiz, sub, bib, id, _caixa_da_ilha(id))
	else:
		_animais_pendentes[id] = true
	if _animais.jogador == null:
		var j := jogador_local()
		if j != null:
			_animais.definir_jogador(j)
	_latentes[id] = criaturas
	if not _deve_povoar(id):
		for c in criaturas:
			Povoamento.latente(c, true)
	_pomar.ligar(raiz, sub, bib, id)
	_coleta.ligar(raiz, sub, bib, progressao, _pomar)
	# Desenho por distância: ilha longe = relevo + blocos + copas; fora de vista, nada.
	await MonitorDeCarga.etapa("Desenho por distância (LOD)", "esconde o que está longe do jogador")
	if not id.is_empty():
		_lod.ligar_ilha(id, raiz, sub["pecas"], bib, _ilhas.caixas)
	_lod.registrar(entidades)
	if _perfil != null:
		_perfil.cobrir(raiz)


# --------------------------------------------------------------------------- povoamento por ilha (10/11/2026)
## Pedido do dono: "o spawn das criaturas fica restrito à ilha em que o jogador se encontra". Criaturas (inimigos, bonecos de duelo,
## personagens do East Blue, bestas, animais, spawn natural) só existem ATIVAS na ilha do jogador; as das outras ilhas montadas ficam
## latentes (`Povoamento`) e os animais nem são criados. Ao trocar de ilha, as da antiga ficam latentes e as da nova acordam.
## Sem restrição quando o mapa não tem ilhas (testes, editor) ou na carga total (`_carregar_tudo`, sem distância).
static var povoamento_por_ilha := true
var _povoada := ""
var _latentes := {}               # id da ilha → criaturas que ela criou
var _subs_de_ilha := {}           # id da ilha → sub-mapa (para criar os animais quando o jogador chegar)
var _animais_pendentes := {}      # id da ilha → true (animais ainda não criados)


func _restringe_por_ilha() -> bool:
	return povoamento_por_ilha and not _carregar_tudo() and _streaming != null


func _deve_povoar(id: String) -> bool:
	return not _restringe_por_ilha() or id.is_empty() or id == _povoada


## Chamado pelo detector quando o jogador passa a estar numa ilha (a primeira vez inclusive).
func trocar_povoada(novo: String) -> void:
	if not _restringe_por_ilha() or novo.is_empty() or novo == _povoada:
		return
	var antigo := _povoada
	_povoada = novo
	var bib := MapaMontador.biblioteca_em_uso()
	if not antigo.is_empty():
		_ia_inimigos.cancelar_fila()
		for c in _latentes.get(antigo, []):
			Povoamento.latente(c, true)
		var sub_antiga: Dictionary = _subs_de_ilha.get(antigo, {})
		if not sub_antiga.is_empty() and not _animais_pendentes.has(antigo):
			var ids: Array = []
			for p: Dictionary in sub_antiga.get("pecas", []):
				ids.append(p["id"])
			_animais.descarregar_ilha(antigo, ids)
			_animais_pendentes[antigo] = true
	var j := jogador_local()
	_ia_inimigos.ativar_em_lotes(_latentes.get(novo, []), j.global_position if j != null else Vector3.ZERO)
	if _animais_pendentes.has(novo) and _subs_de_ilha.has(novo):
		_animais_pendentes.erase(novo)
		_animais.ligar(_raiz_do_mapa, _subs_de_ilha[novo], bib, novo, _caixa_da_ilha(novo))
	if spawn_natural != null:
		spawn_natural.ilha_unica = novo


## Placa da ilha (para os animais que vivem na ilha toda). Vazia = mapa sem ilhas.
func _caixa_da_ilha(id: String) -> Rect2:
	return _streaming.caixas.get(id, Rect2()) if _streaming != null and not id.is_empty() else Rect2()


func ilha_povoada() -> String:
	return _povoada


## Tira a ilha dos sistemas ANTES de os nós dela serem liberados: as listas deixam de apontar para eles na hora.
func _desligar_ilha(id: String, ids_das_pecas: Array, nos: Array) -> void:
	if id.is_empty():
		return
	var da_ilha := {}
	for n in nos:
		if is_instance_valid(n):
			da_ilha[n.get_instance_id()] = true
	# Um nó é da ilha se ele ou um ancestral (até a raiz do mapa) está entre os que ela criou: as plantas de coleta, por exemplo, são
	# filhas das peças.
	var dela := func(n: Node) -> bool:
		var x := n
		while x != null and x != _raiz_do_mapa:
			if da_ilha.has(x.get_instance_id()):
				return true
			x = x.get_parent()
		return false
	_lod.descarregar_ilha(id)
	_latentes.erase(id)
	_subs_de_ilha.erase(id)
	if not _animais_pendentes.has(id):
		_animais.descarregar_ilha(id, ids_das_pecas)
	_animais_pendentes.erase(id)
	_pomar.descarregar_ilha(id)
	_npcs.npcs.assign(_npcs.npcs.filter(func(n: NpcDaIlha) -> bool: return is_instance_valid(n) and not dela.call(n)))
	_navegacao.barcos.assign(_navegacao.barcos.filter(func(b: CharacterBody3D) -> bool: return is_instance_valid(b) and not dela.call(b)))
	_coleta.plantas.assign(_coleta.plantas.filter(func(pl: Node) -> bool: return is_instance_valid(pl) and not dela.call(pl)))


## O barco que o jogador está pilotando impede a descarga da ilha onde está (e a do jogador nunca sai: a distância já garante).
func ilha_carregada(id: String) -> bool:
	return _streaming != null and _streaming.esta_carregada(id)


## Garante a ilha montada (corrotina): quem teletransporta o jogador para longe chama antes.
func garantir_ilha(id: String) -> void:
	if _streaming != null:
		await _streaming.garantir(id)


func _exit_tree() -> void:
	# O local NÃO é gravado aqui: neste ponto o jogador já saiu da árvore, `global_position` volta (0,0,0) e o save da Ilha dos Macacos era
	# sobrescrito por "ilha inicial, 0,0,0" (achado em 22/11/2026 abrindo e fechando o jogo de verdade). Quem grava: `_antes_de_sair` (tree_exiting).
	DanoDaHistoria.fator = 1.0
	DanoDaHistoria.fator_recebido = 1.0
	MapaMontador.sem_geometria_do_terreno = false      # o editor de mapa edita a peça lisa: nunca sem geometria


## Teste automatizado (`tools/dev_tests/…`) NÃO fica esperando a tela de escolha de corpo: ela bloqueava 263 testes que iniciam a história com progresso novo
## (15/11/2026). Escolhe sozinho o corpo de `corpo_de_teste` e SALVA no progresso, como a tela faria. O teste da própria tela liga `exigir_escolha_de_corpo`
## para ver a interface real. Fora de teste a entrada aparece em toda visita, com a aparência salva e os botões Jogar/Customizar.
static var exigir_escolha_de_corpo := false
static var corpo_de_teste := "masculino"


func _escolher_corpo() -> bool:
	if not exigir_escolha_de_corpo and GameFlow.executando_teste_automatizado():
		if progressao.corpo.is_empty():
			progressao.corpo = corpo_de_teste if corpo_de_teste in ProgressaoDoPersonagem.CORPOS else "masculino"
			progressao.salvar(caminho_do_progresso())
		return true
	var tela := preload("res://src/ui/entrada_historia.gd").new()
	tela.corpo = progressao.corpo
	tela.tom_de_pele = progressao.tom_de_pele
	tela.aparencia = progressao.aparencia.duplicate()
	if progressao.corpo.is_empty():       # só quem está começando: o save existente mantém a cara que tem
		var Ap := preload("res://src/player/aparencia_historia.gd")
		tela.tom_de_pele = Ap.TOM_DO_NOVO
		tela.aparencia = Ap.PERSONAGEM_NOVO.duplicate()
	add_child(tela)
	while true:
		var tipo: String = await tela.escolheu
		if tipo.is_empty():
			tela.queue_free()
			MonitorDeCarga.terminar()
			GameFlow.back_to_menu.call_deferred()
			return false
		if Prontos.por_id(tipo) != null:
			perfil_ativo = tipo
			progressao = ProgressaoDoPersonagem.carregar(caminho_do_progresso())
			Prontos.por_id(tipo).preparar(progressao)
			if progressao.salvar(caminho_do_progresso()) == OK:
				tela.queue_free()
				return true
			perfil_ativo = ""
			progressao = ProgressaoDoPersonagem.carregar(caminho_do_progresso())
			tela.mostrar_erro()
			continue
		var corpo_anterior := progressao.corpo
		var tom_anterior := progressao.tom_de_pele
		var aparencia_anterior := progressao.aparencia.duplicate()
		progressao.corpo = tipo
		progressao.tom_de_pele = tela.tom_de_pele
		progressao.aparencia = ProgressaoDoPersonagem.AparenciaHistoria.normalizar(tela.aparencia)
		if progressao.salvar(caminho_do_progresso()) == OK:
			tela.queue_free()
			return true
		progressao.corpo = corpo_anterior
		progressao.tom_de_pele = tom_anterior
		progressao.aparencia = aparencia_anterior
		tela.mostrar_erro()
	return false


## Onde o jogador nasce: o último chão gravado no save (se a ilha ainda existe no mapa e o ponto está nela), senão o spawn do mapa.
## Teste que escolhe a ilha (`ilha_de_teste`) ou força o save não usa isto: ele leva o jogador para onde precisa.
func _onde_nascer(spawn: Vector3) -> Vector3:
	var l := progressao.local_salvo
	if l.is_empty() or not ilha_de_teste.is_empty():
		return spawn
	var p := Vector3(float(l["x"]), float(l["y"]), float(l["z"]))
	if not _ilhas.caixas.has(str(l["ilha"])) or Ilhas_ilha_em(p) != str(l["ilha"]):
		return spawn
	return p + Vector3.UP * 0.3


func Ilhas_ilha_em(p: Vector3) -> String:
	return DetectorDeIlha.Ilhas.ilha_em(_ilhas.caixas, p)


const INTERVALO_DO_LOCAL := 10.0
## Chegar a uma ilha NOVA grava na hora (1 s de checagem): não depende de o jogo fechar direito nem de esperar o relógio de 10 s.
const CHECAGEM_DE_ILHA := 1.0
## Além da placa ainda conta como "na ilha" (praia/costa): a placa exata deixava o morro e a praia de fora e o save ficava na ilha ANTERIOR (22/11/2026).
const MARGEM_DO_LOCAL := 8.0
var _relogio_do_local := INTERVALO_DO_LOCAL
var _relogio_da_ilha := CHECAGEM_DE_ILHA


## Grava onde o jogador está, se estiver NUMA ILHA e em pé no chão (no mar/barco/ar o último chão firme é mantido).
## `fechando`: no fechamento da janela grava mesmo no ar (um salto no último instante não pode custar a ilha inteira).
func gravar_local(fechando := false) -> void:
	var j := jogador_local()
	if j == null or not j.is_inside_tree() or progressao == null or _reiniciando_campanha or (not fechando and not j.is_on_floor()):
		return
	var id := DetectorDeIlha.Ilhas.ilha_em(_ilhas.caixas, j.global_position, MARGEM_DO_LOCAL)
	if id.is_empty():
		return
	var p := j.global_position
	# Fora da placa (praia): leva o ponto para dentro dela, senão o jogador nasceria na água.
	var caixa: Rect2 = _ilhas.caixas[id]
	if DetectorDeIlha.Ilhas.distancia(caixa, p) > 0.0:
		var dentro := Vector2(p.x, p.z).clamp(caixa.position + Vector2.ONE, caixa.end - Vector2.ONE)
		p = Vector3(dentro.x, p.y, dentro.y)
	progressao.local_salvo = {"ilha": id, "x": p.x, "y": p.y, "z": p.z}
	progressao.salvar(caminho_do_progresso())


func _process(delta: float) -> void:
	if not progresso_forcado.is_empty():
		return
	_relogio_do_local -= delta
	if _relogio_do_local <= 0.0:
		_relogio_do_local = INTERVALO_DO_LOCAL
		gravar_local()
	_relogio_da_ilha -= delta
	if _relogio_da_ilha <= 0.0:
		_relogio_da_ilha = CHECAGEM_DE_ILHA
		_gravar_se_mudou_de_ilha()


func _gravar_se_mudou_de_ilha() -> void:
	var j := jogador_local()
	if j == null or progressao == null or not j.is_on_floor():
		return
	var id := DetectorDeIlha.Ilhas.ilha_em(_ilhas.caixas, j.global_position, MARGEM_DO_LOCAL)
	if not id.is_empty() and str(progressao.local_salvo.get("ilha", "")) != id:
		gravar_local()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and progresso_forcado.is_empty():
		gravar_local(true)
	elif what == NOTIFICATION_READY:
		tree_exiting.connect(_antes_de_sair)


## `tree_exiting` sai ANTES dos filhos (o jogador ainda está na árvore): troca de cena e `quit()` também gravam o local.
func _antes_de_sair() -> void:
	if progresso_forcado.is_empty():
		gravar_local(true)


func _nascer_jogador(posicao: Vector3) -> void:
	var jogador: Player
	if _spawner_coop != null:                                    # sala de rede: o anfitrião nasce pelo spawner (os convidados o veem) e ganha o combate depois
		jogador = _spawner_coop.spawn(_dados_de_spawn(multiplayer.get_unique_id(), posicao, progressao.corpo, progressao.tom_de_pele, progressao.aparencia, "", progressao.para_dict())) as Player
		instalar_combate_direcional(jogador)
	else:
		jogador = colocar_civil(_jogadores, multiplayer.get_unique_id(), posicao, progressao.corpo, progressao.tom_de_pele, progressao.aparencia)
	aplicar_progressao(jogador, progressao, true)
	if Prontos.por_id(perfil_ativo) != null:
		Prontos.por_id(perfil_ativo).vestir(jogador)
	if _animais != null:
		_animais.definir_jogador(jogador)
	if not ilha_de_teste.is_empty():
		# O raio até o chão precisa da física já com as peças do mapa.
		await get_tree().physics_frame
		await get_tree().physics_frame
		ir_a_ilha(ilha_de_teste, true)
	_terminar_carga()


## Esta cena é a SALA de rede do Modo História (o anfitrião)? Offline (história sozinha) continua exatamente como antes.
func _e_sala_de_historia() -> bool:
	return GameFlow.modo_da_sala == "historia" and GameFlow.mode == GameFlow.Mode.HOST and multiplayer.has_multiplayer_peer() and multiplayer.is_server() \
		and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer


func _ligar_coop() -> void:
	_ligar_acoes_do_convidado.call_deferred()
	_spawner_coop = ligar_spawner(self, _jogadores)
	multiplayer.peer_disconnected.connect(_convidado_saiu)
	var espelho := EspelhoDeEntidades.new()                      # inimigos e NPCs do mapa: os convidados os veem se mexer (etapa 2a)
	espelho.name = "EspelhoDeEntidades"
	espelho.raiz = _raiz_do_mapa
	add_child(espelho)
	var dele := preload("res://src/historia/inimigos_do_convidado.gd").new()      # inimigos de missão do convidado: aqui se veem e se acertam
	dele.name = "InimigosDoConvidado"
	add_child(dele)
	print("[ModoHistoria] sala de co-op aberta: convidados nascem em %s" % str(_jogadores.get_path()))


static func _dados_de_spawn(id: int, posicao: Vector3, corpo: String, tom, aparencia: Dictionary, fruta := "", ficha: Dictionary = {}) -> Dictionary:
	return {"ficha": ficha, "id": id, "pos": [posicao.x, posicao.y, posicao.z], "corpo": corpo, "tom": tom, "aparencia": aparencia, "fruta": fruta}


## Chamado pelo `GameFlow` quando um convidado pede para nascer (ele manda o corpo, o tom e a aparência do próprio save). Só o servidor.
func nascer_convidado(id: int, corpo: String, tom, aparencia: Dictionary, fruta := "", ficha: Dictionary = {}) -> Node:
	if _spawner_coop == null or _jogadores.has_node(str(id)):
		return null
	var base := _spawn_do_mapa if _spawn_do_mapa != Vector3.INF else Vector3(0.0, 4.0, 0.0)
	var anfitriao := jogador_local()
	if anfitriao != null:
		base = anfitriao.global_position                       # nasce ao lado de quem hospeda
	var lado := Vector3(1.5 + randf() * 1.5, 0.5, randf_range(-1.5, 1.5))
	print("[ModoHistoria] convidado %d nasce" % id)
	# 1) o convidado já está pronto: passa a ver quem já existe; 2) nasce; 3) o recém-nascido aparece para todos os prontos (e para ele mesmo).
	_prontos_coop.append(id)
	for n in _jogadores.get_children():
		_mostrar_para(n, id)
	var fruta_ok := fruta if fruta.length() <= 64 and fruta.is_valid_identifier() else ""      # o servidor não confia no cliente: só um identificador simples
	var novo := _spawner_coop.spawn(_dados_de_spawn(id, base + lado, corpo, tom, aparencia, fruta_ok, ficha))
	for pronto in _prontos_coop:
		_mostrar_para(novo, pronto)
	if VilaDestruida.esta(progressao):
		get_node("EspelhoDeEntidades").vila_destruida.rpc_id(id)
	if not ProgressaoDoPersonagem.Consequencias.perdidas(progressao).is_empty():
		get_node("EspelhoDeEntidades").crises_perdidas.rpc_id(id, ProgressaoDoPersonagem.Consequencias.perdidas(progressao))
	for crise in ProgressaoDoPersonagem.Consequencias.armadas(progressao):
		get_node("EspelhoDeEntidades").aviso_de_crise.rpc_id(id, get_node("VigiaDeCrises").anuncio(crise))
	return novo


const AvisoDeCrise := preload("res://src/ui/aviso_de_crise.gd")
func _avisar_crise(texto: String, do_convidado := "") -> void:
	AvisoDeCrise.mostrar(self, texto)
	_avisar_crise_ao_convidado(texto if do_convidado.is_empty() else do_convidado)


func _avisar_crise_ao_convidado(texto: String) -> void:
	var e := get_node_or_null("EspelhoDeEntidades")
	if e != null and multiplayer.has_multiplayer_peer() and multiplayer.is_server():
		for id in _prontos_coop:
			e.aviso_de_crise.rpc_id(id, texto)


func _mostrar_para(jogador: Node, peer: int) -> void:
	var sync := jogador.get_node_or_null("Sync") as MultiplayerSynchronizer if jogador != null else null
	if sync != null and peer != 1:
		sync.set_visibility_for(peer, true)


## Dano e ritmo do golpe do convidado (PROVISÓRIOS: o dono ajusta no playtest) e o alcance que o servidor aceita (maior que o do clique, por causa da latência).
const XP_POR_GOLPE_DO_CONVIDADO := 2                         # PROVISÓRIO: dono escolheu "XP próprio" (30/11); valores a calibrar no playtest
const XP_POR_DERROTA_DO_CONVIDADO := 10
const DANO_DO_CONVIDADO := 12.0
const ALCANCE_DO_CONVIDADO := 4.0
const RITMO_DO_CONVIDADO_MS := 400
var _golpes_coop := {}                                         # id → msec do último golpe aceito


## O convidado `id` bateu na entidade `chave`. O servidor NÃO confia no cliente: o jogador precisa existir, estar perto e respeitar o ritmo.
## Conversa de convidado com NPC (04/12/2026): imortal só com NPC a ≤ `ConversaComNpc.ALCANCE_DO_SERVIDOR` da cópia DO SERVIDOR, por prazo curto.
func conversa_de_convidado(id: int, conversando: bool) -> bool:
	var jogador := _jogadores.get_node_or_null(str(id)) as Node3D if _jogadores != null else null
	return ConversaComNpc.pedido_do_convidado(jogador, conversando)


func golpe_de_convidado(id: int, chave: String) -> bool:
	var jogador := _jogadores.get_node_or_null(str(id)) as Node3D if _jogadores != null else null
	var no: Node3D = null
	if chave.length() < 256 and not chave.begins_with("/") and not chave.contains(".."):
		if chave.begins_with("~"):
			no = get_node_or_null(NodePath(chave.substr(1))) as Node3D        # criatura de tempo de jogo fora da raiz do mapa
		elif _raiz_do_mapa != null:
			no = _raiz_do_mapa.get_node_or_null(NodePath(chave)) as Node3D
	if jogador == null or no == null or not no.has_method("take_damage"):
		return false
	var agora := Time.get_ticks_msec()
	if agora - int(_golpes_coop.get(id, -100000)) < RITMO_DO_CONVIDADO_MS:
		return false
	if jogador.global_position.distance_to(no.global_position) > ALCANCE_DO_CONVIDADO:
		return false
	_golpes_coop[id] = agora
	var dir := (no.global_position - jogador.global_position)
	dir.y = 0.0
	var antes: Variant = no.get("health")
	no.take_damage(DANO_DO_CONVIDADO, jogador.global_position, dir.normalized() * 3.0, 0.25)
	var depois: Variant = no.get("health") if is_instance_valid(no) else 0.0
	var derrotou := (antes is float or antes is int) and float(antes) > 0.0 and (not is_instance_valid(no) or float(depois) <= 0.0)
	GameFlow.rpc_id(id, "_xp_do_coop", XP_POR_GOLPE_DO_CONVIDADO + (XP_POR_DERROTA_DO_CONVIDADO if derrotou else 0))      # o XP é decidido AQUI; o convidado só recebe e guarda no PC dele
	return true


func _convidado_saiu(id: int) -> void:
	_golpes_coop.erase(id)
	var acoes := get_node_or_null("AcoesDoConvidado")
	if acoes != null:
		acoes.liberar(id)                        # saiu com a mão no leme: o barco volta a ficar livre
	_prontos_coop.erase(id)
	var no := _jogadores.get_node_or_null(str(id)) if _jogadores != null else null
	if no != null:
		no.queue_free()


## Fim da carga: devolve o processamento da cena e fecha o monitor (resumo no console e em `user://carga/ultima_carga.txt`).
func _terminar_carga() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	MonitorDeCarga.terminar()


const Prontos := preload("res://src/historia/prontos/prontos.gd")
## "" = o personagem criado pelo jogador; senão o ID de um personagem pronto (save próprio).
static var perfil_ativo := ""


## Teste automatizado (`--script`) que já usou save de teste nunca mais toca o save real (24/12/2026): muitos testes limpam `progresso_forcado` antes de sair,
## e a gravação de saída apagou a campanha do dono.
static var _save_de_teste := ""


static func caminho_do_progresso() -> String:
	if not progresso_forcado.is_empty():
		_save_de_teste = progresso_forcado
		return progresso_forcado
	if not _save_de_teste.is_empty() and Engine.get_main_loop().get_script() != null:      # no jogo (editor de mapa) volta ao real
		return _save_de_teste
	var pronto: GDScript = Prontos.por_id(perfil_ativo)
	return pronto.PROGRESSO if pronto != null else PROGRESSO_PADRAO


func jogador_local() -> Player:
	if _jogadores == null or not multiplayer.has_multiplayer_peer():
		return null
	return _jogadores.get_node_or_null(str(multiplayer.get_unique_id())) as Player


## Status → corpo. `cheio` enche vida e energia (nascer); sem ele, ganhar Vida só
## aumenta o máximo e soma a diferença — tomar ponto não cura o que já apanhou.
static func aplicar_progressao(jogador: Player, prog: ProgressaoDoPersonagem, cheio := false) -> void:
	if jogador == null or prog == null:
		return
	JogadorDoMod.ligar(jogador, prog)        # conquistas e recompensa do Mine Piece (ver jogador_do_mod.gd)
	var hp_antes := jogador.max_health
	jogador.capacidades = prog.capacidades()
	# O nível do personagem no corpo: a condição "Nível mínimo" das skills do Builder.
	jogador.set_meta("nivel", prog.nivel)
	# Status (17/12/2026): combate multiplica soco/arma/espada (`CombatResolver`); as técnicas usam `fator_tecnica` (`FatorDeTecnica`), que no
	# estilo de luta e na espada é o de combate.
	jogador.set_meta("fator_combate", prog.fator_do_status("combate"))
	jogador.set_meta("fator_tecnica", prog.fator_do_status("combate" if prog.item_em_uso() in ["luta", "espada"] else "fruta"))
	jogador.set_meta("nivel_historia", prog.nivel)
	jogador.set_meta("armadura_veste", prog.pontos_de_armadura())      # ferro ou couro vestido (`Vestes`)
	var modelo := jogador.modelo_visual()
	if is_instance_valid(modelo) and modelo.get_meta("raca_id", "") != prog.raca:
		preload("res://src/historia/agua/visual_sharkman.gd").aplicar(modelo, prog.raca)
	equipar_fruta(jogador, prog.fruta_a_equipar())
	var ferramenta := jogador.get_node_or_null("FerramentaNaMao")
	if ferramenta == null:
		ferramenta = preload("res://src/historia/equipamentos/ferramenta_na_mao.gd").new()
		ferramenta.name = "FerramentaNaMao"
		jogador.add_child(ferramenta)
	ferramenta.progressao = prog
	var mosquete := jogador.get_node_or_null("MosqueteDoJogador")
	if mosquete == null:
		mosquete = preload("res://src/historia/equipamentos/mosquete_do_jogador.gd").new()
		mosquete.name = "MosqueteDoJogador"
		jogador.add_child(mosquete)
	mosquete.progressao = prog
	var arma := jogador.get_node_or_null("EspadaDaHistoria")
	if arma != null:
		arma.definir_escolha(prog.espada_modelo)
		if not arma.has_meta("ef_durabilidade"):
			arma.set_meta("ef_durabilidade", true)
			arma.acertou_com_lamina.connect(_ao_acertar_com_lamina.bind(prog, arma))
		if prog.item_em_uso() == "espada" and prog.lamina_ef != "":
			arma.aplicar_lamina_ef(prog.lamina_ef)      # lâmina do Epic Fight (10/11/2026)
			arma.definir_secundaria(prog.lamina_ef_sec)
		else:
			arma.limpar_lamina_ef()
			arma.aplicar(prog.item_em_uso() == "espada")
	var alimentacao := jogador.get_node_or_null("AlimentacaoVisual")
	if alimentacao != null:
		var provisoes = preload("res://src/historia/tripulantes/provisoes.gd")
		var quantidade: int = provisoes.quantidade_agua(prog) if prog.item_em_uso() == "agua" else provisoes.quantidade_comida(prog)
		var em_uso := prog.item_em_uso()
		var qual: String = provisoes.proxima_bebida(prog) if em_uso == "agua" else (provisoes.proxima_comida(prog) if em_uso == "comida" else "")
		alimentacao.equipar(em_uso, quantidade, qual)       # `qual`: o modelo voxel do alimento que vai ser consumido
	jogador.max_health = prog.hp_maximo()
	jogador.max_energy = prog.energia_maxima()

	if cheio:
		jogador.health = jogador.max_health
		jogador.energy = jogador.max_energy
	else:
		jogador.health = clampf(jogador.health + maxf(jogador.max_health - hp_antes, 0.0), 0.0, jogador.max_health)
		jogador.energy = minf(jogador.energy, jogador.max_energy)


## Põe (ou tira) a Akuma no Mi no corpo: a fruta em si, os números deste modo e a
## regeneração de energia da história. Ponto ÚNICO — o Player não sabe que modo é.
static func equipar_fruta(jogador: Player, id: String) -> void:
	if jogador == null:
		return
	id = str(ConteudoDoMod.MESMO_KIT.get(id, id))
	if ConteudoDoMod.fruta_em_branco(id):
		id = CatalogoFrutasMinePiece.LUTA          # fruta do mod sem golpes (19/12/2026): quem a tem luta com o combate básico
	var perfil: PerfilDeFrutas = null
	if not id.is_empty() and PERFIS_DE_FRUTA.has(id):
		perfil = load(PERFIS_DE_FRUTA[id]) as PerfilDeFrutas
	elif id == GoroGoroMinePiece.ID:
		# Tradução do Mine Piece (18/10/2026): técnicas no controlador, R/Z do mod.
		perfil = GoroGoroMinePiece.perfil()
	elif FrutasDoMod.contem(id):
		perfil = FrutasDoMod.perfil(id)
	elif CatalogoFrutasMinePiece.contem(id):
		perfil = CatalogoFrutasMinePiece.perfil(id)
	elif KitDoBuilder.e_do_builder(id):
		# Kit e frutas do Builder (06/10/2026): as skills publicadas, escala da história.
		perfil = KitDoBuilder.perfil_da_historia(id)
	elif not id.is_empty():
		# Frutas da arena (vendedor de frutas, 03/10/2026): o kit da arena na escala da história.
		perfil = PerfilDeFrutas.da_arena(id)
	if perfil != null:
		var problemas := perfil.problemas()
		if not problemas.is_empty():
			push_warning("[Modo História] perfil da fruta %s: %s" % [id, ", ".join(problemas)])
	jogador.perfil_de_frutas = perfil
	jogador._vida.fator_de_regeneracao = REGENERACAO_DA_HISTORIA
	# A regeneração da arena é percentual (0,5%/s): com energia 10 dá 0,05/s. O perfil
	# manda o número da história; 0 devolve a regra da arena.
	# Sem fruta ou com fruta do Mine Piece: a regeneração do mod, pelo nível (A9); as da arena e do Builder têm a sua.
	if perfil == null or perfil.fiel_ao_mod:
		jogador._vida.regen_energia_do_modo = float(jogador.max_energy) * preload("res://src/historia/status_do_jogador.gd").REGEN_DE_ENERGIA_PCT
		jogador._vida.regen_energia_mod_dobra_com_vida_cheia = true
	else:
		jogador._vida.regen_energia_do_modo = perfil.regen_de_energia
		jogador._vida.regen_energia_mod_dobra_com_vida_cheia = false
	var goro_mp := GoroGoroMinePiece.de(jogador)
	if id == GoroGoroMinePiece.ID and goro_mp == null:
		goro_mp = GoroGoroMinePiece.new()
		goro_mp.name = "GoroGoroMinePiece"
		jogador.add_child(goro_mp)
	elif id != GoroGoroMinePiece.ID and goro_mp != null:
		jogador.remove_child(goro_mp)   # sai já: a fruta seguinte não pode achá-lo
		goro_mp.queue_free()
	var fruta_mp := ControladorFrutaMinePiece.de(jogador)
	if fruta_mp != null and fruta_mp.fruta_id != id:
		jogador.remove_child(fruta_mp)
		fruta_mp.queue_free()
		fruta_mp = null
	if (FrutasDoMod.contem(id) or CatalogoFrutasMinePiece.contem(id)) and fruta_mp == null:
		# Fruta do mod: o jogador usa o FLUXO DO MOD (procedures traduzidas), sem skill builder nem executor
		# à mão (decisão do dono, 03/11/2026). As fichas antigas (`*_mine_piece`) seguem pelo controlador antigo.
		fruta_mp = ControladorFrutaDoMod.new() if FrutasDoMod.contem(id) else ControladorFrutaMinePiece.new()
		fruta_mp.name = "FrutaMinePiece"
		fruta_mp.fruta_id = id
		jogador.add_child(fruta_mp)
	CliqueDaLuta.ajustar(jogador, id)
	_aplicar_passiva_do_builder(jogador, id)
	if jogador.current_fruit_id != id:
		# Adiado como no nascimento: equipar mexe no modelo montado no `_ready`.
		jogador.call_deferred("equip_fruit", id)
	if not id.is_empty():
		jogador.combat_mode = "fruit"


## Passiva da fruta do Builder (06/12/2026, Riki Riki): corpo maior, mais dano causado, menos dano recebido. Só mexe no que ela mesma pôs: a escala de forma
## (Zoan) e a resistência de forma ficam como estavam em quem não tem passiva.
static func _aplicar_passiva_do_builder(jogador: Player, id: String) -> void:
	var nativa := AkumaRegras.passiva(id)         # Riki Riki (código nativo, 06/12/2026): corpo ×1,3, dano ×1,25, defesa 0,8
	var tem := not nativa.is_empty() or (not id.is_empty() and KitDoBuilder.e_do_builder(id) and SkillsPublicadas.fruta(id).has("passiva"))
	if tem:
		var pas: Dictionary = nativa if not nativa.is_empty() else SkillsPublicadas.passiva(id)
		jogador.set_meta("passiva_do_builder", true)
		jogador.set_meta("passiva_dano", float(pas.dano))
		jogador.set_meta("resistencia_de_forma", 1.0 / maxf(0.2, float(pas.defesa)))
		jogador.definir_escala_de_forma(float(pas.escala), float(pas.escala))
	elif jogador.has_meta("passiva_do_builder"):
		jogador.remove_meta("passiva_do_builder")
		jogador.remove_meta("passiva_dano")
		jogador.remove_meta("resistencia_de_forma")
		jogador.definir_escala_de_forma(1.0, 1.0)


## F8 › Corrida: o mesmo caminho do organizador (requisito, trava, prêmio).
## F8 › "Ir à Ilha dos Macacos": põe o jogador em terra, na ponta do píer (teste).
func _ir_a_ilha_dos_macacos() -> void:
	ir_a_ilha(DetectorDeIlha.Ilhas.MACACOS)


## Leva o jogador à borda oeste da placa da ilha `id`, no chão. `renascer_la`: o ponto
## de renascer passa a ser ali (o lançador de teste, `TesteDeIlha`). Devolve se levou.
func ir_a_ilha(id: String, renascer_la := false) -> bool:
	var j := jogador_local()
	var caixa: Rect2 = _ilhas.caixas.get(id, Rect2())
	if j == null or not caixa.has_area():
		push_warning("[Modo História] ilha \"%s\" não está no mapa" % id)
		return false
	# Ilha ainda não montada (carga por distância): monta primeiro e só então leva o jogador (senão cairia no vazio).
	if _streaming != null and not _streaming.esta_carregada(id):
		_ir_a_ilha_quando_montada(id, renascer_la)
		return true
	j.global_position = _ponto_de_chegada(id)
	j.velocity = Vector3.ZERO
	if renascer_la:
		j.ponto_de_renascimento = j.global_position
	return true


## O chão na borda oeste da placa da ilha `id` (6 m para dentro), 1,2 m acima: onde `ir_a_ilha` põe o jogador e onde ele renasce depois de morrer lá.
func _ponto_de_chegada(id: String) -> Vector3:
	var caixa: Rect2 = _ilhas.caixas.get(id, Rect2())
	var onde := Vector3(caixa.position.x + 6.0, 80.0, caixa.get_center().y)
	var ficha: Dictionary = DetectorDeIlha.Ilhas.TABELA.get(id, {})
	if ficha.has("chegada"):                      # navio-ilha: a borda da placa é mar
		var c: Vector2 = caixa.get_center() + (ficha["chegada"] as Vector2)
		onde = Vector3(c.x, 80.0, c.y)
	var hit := jogador_local().get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(onde, onde + Vector3.DOWN * 120.0, 1))
	return (hit["position"] if not hit.is_empty() else Vector3(onde.x, 0.0, onde.z)) + Vector3.UP * 1.2


## Morrer numa ilha NÃO volta o jogador à inicial (pedido do dono, 22/11/2026): o ponto de renascimento acompanha a ilha em que ele está. Na ilha inicial
## vale o spawn do mapa; nas demais, o ponto de chegada dela (a borda oeste, longe do chefe).
func _atualizar_renascimento(id: String) -> void:
	var j := jogador_local()
	if j == null or id.is_empty() or not _ilhas.caixas.has(id):
		return
	if id == DetectorDeIlha.Ilhas.INICIAL:
		if _spawn_do_mapa != Vector3.INF:
			j.ponto_de_renascimento = VilaDestruida.RENASCER if VilaDestruida.esta(progressao) else _spawn_do_mapa
		return
	j.ponto_de_renascimento = _ponto_de_chegada(id)


func _ir_a_ilha_quando_montada(id: String, renascer_la: bool) -> void:
	await _streaming.garantir(id)
	ir_a_ilha(id, renascer_la)


func _correr_pelo_f8() -> void:
	var r := corrida.pedir_largada()
	_hud.avisar(r if not r.is_empty() else "Valendo! Não dá para descer do caranguejo até o fim da corrida.")


## O boneco de duelo do mapa NÃO dá XP (decisão do dono, 30/09/2026): só o aviso.
## O BANDIDO dá XP (08/10/2026) e conta para a missão do Guarda da vila. Desde 18/10/2026 o
## O trecho "  ·  +N moedas" do aviso de abate ("" se não pagou).
static func _moedas_txt(moedas: int) -> String:
	return "  ·  +%d moeda%s" % [moedas, "" if moedas == 1 else "s"] if moedas > 0 else ""


## XP de TODO abate é a recompensa do Mine Piece (`Recompensa`), pela vida/força da vítima.
const Recompensa := preload("res://src/historia/recompensa_mine_piece.gd")


func _ao_derrotar_lutador(ninho: NinhoDeInimigo) -> void:
	if ninho.comportamento != NinhoDeInimigo.BANDIDO:
		_hud.avisar("Boneco de duelo derrotado  ·  volta em %d s" % roundi(InimigoDoMapa.tempo_de_renascer))
		return
	var fama := Recompensa.xp_de_abate(float(NinhoDeInimigo.VIDA_DO_BANDIDO))
	var nivel_dele := preload("res://src/ui/barras_de_criaturas.gd").nivel_de(ninho.boneco) if is_instance_valid(ninho.boneco) else 1
	var tipo := ProgressaoDoPersonagem.CurvaDeXp.COMUM
	var xp := progressao.previa_do_abate(nivel_dele, tipo)
	var moedas := progressao.ganhar_ouro_de_abate(nivel_dele, tipo)
	if is_instance_valid(ninho.boneco):
		XpFlutuante.sobre(ninho.boneco, "Bandido", xp)       # o XP no lugar do nome, no mundo
	var texto := "Bandido derrotado  ·  +%d XP" % xp + _moedas_txt(moedas)
	for id in progressao.contar_abate(NinhoDeInimigo.BANDIDO):
		var d := preload("res://src/historia/missoes/missoes.gd").dados(id)
		texto += "  ·  %s %d / %d" % [d["nome"], progressao.abates_da_missao(id), int(d["meta"])]
	# O aviso ANTES de somar o XP: se subir de nível, o "Level Up!" ganha da notificação.
	_hud.avisar(texto)
	registrar_ato("derrotar_bandido")
	progressao.ganhar_xp_de_abate(nivel_dele, tipo)
	_premiar_convidados(nivel_dele, tipo, [NinhoDeInimigo.BANDIDO], "derrotar_bandido")


## Missão do Guarda "Vencer a corrida dos caranguejos": vale o 1º lugar (o prêmio de
## moedas da corrida é outro: completar em até 5:00).
func _ao_terminar_corrida(resultado: Dictionary) -> void:
	if bool(resultado.get("completou", false)) and int(resultado.get("posicao", 0)) == 1:
		progressao.contar_abate("corrida")


func _ao_chegar_na_ilha(ilha: String, primeira_vez: bool) -> void:
	var texto := "Você chegou à %s" % DetectorDeIlha.Ilhas.nome(ilha)
	_hud.avisar(texto)


## Ilha dos Macacos (05/12/2026, pedido do dono: "o boss da ilha dos macacos deve ser opcional e a história da ilha pode ser finalizada sem ele"):
## "O Rei da Selva" NÃO começa mais ao pisar na ilha (era a primeira missão dada). Aparece como OPCIONAL quando o Gorila-rei vê o jogador de perto
## (`GorilaReiDaIlha.DISTANCIA_DO_ENCONTRO`); a história da ilha são as 5 missões da vila (`ProgressaoDoPersonagem.MISSOES_DOS_MACACOS`).
func _ao_avistar_chefe(animal: AnimalDaIlha) -> void:
	if progressao == null or animal.especie != "gorila_rei":
		return
	if progressao.aceitar_missao("rei_da_selva"):
		_hud.avisar("Missão opcional: O Rei da Selva  ·  derrote o Gorila-rei (os golpes dele avisam em vermelho no chão)")


## XP pela dificuldade de cada espécie (ficha `xp`, 08/10/2026; era 1 para todos) e o
## item "none" (= nada, por enquanto — quando houver itens, é aqui que o drop entra).
## As feras da Dawn que valem na missão da Dadan (`trabalho_da_dadan`): as hostis do Colubo e da Floresta do Meio (`gerar_ilha_dawn.gd` AREAS_DE_ANIMAIS).
const FERAS_DO_COLUBO := ["dawn_animal_urso", "dawn_animal_tigre", "dawn_animal_javali", "dawn_animal_lobo", "dawn_animal_crocodilo"]

func _ao_abater_animal(animal: AnimalDaIlha) -> void:
	var fama := Recompensa.xp_de_abate(animal.max_health, -1.0, -1.0, float(animal.ficha.get("armadura", 0.0)))
	var nivel_dele := preload("res://src/ui/barras_de_criaturas.gd").nivel_de(animal)
	var tipo := ProgressaoDoPersonagem.CurvaDeXp.CHEFE if animal.boss() else ProgressaoDoPersonagem.CurvaDeXp.COMUM
	var xp := progressao.previa_do_abate(nivel_dele, tipo)
	var moedas := progressao.ganhar_ouro_de_abate(nivel_dele, tipo)
	XpFlutuante.sobre(animal, animal.nome_de_exibicao(), xp)
	_hud.avisar("%s abatido  ·  +%d XP%s" % [animal.nome_de_exibicao(), xp, _moedas_txt(moedas)])
	progressao.ganhar_xp_de_abate(nivel_dele, tipo)
	_premiar_convidados(nivel_dele, tipo, ["fera_do_colubo"] if animal.especie in FERAS_DO_COLUBO else (["gorila_rei"] if animal.especie == "gorila_rei" else []), "",
		[animal.global_position, float(fama), animal.nome_de_exibicao()] if animal.boss() else [])
	if animal.boss() and baus_de_chefe != null:
		baus_de_chefe.soltar(animal.global_position, float(fama), animal.nome_de_exibicao())
	if animal.especie in FERAS_DO_COLUBO:
		progressao.contar_abate("fera_do_colubo")     # "Ninguém come de graça" (a Dadan, Dawn, 04/12/2026)
	if animal.especie == "gorila_rei":
		# Missão opcional da ilha: conta e se ENTREGA sozinha (o prêmio chega na hora, sem NPC). Quem o derruba sem tê-la aceitado (golpe de longe,
		# antes do encontro) também recebe: aceita agora e entrega.
		progressao.aceitar_missao("rei_da_selva")
		progressao.contar_abate("gorila_rei")
		if progressao.entregar_missao("rei_da_selva"):
			var d := preload("res://src/historia/missoes/missoes.gd").dados("rei_da_selva")
			_hud.avisar("Missão concluída: %s  ·  +%d XP  ·  +%d moedas" % [d["nome"], int(d["xp"]), int(d["ouro"])])


## Bestas do mar também valem XP pela dificuldade (08/10/2026): a mesma regra dos
## animais, sobre a vida e o dano do perfil (bovina 175, girafa 135, javali 270, Sea
## Serpent 800).
func _ao_abater_besta(besta: Node3D) -> void:
	var ficha: Dictionary = besta.get("ficha")
	var fama := Recompensa.xp_de_abate(float(ficha.get("vida", 1.0)))
	var nivel_dele := preload("res://src/ui/barras_de_criaturas.gd").nivel_de(besta)
	var tipo := ProgressaoDoPersonagem.CurvaDeXp.FORTE
	var xp := progressao.previa_do_abate(nivel_dele, tipo)
	var moedas := progressao.ganhar_ouro_de_abate(nivel_dele, tipo)
	XpFlutuante.sobre(besta, str(ficha.get("nome", "Besta do mar")), xp)
	_hud.avisar("%s abatida  ·  +%d XP%s" % [str(ficha.get("nome", "Besta do mar")), xp, _moedas_txt(moedas)])
	progressao.ganhar_xp_de_abate(nivel_dele, tipo)
	_premiar_convidados(nivel_dele, tipo)


## DOMA (decisões do dono, 01/10/2026): fruta do pomar na mão + Y perto de um herbívoro
## domável (até 3 m). Cada tentativa gasta 1 fruta; sorte fixa de 35 %. Domado vira pet
## no lugar (se houver menos de 6 fora; senão vai para o inventário).
const ALCANCE_DA_DOMA := 3.0
static var chance_de_doma := 0.35


func _tentar_domar(fruta_id: String) -> void:
	if not preload("res://src/historia/tripulantes/regras_de_aliados.gd").PETS_ANTIGOS_ATIVOS:
		_hud.avisar("Domar animais está desligado: aliados são só piratas e marinheiros comuns (capture com a pokébola)")
		return
	var jogador := jogador_local()
	if jogador == null or _animais == null:
		return
	var animal := _herbivoro_mais_perto(jogador)
	if animal == null:
		_hud.avisar("Nenhum animal domável a até %d m" % int(ALCANCE_DA_DOMA))
		return
	if not progressao.gastar_fruta_do_pomar(fruta_id):
		return
	var bib := MapaMontador.biblioteca_em_uso()
	var fruta := str(bib.info(fruta_id)["nome"]) if bib.tem(fruta_id) else fruta_id
	var nome := animal.nome_de_exibicao()
	if randf() >= chance_de_doma:
		_hud.avisar("%s comeu a %s, mas não confiou em você  ·  %d%% por fruta" % [nome, fruta.to_lower(),
			roundi(chance_de_doma * 100.0)])
		return
	var posicao := animal.global_position
	var yaw: float = animal.get("_yaw")
	_animais.retirar_domado(animal)
	var r: Dictionary = _companhia.adotar(animal.especie, nome, posicao, yaw)
	_hud.avisar("%s domado!%s" % [nome, "" if r["fora"] else "  ·  6 pets já fora: foi para o inventário (M › Inventário)"])


func _herbivoro_mais_perto(jogador: Node3D) -> AnimalDaIlha:
	var melhor: AnimalDaIlha = null
	var melhor_d := ALCANCE_DA_DOMA
	for a in _animais.animais:
		if not a.vivo() or not a.visible or not FichaDeAnimal.domavel(a.ficha):
			continue
		var d := Vector2(a.global_position.x - jogador.global_position.x,
			a.global_position.z - jogador.global_position.z).length() - a.raio_de_interacao()
		if d <= melhor_d and absf(a.global_position.y - jogador.global_position.y) < 3.0:
			melhor_d = d
			melhor = a
	return melhor


## Fruta do chão recolhida (passando por cima): vai para a aba FRUTAS do inventário.
func _ao_coletar_fruta(fruta_id: String) -> void:
	progressao.ganhar_fruta_do_pomar(fruta_id)
	var bib := MapaMontador.biblioteca_em_uso()
	_hud.avisar("+1 %s" % (str(bib.info(fruta_id)["nome"]) if bib.tem(fruta_id) else fruta_id))


## Personagem do East Blue: XP pela dificuldade (vida e dano do soco com a força dele),
## a mesma regra dos animais e das bestas.
func _ao_nascer_personagem_natural(p: PersonagemMinePiece) -> void:
	p.derrotado.connect(_ao_derrotar_personagem_east_blue)
	if _lod != null:
		_lod.registrar([p])


## REPUTAÇÃO (04/12/2026): soma o ato e mostra "+N honra" / "+฿N de recompensa" (e a troca de lado, se houver). "" ou ato desconhecido: nada.
func registrar_ato(ato: String) -> Dictionary:
	if ato.is_empty():
		return {}
	var r := Reputacao.registrar(progressao, ato)
	if r.is_empty():
		return r
	if _hud != null and _hud.has_method("mostrar_ato"):
		_hud.mostrar_ato(r)
	return r


func _ao_derrotar_personagem_east_blue(p: PersonagemMinePiece) -> void:
	# 19/11/2026, bug do dono: marinheiros e piratas (capangas de raid e de bando) NÃO davam XP (regra de 08/11). Agora dão, como qualquer
	# personagem. Só o baú é exclusivo de chefe. GATILHO: se virar farm, limitar por ninho/raid.
	var fama := Recompensa.xp_do_personagem(p)
	var nivel_dele := preload("res://src/ui/barras_de_criaturas.gd").nivel_de(p)
	var tipo := ProgressaoDoPersonagem.CurvaDeXp.CHEFE if bool(p.ficha.get("chefe", false)) else (ProgressaoDoPersonagem.CurvaDeXp.FORTE if p.is_in_group(BarrasDeChefes.GRUPO) else ProgressaoDoPersonagem.CurvaDeXp.COMUM)
	var xp := progressao.previa_do_abate(nivel_dele, tipo)
	var moedas := progressao.ganhar_ouro_de_abate(nivel_dele, tipo)
	XpFlutuante.sobre(p, p.nome_de_exibicao(), xp)
	var extra := ""
	if str(p.ficha.get("id", "")) == "bandit":
		for id in progressao.contar_abate(NinhoDeInimigo.BANDIDO):       # missão do bandido (antes contada pelo ninho do boneco)
			var d := preload("res://src/historia/missoes/missoes.gd").dados(id)
			extra += "  ·  %s %d / %d" % [d["nome"], progressao.abates_da_missao(id), int(d["meta"])]
	if str(p.ficha.get("id", "")) == "macaco_humanoide":
		for id in progressao.contar_abate("macaco"):       # missão "Os saqueadores" (Ilha dos Macacos v2)
			var d := preload("res://src/historia/missoes/missoes.gd").dados(id)
			extra += "  ·  %s %d / %d" % [d["nome"], progressao.abates_da_missao(id), int(d["meta"])]
	_hud.avisar("%s derrotado  ·  +%d XP%s%s" % [p.nome_de_exibicao(), xp, _moedas_txt(moedas), extra])
	registrar_ato(Reputacao.ato_de_derrota(p.ficha))
	progressao.ganhar_xp_de_abate(nivel_dele, tipo)
	var alvos := []
	if str(p.ficha.get("id", "")) == "bandit":
		alvos = [NinhoDeInimigo.BANDIDO]
	elif str(p.ficha.get("id", "")) == "macaco_humanoide":
		alvos = ["macaco"]
	_premiar_convidados(nivel_dele, tipo, alvos, Reputacao.ato_de_derrota(p.ficha),
		[p.global_position, float(fama), p.nome_de_exibicao()] if bool(p.ficha.get("chefe", false)) else [])
	if bool(p.ficha.get("chefe", false)) and baus_de_chefe != null:
		baus_de_chefe.soltar(p.global_position, float(fama), p.nome_de_exibicao())      # o chefe solta um baú com uma fruta


func _ao_derrotar_inimigo(inimigo: InimigoDoMapa) -> void:
	var fama := Recompensa.xp_de_abate(inimigo.max_health)
	var nivel_dele := preload("res://src/ui/barras_de_criaturas.gd").nivel_de(inimigo)
	var tipo := ProgressaoDoPersonagem.CurvaDeXp.COMUM
	var xp := progressao.previa_do_abate(nivel_dele, tipo)
	var moedas := progressao.ganhar_ouro_de_abate(nivel_dele, tipo)
	# O aviso de XP vem ANTES de somar: se subir de nível, o "Level Up!" (emitido
	# dentro de `ganhar_xp`) toma o lugar dele — o marco raro ganha da notificação.
	XpFlutuante.sobre(inimigo, "Inimigo", xp)
	_hud.avisar("Inimigo derrotado  ·  +%d XP%s" % [xp, _moedas_txt(moedas)])
	progressao.ganhar_xp_de_abate(nivel_dele, tipo)
	_premiar_convidados(nivel_dele, tipo)


## TESTE (painel F8): um parceiro de treino com o MESMO corpo e o MESMO executor do
## jogador. Os inimigos do mapa são estáticos; sem ele, defesa, aparo, riposte e finta
## só existiam nos testes automáticos, e o playtest que o plano pede não tinha contra
## quem acontecer. Pedir de novo troca o modo e o traz de volta para a frente do jogador.
func invocar_boneco(chave: StringName) -> BonecoDeDuelo:
	var jogador := jogador_local()
	if jogador == null or jogador.combate_direcional == null or not MODOS_DO_BONECO.has(chave):
		return null
	var ponto := _ponto_do_boneco(jogador)
	if not is_instance_valid(_boneco) or _boneco.health <= 0.0:
		remover_boneco()
		_boneco = BonecoDeDuelo.new()
		_boneco.name = "BonecoDeDuelo"
		# Posição ANTES de entrar na árvore: nascido na origem, ele pode aparecer dentro do
		# jogador e virar plataforma (docs/erros.md, 16/09).
		_boneco.position = to_local(ponto)
		add_child(_boneco)
		var novo_cerebro := CerebroDeTreino.new()
		novo_cerebro.name = "CerebroDeTreino"
		_boneco.add_child(novo_cerebro)
		novo_cerebro.montar(_boneco, jogador)
		_boneco.derrotado.connect(_ao_derrotar_boneco)
	var cerebro := _boneco.get_node("CerebroDeTreino") as CerebroDeTreino
	cerebro.modo = MODOS_DO_BONECO[chave]
	cerebro.intervalo = INTERVALO_DO_BONECO
	cerebro.sequencia = _sequencia_sorteada(_boneco.combate_direcional.estilo)
	_boneco.combate_direcional.cancelar(&"trocou_de_modo")
	_boneco.combate_direcional.baixar_guarda()
	_boneco.parar()
	_boneco.global_position = ponto
	_boneco.encarar(jogador.global_position)
	_hud.avisar("Boneco de duelo pronto  ·  F8 troca o modo")
	return _boneco


func remover_boneco() -> void:
	if is_instance_valid(_boneco):
		# Fora da árvore JÁ: um boneco novo pedido no mesmo quadro não esbarra no velho.
		if _boneco.get_parent() != null:
			_boneco.get_parent().remove_child(_boneco)
		_boneco.queue_free()
	_boneco = null


func _ponto_do_boneco(jogador: Player) -> Vector3:
	var frente := jogador.combate_direcional.ator.base_do_corpo() * Vector3.FORWARD
	frente.y = 0.0
	frente = frente.normalized() if frente.length_squared() > 0.0001 else Vector3.FORWARD
	return jogador.global_position + frente * DISTANCIA_DO_BONECO


## Direções SORTEADAS entre as que o estilo tem: numa sequência fixa, o jogador
## defenderia pelo ritmo e não pela leitura da carga. (Direção sem golpe travaria o
## cérebro, que só avança a sequência quando o pedido é aceito.)
static func _sequencia_sorteada(estilo: EstiloCorpoACorpo) -> Array[int]:
	var existentes := estilo.direcoes_com_golpe()
	var sequencia: Array[int] = []
	for i in 16:
		sequencia.append(existentes.pick_random())
	return sequencia


## Cada golpe que acerta com uma arma do Epic Fight gasta 1 uso (o mod: `hurtAndBreak(1)`); zerou = quebrou, some do inventário.
static func _ao_acertar_com_lamina(id: String, prog: ProgressaoDoPersonagem, arma: Node) -> void:
	if prog != null and prog.gastar_durabilidade(id) and is_instance_valid(arma):
		var hud := arma.get_tree().get_first_node_in_group("hud")
		if hud != null and hud.has_method("avisar"):
			hud.avisar("%s quebrou!" % str(LaminasEpicFight.dados(id).get("nome", "A arma")))


func _ao_derrotar_boneco(boneco: BonecoDeDuelo) -> void:
	_hud.avisar("Boneco de duelo derrotado  ·  F8 invoca outro")
	# Um instante para o último acerto aparecer. Sem XP: é ferramenta de teste.
	get_tree().create_timer(1.0).timeout.connect(boneco.queue_free)


## TESTE (painel F8): comer uma fruta agora. No jogo de verdade a fruta é uma peça do
## mapa (categoria "frutas"); este botão existe para provar o kit sem procurar a peça.
func dar_fruta(id: String) -> void:
	if id == KitDoBuilder.ID:
		if not KitDoBuilder.disponivel():
			_hud.avisar("Nenhuma skill de Jogador publicada no Skills Builder")
		elif progressao.comer_fruta(id):
			_hud.avisar("%s equipado  ·  %s" % [KitDoBuilder.NOME, ", ".join(KitDoBuilder.teclas())])
		else:
			_hud.avisar("O %s já está equipado" % KitDoBuilder.NOME)
		return
	if not PERFIS_DE_FRUTA.has(id):
		push_warning("[Modo História] fruta sem perfil: %s" % id)
		return
	if progressao.comer_fruta(id):
		_hud.avisar("Você comeu a %s  ·  Z, X, C e F liberados" % id.capitalize())
	else:
		_hud.avisar("Você já é usuário da %s" % id.capitalize())


func tirar_fruta() -> void:
	if progressao.fruta.is_empty():
		return
	progressao.tirar_fruta()
	_hud.avisar("Fruta removida")


## Só chamado depois da confirmação da janela M. Grava primeiro; um erro de
## disco mantém a campanha atual. Recarregar limpa também pets, barcos e efeitos.
func reiniciar_campanha() -> void:
	if _reiniciando_campanha:
		return
	var nova := ProgressaoDoPersonagem.new()
	var erro := nova.salvar(caminho_do_progresso())
	if erro != OK:
		_hud.avisar("Não foi possível reiniciar: falha ao salvar (%s)." % error_string(erro))
		return
	_reiniciando_campanha = true
	_recarregar_campanha.call_deferred()


func _recarregar_campanha() -> void:
	var erro := get_tree().reload_current_scene()
	if erro != OK:
		var restauracao := progressao.salvar(caminho_do_progresso())
		_reiniciando_campanha = restauracao != OK
		_hud.avisar("Não foi possível recarregar. Seu progresso foi preservado." if restauracao == OK else
			"Progresso zerado. Reabra o Modo História para começar novamente.")


## Itens do mod (biscoito) mudaram: só SALVA, com 3 s de atraso e sem reaplicar a progressão (reaplicar reequipa a fruta no meio da técnica).
var _salvar_itens_pendente := false

func _salvar_itens_adiado() -> void:
	if _salvar_itens_pendente or not is_inside_tree():
		return
	_salvar_itens_pendente = true
	get_tree().create_timer(3.0).timeout.connect(func():
		_salvar_itens_pendente = false
		if progressao != null and not _reiniciando_campanha:
			progressao.salvar(caminho_do_progresso()))


func _ao_mudar_progresso() -> void:
	if _reiniciando_campanha:
		return
	aplicar_progressao(jogador_local(), progressao)
	# Um item na mão por vez: vara/espada ativas guardam a fruta do pomar
	# (ela volta ao inventário; usam o mesmo encaixe da mão direita).
	if _mao != null and _mao.tem_fruta() and progressao.item_em_uso() in ["vara", "espada", "machado", "agua", "comida", "pokebola", "bandeira"]:
		_mao.guardar()
	var erro := progressao.salvar(caminho_do_progresso())
	if erro != OK:
		push_warning("[Modo História] progresso não foi salvo: %s" % error_string(erro))


## O jogador do Modo História, pronto e já na árvore. É FONTE ÚNICA: o "Testar" do
## editor de mapa chama esta mesma função, para o teste ser o jogo de verdade.
## `pai` precisa estar na origem (a posição é aplicada como local).
## CO-OP DO MODO HISTÓRIA (30/11/2026, docs/MODO_HISTORIA_COOP_PLANO.md, etapa 1): o servidor cria os jogadores por um `MultiplayerSpawner` (o mesmo caminho nos
## dois lados: `ModoHistoria/PlayerSpawner` → `ModoHistoria/Players`) e o `MultiplayerSynchronizer` mantém posição e pose. Dados do spawn: id, pos, corpo, tom, aparência.
static func spawn_civil_data(dados: Dictionary) -> Node:
	var id := int(dados.get("id", 1))
	var p: Array = dados.get("pos", [0.0, 4.0, 0.0])
	var jogador := criar_civil(id, Vector3(p[0], p[1], p[2]), str(dados.get("corpo", "masculino")), dados.get("tom", ProgressaoDoPersonagem.TonsDePele.PADRAO), dados.get("aparencia", {}))
	var sync := sync_do_jogador()
	# O Sync é criado depois de `criar_civil` definir a autoridade do corpo;
	# sem isto ele fica no peer 1 e sobrescreve a posição do convidado.
	sync.set_multiplayer_authority(id)
	var arvore := Engine.get_main_loop() as SceneTree
	if arvore != null and arvore.get_multiplayer().has_multiplayer_peer() and arvore.get_multiplayer().is_server():
		sync.public_visibility = false          # NO SERVIDOR o jogador só aparece (spawn) para quem já avisou que a cena está pronta: ver `nascer_convidado`
	jogador.add_child(sync)
	var fruta := str(dados.get("fruta", ""))
	# 24/12/2026: o jogador de rede leva a FICHA dele (vida, energia, dash, fruta) e as peças do corpo, nos dois lados. O do próprio anfitrião é
	# montado por `_nascer_jogador`. Sem isto o convidado ficava com os números da arena (2048/4096) e o anfitrião mandava RPC a nós que não existiam.
	var ficha: Variant = dados.get("ficha", {})
	var do_anfitriao := id == 1 and arvore != null and arvore.get_multiplayer().has_multiplayer_peer() and arvore.get_multiplayer().is_server()
	if ficha is Dictionary and not (ficha as Dictionary).is_empty() and not do_anfitriao:
		var prog := progresso_da_rede(ficha)        # veio da rede: a leitura prende tudo a valores possíveis
		jogador.ready.connect(func() -> void:
			(func() -> void:
				instalar_combate_direcional(jogador)             # as peças inteiras; o que lê teclado fica só no dono do corpo
				var meu := jogador.is_multiplayer_authority()
				if not meu:                                      # o do dono o `ModoHistoriaConvidado` monta com o progresso vivo dele
					aplicar_progressao(jogador, prog, true)
				var acoes := jogador.get_parent().get_parent().get_node_or_null("AcoesDoConvidado")
				if acoes != null:
					if jogador.is_multiplayer_authority():
						acoes.ligar_local(jogador)
					elif jogador.multiplayer.is_server():
						acoes.ligar_corpo(jogador)
			).call_deferred(), CONNECT_ONE_SHOT)
		return jogador
	if fruta.is_empty():
		jogador.call_deferred("equip_fruit", "")                # o Civil não tem fruta (adiado: equipar mexe no modelo montado no `_ready`)
	else:
		jogador.capacidades = CapacidadesDoJogador.completas()  # co-op: o convidado que leva fruta luta (ANTES de entrar na árvore)
		(func() -> void:                                         # em TODOS os processos: cada um precisa da fruta (id + perfil) para ver e rodar a técnica
			jogador.equip_fruit(fruta)
			equipar_fruta(jogador, fruta)).call_deferred()
	return jogador


const AcoesDoConvidado := preload("res://src/historia/acoes_do_convidado.gd")


func _ligar_acoes_do_convidado() -> void:
	var acoes := AcoesDoConvidado.new()
	acoes.jogadores = _jogadores
	acoes.espelho = get_node("EspelhoDeEntidades")
	add_child(acoes)
	acoes.xp_ganho.connect(func(id: int, derrotou: bool) -> void:
		GameFlow.rpc_id(id, "_xp_do_coop", XP_POR_GOLPE_DO_CONVIDADO + (XP_POR_DERROTA_DO_CONVIDADO if derrotou else 0)))


## Inimigo do mundo derrotado: quem joga junto ganha o mesmo prêmio na própria ficha.
func _premiar_convidados(nivel_inimigo: int, tipo: int, alvos := [], ato := "", bau := []) -> void:
	if _spawner_coop == null or not multiplayer.has_multiplayer_peer() or not multiplayer.is_server():
		return
	var acoes := get_node_or_null("AcoesDoConvidado")
	if acoes != null:
		for id in _prontos_coop:
			acoes.premio.rpc_id(id, nivel_inimigo, tipo, alvos, ato, bau)


## O convidado trocou o item na mão, a fruta ou os pontos: o anfitrião reaplica no corpo dele.
## Carregar um save guarda a lâmina e esvazia a mão; pela rede a mão tem de continuar como está no PC do convidado.
static func progresso_da_rede(ficha: Dictionary) -> ProgressaoDoPersonagem:
	var p := ProgressaoDoPersonagem.de_dict(ficha)
	if str(ficha.get("item_ativo", "")) == "espada" and p.lamina_ef != "":
		p.item_ativo = "espada"
	return p


func atualizar_ficha(id: int, ficha: Dictionary) -> void:
	var jogador := _jogadores.get_node_or_null(str(id)) as Player
	if jogador != null and id != 1:
		aplicar_progressao(jogador, progresso_da_rede(ficha))


## A mesma lista de propriedades replicadas do `Main._make_player_sync` (cópia: unificar num ponto só quando surgir um 3º usuário).
static func sync_do_jogador() -> MultiplayerSynchronizer:
	var cfg := SceneReplicationConfig.new()
	for p in ["position", "net_velocity", "net_facing", "net_on_floor", "net_charge_pose",
			"net_charge_progress", "current_fruit_id", "combat_mode", "current_style_idx",
			"net_parkour", "net_agachado", "net_assento", "net_assento_yaw", "net_escalando", "net_parede_lado", "net_subida", "net_inclinacao",
			"net_acao_clipe", "net_acao_tempo", "energy"]:
		cfg.add_property(NodePath(".:" + p))
	var sync := MultiplayerSynchronizer.new()
	sync.name = "Sync"
	sync.replication_config = cfg
	return sync


## Spawner dos jogadores sobre o nó `Players` (criado nos dois lados com o MESMO caminho). Só o servidor chama `spawn`.
static func ligar_spawner(pai: Node3D, jogadores: Node3D) -> MultiplayerSpawner:
	var spawner := MultiplayerSpawner.new()
	spawner.name = "PlayerSpawner"
	pai.add_child(spawner)
	spawner.spawn_path = jogadores.get_path()
	spawner.spawn_function = spawn_civil_data
	return spawner


## Monta o Civil SEM pôr na árvore e sem o combate: é o que o spawner de rede (co-op) cria nos dois lados. `colocar_civil` é o caminho de sempre.
static func criar_civil(id: int, posicao: Vector3, corpo := "masculino", tom := ProgressaoDoPersonagem.TonsDePele.PADRAO, aparencia: Dictionary = {}) -> Player:
	var jogador: Player = load("res://Player.gd").new()
	jogador.name = str(id)
	jogador.set_multiplayer_authority(id)
	jogador.set_meta("corpo_historia", corpo if corpo in ProgressaoDoPersonagem.CORPOS else "masculino")
	jogador.set_meta("tom_de_pele", ProgressaoDoPersonagem.TonsDePele.normalizar(tom))
	jogador.set_meta("aparencia_historia", ProgressaoDoPersonagem.AparenciaHistoria.normalizar(aparencia))
	# ANTES do `add_child`: o `_ready` do Player já pode ler as capacidades, e o
	# corpo não pode existir nem um quadro com o combate liberado.
	jogador.capacidades = CapacidadesDoJogador.civil()
	jogador.ecos_de_movimento_ligados = false
	# Cápsula no lugar da caixa: pés no chão em encosta e beirada baixa vencida
	# (decisão do dono, 01/10/2026 — só aqui; a arena segue com a caixa).
	jogador.colisor_capsula = true
	jogador.escala_de_modo = Player.escala_para_altura_dos_inimigos()      # 19/11/2026: do tamanho dos piratas e marinheiros básicos (antes 27 % menor)
	jogador.ponto_de_renascimento = posicao
	# `position` local antes de entrar é seguro com o pai na origem.
	# (A regra 3 do guia é sobre `global_position`/`look_at` fora da árvore.)
	jogador.position = posicao
	jogador.ready.connect(_atravessar_companheiros.bind(jogador), CONNECT_ONE_SHOT)
	return jogador


## Dois jogadores no mesmo ponto (nascer junto, teleporte): cada máquina punha o seu corpo em cima do outro e os dois subiam sem parar
## (medido em 24/12/2026: de 61 m a 115 m em 55 quadros). No co-op os companheiros se atravessam; golpe não usa esta colisão.
static func _atravessar_companheiros(jogador: Player) -> void:
	for outro: Node in jogador.get_tree().get_nodes_in_group("player"):
		if outro != jogador and outro is PhysicsBody3D:
			jogador.add_collision_exception_with(outro)
			(outro as PhysicsBody3D).add_collision_exception_with(jogador)


static func colocar_civil(pai: Node3D, id: int, posicao: Vector3, corpo := "masculino", tom := ProgressaoDoPersonagem.TonsDePele.PADRAO, aparencia: Dictionary = {}) -> Player:
	var jogador := criar_civil(id, posicao, corpo, tom, aparencia)
	pai.add_child(jogador)
	instalar_combate_direcional(jogador)
	# O Player nasce com `FRUTA_INICIAL` para a arena. O Civil não tem fruta —
	# adiado como no `Main`, porque equipar mexe no modelo montado no `_ready`.
	jogador.call_deferred("equip_fruit", "")
	return jogador


## Pendura o combate direcional num jogador. PONTO ÚNICO de instalação (plano, D2):
## o jogo e o "Testar" do editor passam por `colocar_civil`, e é só daqui que ele
## nasce — nenhum `if modo_historia` espalhado pelo Player.
##
## Depois do `add_child` do corpo, de propósito: filho adicionado por último roda
## depois do Player no quadro, e o executor não precisa de nada do `_ready` dele.
## O CLIQUE DO MINECRAFT (V5): quebra/coloca blocos e bate com recarga no lugar do soco (`CliqueDeBlocos`, chave `SOCO_ANTIGO=1` volta ao soco).
## A progressão é achada pela árvore (o `ModoHistoria` a guarda; a instalação é estática como a do combate).
static func instalar_clique_de_blocos(jogador: Player, entrada: EntradaCorpoACorpo) -> void:
	if not CliqueDeBlocos.ligado:
		return
	var modo := jogador.get_tree().get_first_node_in_group("modo_historia") if jogador.is_inside_tree() else null
	var prog: ProgressaoDoPersonagem = modo.get("progressao") if modo != null else null
	if prog == null:
		return
	var clique := CliqueDeBlocos.new()
	clique.name = "CliqueDeBlocos"
	clique.montar(jogador, prog)
	jogador.add_child(clique)
	jogador.clique_de_blocos = clique
	var hud: Object = modo.get("_hud")
	if hud != null and hud.has_method("avisar"):
		clique.avisou.connect(hud.avisar)
	if hud != null and hud.has_method("abrir_estacao"):
		clique.usou_objeto.connect(hud.abrir_estacao)            # botão direito na bancada, fornalha ou baú
	entrada.cedida = clique.assume_as_maos
	ItensEpicFight.limpar_concedidos(prog, frutas_de_teste())    # 18/11/2026: tira as lâminas e frutas que saves antigos receberam de graça (uma vez)


static func instalar_combate_direcional(jogador: Player) -> ExecutorCorpoACorpo:
	var executor := ExecutorCorpoACorpo.new()
	executor.name = "CombateDirecional"
	executor.montar(AtorJogador.new(jogador), load(ESTILO_CORPO_A_CORPO) as EstiloCorpoACorpo)
	# Soco do jogador −50 % (23/10/2026, `Balance.HISTORIA_SOCO`). O estilo é o mesmo dos
	# inimigos: a escala é do corpo, e só no estilo desarmado (espada/machado não).
	executor.multiplicador_desarmado = Balance.HISTORIA_SOCO
	jogador.add_child(executor)
	# Apanhar no estilo Minecraft (23/10/2026): empurrão fixo, pulinho e 0,5 s invulnerável.
	jogador.knockback_minecraft = KnockbackMinecraft.new()
	# Velocidade ao correr e Pulo ao agachar/no ar, como o `PlayerPhysicalAbilityProcedure` do mod (A6b).
	var vel_mp := VelocidadeMinePiece.new()
	vel_mp.name = "VelocidadeMinePiece"
	vel_mp.jogador = jogador
	jogador.add_child(vel_mp)
	# Vida zero: a morte de sempre (câmera lenta, texto, fade). Sem ressurreição desde 19/12/2026 (pedido do dono).
	if jogador.is_multiplayer_authority():
		jogador.ao_morrer = MorteDoJogador.iniciar
	# Vida baixa desacelera o mundo ao redor (20 m) e, abaixo de 25 %, mostra as hitboxes dos disparos.
	if jogador.is_multiplayer_authority():
		var tempo_local := TempoLocalDaHistoria.new()
		tempo_local.name = "TempoLocalDaHistoria"
		tempo_local.jogador = jogador
		jogador.add_child(tempo_local)
	jogador.combate_direcional = executor
	executor.armadura_no_preparo = true      # a sequência de socos não é cortada por quem bate pelas costas (decisão do dono, 15/11/2026)
	# A entrada é do jogador; a IA chama o executor direto e não tem uma destas.
	if jogador.is_multiplayer_authority():                # teclado e mouse só no corpo de quem joga aqui (co-op, 24/12/2026)
		var entrada := EntradaCorpoACorpo.new()
		entrada.name = "EntradaCorpoACorpo"
		entrada.montar(executor, Player.MOUSE_SENS)
		executor.add_child(entrada)
		jogador.entrada_combate_direcional = entrada
		jogador.zoom_por_teclas = true          # I/O aproximam e afastam a câmera; a roda é da hotbar
		instalar_clique_de_blocos(jogador, entrada)
	var arma := load("res://src/historia/equipamentos/espada_da_historia.gd").new() as Node
	arma.name = "EspadaDaHistoria"
	jogador.add_child(arma)
	var alimentacao := preload("res://src/historia/equipamentos/alimentacao_visual.gd").new()
	alimentacao.name = "AlimentacaoVisual"
	jogador.add_child(alimentacao)
	var bicicleta := preload("res://src/historia/equipamentos/bicicleta_de_gelo.gd").new()
	bicicleta.name = "BicicletaDeGelo"
	jogador.add_child(bicicleta)
	var apresentacao := ApresentacaoDeCombate.new()
	apresentacao.name = "ApresentacaoDeCombate"
	executor.add_child(apresentacao)
	apresentacao.montar(executor)
	if jogador.is_multiplayer_authority():
		var painel := DepuracaoDeCombate.new()
		painel.name = "DepuracaoDeCombate"
		painel.montar(executor)
		executor.add_child(painel)
	return executor


func _espalhar_baus_da_ilha(mapa: Dictionary) -> void:
	if not _ilhas.caixas.has(DetectorDeIlha.Ilhas.INICIAL):
		return
	baus_da_ilha = BausDaIlha.new()
	baus_da_ilha.name = "BausDaIlha"
	add_child(baus_da_ilha)
	baus_da_ilha.ligar(progressao, _hud, jogador_local, _ilhas.caixas[DetectorDeIlha.Ilhas.INICIAL], mapa)
