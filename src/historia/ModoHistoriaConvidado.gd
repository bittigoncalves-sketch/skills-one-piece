extends "res://src/historia/ModoHistoria.gd"
## CENA DO CONVIDADO no Modo História em rede (30/11/2026; refeita em 24/12/2026, pedido do dono: "colocar tudo existente ao jogador convidado").
##
## HERDA o Modo História: HUD, lojas, conversas, missões, pets, pesca, baús, inventário e o save são os dele, com o progresso no PC do convidado.
## Só muda o que é do anfitrião:
##   · inimigos, bestas, animais e personagens do mapa são FANTOCHES movidos pelo `EspelhoDeEntidades`, e quem os fere é o anfitrião;
##   · o corpo nasce pelo `MultiplayerSpawner` do servidor;
##   · soco, espada, guarda e o leme do barco do anfitrião viram pedidos (`AcoesDoConvidado`).
## Missões são do progresso DELE: os inimigos que elas criam nascem aqui; o anfitrião os vê e acerta (`inimigos_do_convidado.gd`).
## A raiz TEM de se chamar "ModoHistoria" (ver o .tscn): os caminhos do spawner e do `Players` precisam ser idênticos nos dois lados.

const ModoHistoriaScript := preload("res://src/historia/ModoHistoria.gd")
const AcoesDoConvidadoNet := preload("res://src/historia/acoes_do_convidado.gd")

const ARQUIVO_LOCAL := "user://coop_convidado.json"          # contador de golpes e XP das partidas em rede
static var fruta_forcada := ""                                 # só em teste: a fruta que o convidado leva sem depender do save
var golpes_dados := 0
var xp := 0
var pronto := false                                            # o pedido de nascer foi mandado (as sondas esperam isto)
var _rotulo: Label
var _espelho: EspelhoDeEntidades
var _acoes: Node

var raiz_do_mapa: Node3D:
	get: return _raiz_do_mapa


func _ready() -> void:
	convidado = true
	add_to_group("modo_historia_convidado")
	multiplayer.server_disconnected.connect(_servidor_caiu)
	_ligar_contador()
	# Os dois nós que recebem RPC existem ANTES da carga: o anfitrião já transmite enquanto o mapa daqui ainda monta.
	_espelho = EspelhoDeEntidades.new()
	_espelho.name = "EspelhoDeEntidades"
	add_child(_espelho)
	_acoes = AcoesDoConvidadoNet.new()
	_acoes.espelho = _espelho
	_acoes.jogador_de = jogador_local
	add_child(_acoes)
	var meus := preload("res://src/historia/inimigos_do_convidado.gd").new()
	meus.name = "InimigosDoConvidado"
	add_child(meus)
	await super()


## Chamado pelo `_ready` do Modo História depois que o mapa está de pé.
func _nascer_jogador(_posicao: Vector3) -> void:
	ModoHistoriaScript.ligar_spawner(self, _jogadores)
	_espelho.raiz = _raiz_do_mapa
	_acoes.jogadores = _jogadores
	move_child(_acoes, -1)                  # nasceu antes da carga (RPC); no teclado ele vem na frente: o Y do barco é dele quando há barco
	if not fruta_forcada.is_empty():
		progressao.comer_fruta(fruta_forcada)
		progressao.item_ativo = "fruta"
	GameFlow.rpc_id(1, "_pedir_nascer_na_historia", progressao.corpo, progressao.tom_de_pele, progressao.aparencia,
		progressao.fruta_a_equipar(), progressao.para_dict())
	pronto = true
	var jogador: Player = null
	while jogador == null and is_inside_tree():
		await get_tree().physics_frame
		jogador = jogador_local()
	if jogador == null:
		return
	await get_tree().process_frame                              # o spawn instala o combate no quadro seguinte
	aplicar_progressao(jogador, progressao, true)
	if Prontos.por_id(perfil_ativo) != null:
		Prontos.por_id(perfil_ativo).vestir(jogador)
	if _animais != null:
		_animais.definir_jogador(jogador)
	GameFlow.rpc_id(1, "_item_chao_pedir_tudo")
	_terminar_carga()


## Uma ilha entrou: o que é local (NPCs com conversa e loja, casas, pomar, coleta, pets) como no anfitrião; o que ele governa vira fantoche.
func _ligar_ilha(id: String, sub: Dictionary) -> void:
	var bib := MapaMontador.biblioteca_em_uso()
	var raiz := _raiz_do_mapa
	_subs_de_ilha[id] = sub
	_companhia.ligar_no_mapa(raiz, sub, bib)
	_navegacao.ligar_no_mapa(raiz, sub, bib)
	var n0 := _npcs.npcs.size()
	_npcs.ligar_no_mapa(raiz, sub, bib)
	var entidades: Array = []
	entidades.append_array(_npcs.npcs.slice(n0))
	if casas != null:
		casas.ligar_no_mapa(raiz, sub, bib)
	if props_dos_macacos != null:
		props_dos_macacos.ligar_no_mapa(raiz, sub)
	for p: Dictionary in sub["pecas"]:                           # as áreas de animais são do editor: no jogo não se veem
		if p["tipo"] == "area_animais":
			var area := raiz.get_node_or_null(NodePath(String(p["id"]))) as Node3D
			if area != null:
				area.visible = false
	EspelhoDeEntidades.Fantoches.ligar_pecas(raiz, sub, bib, false)        # bestas (os NPCs são os locais, acima)
	for pers in PersonagensEastBlue.ligar_no_mapa(raiz, sub, bib):
		pers.process_mode = Node.PROCESS_MODE_DISABLED
		EspelhoDeEntidades.acordar_visual(pers)
		pers.add_to_group("fantoche_coop")
		entidades.append(pers)
	_pomar.ligar(raiz, sub, bib, id)
	_coleta.ligar(raiz, sub, bib, progressao, _pomar)
	if not id.is_empty():
		_lod.ligar_ilha(id, raiz, sub["pecas"], bib, _ilhas.caixas)
	_lod.registrar(entidades)
	if _perfil != null:
		_perfil.cobrir(raiz)                                   # objetos pequenos somem de longe, como no anfitrião


## O progresso dele é gravado; o lugar onde está no mundo do anfitrião não (a campanha solo continua de onde parou).
func gravar_local(_fechando := false) -> void:
	if progressao != null:
		progressao.salvar(caminho_do_progresso())


## Povoar/despovoar ilha é decisão do anfitrião.
func trocar_povoada(_novo: String) -> void:
	pass


## Trocou o item na mão, a fruta, a armadura ou os pontos: aplica e grava aqui (como na história) e avisa o anfitrião.
func _ao_mudar_progresso() -> void:
	super()
	if jogador_local() != null and multiplayer.has_multiplayer_peer():
		GameFlow.rpc_id(1, "_ficha_na_historia", progressao.para_dict())


func _ligar_contador() -> void:
	if FileAccess.file_exists(ARQUIVO_LOCAL):
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO_LOCAL))
		if lido is Dictionary:
			golpes_dados = int((lido as Dictionary).get("golpes", 0))
			xp = int((lido as Dictionary).get("xp", 0))
	var camada := CanvasLayer.new()
	_rotulo = Label.new()
	_rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER       # no topo ao centro: o canto é das barras de vida
	_rotulo.add_theme_font_size_override("font_size", 16)
	_rotulo.add_theme_color_override("font_outline_color", Color.BLACK)
	_rotulo.add_theme_constant_override("outline_size", 6)
	camada.add_child(_rotulo)
	_rotulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_rotulo.offset_top = 4.0
	add_child(camada)
	_atualizar_contador()


func _atualizar_contador() -> void:
	if _rotulo != null:
		_rotulo.text = "CO-OP"


func _gravar_contador() -> void:
	var f := FileAccess.open(ARQUIVO_LOCAL, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"golpes": golpes_dados, "xp": xp}))


## Chamado pelo servidor (via GameFlow): XP ganho com o golpe validado, na ficha do convidado.
func ganhar_xp(quanto: int) -> void:
	xp += maxi(quanto, 0)
	if progressao != null:
		progressao.ganhar_xp(maxi(quanto, 0))
	_gravar_contador()


## Um inimigo do anfitrião caiu perto: o mesmo prêmio de abate, na ficha do convidado.
func premio_de_abate(nivel_inimigo: int, tipo: int, alvos := [], ato := "", bau := []) -> void:
	if progressao == null:
		return
	var moedas: int = progressao.ganhar_ouro_de_abate(nivel_inimigo, tipo)
	var extra := ""
	for alvo in alvos:                                                   # as missões dele andam com o abate do mundo do anfitrião
		if str(alvo) == "gorila_rei":
			progressao.aceitar_missao("rei_da_selva")
		for id in progressao.contar_abate(str(alvo)):
			var d := preload("res://src/historia/missoes/missoes.gd").dados(id)
			extra += "  ·  %s %d / %d" % [d["nome"], progressao.abates_da_missao(id), int(d["meta"])]
		if str(alvo) == "gorila_rei":
			progressao.entregar_missao("rei_da_selva")
	if _hud != null:
		_hud.avisar("Inimigo derrotado  ·  +%d moedas%s" % [moedas, extra])
	registrar_ato(str(ato))
	progressao.ganhar_xp_de_abate(nivel_inimigo, tipo)
	if bau.size() == 3 and baus_de_chefe != null:
		baus_de_chefe.soltar(bau[0], float(bau[1]), str(bau[2]))          # o baú do chefe: cada jogador abre o seu


## Golpe simples no inimigo do espelho (até 3,2 m). O jogo usa o soco direcional; este fica para a sonda de rede.
const ALCANCE_DO_GOLPE := 3.2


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
	_gravar_contador()
	SunaVisual.estouro(get_tree(), melhor.global_position + Vector3.UP, 0.4, 14, 4.0)
	return true


## Fruta dos OUTROS jogadores trocada no meio da sessão (02/12/2026): a fruta só vinha no nascimento; `current_fruit_id` é replicado e,
## quando muda, reequipa aqui. Só desenho; o dano continua no servidor.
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
			ModoHistoriaScript.equipar_fruta(j, id)


static func precisa_reequipar(j: Player, id: String) -> bool:
	var ctl := ControladorFrutaMinePiece.de(j)
	var do_mod := FrutasDoMod.contem(id) or CatalogoFrutasMinePiece.contem(id)
	if do_mod:
		return ctl == null or ctl.fruta_id != id
	if ctl != null:
		return true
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
		for n in _raiz_do_mapa.get_children():
			if n is NpcDaIlha and n.tipo in c["npcs"]:
				n.queue_free()
		if not _tumulos.has(id):
			var lugar: Variant = Tumulo.lugar(_streaming.mapa["pecas"], MapaMontador.biblioteca_em_uso(), c["npcs"][0])
			if lugar != null:
				_tumulos[id] = Tumulo.new(c["tumulo"])
				add_child(_tumulos[id])
				_tumulos[id].global_transform = lugar


func _servidor_caiu() -> void:
	push_warning("[ModoHistoriaConvidado] o servidor caiu: voltando ao menu")
	ClientManager.leave()
	get_tree().change_scene_to_file(GameFlow.MENU_SCENE)
