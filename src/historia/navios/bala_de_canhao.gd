extends Node3D
## A bala de canhão de um navio do jogador: arco até o destino; fere os inimigos perto de onde cai (ou o primeiro em que encosta no caminho).

const VELOCIDADE := 45.0
const RAIO := 4.0
const DANO := 60.0

var _de := Vector3.ZERO
var _ate := Vector3.ZERO
var _espera := 0.0
var _t := 0.0
var _duracao := 1.0
var _autor: Node
var _barco: Node
var _malha: MeshInstance3D


func configurar(de: Vector3, ate: Vector3, espera: float, autor: Node, barco: Node) -> void:
	_de = de
	_ate = ate
	_espera = espera
	_autor = autor
	_barco = barco
	_duracao = maxf(de.distance_to(ate) / VELOCIDADE, 0.3)


func _ready() -> void:
	add_to_group("perigo_do_mar")           # co-op: o espelho mostra a bala ao outro jogador
	set_meta("efeito_coop", "bala")
	_malha = MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.35
	esfera.height = 0.7
	_malha.mesh = esfera
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.08, 0.08, 0.1)
	_malha.material_override = m
	_malha.visible = false
	add_child(_malha)


func _physics_process(delta: float) -> void:
	if _espera > 0.0:
		_espera -= delta
		if _espera <= 0.0:
			McVisual.som(get_tree(), "entity.generic.explode", McVec3.de_godot(_de), 1.0, 0.8)
		return
	_malha.visible = true
	_t += delta
	var u := minf(_t / _duracao, 1.0)
	global_position = _de.lerp(_ate, u) + Vector3.UP * sin(u * PI) * _de.distance_to(_ate) * 0.08
	for n in get_tree().get_nodes_in_group("enemy"):
		if n != _barco and n is Node3D and u > 0.1 and (n as Node3D).global_position.distance_to(global_position) < 2.5:
			_estourar()
			return
	if u >= 1.0:
		_estourar()


func _estourar() -> void:
	for n in get_tree().get_nodes_in_group("enemy"):
		var e := n as Node3D
		if e == null or e == _barco or not e.has_method("take_damage"):
			continue
		var d := Vector2(e.global_position.x - global_position.x, e.global_position.z - global_position.z).length()
		if d > RAIO:
			continue
		if is_instance_valid(_autor):
			e.set_meta("autor_do_dano", _autor.get_instance_id())
		e.call("take_damage", DANO, global_position)
		if is_instance_valid(e):
			e.remove_meta("autor_do_dano")
	McVisual.som(get_tree(), "entity.generic.explode", McVec3.de_godot(global_position), 0.8, 1.2)
	queue_free()
