class_name PainelDeReputacao
extends Control
# ============================================================================
#  REPUTAÇÃO NA LATERAL DIREITA (04/12/2026, pedido do dono: "sistema de recompensas na lateral direita da tela").
#  Abaixo das barras de fome e sede (`SobrevivenciaHud`, canto superior direito), na mesma largura:
#    PIRATA / MARINHA / CIVIL       ← o lado, pela regra de `Reputacao.lado` (a cor também muda)
#    RECOMPENSA   1.250 berries     ← destacada quando é a maior
#    HONRA        300
#    Cartazes de raid: 650 / 1000   ← só até liberar; depois "Cartazes de procurado à vista"
#  Cada ato pisca a linha que subiu (0,8 s). Some com menu aberto, como o resto da HUD.
# ============================================================================

const LARGURA := VidaEnergiaHud.LARGURA
const MARGEM := VidaEnergiaHud.MARGEM
const COR_PIRATA := Color(0.92, 0.3, 0.25)
const COR_MARINHA := Color(0.35, 0.62, 0.98)
const COR_CIVIL := Color(0.82, 0.82, 0.78)
const COR_APAGADA := Color(0.62, 0.64, 0.66)
const ALTURA := 112.0

var progressao: ProgressaoDoPersonagem
var abaixo_de: Control = null        # o `SobrevivenciaHud` (o painel desce até o fim dele, com o texto da equipe)
var _lado: Label
var _recompensa: Label
var _honra: Label
var _raids: Label
var _brilho := {"recompensa": 0.0, "honra": 0.0}
var _ultimo := [-1, -1]


func _ready() -> void:
	name = "PainelDeReputacao"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	offset_left = -(LARGURA + MARGEM)
	offset_right = -MARGEM
	custom_minimum_size = Vector2(LARGURA, ALTURA)
	var fundo := Panel.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.03, 0.04, 0.06, 0.72)
	estilo.border_color = Color(0.95, 0.79, 0.40, 0.8)
	estilo.border_width_left = 3
	estilo.set_corner_radius_all(4)
	fundo.add_theme_stylebox_override("panel", estilo)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	_lado = _rotulo(18, 8.0)
	_recompensa = _rotulo(16, 36.0)
	_honra = _rotulo(16, 60.0)
	_raids = _rotulo(13, 86.0)
	if progressao != null:
		progressao.mudou.connect(atualizar)
	atualizar()


func _rotulo(tamanho: int, y: float) -> Label:
	var l := EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO, tamanho)
	l.position = Vector2(14.0, y)
	l.custom_minimum_size.x = LARGURA - 28.0
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _process(delta: float) -> void:
	var hud := get_parent()
	visible = progressao != null and not (hud != null and hud.has_method("is_menu_open") and hud.call("is_menu_open"))
	if abaixo_de != null and is_instance_valid(abaixo_de):
		var fim := abaixo_de.get_global_rect().end.y
		for filho in abaixo_de.get_children():
			if filho is Label and (filho as Label).visible and not (filho as Label).text.is_empty():
				fim = maxf(fim, (filho as Label).get_global_rect().end.y)
		offset_top = fim + 10.0
	else:
		offset_top = MARGEM + VidaEnergiaHud.FAIXA_DO_NIVEL + VidaEnergiaHud.ALTURA * 2.0 + 60.0
	offset_bottom = offset_top + ALTURA
	for campo in _brilho:
		_brilho[campo] = maxf(float(_brilho[campo]) - delta, 0.0)
	_pintar()


## Um ato acabou de somar `campo` ("recompensa"/"honra"): a linha pisca.
func piscar(campo: String) -> void:
	if _brilho.has(campo):
		_brilho[campo] = 0.8
	atualizar()


func atualizar() -> void:
	if progressao == null or _lado == null:
		return
	Reputacao.sincronizar(progressao)
	var r := Reputacao.recompensa(progressao)
	var h := Reputacao.honra(progressao)
	if [r, h] != _ultimo:
		if _ultimo[0] >= 0 and r > _ultimo[0]:
			_brilho["recompensa"] = 0.8
		if _ultimo[1] >= 0 and h > _ultimo[1]:
			_brilho["honra"] = 0.8
		_ultimo = [r, h]
	var lado := Reputacao.lado(progressao)
	_lado.text = {"pirata": "PIRATA", "marinha": "MARINHA"}.get(lado, "CIVIL")       # sem ☠/⚓/฿: a fonte da HUD não os tem
	_recompensa.text = "RECOMPENSA   " + Reputacao.em_berries_texto(r)
	_honra.text = "HONRA            %d" % h
	if Reputacao.raids_liberadas(progressao):
		_raids.text = "Cartazes de procurado à vista"
	else:
		_raids.text = "Cartazes de raid: %d / %d" % [Reputacao.maior(progressao), Reputacao.LIMITE_DAS_RAIDS]
	_pintar()


func _pintar() -> void:
	if progressao == null or _lado == null:
		return
	var lado := Reputacao.lado(progressao)
	var cor_lado: Color = {"pirata": COR_PIRATA, "marinha": COR_MARINHA}.get(lado, COR_CIVIL)
	_lado.add_theme_color_override("font_color", cor_lado)
	var cor_r := COR_PIRATA if lado == Reputacao.PIRATA else COR_APAGADA
	var cor_h := COR_MARINHA if lado == Reputacao.MARINHA else COR_APAGADA
	_recompensa.add_theme_color_override("font_color", cor_r.lerp(Color.WHITE, float(_brilho["recompensa"])))
	_honra.add_theme_color_override("font_color", cor_h.lerp(Color.WHITE, float(_brilho["honra"])))
	_raids.add_theme_color_override("font_color", EstiloDaHistoria.DOURADO if Reputacao.raids_liberadas(progressao) else COR_APAGADA)


func texto_do_lado() -> String:
	return _lado.text if _lado != null else ""
