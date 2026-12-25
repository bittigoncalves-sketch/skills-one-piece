class_name MenuDePausa
extends Control
# ============================================================================
#  MENU DE PAUSA DO MODO HISTÓRIA (25/11/2026, pedido do dono): o ESC não leva mais ao menu inicial com "Sair do jogo" — abre
#  "Configurações" (volume geral, tela cheia, sensibilidade do mouse, bonecos de treino) e a opção "Salvar e sair", que grava
#  o progresso e fecha o jogo. Mesma interface do `MainMenu` que a HUD usava (`setup/open_menu/close_menu/toggle/is_open`).
#  O jogo NÃO pausa (é multiplayer-capaz); só o mouse é solto e as janelas se fecham pela HUD.
# ============================================================================

const LARGURA := 460.0

var _open := false
var _hud_ref: Node = null
var _volume: HSlider
var _tela_cheia: CheckBox
var _efeitos: CheckBox
var _sens: HSlider
var _desempenho: OptionButton
var _distancia: OptionButton
var _principal: VBoxContainer
var _otimizacao: VBoxContainer
var _textura: OptionButton
var _opcoes := {}
## Ordem da lista → modo gravado.
const MODOS_DE_DESEMPENHO := [["Automático", PerfilGrafico.Modo.AUTO], ["PC batata", PerfilGrafico.Modo.BATATA], ["PC fraco", PerfilGrafico.Modo.FRACO],
	["PC considerável", PerfilGrafico.Modo.CONSIDERAVEL], ["PC moderno", PerfilGrafico.Modo.MODERNO]]
var _bonecos := {}
var _salvando := false


func setup(hud: Node) -> void:
	_hud_ref = hud


func is_open() -> bool:
	return _open


func toggle() -> void:
	if _open:
		close_menu()
	else:
		open_menu()


func open_menu() -> void:
	_mostrar_otimizacao(false)
	_open = true
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_menu() -> void:
	_open = false
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	name = "MenuDePausa"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.55)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var painel := PanelContainer.new()
	painel.name = "Painel"
	painel.add_theme_stylebox_override("panel", EstiloDaHistoria.painel())
	painel.custom_minimum_size = Vector2(LARGURA, 0)
	centro.add_child(painel)
	var margem := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 24)
	painel.add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	margem.add_child(coluna)
	_principal = coluna
	_criar_otimizacao(margem)
	coluna.add_child(EstiloDaHistoria.rotulo("Configurações", EstiloDaHistoria.DOURADO, 26))
	_volume = _controle(coluna, "Volume geral", 0.0, 1.0, 0.05, func(v): _gf().call("set_volume", v))
	_volume.name = "Volume"
	_sens = _controle(coluna, "Sensibilidade do mouse", 0.25, 2.0, 0.05, func(v): _gf().call("set_sensibilidade", v))
	_sens.name = "Sensibilidade"
	_tela_cheia = CheckBox.new()
	_tela_cheia.name = "TelaCheia"
	_tela_cheia.text = "Tela cheia"
	_tela_cheia.toggled.connect(func(b): _gf().call("set_tela_cheia", b))
	coluna.add_child(_tela_cheia)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	var rot := EstiloDaHistoria.rotulo("Modo de desempenho", EstiloDaHistoria.TEXTO, 15)
	rot.custom_minimum_size = Vector2(190, 0)
	linha.add_child(rot)
	_desempenho = OptionButton.new()
	_desempenho.name = "Desempenho"
	_desempenho.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m in MODOS_DE_DESEMPENHO:
		_desempenho.add_item(m[0])
	_desempenho.item_selected.connect(func(i: int): PerfilGrafico.definir_modo(MODOS_DE_DESEMPENHO[i][1], get_tree()))
	linha.add_child(_desempenho)
	coluna.add_child(linha)
	var linha_dist := HBoxContainer.new()
	linha_dist.add_theme_constant_override("separation", 12)
	var rot_dist := EstiloDaHistoria.rotulo("Distância de renderização", EstiloDaHistoria.TEXTO, 15)
	rot_dist.custom_minimum_size = Vector2(190, 0)
	linha_dist.add_child(rot_dist)
	_distancia = OptionButton.new()
	_distancia.name = "Distancia"
	_distancia.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for d in PerfilGrafico.DISTANCIAS:
		_distancia.add_item(d[0])
	_distancia.item_selected.connect(func(i: int): PerfilGrafico.definir_distancia(PerfilGrafico.DISTANCIAS[i][1], get_tree()))
	linha_dist.add_child(_distancia)
	coluna.add_child(linha_dist)
	var abrir := EstiloDaHistoria.botao("Configurações de otimização", _mostrar_otimizacao.bind(true), false)
	abrir.name = "AbrirOtimizacao"
	coluna.add_child(abrir)
	_efeitos = CheckBox.new()
	_efeitos.name = "EfeitosDeTela"
	_efeitos.text = "Efeitos de tela nos golpes"
	_efeitos.tooltip_text = "Quadro de impacto (clarão rápido) e borrão de velocidade. Desligue se incomodar."
	_efeitos.toggled.connect(func(b: bool): PerfilGrafico.definir_efeitos_de_tela(b))
	coluna.add_child(_efeitos)
	for tipo in ["TrainingDummy", "AutoDummy"]:
		var cb := CheckBox.new()
		cb.name = "Boneco_" + tipo
		cb.text = str(_gf().get("DUMMIES").get(tipo, tipo))
		cb.toggled.connect(func(b): _gf().call("set_dummy", tipo, b))
		coluna.add_child(cb)
		_bonecos[tipo] = cb
	coluna.add_child(HSeparator.new())
	var continuar := EstiloDaHistoria.botao("Continuar", close_menu, true)
	continuar.name = "Continuar"
	coluna.add_child(continuar)
	# Preso no chão/numa parede (05/12/2026, jogadores de teste): volta ao ponto de chegada da ilha. Recusado em cena e luta de chefe (`Destravar`).
	var destravar := EstiloDaHistoria.botao("Destravar (F7)", _destravar, false)
	destravar.name = "Destravar"
	destravar.tooltip_text = "Preso no chão ou numa parede? Volta ao ponto de chegada desta ilha."
	coluna.add_child(destravar)
	var sair := EstiloDaHistoria.botao("Salvar e sair", salvar_e_sair, false)
	sair.name = "SalvarESair"
	coluna.add_child(sair)


## O painel das opções de otimização (24/12/2026, pedido do dono), no lugar do menu principal até o "Voltar".
func _criar_otimizacao(margem: MarginContainer) -> void:
	_otimizacao = VBoxContainer.new()
	_otimizacao.name = "Otimizacao"
	_otimizacao.visible = false
	_otimizacao.add_theme_constant_override("separation", 12)
	margem.add_child(_otimizacao)
	_otimizacao.add_child(EstiloDaHistoria.rotulo("Configurações de otimização", EstiloDaHistoria.DOURADO, 22))
	for o in PerfilGrafico.OPCOES_SIM_NAO:
		var cb := CheckBox.new()
		cb.name = "Opcao_" + str(o[0])
		cb.text = o[1]
		cb.toggled.connect(func(b: bool): PerfilGrafico.definir_opcao(o[0], b, get_tree()))
		_otimizacao.add_child(cb)
		_opcoes[o[0]] = cb
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	var rot := EstiloDaHistoria.rotulo("Nível de textura", EstiloDaHistoria.TEXTO, 15)
	rot.custom_minimum_size = Vector2(190, 0)
	linha.add_child(rot)
	_textura = OptionButton.new()
	_textura.name = "Textura"
	_textura.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for t in PerfilGrafico.TEXTURAS:
		_textura.add_item(t[0])
	_textura.item_selected.connect(func(i: int): PerfilGrafico.definir_opcao("textura", PerfilGrafico.TEXTURAS[i][1], get_tree()))
	linha.add_child(_textura)
	_otimizacao.add_child(linha)
	var padrao := EstiloDaHistoria.botao("Usar as do modo de desempenho", func():
		PerfilGrafico.restaurar_opcoes(get_tree())
		_sincronizar(), false)
	padrao.name = "OpcoesDoModo"
	_otimizacao.add_child(padrao)
	var voltar := EstiloDaHistoria.botao("Voltar", _mostrar_otimizacao.bind(false), true)
	voltar.name = "Voltar"
	_otimizacao.add_child(voltar)


func _mostrar_otimizacao(sim: bool) -> void:
	_sincronizar()
	_principal.visible = not sim
	_otimizacao.visible = sim


func _controle(coluna: VBoxContainer, titulo: String, minimo: float, maximo: float, passo: float, ao_mudar: Callable) -> HSlider:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	var rot := EstiloDaHistoria.rotulo(titulo, EstiloDaHistoria.TEXTO, 15)
	rot.custom_minimum_size = Vector2(190, 0)
	linha.add_child(rot)
	var s := HSlider.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = passo
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size = Vector2(160, 24)
	s.value_changed.connect(ao_mudar)
	linha.add_child(s)
	coluna.add_child(linha)
	return s


func _gf() -> Node:
	return get_node("/root/GameFlow")


func _sincronizar() -> void:
	if _volume == null:
		return
	var gf := _gf()
	_volume.set_value_no_signal(float(gf.get("volume")))
	_sens.set_value_no_signal(float(gf.get("sensibilidade")))
	_tela_cheia.set_pressed_no_signal(bool(gf.get("tela_cheia")))
	PerfilGrafico.carregar_uma_vez()
	for i in MODOS_DE_DESEMPENHO.size():
		if MODOS_DE_DESEMPENHO[i][1] == PerfilGrafico.modo:
			_desempenho.select(i)
	for i in PerfilGrafico.DISTANCIAS.size():
		if PerfilGrafico.DISTANCIAS[i][1] == PerfilGrafico.distancia:
			_distancia.select(i)
	_efeitos.set_pressed_no_signal(PerfilGrafico.efeitos_de_tela(false))
	for nome in _opcoes:
		(_opcoes[nome] as CheckBox).set_pressed_no_signal(bool(PerfilGrafico.valor_de(nome)))
	_textura.select(int(PerfilGrafico.valor_de("textura")))
	for tipo in _bonecos:
		(_bonecos[tipo] as CheckBox).set_pressed_no_signal(bool(gf.call("dummy_ligado", tipo)))


## Grava o progresso e fecha o jogo. Devolve true se gravou (os testes não fecham o programa: `fechar_o_jogo = false`).
var fechar_o_jogo := true


func _destravar() -> void:
	if _hud_ref != null and _hud_ref.has_method("destravar_jogador") and bool(_hud_ref.call("destravar_jogador")):
		close_menu()


func salvar_e_sair() -> bool:
	if _salvando:
		return false
	_salvando = true
	var gravou := false
	var modo := get_tree().get_first_node_in_group("modo_historia")
	if modo != null:
		modo.call("gravar_local", true)               # posição + progresso (recusa jogador fora da árvore)
		var prog: ProgressaoDoPersonagem = modo.get("progressao")
		if prog != null:
			gravou = prog.salvar(str(modo.call("caminho_do_progresso"))) == OK     # garante o save mesmo sem ilha sob os pés
	if fechar_o_jogo:
		_gf().call("quit_game")
	_salvando = false
	return gravou
