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

const COR_PIRATA := Color(0.92, 0.3, 0.25)
const COR_MARINHA := Color(0.35, 0.62, 0.98)
const COR_CIVIL := Color(0.82, 0.82, 0.78)
## 19/12/2026, pedido do dono: facção e recompensa numa linha EM CIMA da faixa de vida/energia/fome/sede; marinha mostra só "MARINHA: honra";
## a linha dos cartazes de procurado saiu.
const ONDE := Vector2(114.0, 12.0)
const TAMANHO := Vector2(354.0, 26.0)

var progressao: ProgressaoDoPersonagem
var _linha: Label
var _brilho := {"recompensa": 0.0, "honra": 0.0}
var _ultimo := [-1, -1]


func _ready() -> void:
	name = "PainelDeReputacao"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = ONDE
	size = TAMANHO
	_linha = EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO, 15)
	_linha.position = Vector2(10.0, 3.0)
	_linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_linha)
	if progressao != null:
		progressao.mudou.connect(atualizar)
	atualizar()


func _draw() -> void:
	ArteDoHud.moldura(self, Rect2(Vector2.ZERO, TAMANHO))


func _process(delta: float) -> void:
	var hud := get_parent()
	visible = progressao != null and not (hud != null and hud.has_method("is_menu_open") and hud.call("is_menu_open"))
	for campo in _brilho:
		_brilho[campo] = maxf(float(_brilho[campo]) - delta, 0.0)
	_pintar()


## Um ato acabou de somar `campo` ("recompensa"/"honra"): a linha pisca.
func piscar(campo: String) -> void:
	if _brilho.has(campo):
		_brilho[campo] = 0.8
	atualizar()


func atualizar() -> void:
	if progressao == null or _linha == null:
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
	if lado == Reputacao.MARINHA:
		_linha.text = "MARINHA: %d" % h
	else:
		_linha.text = "%s   RECOMPENSA %s" % ["PIRATA" if lado == Reputacao.PIRATA else "CIVIL", Reputacao.em_berries_texto(r)]      # sem ☠/฿: a fonte da HUD não os tem
	_pintar()


func _pintar() -> void:
	if progressao == null or _linha == null:
		return
	var lado := Reputacao.lado(progressao)
	var cor: Color = {"pirata": COR_PIRATA, "marinha": COR_MARINHA}.get(lado, COR_CIVIL)
	var brilho := float(_brilho["honra" if lado == Reputacao.MARINHA else "recompensa"])
	_linha.add_theme_color_override("font_color", cor.lerp(Color.WHITE, brilho))


func texto_do_lado() -> String:
	return _linha.text if _linha != null else ""
