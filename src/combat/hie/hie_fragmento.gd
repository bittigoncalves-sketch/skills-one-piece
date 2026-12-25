class_name HieFragmento
extends Node3D
## Caco de gelo (Ice Ball e acertos): voa para fora, quica no chão e encolhe até sumir. Só visual.

const GRAVIDADE := 22.0
var velocidade := Vector3.ZERO
var vida := HieRegras.FRAGMENTO_VIDA
var _idade := 0.0
var _giro := Vector3.ZERO
var _base := 0.2
var _malha: MeshInstance3D


## Gera `n` fragmentos saindo de `ponto` em torno de `normal`.
static func estilhaco(arvore: SceneTree, ponto: Vector3, normal: Vector3, n: int, forca := 1.0) -> void:
	var cena := arvore.current_scene
	if cena == null:
		return
	var n_ok := normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	for i in n:
		var f := HieFragmento.new()
		cena.add_child(f)
		f.global_position = ponto + n_ok * 0.2
		f.velocidade = _cone(n_ok, 1.2) * randf_range(4.0, 10.0) * forca
		f._base = randf_range(0.14, 0.34)


## UM minicubo solto com velocidade e tamanho dados (a Ice Ball segurando e a partida da águia).
static func solto(arvore: SceneTree, ponto: Vector3, velocidade: Vector3, tamanho: float, vida_s := 0.9) -> void:
	var cena := arvore.current_scene
	if cena == null:
		return
	var f := HieFragmento.new()
	cena.add_child(f)
	f.global_position = ponto
	f.velocidade = velocidade
	f._base = tamanho
	f.vida = vida_s


## `n` minicubos saindo do CORPO (esfera de `raio` ao redor de `centro`) para fora e um pouco para cima.
static func jorro(arvore: SceneTree, centro: Vector3, raio: float, n: int, forca := 3.0) -> void:
	for i in n:
		var d := Vector3(randf_range(-1.0, 1.0), randf_range(-0.3, 1.0), randf_range(-1.0, 1.0)).normalized()
		solto(arvore, centro + d * raio, d * randf_range(0.6, 1.0) * forca + Vector3.UP * 1.5, randf_range(0.06, 0.12), randf_range(0.7, 1.1))


static func _cone(eixo: Vector3, abertura: float) -> Vector3:
	var o := eixo.cross(Vector3.UP if absf(eixo.y) < 0.9 else Vector3.RIGHT).normalized()
	var p := eixo.cross(o)
	var ang := randf() * TAU
	var inc := randf() * abertura
	return (eixo * cos(inc) + (o * cos(ang) + p * sin(ang)) * sin(inc)).normalized()


func _ready() -> void:
	_malha = MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3.ONE * _base
	_malha.mesh = caixa
	_malha.material_override = HieVisual.material("fragmento_gelo", Color(0.9, 0.97, 1.0), 0.15, true)
	_malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_malha)
	_giro = Vector3(randf_range(-12, 12), randf_range(-12, 12), randf_range(-12, 12))


func _physics_process(dt: float) -> void:
	_idade += dt
	if _idade >= vida:
		queue_free()
		return
	velocidade.y -= GRAVIDADE * dt
	var de := global_position
	var para := de + velocidade * dt
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, para, 1))
	if hit.is_empty():
		global_position = para
	else:
		global_position = hit.position + hit.normal * 0.05
		velocidade = velocidade.bounce(hit.normal) * 0.35
		velocidade.x *= 0.7
		velocidade.z *= 0.7
	_malha.rotation += _giro * dt
	var falta := vida - _idade
	if falta < 0.4:
		_malha.scale = Vector3.ONE * clampf(falta / 0.4, 0.0, 1.0)
