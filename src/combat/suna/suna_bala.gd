class_name SunaBala
extends Node3D
## Z no AR — bala de areia SUPERCOMPRIMIDA (30/11/2026). SEGURANDO: uma esfera de areia cresce parada à frente do jogador. Ao soltar voa reta rumo ao ponto mirado e
## EXPLODE por proximidade (`Z_BALA_ESPOLETA`) ou ao bater num bloco/cenário, ou no fim do alcance: dano em área, muitos grãos de areia e um tremor leve.
## `com_dano` só no servidor; cópias remotas são só visuais.

var dono: Node3D
var com_dano := true
var ativo := false
var dir := Vector3.FORWARD           # direção 3D do voo (definida ao soltar)
var explodiu := false
var _idade := 0.0
var _percorrido := 0.0
var _poeira := 0.0
var _esfera: MeshInstance3D


static func criar(quem: Node3D, dano: bool) -> SunaBala:
	var b := SunaBala.new()
	b.dono = quem
	b.com_dano = dano
	quem.get_tree().current_scene.add_child(b)
	return b


func _ready() -> void:
	_esfera = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.25
	s.height = 0.5
	_esfera.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_texture = SunaVisual.textura("areia_lisa_estrias_256")
	m.albedo_color = Color(1.0, 0.9, 0.7)
	m.roughness = 1.0
	m.emission_enabled = true
	m.emission = Color(0.55, 0.4, 0.18)
	_esfera.material_override = m
	_esfera.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_esfera)
	_posicionar()


func atualizar(direcao: Vector3) -> void:
	var h := Vector3(direcao.x, 0.0, direcao.z)
	if h.length_squared() > 0.0001:
		dir = h.normalized()


func soltar(direcao_3d := Vector3.ZERO) -> void:
	ativo = true
	_percorrido = 0.0
	if direcao_3d.length_squared() > 0.0001:
		dir = direcao_3d.normalized()


func _posicionar() -> void:
	if is_instance_valid(dono) and not ativo:
		global_position = dono.global_position + Vector3(dir.x, 0.0, dir.z).normalized() * 1.3 + Vector3.UP * 1.0
	_esfera.scale = Vector3.ONE * SunaRegras.escala_segurando(_idade, SunaRegras.PREPARO["Z"])


func _physics_process(dt: float) -> void:
	_idade += dt
	if explodiu:
		return
	if not ativo:
		_posicionar()
		return
	var de := global_position
	var para := de + dir * SunaRegras.Z_BALA_VELOCIDADE * dt
	_percorrido += SunaRegras.Z_BALA_VELOCIDADE * dt
	_poeira -= dt
	if _poeira <= 0.0:
		_poeira = 0.05
		SunaPoeira.criar(get_tree(), de, 0.9)                                     # rastro
	if com_dano:
		for a in SunaAcerto.alvos(get_tree(), dono):                              # espoleta de proximidade
			if (a.global_position + Vector3.UP * 0.9).distance_to(para) <= SunaRegras.Z_BALA_ESPOLETA:
				_explodir(para)
				return
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, para, 1))
	if not hit.is_empty():
		_explodir(hit.position)
		return
	global_position = para
	if _percorrido >= SunaRegras.Z_BALA_ALCANCE:
		_explodir(para)


func _explodir(onde: Vector3) -> void:
	if explodiu:
		return
	explodiu = true
	global_position = onde
	if com_dano:
		for a in SunaAcerto.alvos(get_tree(), dono):
			var d := (a.global_position + Vector3.UP * 0.9) - onde
			if d.length() <= SunaRegras.Z_BALA_EXPLOSAO:
				var fora := Vector3(d.x, 0.0, d.z).normalized()
				SunaAcerto.ferir(dono, a, SunaRegras.Z_BALA_DANO, onde, fora * 5.0 + Vector3.UP * 3.5)
				SunaAcerto.atirar(a, onde, 5.0, 3.5)
	SunaVisual.jato(get_tree(), onde, SunaRegras.Z_BALA_GRAOS, 11.0, 0.14, 1.6, 80.0)     # MUITOS grãos de areia acumulados saindo da explosão
	SunaVisual.estouro(get_tree(), onde, 1.2, 40, 7.0)
	SunaVisual.som(get_tree(), "suna_explosao", onde, 0.0)
	if is_instance_valid(dono) and dono.global_position.distance_to(onde) < 25.0:
		SunaAcerto.tremer(dono, 0.05, 0.45)
	queue_free()
