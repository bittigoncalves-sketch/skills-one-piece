class_name MainMenu
extends Control

# ============================================================================
#  MENU PRINCIPAL — SKILLS ONE PIECE (Estilo Clean Claro)
# ============================================================================

var _open := false
var _hud_ref: Node = null

## Paleta: a clara de sempre; com o tema do Minecraft (12/11/2026) vira a das telas de opções — fundo grafite, cartões escuros, texto branco.
static var COLOR_BG := Color(0.18, 0.18, 0.18, 1.0) if GuiMinecraft.disponivel() else Color(0.98, 0.98, 0.98, 1.0)
static var COLOR_TEXT_DARK := Color(0.88, 0.88, 0.88, 1.0) if GuiMinecraft.disponivel() else Color(0.1, 0.1, 0.1, 1.0)
static var COLOR_TEXT_LIGHT := Color(0.63, 0.63, 0.63, 1.0) if GuiMinecraft.disponivel() else Color(0.5, 0.5, 0.5, 1.0)
static var COLOR_BLUE := Color(0.2, 0.5, 1.0, 1.0)
static var COLOR_BORDER := Color(0.0, 0.0, 0.0, 1.0) if GuiMinecraft.disponivel() else Color(0.85, 0.85, 0.85, 1.0)
static var COLOR_CARD_BG := Color(0.12, 0.12, 0.12, 1.0) if GuiMinecraft.disponivel() else Color(1.0, 1.0, 1.0, 1.0)
static var COLOR_CARD_HOVER := Color(0.22, 0.22, 0.22, 1.0) if GuiMinecraft.disponivel() else Color(0.95, 0.96, 0.98, 1.0)

var _device_options: Array = []
var _online_input: LineEdit
var _lan_status: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	GuiMinecraft.limpar_emojis(self)
	MonitorDeCarga.marco("menu principal montado (%s)" % ("cena principal" if _hud_ref == null else "menu em jogo"))
	if _hud_ref == null:
		# Estamos na cena principal (MainMenu.tscn)
		call_deferred("open_menu")
	else:
		# Fomos instanciados pela HUD, o HUD que chama open_menu
		visible = false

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
	_open = true
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func close_menu() -> void:
	_open = false
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	# Workaround p/ bug do Godot no Linux/Wayland que trava o mouse no centro
	if _open and Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_ui() -> void:
	# Fundo branco
	var bg := ColorRect.new()
	bg.color = COLOR_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Margem principal
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(m, 18)
	add_child(margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_theme_constant_override("separation", 14)
	margin.add_child(main_vbox)

	# --- LOGO ---
	var logo_vbox := VBoxContainer.new()
	logo_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	logo_vbox.add_theme_constant_override("separation", -10)
	main_vbox.add_child(logo_vbox)

	var lbl_skills := Label.new()
	lbl_skills.text = "S  K  I  L  L  S"
	lbl_skills.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_skills.add_theme_font_size_override("font_size", 18)
	lbl_skills.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	logo_vbox.add_child(lbl_skills)

	var lbl_op := RichTextLabel.new()
	lbl_op.bbcode_enabled = true
	lbl_op.text = "[center][b][color=#1a5fb4]ONE[/color] [color=#c01c28]P I E C E[/color][/b][/center]"
	lbl_op.custom_minimum_size = Vector2(0, 58)
	lbl_op.add_theme_font_size_override("normal_font_size", 52)
	lbl_op.add_theme_font_size_override("bold_font_size", 52)
	lbl_op.scroll_active = false
	# Simula o contorno e sombra via outline nativo do texto
	lbl_op.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_op.add_theme_constant_override("outline_size", 9)
	logo_vbox.add_child(lbl_op)

	var lbl_jp := Label.new()
	lbl_jp.text = "—— ワンピース ——"
	lbl_jp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_jp.add_theme_font_size_override("font_size", 20)
	lbl_jp.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	logo_vbox.add_child(lbl_jp)

	# --- CONTEÚDO CENTRAL (Botões + Dispositivo) ---
	var center_hbox := HBoxContainer.new()
	center_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center_hbox.add_theme_constant_override("separation", 50)
	main_vbox.add_child(center_hbox)

	# Esquerda: Botões Principais
	var left_vbox := VBoxContainer.new()
	left_vbox.custom_minimum_size = Vector2(450, 0)
	left_vbox.add_theme_constant_override("separation", 10)
	center_hbox.add_child(left_vbox)

	left_vbox.add_child(_create_play_card())

	var btn_online = _create_main_button("ONLINE", "CRIE UMA SALA OU ENTRE POR ID", "🌐", false)
	var online_vbox_parent: VBoxContainer = btn_online.get_meta("content_vbox")
	var online_margin := MarginContainer.new()
	online_margin.add_theme_constant_override("margin_top", 14)
	var online_vbox := VBoxContainer.new()
	online_vbox.add_theme_constant_override("separation", 10)
	online_margin.add_child(online_vbox)

	var in_style := StyleBoxFlat.new()
	in_style.bg_color = COLOR_CARD_HOVER
	in_style.set_corner_radius_all(6)
	in_style.set_border_width_all(1)
	in_style.border_color = COLOR_BORDER

	# --- CRIAR SERVIDOR ---
	var btn_create := Button.new()
	btn_create.text = "＋  CRIAR SERVIDOR"
	btn_create.custom_minimum_size = Vector2(0, 40)
	btn_create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var create_style := in_style.duplicate()
	create_style.bg_color = COLOR_BLUE
	create_style.border_color = Color(0.1, 0.4, 0.85, 1.0)
	btn_create.add_theme_stylebox_override("normal", create_style)
	btn_create.add_theme_stylebox_override("hover", _hover_style(create_style))
	btn_create.add_theme_stylebox_override("pressed", create_style)
	btn_create.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_create.add_theme_font_size_override("font_size", 15)
	btn_create.pressed.connect(_on_create_server_pressed)
	# Lado a lado com o CRIAR SERVIDOR (30/11/2026): a altura do menu é medida, uma linha a mais empurra CONFIGURAÇÕES para fora.
	# "NA HISTÓRIA" cria a sala no Modo História (co-op: os amigos entram no mundo do anfitrião).
	var linha_servidor := HBoxContainer.new()
	linha_servidor.name = "LinhaCriarServidor"
	linha_servidor.add_theme_constant_override("separation", 6)
	linha_servidor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_create.text = "＋  CRIAR SERVIDOR"
	btn_create.size_flags_stretch_ratio = 1.0
	linha_servidor.add_child(btn_create)
	var btn_create_story := Button.new()
	btn_create_story.name = "CriarServidorHistoria"
	btn_create_story.text = "📜  NA HISTÓRIA"
	btn_create_story.tooltip_text = "Cria o servidor no Modo História: os amigos entram no seu mundo"
	btn_create_story.custom_minimum_size = Vector2(0, 40)
	btn_create_story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var story_style := create_style.duplicate()
	story_style.bg_color = Color(0.75, 0.11, 0.16)
	story_style.border_color = Color(0.55, 0.06, 0.1, 1.0)
	btn_create_story.add_theme_stylebox_override("normal", story_style)
	btn_create_story.add_theme_stylebox_override("hover", _hover_style(story_style))
	btn_create_story.add_theme_stylebox_override("pressed", story_style)
	btn_create_story.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_create_story.add_theme_font_size_override("font_size", 15)
	btn_create_story.pressed.connect(_on_create_story_server_pressed)
	linha_servidor.add_child(btn_create_story)
	online_vbox.add_child(linha_servidor)

	# --- CONECTAR POR LAN ---
	# Caminho SEM digitação: o host anuncia por UDP e este botão acha sozinho.
	# Fica logo abaixo do CRIAR SERVIDOR porque é o par natural dele — um abre a
	# sala, o outro entra nela. O campo de ID continua abaixo, para internet.
	var btn_lan := Button.new()
	btn_lan.text = "🔍  CONECTAR POR LAN"
	btn_lan.custom_minimum_size = Vector2(0, 40)
	btn_lan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lan_style := in_style.duplicate()
	lan_style.bg_color = Color(0.13, 0.55, 0.35, 1.0)
	lan_style.border_color = Color(0.08, 0.40, 0.25, 1.0)
	btn_lan.add_theme_stylebox_override("normal", lan_style)
	btn_lan.add_theme_stylebox_override("hover", _hover_style(lan_style))
	btn_lan.add_theme_stylebox_override("pressed", lan_style)
	btn_lan.add_theme_color_override("font_color", Color(1, 1, 1))
	btn_lan.add_theme_font_size_override("font_size", 15)
	btn_lan.pressed.connect(_on_lan_pressed.bind(btn_lan))
	online_vbox.add_child(btn_lan)

	_lan_status = Label.new()
	_lan_status.add_theme_font_size_override("font_size", 12)
	_lan_status.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	_lan_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lan_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lan_status.visible = false
	online_vbox.add_child(_lan_status)

	# --- ENTRAR POR ID ---
	var online_hbox := HBoxContainer.new()
	online_hbox.add_theme_constant_override("separation", 8)
	_online_input = LineEdit.new()
	_online_input.placeholder_text = "ID DA SALA"
	_online_input.custom_minimum_size = Vector2(0, 40)
	_online_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_online_input.add_theme_font_size_override("font_size", 14)
	_online_input.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	_online_input.add_theme_stylebox_override("normal", in_style)
	online_hbox.add_child(_online_input)

	var btn_join := Button.new()
	btn_join.text = "ENTRAR"
	btn_join.custom_minimum_size = Vector2(85, 40)
	var join_style := in_style.duplicate()
	btn_join.add_theme_stylebox_override("normal", join_style)
	btn_join.add_theme_stylebox_override("hover", _hover_style(join_style))
	btn_join.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	btn_join.add_theme_font_size_override("font_size", 14)
	btn_join.pressed.connect(_on_join_pressed)
	online_hbox.add_child(btn_join)
	online_vbox.add_child(online_hbox)

	online_vbox_parent.add_child(online_margin)
	left_vbox.add_child(btn_online)
	_online_input.text_submitted.connect(func(_t): _on_join_pressed())

	# ⚠️ CUSTOMIZAÇÃO BLOQUEADA enquanto o modelo do personagem é atualizado
	# (2026-09-08). O botão continua na tela, mas dizendo POR QUE não abre — some
	# do menu seria pior: o jogador acharia que o recurso foi removido.
	#
	# Quem manda é `Visual.PADRONIZADO`, não este arquivo. A trava real está lá,
	# no ponto por onde o jogo TAMBÉM passa; aqui é só a porta da frente. Ligar
	# só aqui deixaria a partida continuar montando o personagem salvo.
	var btn_custom = _create_main_button(
		"CUSTOMIZAÇÃO",
		"EM ATUALIZAÇÃO — PERSONAGEM PADRÃO POR ENQUANTO" if Visual.PADRONIZADO \
			else "ACESSÓRIOS E COR DO PERSONAGEM",
		"🎩", true)
	if Visual.PADRONIZADO:
		btn_custom.modulate = Color(1, 1, 1, 0.45)
		btn_custom.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
	else:
		btn_custom.gui_input.connect(_on_btn_input.bind(btn_custom, _on_customizacao_pressed))
	left_vbox.add_child(btn_custom)

	var btn_config = _create_main_button("CONFIGURAÇÕES", "AJUSTE AS OPÇÕES DO JOGO", "⚙️", true)
	btn_config.gui_input.connect(_on_btn_input.bind(btn_config, _on_config_pressed))
	left_vbox.add_child(btn_config)

	# Direita: Seletor de Dispositivo
	var right_vbox := VBoxContainer.new()
	center_hbox.add_child(right_vbox)

	var dev_panel := PanelContainer.new()
	var dp_style := StyleBoxFlat.new()
	dp_style.bg_color = COLOR_CARD_BG
	dp_style.border_color = COLOR_BORDER
	dp_style.set_border_width_all(1)
	dp_style.set_corner_radius_all(8)
	dp_style.shadow_color = Color(0, 0, 0, 0.05)
	dp_style.shadow_size = 10
	dev_panel.add_theme_stylebox_override("panel", dp_style)
	dev_panel.custom_minimum_size = Vector2(280, 0)
	right_vbox.add_child(dev_panel)

	var dev_margin := MarginContainer.new()
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		dev_margin.add_theme_constant_override(m, 20)
	dev_panel.add_child(dev_margin)

	var dev_list := VBoxContainer.new()
	dev_list.add_theme_constant_override("separation", 15)
	dev_margin.add_child(dev_list)

	var lbl_dev := Label.new()
	lbl_dev.text = "ESTOU JOGANDO EM:"
	lbl_dev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_dev.add_theme_font_size_override("font_size", 14)
	lbl_dev.add_theme_font_size_override("font_weight", 700)
	lbl_dev.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	dev_list.add_child(lbl_dev)

	var opt_cel := _create_device_option("📱", "CELULAR", false); opt_cel.set_meta("dev_id", "celular")
	var opt_tab := _create_device_option("📱", "TABLET", false); opt_tab.set_meta("dev_id", "tablet")
	var opt_pc := _create_device_option("💻", "PC / NOTEBOOK", true); opt_pc.set_meta("dev_id", "pc")
	_device_options = [opt_cel, opt_tab, opt_pc]

	for opt in _device_options:
		dev_list.add_child(opt)
		opt.gui_input.connect(_on_device_selected.bind(opt))

	var lbl_dev_info := Label.new()
	lbl_dev_info.text = "Padrão definido para PC / Notebook"
	lbl_dev_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_dev_info.add_theme_font_size_override("font_size", 11)
	lbl_dev_info.add_theme_color_override("font_color", COLOR_TEXT_LIGHT)
	right_vbox.add_child(lbl_dev_info)

	var builder := _play_button("SKILLS BUILDER", Color(0.13, 0.35, 0.31), _on_skills_builder_pressed)
	builder.name = "SkillsBuilder"
	builder.tooltip_text = "Criar, editar e testar habilidades em uma arena própria"
	builder.custom_minimum_size.y = 44
	builder.visible = SkillsPublicadas.ativo()      # desativado por padrão (27/10/2026)
	right_vbox.add_child(builder)

	# --- RODAPÉ ---
	var footer := Control.new()
	footer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)

	var lbl_version := Label.new()
	lbl_version.text = "VERSÃO 0.1.0"
	lbl_version.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	lbl_version.position = Vector2(40, -60)
	lbl_version.add_theme_font_size_override("font_size", 14)
	lbl_version.add_theme_color_override("font_color", COLOR_TEXT_LIGHT)
	footer.add_child(lbl_version)

	var social_hbox := HBoxContainer.new()
	social_hbox.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	social_hbox.position.y = -70
	social_hbox.add_theme_constant_override("separation", 15)
	footer.add_child(social_hbox)

	# Com o tema do Minecraft a fonte pixel não tem emoji: os botões levam uma sigla de texto.
	var vanilla := GuiMinecraft.disponivel()
	social_hbox.add_child(_create_social_btn("DC" if vanilla else "👾")) # Discord
	social_hbox.add_child(_create_social_btn("GH" if vanilla else "🐙")) # GitHub
	social_hbox.add_child(_create_social_btn("?" if vanilla else "📖")) # Wiki/Docs

	# --- BONECOS DE TREINO (canto inferior direito, logo acima do SAIR) ---
	#
	# Fica no RODAPÉ e não na coluna de CONFIGURAÇÕES por uma razão prática: o
	# botão de configurações ainda é um `print` de "not implemented", e enterrar
	# a única preferência que o jogo tem atrás dele seria escondê-la. Aqui ela
	# está no mesmo canto em que aparece durante a partida, então o jogador
	# aprende o lugar uma vez só.
	#
	# O menu escreve no `GameFlow`, que grava em `user://settings.cfg` e, se já
	# houver mundo carregado (este menu também abre no ESC, em partida), manda o
	# pedido para o servidor na hora. O painel não conhece nem `Main` nem rede.
	var dummy_box := VBoxContainer.new()
	dummy_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dummy_box.position = Vector2(-260, -190)
	dummy_box.custom_minimum_size = Vector2(220, 0)
	dummy_box.add_theme_constant_override("separation", 6)
	footer.add_child(dummy_box)

	var lbl_dummy := Label.new()
	lbl_dummy.text = "BONECOS DE TREINO"
	lbl_dummy.add_theme_font_size_override("font_size", 12)
	lbl_dummy.add_theme_color_override("font_color", COLOR_TEXT_LIGHT)
	dummy_box.add_child(lbl_dummy)

	for tipo in GameFlow.DUMMIES:
		var cb := CheckBox.new()
		cb.text = str(GameFlow.DUMMIES[tipo])
		cb.button_pressed = GameFlow.dummy_ligado(str(tipo))
		cb.add_theme_font_size_override("font_size", 13)
		cb.add_theme_color_override("font_color", COLOR_TEXT_DARK)
		cb.add_theme_color_override("font_hover_color", COLOR_TEXT_DARK)
		cb.add_theme_color_override("font_pressed_color", COLOR_TEXT_DARK)
		cb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cb.toggled.connect(_on_dummy_toggled.bind(str(tipo)))
		dummy_box.add_child(cb)

	var btn_exit := Button.new()
	btn_exit.text = "🚪 SAIR DO JOGO"
	btn_exit.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_exit.position = Vector2(-220, -70)
	btn_exit.custom_minimum_size = Vector2(180, 45)
	btn_exit.add_theme_font_size_override("font_size", 14)
	btn_exit.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	var exit_style := dp_style.duplicate()
	btn_exit.add_theme_stylebox_override("normal", exit_style)
	btn_exit.add_theme_stylebox_override("hover", _hover_style(exit_style))
	btn_exit.pressed.connect(_on_quit_pressed)
	footer.add_child(btn_exit)


## JOGAR — os modos de um jogador e o editor de mapa num card só (2026-09-14,
## escolha do dono).
##
## ⚠️ MEDIDO, NÃO ESCOLHIDO A OLHO. Sem o Modo História o menu somava 716 px numa
## tela de 720; um card a mais (99 px + 10 de espaço) levou a 825 e empurrou
## CONFIGURAÇÕES para fora. Empilhar os dois botões dentro do card dava ~185 px
## e também não cabia. Lado a lado, o card tem a altura do botão antigo.
## Quem acrescentar outro modo aqui: rode `tools/dev_tests/medir_menu_principal.gd`.
func _create_play_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "CardJogar"
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_CARD_BG
	style.border_color = COLOR_BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.05)
	style.shadow_size = 10
	panel.add_theme_stylebox_override("panel", style)

	var m := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(lado, 18 if lado.ends_with("left") or lado.ends_with("right") else 16)
	panel.add_child(m)

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	m.add_child(linha)
	# Azul e vermelho do logo: os dois modos ficam distintos entre si e do azul
	# mais claro do CRIAR SERVIDOR, logo abaixo. O editor é ferramenta, não modo de
	# jogo: cinza-escuro, para não disputar atenção com os dois.
	linha.add_child(_play_button("☠️ SINGLEPLAYER", Color(0.10, 0.37, 0.71), _on_singleplayer_pressed))
	linha.add_child(_play_button("📜 MODO HISTÓRIA", Color(0.75, 0.11, 0.16), _on_story_pressed))
	linha.add_child(_play_button("✏️ EDITOR", Color(0.22, 0.24, 0.28), _on_map_editor_pressed))
	return panel


func _play_button(texto: String, cor: Color, ao_clicar: Callable) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = Vector2(0, 56)
	botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	botao.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.border_color = cor.darkened(0.25)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	botao.add_theme_stylebox_override("normal", estilo)
	# Não usa `_hover_style`: ele troca o fundo por quase-branco, e com texto
	# branco o rótulo sumiria justamente sob o mouse.
	var sob_mouse := estilo.duplicate() as StyleBoxFlat
	sob_mouse.bg_color = cor.lightened(0.15)
	botao.add_theme_stylebox_override("hover", sob_mouse)
	botao.add_theme_stylebox_override("pressed", estilo)
	botao.add_theme_stylebox_override("focus", estilo)
	botao.add_theme_color_override("font_color", Color(1, 1, 1))
	botao.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	botao.add_theme_font_size_override("font_size", 14)
	botao.pressed.connect(ao_clicar)
	return botao


func _create_main_button(title: String, subtitle: String, icon: String, center_y: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_CARD_BG
	style.border_color = COLOR_BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.05)
	style.shadow_size = 10
	panel.add_theme_stylebox_override("panel", style)
	# ⚠️ ALTURA MEDIDA CONTRA A TELA, não escolhida a olho. Com 90 px e cinco
	# botões o conteúdo somava 831 px numa tela de 720 — o último ficava
	# INTEIRAMENTE fora, e nada avisava. A sonda `medir_menu_principal.gd` agora
	# reprova se qualquer controle passar da tela, para a próxima adição não
	# quebrar em silêncio como esta quebrou.
	panel.custom_minimum_size = Vector2(0, 62)
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var hbox := HBoxContainer.new()
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 20)
	m.add_theme_constant_override("margin_right", 20)
	if center_y:
		m.add_theme_constant_override("margin_top", 20)
		m.add_theme_constant_override("margin_bottom", 20)
	else:
		m.add_theme_constant_override("margin_top", 18)
		m.add_theme_constant_override("margin_bottom", 18)
	m.add_child(hbox)
	panel.add_child(m)

	var icon_lbl := Label.new()
	icon_lbl.text = icon
	icon_lbl.add_theme_font_size_override("font_size", 40)
	icon_lbl.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	icon_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(icon_lbl)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m2 := MarginContainer.new()
	m2.add_theme_constant_override("margin_left", 20)
	m2.add_child(vbox)
	hbox.add_child(m2)
	panel.set_meta("content_vbox", vbox)

	var t_lbl := Label.new()
	t_lbl.text = title
	t_lbl.add_theme_font_size_override("font_size", 20)
	t_lbl.add_theme_font_size_override("font_weight", 800)
	t_lbl.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	vbox.add_child(t_lbl)

	var s_lbl := Label.new()
	s_lbl.text = subtitle
	s_lbl.add_theme_font_size_override("font_size", 12)
	s_lbl.add_theme_color_override("font_color", COLOR_TEXT_LIGHT)
	vbox.add_child(s_lbl)

	var arrow := Label.new()
	arrow.text = "＞"
	arrow.add_theme_font_size_override("font_size", 20)
	arrow.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow.visible = center_y
	hbox.add_child(arrow)

	# Hover effects
	panel.mouse_entered.connect(func(): style.bg_color = COLOR_CARD_HOVER)
	panel.mouse_exited.connect(func(): style.bg_color = COLOR_CARD_BG)
	
	return panel

func _create_device_option(icon: String, text: String, active: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_CARD_BG
	style.set_corner_radius_all(6)
	style.set_border_width_all(1)
	style.border_color = COLOR_BLUE if active else COLOR_BORDER
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(0, 50)
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel.set_meta("active", active)

	var hbox := HBoxContainer.new()
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 15)
	m.add_theme_constant_override("margin_right", 15)
	m.add_child(hbox)
	panel.add_child(m)

	var icon_lbl := Label.new()
	icon_lbl.text = icon
	icon_lbl.add_theme_font_size_override("font_size", 24)
	icon_lbl.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	hbox.add_child(icon_lbl)

	var t_lbl := Label.new()
	t_lbl.text = text
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.add_theme_font_size_override("font_size", 13)
	t_lbl.add_theme_font_size_override("font_weight", 700)
	t_lbl.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	hbox.add_child(t_lbl)

	var check := Label.new()
	check.text = "✅" if active else "◯"
	check.add_theme_font_size_override("font_size", 16)
	check.add_theme_color_override("font_color", COLOR_BLUE if active else COLOR_BORDER)
	hbox.add_child(check)
	panel.set_meta("check_lbl", check)
	panel.set_meta("stylebox", style)

	return panel

func _create_social_btn(icon: String) -> Button:
	var btn := Button.new()
	btn.text = icon
	btn.custom_minimum_size = Vector2(45, 45)
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_CARD_BG
	style.border_color = COLOR_BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", _hover_style(style))
	return btn

func _hover_style(base: StyleBoxFlat) -> StyleBoxFlat:
	var h = base.duplicate()
	h.bg_color = COLOR_CARD_HOVER
	return h

# --- INTERAÇÕES ---
func _on_btn_input(event: InputEvent, panel: PanelContainer, callback: Callable) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		callback.call()

func _on_device_selected(event: InputEvent, panel: PanelContainer) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for opt in _device_options:
			var style: StyleBoxFlat = opt.get_meta("stylebox")
			var check: Label = opt.get_meta("check_lbl")
			if opt == panel:
				opt.set_meta("active", true)
				style.border_color = COLOR_BLUE
				check.text = "✅"
				check.add_theme_color_override("font_color", COLOR_BLUE)
			else:
				opt.set_meta("active", false)
				style.border_color = COLOR_BORDER
				check.text = "◯"
				check.add_theme_color_override("font_color", COLOR_BORDER)
		GameFlow.set_device(str(panel.get_meta("dev_id", "pc")))

# --- MODOS (via fachada GameFlow) ---
func _on_singleplayer_pressed() -> void:
	GameFlow.start_singleplayer()

func _on_story_pressed() -> void:
	GameFlow.start_story()

func _on_map_editor_pressed() -> void:
	GameFlow.start_map_editor()

func _on_skills_builder_pressed() -> void:
	GameFlow.start_skills_builder()

func _on_create_story_server_pressed() -> void:
	GameFlow.create_room_historia()


func _on_create_server_pressed() -> void:
	# Cria a sala (host). O ID gerado (codifica o IP do host) aparece no HUD do jogo.
	GameFlow.create_room()

# Procura uma sala aberta na rede local e entra. Sem digitar nada.
# É corrotina porque a busca escuta o farol por alguns segundos — o botão fica
# desabilitado e com texto de progresso, senão parece que o clique não pegou.
func _on_lan_pressed(btn: Button) -> void:
	btn.disabled = true
	var texto_original := btn.text
	btn.text = "🔍  PROCURANDO..."
	_lan_status.visible = true
	_lan_status.text = "ouvindo a rede local…"
	_lan_status.add_theme_color_override("font_color", COLOR_TEXT_DARK)

	var r: Dictionary = await GameFlow.join_lan()

	# Se deu certo, a cena já trocou e este nó pode nem existir mais.
	if not is_instance_valid(btn):
		return
	btn.disabled = false
	btn.text = texto_original
	if bool(r.get("ok", false)):
		_lan_status.text = "conectado em %s" % str(r.get("ip", ""))
		return
	_lan_status.text = "%s.\nUse o ID da sala abaixo se o host estiver em outra rede." % str(r.get("motivo", "falhou"))
	_lan_status.add_theme_color_override("font_color", Color(0.75, 0.25, 0.2))

func _on_join_pressed() -> void:
	var id := _online_input.text.strip_edges()
	if id.is_empty():
		return
	GameFlow.join_room(id)



func _on_play_pressed() -> void:
	close_menu()

func _on_dummy_toggled(ligado: bool, tipo: String) -> void:
	GameFlow.set_dummy(tipo, ligado)
	print("🎯 %s: %s" % [GameFlow.DUMMIES.get(tipo, tipo), "LIGADO" if ligado else "DESLIGADO"])

## A tela de Customização entra POR CIMA do menu, e não no lugar dele: voltar é
## só escondê-la, sem reconstruir o menu inteiro nem perder o que o jogador
## tivesse digitado no campo de sala online.
var _customizacao: CustomizacaoMenu = null

func _on_customizacao_pressed() -> void:
	if _customizacao == null or not is_instance_valid(_customizacao):
		_customizacao = CustomizacaoMenu.new()
		_customizacao.name = "Customizacao"
		add_child(_customizacao)
		_customizacao.fechado.connect(func(): pass)
	_customizacao.show()
	_customizacao.move_to_front()


func _on_config_pressed() -> void:
	print("Settings not implemented yet.")

func _on_quit_pressed() -> void:
	get_tree().quit()
