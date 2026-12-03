class_name HieAguaGelo
extends StaticBody3D
## V da Hie Hie: UMA placa de gelo sobre a água (28/11/2026). Sólida (camada 1, o jogador anda em cima), com o topo logo acima da
## superfície — os pés ficam fora da água (`JogadorNaAgua.submerso` ≈ 0). Quebra com ataques que acertem perto (`golpe_perto`, gancho
## no `CombatResolver`) e quando a Ice Age acaba (`derreter`); sem a placa, quem está em cima cai na água.

static var _vivas: Array[HieAguaGelo] = []
static var _material: StandardMaterial3D
var _quebrada := false


static func quantas() -> int:
	return _vivas.size()


## Um ataque acertou alguém em `ponto`: quebra as placas debaixo/ao redor (raio horizontal).
static func golpe_perto(ponto: Vector3, raio := 2.2) -> void:
	if _vivas.is_empty():
		return
	for t in _vivas.duplicate():
		if is_instance_valid(t):
			var d := Vector2(t.global_position.x - ponto.x, t.global_position.z - ponto.z).length()
			if d <= raio and absf(t.global_position.y - ponto.y) < 3.0:
				t.quebrar()


## Cria a placa com o topo em `nivel + AGUA_TOPO_ACIMA`, centrada em (x, z).
static func criar(pai: Node3D, x: float, z: float, nivel: float) -> HieAguaGelo:
	var t := HieAguaGelo.new()
	pai.add_child(t)
	t.global_position = Vector3(x, nivel + HieRegras.AGUA_TOPO_ACIMA - HieRegras.AGUA_ESPESSURA * 0.5, z)
	t._montar()
	_vivas.append(t)
	return t


func _montar() -> void:
	collision_layer = 1
	collision_mask = 0
	var tam := Vector3(HieRegras.AGUA_LADRILHO, HieRegras.AGUA_ESPESSURA, HieRegras.AGUA_LADRILHO)
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	add_child(col)
	var malha := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = tam * Vector3(0.98, 1.0, 0.98)                   # frestas finas: lê como placas, não como um tapete
	malha.mesh = caixa
	if _material == null:
		_material = HieVisual.material("gelo_azul", Color(0.85, 0.95, 1.0, 0.92), 0.0, true)
		_material.uv1_triplanar = true
		_material.uv1_scale = Vector3.ONE * 0.5
	malha.material_override = _material
	malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(malha)


func quebrar() -> void:
	if _quebrada:
		return
	_quebrada = true
	if is_inside_tree():
		HieFragmento.estilhaco(get_tree(), global_position + Vector3.UP * 0.3, Vector3.UP, 6, 0.6)
	queue_free()


## A Ice Age acabou: a placa afunda e some em `segundos`.
func derreter(segundos: float) -> void:
	if _quebrada:
		return
	var tw := create_tween()
	tw.tween_property(self, "scale:y", 0.05, maxf(segundos, 0.01))
	tw.tween_callback(quebrar)


func _exit_tree() -> void:
	_vivas.erase(self)
