class_name GuraTrinca
extends CanvasLayer
## Trinca na tela ao lançar um golpe (Unreal, AMaguMaguHUD::DrawHUD): clarão branco de 0,07 s, vidro rachado que entra com tranco
## (1,12 → 1,0), separação cromática vermelho/azul que se fecha, e fade. Ângulo e espelhamento aleatórios a cada golpe; só quem lança vê.
const TEXTURA := "res://assets/gura/texturas/gura_tela_trinca_1024.png"
const CLARAO := 0.07
const TRANCO := 0.12
const TOTAL := 1.0
var _tempo := 0.0
var _clarao: ColorRect
var _vidro: TextureRect
var _vermelho: TextureRect
var _azul: TextureRect
var _giro := 0.0
var _espelho := 1.0
var _forca := 1.0

## Cria a trinca. `forca` 0–1 escala a opacidade (o V é mais forte que o Z).
static func lancar(arvore: SceneTree, forca := 1.0) -> GuraTrinca:
	if arvore == null or arvore.root == null or DisplayServer.get_name() == "headless":
		return null
	var antiga := arvore.root.get_node_or_null("GuraTrinca")
	if antiga != null:
		antiga.queue_free()
	var t := GuraTrinca.new()
	t.name = "GuraTrinca"
	t._forca = clampf(forca, 0.2, 1.0)
	arvore.root.add_child(t)
	return t

func _ready() -> void:
	layer = 109
	_giro = randf_range(-0.35, 0.35)
	_espelho = -1.0 if randf() < 0.5 else 1.0
	_clarao = ColorRect.new()
	_clarao.color = Color(1, 1, 1, 0.55 * _forca)
	_clarao.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clarao)
	var tex := load(TEXTURA) as Texture2D
	_vermelho = _camada(tex, Color(1.0, 0.25, 0.25, 0.0))
	_azul = _camada(tex, Color(0.3, 0.45, 1.0, 0.0))
	_vidro = _camada(tex, Color(1, 1, 1, 0.0))

func _camada(tex: Texture2D, cor: Color) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate = cor
	add_child(r)
	return r

func _process(dt: float) -> void:
	_tempo += dt
	if _tempo >= TOTAL:
		queue_free()
		return
	var tam := get_viewport().get_visible_rect().size
	_clarao.modulate.a = clampf(1.0 - _tempo / CLARAO, 0.0, 1.0)
	var entrada := clampf(_tempo / TRANCO, 0.0, 1.0)
	var escala := lerpf(1.12, 1.0, entrada)
	var fade := clampf((TOTAL - _tempo) / (TOTAL * 0.6), 0.0, 1.0)
	var alfa := fade * _forca
	# Separação cromática: começa aberta e se fecha junto com o tranco.
	var separacao := lerpf(18.0, 0.0, clampf(_tempo / 0.4, 0.0, 1.0))
	_ajustar(_vidro, tam, escala, 0.0, Color(1, 1, 1, alfa))
	_ajustar(_vermelho, tam, escala, separacao, Color(1.0, 0.25, 0.25, alfa * 0.45))
	_ajustar(_azul, tam, escala, -separacao, Color(0.3, 0.45, 1.0, alfa * 0.45))

func _ajustar(r: TextureRect, tam: Vector2, escala: float, deslocar: float, cor: Color) -> void:
	r.pivot_offset = tam * 0.5
	r.scale = Vector2(escala * _espelho, escala)
	r.rotation = _giro
	r.position = Vector2(deslocar, 0.0)
	r.modulate = cor
