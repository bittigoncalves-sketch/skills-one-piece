extends Node3D
## "ALVO PARALISADO" com barra turquesa (pedido do README do OCEAN MAN): texto pequeno e uma faixa que encolhe com o tempo que resta.
## Um por alvo (um prazo novo estende, nunca encurta). Só desenho: roda em todos os peers; quem paralisa é a `ReacaoDeGolpe`.

const NOME := "AvisoParalisado"
const COR := Color(0.2, 0.92, 0.86)
const LARGURA := 64

static var _faixa: Texture2D

var resta := 0.0
var total := 0.0
var _barra: Sprite3D


static func mostrar(alvo: Node3D, segundos: float) -> void:
	if not is_instance_valid(alvo) or segundos <= 0.0:
		return
	var no := alvo.get_node_or_null(NOME)
	if no == null:
		no = load("res://src/combat/akumas/ocean_man/aviso_paralisado.gd").new()
		no.name = NOME
		no.process_mode = Node.PROCESS_MODE_PAUSABLE          # pendurado num fantoche do co-op (corpo desligado) também conta o prazo
		alvo.add_child(no)
	if segundos > no.resta:
		no.resta = segundos
		no.total = segundos


func _ready() -> void:
	position.y = 2.25
	if _faixa == null:
		var img := Image.create(LARGURA, 5, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_faixa = ImageTexture.create_from_image(img)
	var texto := Label3D.new()
	texto.text = "ALVO PARALISADO"
	texto.font_size = 28
	texto.pixel_size = 0.0045
	texto.outline_size = 7
	texto.modulate = COR
	texto.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	texto.no_depth_test = true
	texto.position.y = 0.11
	add_child(texto)
	_barra = Sprite3D.new()
	_barra.texture = _faixa
	_barra.pixel_size = 0.0125
	_barra.modulate = COR
	_barra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_barra.no_depth_test = true
	_barra.region_enabled = true
	_barra.region_rect = Rect2(0, 0, LARGURA, 5)
	add_child(_barra)


func _physics_process(dt: float) -> void:
	resta -= dt
	if resta <= 0.0:
		get_parent().remove_child(self)          # sai já: o próximo aviso cria outro
		queue_free()
		return
	_barra.region_rect = Rect2(0, 0, maxf(LARGURA * resta / total, 1.0), 5)


