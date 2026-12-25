class_name PainelDeTecla
extends CanvasLayer
# ============================================================================
#  O PAINEL DAS LUTAS POR TECLAS (05/12/2026) — a tela que a luta do Buggy montava sozinha, extraída quando a Alvida passou a usar a mesma mecânica
#  (o gatilho "um 3º minigame de teclas" da `LutaDoBuggy`): as duas barras de vida em quadradinhos, a TECLA da rodada numa caixa (creme no ataque, azul na
#  defesa, com o selo opcional ao lado do F), a barra do tempo (amarela, vermelha no fim), o retorno da rodada ("BOA!", "LEVOU!"…) e a fala curta do oponente.
#  Só mostra: quem lê as teclas, conta o tempo e decide é o dono da luta.
# ============================================================================
const COR_DO_JOGADOR := Color(0.2, 0.75, 0.3)
const COR_DO_OPONENTE := Color(0.9, 0.2, 0.2)
const COR_DO_TEMPO := Color(1.0, 0.82, 0.12)
const COR_DO_TEMPO_NO_FIM := Color(0.95, 0.25, 0.2)
const COR_DA_DEFESA := Color(0.45, 0.75, 1.0)
const COR_DO_ATAQUE := Color(1.0, 0.82, 0.2)

var vida_maxima := 11
var tempo_maximo := 1.2
var dica_de_ataque := "ATAQUE!"
var dica_de_defesa := "DEFENDA!"
## true = a dica, a tecla e o tempo no RODAPÉ (a câmera do duelo da Alvida enquadra os lutadores no meio da tela e a caixa os cobria —
## captura de 05/12/2026); false = no alto, como no ringue do Buggy. Definir antes de `montar`.
var pedido_embaixo := false
var vidas_do_jogador := 0                    # o que está desenhado (leitura dos testes)
var vidas_do_oponente := 0
var tecla := ""                              # "" = sem pedido na tela

var _pips_jogador: Array[ColorRect] = []
var _pips_oponente: Array[ColorRect] = []
var _caixa: PanelContainer
var _rotulo_tecla: Label
var _rotulo_dica: Label
var _barra: ProgressBar
var _fill: StyleBoxFlat
var _rotulo_feedback: Label
var _rotulo_fala: Label
var _selo_f: TextureRect


## Monta a tela. `selo_de_defesa`: imagem ao lado da tecla F (o escudo do Buggy); null = sem selo.
func montar(nome_do_jogador: String, nome_do_oponente: String, a_vida_maxima: int, a_tempo_maximo: float, selo_de_defesa: Texture2D = null) -> void:
	layer = 30
	vida_maxima = maxi(a_vida_maxima, 1)
	tempo_maximo = maxf(a_tempo_maximo, 0.1)
	var raiz := Control.new()
	raiz.name = "Raiz"
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	var largura_da_barra := vida_maxima * 29.0
	_pips_jogador = _barra_de_vida(raiz, nome_do_jogador, Vector2(-100.0 - largura_da_barra, 150), COR_DO_JOGADOR, false)
	_pips_oponente = _barra_de_vida(raiz, nome_do_oponente, Vector2(40, 150), COR_DO_OPONENTE, true)
	var ancora := Control.PRESET_CENTER_BOTTOM if pedido_embaixo else Control.PRESET_CENTER_TOP
	var y0 := -262.0 if pedido_embaixo else 202.0              # topo da dica; a caixa vem 34 px abaixo e a barra 176
	_caixa = PanelContainer.new()
	_caixa.set_anchors_preset(ancora)
	_caixa.position = Vector2(-72, y0 + 34)
	_caixa.custom_minimum_size = Vector2(144, 124)
	raiz.add_child(_caixa)
	_rotulo_tecla = Label.new()
	_rotulo_tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo_tecla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rotulo_tecla.add_theme_font_size_override("font_size", 84)
	_rotulo_tecla.add_theme_color_override("font_color", Color(0.12, 0.12, 0.16))
	_caixa.add_child(_rotulo_tecla)
	_selo_f = TextureRect.new()
	_selo_f.set_anchors_preset(ancora)
	_selo_f.position = Vector2(-150, y0 + 42)
	_selo_f.custom_minimum_size = Vector2(64, 64)
	_selo_f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_selo_f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_selo_f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_selo_f.texture = selo_de_defesa
	raiz.add_child(_selo_f)
	_rotulo_dica = Label.new()
	_rotulo_dica.set_anchors_preset(ancora)
	_rotulo_dica.position = Vector2(-160, y0)
	_rotulo_dica.custom_minimum_size = Vector2(320, 30)
	_rotulo_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo_dica.add_theme_font_size_override("font_size", 24)
	raiz.add_child(_rotulo_dica)
	_barra = ProgressBar.new()
	_barra.set_anchors_preset(ancora)
	_barra.position = Vector2(-190, y0 + 176)
	_barra.custom_minimum_size = Vector2(380, 22)
	_barra.size = Vector2(380, 22)
	_barra.show_percentage = false
	_barra.min_value = 0.0
	_barra.max_value = tempo_maximo
	_barra.add_theme_stylebox_override("background", estilo(Color(0.12, 0.13, 0.17), Color(0.9, 0.9, 0.92), 11, 3, 0))
	_fill = estilo(COR_DO_TEMPO, COR_DO_TEMPO, 8, 0, 0)
	_barra.add_theme_stylebox_override("fill", _fill)
	raiz.add_child(_barra)
	_rotulo_fala = Label.new()
	_rotulo_fala.set_anchors_preset(Control.PRESET_CENTER_TOP if pedido_embaixo else Control.PRESET_CENTER_BOTTOM)
	_rotulo_fala.position = Vector2(-380, 210) if pedido_embaixo else Vector2(-380, -250)
	_rotulo_fala.custom_minimum_size = Vector2(760, 40)
	_rotulo_fala.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rotulo_fala.add_theme_font_size_override("font_size", 24)
	_rotulo_fala.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	_rotulo_fala.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_rotulo_fala.add_theme_constant_override("outline_size", 8)
	_rotulo_fala.modulate.a = 0.0
	raiz.add_child(_rotulo_fala)
	_rotulo_feedback = Label.new()
	_rotulo_feedback.set_anchors_preset(Control.PRESET_CENTER)
	_rotulo_feedback.position = Vector2(-220, -40)
	_rotulo_feedback.custom_minimum_size = Vector2(440, 60)
	_rotulo_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo_feedback.add_theme_font_size_override("font_size", 46)
	raiz.add_child(_rotulo_feedback)
	atualizar_vidas(vida_maxima, vida_maxima)
	esconder_pedido()


## Nome + N quadradinhos. `a_direita`: o oponente, alinhado pelo lado de dentro.
func _barra_de_vida(raiz: Control, nome: String, pos: Vector2, cor: Color, a_direita: bool) -> Array[ColorRect]:
	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_CENTER_TOP)
	caixa.position = pos
	raiz.add_child(caixa)
	var titulo := Label.new()
	titulo.text = nome
	titulo.add_theme_font_size_override("font_size", 22)
	titulo.add_theme_color_override("font_color", cor)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if a_direita else HORIZONTAL_ALIGNMENT_LEFT
	caixa.add_child(titulo)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 3)
	caixa.add_child(linha)
	var pips: Array[ColorRect] = []
	for i in vida_maxima:
		var p := ColorRect.new()
		p.custom_minimum_size = Vector2(26, 20)
		p.color = cor
		linha.add_child(p)
		pips.append(p)
	return pips


static func estilo(fundo: Color, borda: Color, raio: int, largura_borda: int, sombra_baixo: int) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = fundo
	e.border_color = borda
	e.set_corner_radius_all(raio)
	e.set_border_width_all(largura_borda)
	e.border_width_bottom = largura_borda + sombra_baixo
	return e


func atualizar_vidas(do_jogador: int, do_oponente: int) -> void:
	vidas_do_jogador = do_jogador
	vidas_do_oponente = do_oponente
	for i in _pips_jogador.size():
		_pips_jogador[i].modulate.a = 1.0 if i < do_jogador else 0.15
	for i in _pips_oponente.size():
		_pips_oponente[i].modulate.a = 1.0 if i < do_oponente else 0.15


## Mostra a tecla da rodada (caixa, dica e barra cheia). `defesa`: caixa azul, dica de defesa e o selo.
func pedir(a_tecla: String, defesa: bool) -> void:
	tecla = a_tecla
	_caixa.visible = true
	_barra.visible = true
	_rotulo_dica.visible = true
	_rotulo_tecla.text = a_tecla
	_selo_f.visible = defesa and _selo_f.texture != null
	_rotulo_dica.text = dica_de_defesa if defesa else dica_de_ataque
	_rotulo_dica.add_theme_color_override("font_color", COR_DA_DEFESA if defesa else COR_DO_ATAQUE)
	_caixa.add_theme_stylebox_override("panel", estilo(Color(0.78, 0.9, 1.0) if defesa else Color(0.96, 0.94, 0.89), Color(0.13, 0.13, 0.17), 14, 4, 12))
	tempo(tempo_maximo)


func esconder_pedido() -> void:
	tecla = ""
	_caixa.visible = false
	_barra.visible = false
	_rotulo_dica.visible = false
	_selo_f.visible = false
	_rotulo_tecla.text = ""


## O tempo que falta da rodada: a barra esvazia e fica vermelha nos últimos 30 %.
func tempo(restante: float) -> void:
	_barra.value = maxf(restante, 0.0)
	_fill.bg_color = COR_DO_TEMPO if restante > tempo_maximo * 0.3 else COR_DO_TEMPO_NO_FIM


func retorno(texto: String, cor: Color) -> void:
	_rotulo_feedback.text = texto
	_rotulo_feedback.modulate = cor


func texto_do_retorno() -> String:
	return _rotulo_feedback.text


## A fala curta (uma linha, some sozinha em `dura` s).
func fala(texto: String, dura := 1.6) -> void:
	_rotulo_fala.text = texto
	_rotulo_fala.modulate.a = 1.0
	var t := _rotulo_fala.create_tween()
	t.tween_interval(dura)
	t.tween_property(_rotulo_fala, "modulate:a", 0.0, 0.8)
