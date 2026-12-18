class_name HudDoDueloOeste
extends CanvasLayer
# ============================================================================
#  TELA DO DUELO DO HIGUMA (03/12/2026). Só desenha e lê a entrada; quem decide é `MissaoDoHiguma` + `RegrasDoDueloOeste`.
#  - `mostrar_z()`: um Z ENORME no meio da tela. Cada Z apertado: o Z dá um soco de escala e treme (a câmera treme por conta do orquestrador).
#    O número de apertos NÃO aparece (pedido do dono).
#  - `mostrar_mira()`: some o Z, o mouse fica livre e uma mira o acompanha; o 1º clique esquerdo emite `clicou(posição)`.
#  - Indicações (03/12/2026, o dono sentiu falta): `mostrar_instrucoes()` = cartão antes do duelo com os dois passos e a regra da morte;
#    `dica()` = a ordem curta embaixo do Z / da mira; `tempo()` = barra que esvazia (mostra o TEMPO, nunca quantos Z faltam).
#  As entradas usadas aqui são CONSUMIDAS (o Z não vira habilidade, o clique não vira soco). Animações em tempo real (a câmera lenta não as atrasa).
# ============================================================================
signal apertou_z
signal clicou(posicao: Vector2)

enum Modo { NADA, Z, MIRA }

var modo := Modo.NADA
var _z: Label
var _texto: Label
var _mira: Control
var _clarao: ColorRect
var _mouse_antes := Input.MOUSE_MODE_VISIBLE
var _mexeu_no_mouse := false
var _tremor := 0.0
var _cartao: PanelContainer
var _dica: Label
var _barra_fundo: ColorRect
var _barra: ColorRect
const LARGURA_DA_BARRA := 520.0


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	_clarao = ColorRect.new()
	_clarao.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.color = Color(1, 1, 1, 0)
	raiz.add_child(_clarao)
	_z = Label.new()
	_z.text = "Z"
	_z.set_anchors_preset(Control.PRESET_CENTER)
	_z.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_z.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_z.add_theme_font_size_override("font_size", 340)
	_z.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	_z.add_theme_color_override("font_outline_color", Color(0.25, 0.05, 0.02))
	_z.add_theme_constant_override("outline_size", 48)
	_z.size = Vector2(420, 440)
	_z.position = -_z.size * 0.5
	_z.pivot_offset = _z.size * 0.5
	_z.visible = false
	raiz.add_child(_z)
	_texto = Label.new()
	_texto.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.add_theme_font_size_override("font_size", 44)
	_texto.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	_texto.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_texto.add_theme_constant_override("outline_size", 14)
	_texto.size = Vector2(1200, 70)
	_texto.position = Vector2(-600, 90)
	raiz.add_child(_texto)
	_montar_indicacoes(raiz)
	_mira = _MiraDoDuelo.new()
	_mira.visible = false
	_mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_mira)


func _montar_indicacoes(raiz: Control) -> void:
	# Ordem curta, logo abaixo do Z gigante.
	_dica = Label.new()
	_dica.set_anchors_preset(Control.PRESET_CENTER)
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dica.add_theme_font_size_override("font_size", 40)
	_dica.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	_dica.add_theme_color_override("font_outline_color", Color(0.12, 0.03, 0.0))
	_dica.add_theme_constant_override("outline_size", 12)
	_dica.size = Vector2(1000, 60)
	_dica.position = Vector2(-500, 230)
	_dica.visible = false
	raiz.add_child(_dica)
	# Barra de tempo (esvazia da direita para a esquerda).
	_barra_fundo = ColorRect.new()
	_barra_fundo.set_anchors_preset(Control.PRESET_CENTER)
	_barra_fundo.color = Color(0.05, 0.03, 0.02, 0.75)
	_barra_fundo.size = Vector2(LARGURA_DA_BARRA + 8.0, 26.0)
	_barra_fundo.position = Vector2(-(LARGURA_DA_BARRA + 8.0) * 0.5, 300.0)
	_barra_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra_fundo.visible = false
	raiz.add_child(_barra_fundo)
	_barra = ColorRect.new()
	_barra.position = Vector2(4, 4)
	_barra.size = Vector2(LARGURA_DA_BARRA, 18.0)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra_fundo.add_child(_barra)
	# Cartão de instruções (antes do duelo).
	_cartao = PanelContainer.new()
	_cartao.set_anchors_preset(Control.PRESET_CENTER)
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.13, 0.08, 0.05, 0.9)
	estilo.border_color = Color(0.85, 0.62, 0.28)
	estilo.set_border_width_all(4)
	estilo.set_content_margin_all(26)
	_cartao.add_theme_stylebox_override("panel", estilo)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 14)
	_cartao.add_child(coluna)
	_cartao.visible = false
	raiz.add_child(_cartao)


## Cartão central: `titulo` grande e uma linha por passo. Some sozinho com `esconder_instrucoes()`.
func mostrar_instrucoes(titulo: String, passos: Array, aviso: String) -> void:
	var coluna := _cartao.get_child(0) as VBoxContainer
	for filho in coluna.get_children():
		filho.free()
	coluna.add_child(_rotulo(titulo, 52, Color(1.0, 0.84, 0.35)))
	for passo in passos:
		coluna.add_child(_rotulo(str(passo), 30, Color(1, 0.97, 0.9)))
	coluna.add_child(_rotulo(aviso, 26, Color(1.0, 0.45, 0.38)))
	_cartao.visible = true
	_cartao.reset_size()
	_cartao.position = -_cartao.size * 0.5 + Vector2(0, -40)
	_cartao.modulate.a = 0.0
	create_tween().set_ignore_time_scale(true).tween_property(_cartao, "modulate:a", 1.0, 0.2)


func esconder_instrucoes() -> void:
	if not _cartao.visible:
		return
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(_cartao, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func() -> void: _cartao.visible = false)


## Ordem curta embaixo do centro ("" esconde).
func dica(t: String, cor := Color(1.0, 0.96, 0.82)) -> void:
	_dica.text = t
	_dica.visible = t != ""
	_dica.add_theme_color_override("font_color", cor)


## Barra de tempo: `restante` de 1 (cheia) a 0; `restante < 0` esconde. Amarela → vermelha no fim.
func tempo(restante: float, cor_cheia := Color(1.0, 0.8, 0.25)) -> void:
	_barra_fundo.visible = restante >= 0.0
	if restante < 0.0:
		return
	var k := clampf(restante, 0.0, 1.0)
	_barra.size.x = LARGURA_DA_BARRA * k
	_barra.color = cor_cheia.lerp(Color(0.95, 0.18, 0.12), clampf(1.0 - k * 2.0, 0.0, 1.0))


func _rotulo(t: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 8)
	return l


func _exit_tree() -> void:
	_soltar_mouse(false)


func texto(t: String) -> void:
	_texto.text = t


func mostrar_z() -> void:
	modo = Modo.Z
	_z.visible = true
	_z.scale = Vector2.ONE * 0.2
	_z.modulate = Color(1, 1, 1, 0)
	var tw := create_tween().set_ignore_time_scale(true).set_parallel(true)
	tw.tween_property(_z, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_z, "modulate:a", 1.0, 0.1)


func mostrar_mira() -> void:
	modo = Modo.MIRA
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(_z, "modulate:a", 0.0, 0.12)
	tw.tween_callback(func() -> void: _z.visible = false)
	_soltar_mouse(true)
	_mira.visible = true
	_mira.position = get_viewport().get_mouse_position()


func encerrar_entrada() -> void:
	modo = Modo.NADA
	_mira.visible = false
	_z.visible = false
	dica("")
	tempo(-1.0)
	_soltar_mouse(false)


## Clarão de tela cheia (branco no tiro, vermelho na derrota).
func clarao(cor: Color, forca := 0.7, dur := 0.35) -> void:
	_clarao.color = Color(cor.r, cor.g, cor.b, forca)
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(_clarao, "color:a", 0.0, dur)


func _process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.001)
	if _mira.visible:
		_mira.position = get_viewport().get_mouse_position()
	if _z.visible and _tremor > 0.0:
		_tremor = maxf(_tremor - real * 3.0, 0.0)
		_z.position = -_z.size * 0.5 + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 26.0 * _tremor
	elif _z.visible:
		_z.position = -_z.size * 0.5


func _input(event: InputEvent) -> void:
	if modo == Modo.Z and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_Z:
		get_viewport().set_input_as_handled()
		_soco_no_z()
		apertou_z.emit()
	elif modo == Modo.MIRA and event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		var onde := (event as InputEventMouseButton).position
		encerrar_entrada()
		clicou.emit(onde)
	elif modo != Modo.NADA and (event is InputEventKey or event is InputEventMouseButton):
		get_viewport().set_input_as_handled()            # nada de soco/habilidade/menu no meio do duelo


func _soco_no_z() -> void:
	_tremor = 1.0
	_z.scale = Vector2.ONE * 1.35
	_z.add_theme_color_override("font_color", Color(1, 1, 1))
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(_z, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: _z.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3)))


func _soltar_mouse(soltar: bool) -> void:
	if soltar and not _mexeu_no_mouse:
		_mouse_antes = Input.mouse_mode
		_mexeu_no_mouse = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not soltar and _mexeu_no_mouse:
		_mexeu_no_mouse = false
		Input.mouse_mode = _mouse_antes


## Mira: anel com cruz e ponto, desenhada em volta da posição (o nó fica sempre no mouse).
class _MiraDoDuelo extends Control:
	func _draw() -> void:
		var cor := Color(1, 0.25, 0.15)
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 40, cor, 3.0, true)
		for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			draw_line(d * 12.0, d * 32.0, cor, 3.0, true)
		draw_circle(Vector2.ZERO, 2.5, cor)
