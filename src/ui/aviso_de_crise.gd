extends CanvasLayer
## AVISO DE CRISE (24/12/2026): a faixa que diz que alguém corre perigo ou se perdeu para sempre (`consequencias/`). Separada de `HistoriaHud.avisar`,
## desligada pelo dono em 17/12/2026: aqui só entra o que não tem volta. Serve ao anfitrião e ao convidado (que não tem a `HistoriaHud`).
## Vale só a ÚLTIMA mensagem: em fila, "você está abandonando a ilha" ainda aparecia com a Kaya já salva. Durante uma cena ela espera.
const SEGUNDOS := 6.0
const MAXIMO_DE_LETRAS := 240             # o texto do convidado vem da rede
const NO := "AvisoDeCrise"

var _painel: PanelContainer
var _texto: Label
var _espera := ""
var _resta := 0.0


## Mostra em `pai` (a cena do modo), criando a faixa na primeira vez.
static func mostrar(pai: Node, texto: String) -> void:
	var a := pai.get_node_or_null(NO)
	if a == null:
		a = (load("res://src/ui/aviso_de_crise.gd") as GDScript).new()
		a.name = NO
		pai.add_child(a)
	a.call("trocar", texto)


func _init() -> void:
	layer = 6                                # acima da HUD (5): o aviso não some atrás de janela aberta
	_painel = PanelContainer.new()
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel.visible = false
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.16, 0.03, 0.03, 0.88)
	fundo.border_color = Color(0.85, 0.2, 0.15)
	fundo.set_border_width_all(2)
	fundo.set_content_margin_all(12.0)
	_painel.add_theme_stylebox_override("panel", fundo)
	_texto = Label.new()
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size.x = 560.0
	_texto.add_theme_font_size_override("font_size", 20)
	_texto.add_theme_color_override("font_color", Color(1.0, 0.9, 0.85))
	_painel.add_child(_texto)
	add_child(_painel)
	_painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_painel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_painel.offset_top = 150.0


func trocar(texto: String) -> void:
	_espera = texto.left(MAXIMO_DE_LETRAS)


## O que está na tela agora ("" = nada).
func na_tela() -> String:
	return _texto.text if _painel.visible else ""


func _process(delta: float) -> void:
	if CenaCinematografica.alguma_rodando(get_tree()):
		_painel.visible = false
		return
	_resta -= delta
	if not _espera.is_empty():
		_texto.text = _espera
		_espera = ""
		_resta = SEGUNDOS
	_painel.visible = _resta > 0.0
