class_name PainelDeMissao
extends CanvasLayer
# ============================================================================
#  PAINEL DAS CUTSCENES DE MISSÃO (03/12/2026; nasceu na Missão 3, vale para TODAS) — o que a `CenaDeMissao` escreve NA TELA por cima do mundo:
#  a faixa de título ("MISSÃO 3 · RESGATE O BAÚ", depois "MISSÃO CUMPRIDA"), o cartão de objetivo e os de recompensa (+XP, +moedas, fruta, barco…),
#  que entram da direita um a um.
#  Arte: `res://assets/ui/missoes/` (faixa_titulo, cartao_recompensa, icone_* — Codex); arquivo ausente = moldura de `EstiloDaHistoria`
#  (nunca erro). Os valores vêm de quem chama (a tabela `Missoes`), nunca daqui. Liberar a camada mata as animações junto (pular a cena não deixa resto).
# ============================================================================
const PASTA := "res://assets/ui/missoes/"
const ENTRADA := 0.45

var _titulo: Control
var _cartoes: VBoxContainer


func _ready() -> void:
	name = "PainelDeMissao"
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	_cartoes = VBoxContainer.new()
	_cartoes.add_theme_constant_override("separation", 10)
	_cartoes.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_cartoes.offset_left = -400
	_cartoes.offset_right = -32
	_cartoes.offset_top = -150
	_cartoes.offset_bottom = 150
	_cartoes.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_cartoes)


static func textura(nome: String) -> Texture2D:
	var c := PASTA + nome + ".png"
	return load(c) as Texture2D if ResourceLoader.exists(c) else null


## Faixa de título centrada no alto (abaixo da tarja do cinema). Substitui a anterior.
func titulo(linha_grande: String, linha_pequena := "") -> void:
	esconder_titulo(0.0)
	var caixa := _moldura("faixa_titulo", Vector2(720, 135))
	caixa.set_anchors_preset(Control.PRESET_CENTER_TOP)
	caixa.offset_left = -360
	caixa.offset_right = 360
	caixa.offset_top = 92
	caixa.offset_bottom = 92 + 135
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(col)
	var g := _rotulo(linha_grande, EstiloDaHistoria.DOURADO, 40 if linha_grande.length() <= 16 else 28)      # "MISSÃO · ILHA DOS MACACOS" estourava a faixa a 40
	col.add_child(g)
	if not linha_pequena.is_empty():
		col.add_child(_rotulo(linha_pequena, Color(0.96, 0.93, 0.86), 24))
	get_child(0).add_child(caixa)
	_titulo = caixa
	caixa.pivot_offset = Vector2(360, 67)
	caixa.modulate.a = 0.0
	caixa.scale = Vector2(0.86, 0.86)
	var tw := caixa.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(caixa, "modulate:a", 1.0, ENTRADA * 0.7)
	tw.tween_property(caixa, "scale", Vector2.ONE, ENTRADA)


func esconder_titulo(dur := 0.4) -> void:
	if not is_instance_valid(_titulo):
		return
	var t := _titulo
	_titulo = null
	if dur <= 0.0:
		t.queue_free()
		return
	var tw := t.create_tween()
	tw.tween_property(t, "modulate:a", 0.0, dur)
	tw.tween_callback(t.queue_free)


func tem_titulo() -> bool:
	return is_instance_valid(_titulo)


## Um cartão de recompensa: ícone (textura ou null) + texto. Entra deslizando da direita.
func cartao(icone: Texture2D, texto: String, cor := Color(0.96, 0.93, 0.86)) -> void:
	var caixa := _moldura("cartao_recompensa", Vector2(360, 105))
	var linha := HBoxContainer.new()
	linha.set_anchors_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 26
	linha.offset_right = -22
	linha.add_theme_constant_override("separation", 14)
	linha.alignment = BoxContainer.ALIGNMENT_BEGIN
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(linha)
	if icone != null:
		var tr := TextureRect.new()
		tr.texture = icone
		tr.custom_minimum_size = Vector2(64, 64)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha.add_child(tr)
	# Sem quebra de linha: um Label com autowrap dentro de HBox recebe largura 0 e some (vimos os cartões vazios, 03/12/2026). Texto longo encolhe a fonte.
	var r := _rotulo(texto, cor, 27 if texto.length() <= 16 else (21 if texto.length() <= 24 else 18))
	if texto.length() > 24:
		# Texto longo (o objetivo da missão) QUEBRA em até 3 linhas: com largura mínima fixa o autowrap funciona dentro do HBox.
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size.x = 250.0 if icone != null else 310.0
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.clip_text = false
	linha.add_child(r)
	_cartoes.add_child(caixa)
	caixa.modulate.a = 0.0
	var tw := caixa.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(caixa, "modulate:a", 1.0, ENTRADA)
	# O container posiciona o filho no próximo quadro: o deslize é no conteúdo (dentro da moldura), não na moldura.
	linha.position.x = 120.0
	tw.tween_property(linha, "position:x", 0.0, ENTRADA)


func quantos_cartoes() -> int:
	return _cartoes.get_child_count()


func esconder_cartoes(dur := 0.5) -> void:
	for c in _cartoes.get_children():
		var tw := (c as Control).create_tween()
		tw.tween_property(c, "modulate:a", 0.0, dur)
		tw.tween_callback(c.queue_free)


## Moldura: a arte do Codex se houver, senão o painel da campanha.
func _moldura(arte: String, tamanho: Vector2) -> Control:
	var tex := textura(arte)
	var c: Control
	if tex != null:
		var tr := TextureRect.new()             # madeira pintada com veios: escala inteira (nine-patch esticaria os veios); o tamanho pedido segue a proporção da arte
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		c = tr
	else:
		var p := Panel.new()
		var st := EstiloDaHistoria.painel()
		st.bg_color = Color(0.08, 0.05, 0.03, 0.9)
		st.border_color = EstiloDaHistoria.DOURADO
		st.set_border_width_all(3)
		st.set_corner_radius_all(6)
		p.add_theme_stylebox_override("panel", st)
		c = p
	c.custom_minimum_size = tamanho
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _rotulo(texto: String, cor: Color, tamanho: int) -> Label:
	var r := Label.new()
	r.text = texto
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.add_theme_color_override("font_color", cor)
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.01))
	r.add_theme_constant_override("outline_size", 8)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
