class_name ItemNoChao
extends Node3D
## UM item largado no mundo (16/12/2026): o ícone do item girando e flutuando perto do chão, com a quantidade ao lado. Só a APRESENTAÇÃO e a queda; quem decide
## quem pega, quanto e quando some é `ItensNoChao`. A queda é uma parábola simples com raio contra o terreno (máscara 1) e é a MESMA em todos os processos
## (sai da mesma posição e velocidade), então o item pousa no mesmo lugar para todo mundo sem replicar posição a cada quadro.

const GRAVIDADE := 14.0
const MASCARA_DO_CHAO := 1
const ALTURA_DO_CENTRO := 0.32        # do chão ao centro do ícone
const VOO_MAXIMO := 3.0               # s: depois disso pousa onde estiver (buraco no mapa)
const TAMANHO := 0.5                  # lado do ícone em metros

var uid := 0
var id := ""
var quantidade := 1
var dano := 0
var extra: Dictionary = {}
var dono_peer := 0                    # quem largou (ele só pode pegar de volta depois da espera)
var espera := 0.0                     # s restantes até o item poder ser pego
var idade := 0.0
var pedido_em := 0.0                  # convidado: s até poder pedir este item de novo
var pousou := false
var origem := Vector3.ZERO           # de onde saiu e com que velocidade (para o servidor contar o mesmo arremesso aos convidados)
var vel0 := Vector3.ZERO

var _vel := Vector3.ZERO
var _voo := 0.0
var _sprite: Sprite3D
var _rotulo: Label3D


func iniciar(uid_: int, id_: String, n: int, dano_: int, extra_: Dictionary, de: Vector3, vel: Vector3) -> void:
	uid = uid_
	id = id_
	quantidade = n
	dano = dano_
	extra = extra_
	position = de
	_vel = vel
	origem = de
	vel0 = vel
	name = "Item_%d" % uid_


func _ready() -> void:
	_sprite = Sprite3D.new()
	_sprite.texture = RegrasDeItens.icone(id)
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.double_sided = true
	_sprite.shaded = false
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	if _sprite.texture != null:
		_sprite.pixel_size = TAMANHO / float(maxi(_sprite.texture.get_width(), 1))
	add_child(_sprite)
	_rotulo = Label3D.new()
	_rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rotulo.no_depth_test = true
	_rotulo.font_size = 48
	_rotulo.pixel_size = 0.004
	_rotulo.outline_size = 12
	_rotulo.position = Vector3(0.3, 0.3, 0.0)
	add_child(_rotulo)
	_atualizar_rotulo()


func definir_quantidade(n: int) -> void:
	quantidade = n
	_atualizar_rotulo()


func _atualizar_rotulo() -> void:
	if _rotulo != null:
		_rotulo.text = "x%d" % quantidade if quantidade > 1 else ""
		_rotulo.visible = quantidade > 1


func _physics_process(dt: float) -> void:
	idade += dt
	espera = maxf(espera - dt, 0.0)
	pedido_em = maxf(pedido_em - dt, 0.0)
	if pousou:
		if _sprite != null:
			_sprite.position.y = sin(idade * 2.2) * 0.06
		return
	_voo += dt
	_vel.y -= GRAVIDADE * dt
	var passo := _vel * dt
	var alvo := global_position + passo
	var q := PhysicsRayQueryParameters3D.create(global_position, alvo + Vector3.DOWN * 0.05, MASCARA_DO_CHAO)
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	if not h.is_empty():
		global_position = (h["position"] as Vector3) + Vector3.UP * ALTURA_DO_CENTRO
		pousou = true
	else:
		global_position = alvo
		if _voo >= VOO_MAXIMO:
			pousou = true
