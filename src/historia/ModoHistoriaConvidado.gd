extends Node3D
## CENA DO CONVIDADO no Modo História em rede (30/11/2026, docs/MODO_HISTORIA_COOP_PLANO.md, etapa 1).
##
## O anfitrião roda a história inteira (`ModoHistoria`). Quem entra na sala carrega ESTA cena enxuta: o mesmo relevo das ilhas, o oceano e o céu, mais o
## `MultiplayerSpawner` que recebe os jogadores (inclusive o próprio, que o servidor cria quando este convidado pede). A raiz TEM de se chamar "ModoHistoria"
## (ver o .tscn): os caminhos do spawner e do `Players` precisam ser idênticos nos dois lados.
## ETAPA 1: o convidado vê o terreno e os outros jogadores. Peças das ilhas (casas, árvores), NPCs, inimigos e missões são a etapa 2 do plano
## (gatilho: o dono pedir que os convidados vejam e enfrentem os mesmos inimigos).

const ModoHistoriaScript := preload("res://src/historia/ModoHistoria.gd")        # a história do anfitrião (constantes e funções estáticas dela)
const RelevoDasIlhas := preload("res://src/historia/ilhas/relevo_das_ilhas.gd")

var _jogadores: Node3D
var raiz_do_mapa: Node3D
var itens_no_chao: ItensNoChao
var pronto := false                                            # as peças carregaram e o pedido de nascer foi mandado (as sondas esperam isto)
var _streaming: StreamingDeIlhas
var progressao: ProgressaoDoPersonagem          # a do PRÓPRIO save dele; a HUD a lê (nada é gravado daqui)
var _hud: HistoriaHud
var _perfil: PerfilGrafico
var _na_agua: JogadorNaAgua


## Só os pontos de status e o item na mão voltam para o save da história dele; o resto do save não é tocado pela partida em rede.
func _guardar_escolhas() -> void:
	var caminho: String = ModoHistoriaScript.caminho_do_progresso()
	if not fruta_forcada.is_empty() or not FileAccess.file_exists(caminho):
		return
	var salvo := ProgressaoDoPersonagem.carregar(caminho)
	salvo.pontos_de_status = progressao.pontos_de_status.duplicate()
	salvo.item_ativo = progressao.item_ativo
	salvo.salvar(caminho)


## Trocou o item na mão, a fruta ou gastou pontos: aplica aqui e avisa o anfitrião.
func _ao_mudar_progresso() -> void:
	var eu := jogador_local()
	if eu == null:
		return
	ModoHistoriaScript.aplicar_progressao(eu, progressao)
	_guardar_escolhas()
	GameFlow.rpc_id(1, "_ficha_na_historia", progressao.para_dict())


func _ready() -> void:
	add_to_group("modo_historia_convidado")
	WorldEnv.apply(self)
	_ligar_hud_local()
	# A MESMA HUD do anfitrião (24/12/2026): vida, técnicas, barra de itens, menu ESC e M. Antes o convidado só tinha o contador.
	progressao = ProgressaoDoPersonagem.carregar(ModoHistoriaScript.caminho_do_progresso())
	if not fruta_forcada.is_empty():                                # só em teste: a fruta já vem na mão
		progressao.comer_fruta(fruta_forcada)
		progressao.item_ativo = "fruta"
	_hud = HistoriaHud.new()
	_hud.name = "HistoriaHud"
	add_child(_hud)
	_hud.ligar_progressao(progressao)
	var clima := VentoDoMar.new()                        # vento e chuva vêm do anfitrião, pelo espelho
	clima.automatico = false
	add_child(clima)
	var ciclo := CicloDiaNoite.new()                     # céu, sol e névoa por hora do dia, como na história; sem `ligar` o ciclo não acha o ambiente e a névoa sai esverdeada
	add_child(ciclo)
	ciclo.ligar(self)
	var lido := MapaArquivo.carregar(ModoHistoriaScript.MAPA_INICIAL)
	if not lido["ok"]:
		push_error("Mapa do Modo História inválido para o convidado: %s" % str(lido["erros"]))
		MonitorDeCarga.terminar()
		return
	var mapa: Dictionary = lido["mapa"]
	MapaMontador.sem_geometria_do_terreno = not RelevoDasIlhas.desligado
	var raiz := MapaMontador.criar_raiz(self)
	raiz_do_mapa = raiz
	# As PEÇAS do mapa (casas, árvores, e os modelos de inimigos e NPCs, que o espelho move) entram ilha por ilha, perto do jogador, como na história.
	var bib := MapaMontador.biblioteca_em_uso()
	var caixas: Dictionary = ModoHistoriaScript.DetectorDeIlha.Ilhas.caixas(mapa)
	_streaming = StreamingDeIlhas.new()
	_streaming.name = "StreamingDeIlhas"
	add_child(_streaming)
	_streaming.configurar(raiz, mapa, bib, caixas)
	_streaming.jogador_de = jogador_local
	_streaming.ao_ligar = _ligar_ilha_do_convidado                                  # as peças + os personagens como FANTOCHES (sem IA); a vida deles é do anfitrião
	_perfil = PerfilGrafico.new()                       # modos de desempenho e distância, como no anfitrião
	_perfil.name = "PerfilGrafico"
	_perfil.raiz_do_mapa = raiz
	_perfil.streaming = _streaming
	add_child(_perfil)
	_streaming.ao_desligar = func(_id: String, _ids: Array, _nos: Array) -> void: pass      # mesma assinatura do `ao_desligar.call(id, ids, nos)` (04/12: com 1 argumento a descarga parava no meio)
	RelevoDasIlhas.montar(raiz, mapa)
	MapaMontador.marcar_cenario(raiz)
	var oceano := preload("res://src/world/oceano_historia.gd").new()
	oceano.name = "Oceano"
	add_child(oceano)
	oceano.configurar(mapa)
	AguaDoMundo.registrar(mapa, oceano)       # o jogo sabe onde é água (sem isto a câmera é tratada como submersa: tudo sai com um tom verde)
	_na_agua = JogadorNaAgua.new()                    # rasa, nado e fôlego, como no anfitrião (24/12/2026)
	_na_agua.name = "JogadorNaAgua"
	_na_agua.jogador_de = jogador_local
	_na_agua.progressao = progressao
	add_child(_na_agua)
	_hud.ligar_agua(_na_agua)
	var mergulho := preload("res://src/historia/agua/luz_de_mergulho.gd").new()
	mergulho.name = "LuzDeMergulho"
	mergulho.jogador_de = jogador_local
	add_child(mergulho)
	_jogadores = Node3D.new()
	_jogadores.name = "Players"
	add_child(_jogadores)
	ModoHistoriaScript.ligar_spawner(self, _jogadores)
	var espelho := EspelhoDeEntidades.new()
	espelho.name = "EspelhoDeEntidades"
	espelho.raiz = raiz
	add_child(espelho)
	var acoes := preload("res://src/historia/acoes_do_convidado.gd").new()      # soco, espada, guarda e leme: pedidos ao anfitrião
	acoes.jogadores = _jogadores
	acoes.espelho = espelho
	acoes.jogador_de = jogador_local
	add_child(acoes)
	# Itens largados no chão (16/12/2026): o convidado os vê (e, quando tiver mochila, pega: `capacidade`/`receptor`). O servidor manda o que já existe.
	itens_no_chao = ItensNoChao.new()
	itens_no_chao.name = "ItensNoChao"
	itens_no_chao.jogador_de = jogador_local
	add_child(itens_no_chao)
	GameFlow.rpc_id(1, "_item_chao_pedir_tudo")
	var onde: Vector3 = mapa["spawn"]["posicao"]
	var tudo := OS.get_environment("SOP_COOP_CARREGAR_TUDO") == "1"          # só em teste: carrega todas as ilhas (como o anfitrião de teste faz)
	_streaming.descarrega = not tudo
	await _streaming.carregar_inicial(onde, tudo)
	multiplayer.server_disconnected.connect(_servidor_caiu)
	# Pede ao servidor para nascer, com o corpo e a aparência do PRÓPRIO save (o progresso de cada convidado fica no PC dele).
	var prog := progressao
	var fruta := fruta_forcada if not fruta_forcada.is_empty() else prog.fruta_a_equipar()      # a fruta do PRÓPRIO save dele
	progressao.mudou.connect(_ao_mudar_progresso)
	GameFlow.rpc_id(1, "_pedir_nascer_na_historia", prog.corpo, prog.tom_de_pele, prog.aparencia, fruta, prog.para_dict())
	pronto = true
	MonitorDeCarga.terminar()


## Os personagens do East Blue (a maioria dos inimigos e aliados do mapa) nascem das peças, com o mesmo nome "MP_<id>" que o anfitrião usa. Aqui são FANTOCHES: o corpo e o
## visual idênticos, mas sem processamento próprio (sem IA, sem física, sem dano): quem os move é o `EspelhoDeEntidades`, pelo nome.
func _ligar_ilha_do_convidado(_id: String, sub: Dictionary) -> void:
	var bib := MapaMontador.biblioteca_em_uso()
	for p: Dictionary in sub["pecas"]:                                              # as áreas de animais são do editor: no jogo não se veem (como em PopulacaoDeAnimais.ligar)
		if p["tipo"] == "area_animais":
			var area := raiz_do_mapa.get_node_or_null(NodePath(String(p["id"]))) as Node3D
			if area != null:
				area.visible = false
	EspelhoDeEntidades.Fantoches.ligar_pecas(raiz_do_mapa, sub, bib)                  # NPCs e bestas, idem (23/12/2026)
	_aplicar_crises()
	for pers in PersonagensEastBlue.ligar_no_mapa(raiz_do_mapa, sub, bib):
		pers.process_mode = Node.PROCESS_MODE_DISABLED
		EspelhoDeEntidades.acordar_visual(pers)
		pers.add_to_group("fantoche_coop")
	_perfil.cobrir(raiz_do_mapa)


## Golpe simples no inimigo do espelho (até 3,2 m). O jogo usa o soco direcional (`AcoesDoConvidado`); este fica para a sonda de rede.
const ALCANCE_DO_GOLPE := 3.2


const ARQUIVO_LOCAL := "user://coop_convidado.json"          # progresso do convidado: fica no PC dele (decisão do dono, 30/11)
static var fruta_forcada := ""                                 # só em teste: a fruta que o convidado leva sem depender do save
var golpes_dados := 0
var xp := 0
var _rotulo: Label


## Lê o total de golpes do arquivo local e põe um contador discreto na tela.
func _ligar_hud_local() -> void:
	if FileAccess.file_exists(ARQUIVO_LOCAL):
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO_LOCAL))
		if lido is Dictionary:
			golpes_dados = int((lido as Dictionary).get("golpes", 0))
			xp = int((lido as Dictionary).get("xp", 0))
	var camada := CanvasLayer.new()
	_rotulo = Label.new()
	_rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER       # no topo ao centro: o canto é das barras de vida
	_rotulo.add_theme_font_size_override("font_size", 18)
	_rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	_rotulo.add_theme_constant_override("outline_size", 6)
	camada.add_child(_rotulo)
	_rotulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_rotulo.offset_top = 6.0
	add_child(camada)
	_atualizar_hud_local()


func _atualizar_hud_local() -> void:
	if _rotulo != null:
		_rotulo.text = "CO-OP · nível %d · XP %d · golpes %d" % [nivel(), xp, golpes_dados]


func _gravar_local() -> void:
	var f := FileAccess.open(ARQUIVO_LOCAL, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"golpes": golpes_dados, "xp": xp}))


func nivel() -> int:
	return 1 + xp / 100


## Chamado pelo servidor (via GameFlow): XP ganho com o golpe validado.
func ganhar_xp(quanto: int) -> void:
	xp += maxi(quanto, 0)
	_atualizar_hud_local()
	_gravar_local()


func golpear_mais_proximo() -> bool:
	var eu := jogador_local()
	var espelho := get_node_or_null("EspelhoDeEntidades") as EspelhoDeEntidades
	if eu == null or espelho == null:
		return false
	var melhor: Node3D = null
	var menor := ALCANCE_DO_GOLPE
	for no in espelho.alvos_conhecidos():
		var d := no.global_position.distance_to(eu.global_position)
		if d < menor:
			menor = d
			melhor = no
	if melhor == null:
		return false
	var chave := espelho.chave_de(melhor)
	if chave.is_empty():
		return false
	GameFlow.rpc_id(1, "_golpe_na_historia", chave)
	golpes_dados += 1
	_atualizar_hud_local()
	_gravar_local()
	SunaVisual.estouro(get_tree(), melhor.global_position + Vector3.UP, 0.4, 14, 4.0)     # um respingo de acerto (a vida real é do servidor)
	return true


## Quem leva as teclas de técnica à fruta no anfitrião é a `HistoriaHud`, que o convidado não tem.
func _tecla_de_fruta(k: InputEventKey) -> bool:
	var eu := jogador_local()
	var ctl := ControladorFrutaMinePiece.de(eu) if eu != null else null
	if ctl == null or not ctl.fruta_ativa() or not ctl.has_method("usar_tecla"):
		return false
	var t := OS.get_keycode_string(k.keycode if k.keycode != 0 else k.physical_keycode)
	if not (t in ["Z", "X", "C", "V", "B", "N"] or (t in ["F", "G"] and k.pressed and not AkumaRegras.golpe(ctl.fruta_id, t).is_empty())):
		return false
	ctl.usar_tecla(t, k.pressed)
	return true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo and _tecla_de_fruta(event):
		get_viewport().set_input_as_handled()
		return


## Fruta dos OUTROS jogadores trocada no meio da sessão (02/12/2026, achado pela sonda de rede da Moku): a fruta só vinha
## nos dados do nascimento, então se o host comia outra fruta depois, este convidado não criava o controlador dela e
## os efeitos dele (eventos `mostrar_*`) caíam em "Node not found". `current_fruit_id` já é replicado: quando ele muda,
## reequipa aqui pelo mesmo caminho do nascimento. Só desenho/cópias; o dano continua decidido no servidor.
var _frutas_t := 0.0
func _physics_process(dt: float) -> void:
	_frutas_t -= dt
	if _frutas_t > 0.0 or _jogadores == null:
		return
	_frutas_t = 0.25
	for j in _jogadores.get_children():
		if not (j is Player) or j._is_authority:
			continue
		var id := str(j.current_fruit_id)
		if precisa_reequipar(j, id):
			load("res://src/historia/ModoHistoria.gd").equipar_fruta(j, id)      # sem class_name; carregado sob demanda (cacheado pelo ResourceLoader)


static func precisa_reequipar(j: Player, id: String) -> bool:
	var ctl := ControladorFrutaMinePiece.de(j)
	var do_mod := FrutasDoMod.contem(id) or CatalogoFrutasMinePiece.contem(id)
	if do_mod:
		return ctl == null or ctl.fruta_id != id
	if ctl != null:
		return true                                    # trocou para fruta sem controlador do mod: o antigo sai
	return id == GoroGoroMinePiece.ID and GoroGoroMinePiece.de(j) == null


## O anfitrião avisou que a Vila Inicial foi destruída.
func destruir_vila() -> void:
	VilaDestruida.tirar_da_particao(_streaming)


## Crises perdidas no mundo do anfitrião. Nada disto entra no save do convidado.
const Crises := preload("res://src/historia/consequencias/tabela_de_crises.gd")
const Tumulo := preload("res://src/historia/consequencias/tumulo.gd")
var _crises: PackedStringArray = []
var _tumulos := {}


func receber_crises(ids: PackedStringArray) -> void:
	_crises = ids
	_aplicar_crises()


func _aplicar_crises() -> void:
	for id in _crises:
		var c: Dictionary = Crises.TABELA.get(id, {})
		if c.is_empty():
			continue                                     # veio da rede: só o que a tabela conhece
		for n in raiz_do_mapa.get_children():
			if n is NpcDaIlha and n.tipo in c["npcs"]:
				n.queue_free()
		if not _tumulos.has(id):
			var lugar: Variant = Tumulo.lugar(_streaming.mapa["pecas"], MapaMontador.biblioteca_em_uso(), c["npcs"][0])
			if lugar != null:
				_tumulos[id] = Tumulo.new(c["tumulo"])
				add_child(_tumulos[id])
				_tumulos[id].global_transform = lugar


func jogador_local() -> Player:
	return _jogadores.get_node_or_null(str(multiplayer.get_unique_id())) as Player if _jogadores != null and multiplayer.has_multiplayer_peer() else null      # saindo da partida: já sem rede


func _servidor_caiu() -> void:
	push_warning("[ModoHistoriaConvidado] o servidor caiu: voltando ao menu")
	ClientManager.leave()
	get_tree().change_scene_to_file(GameFlow.MENU_SCENE)
