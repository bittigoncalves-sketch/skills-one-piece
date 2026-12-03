class_name MaguGota
extends Node3D
## Gota de lava do monstro (V + clique): sai da mão, voa em arco, acerta quem toca ou o chão e respinga. `teto`: Callable(alvo, quer) → dano permitido.

var autor: Node3D
var vel := Vector3.ZERO
var com_dano := true
var teto := Callable()
var _vida := 4.0
var _brasa := 0.0
const RAIO_VISUAL := 0.16


static func lancar(quem: Node3D, origem: Vector3, velocidade: Vector3, dano: bool, limite := Callable()) -> MaguGota:
	var g := MaguGota.new()
	g.autor = quem
	g.vel = velocidade
	g.com_dano = dano
	g.teto = limite
	quem.get_tree().current_scene.add_child(g)
	g.global_position = origem
	return g


func _ready() -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = RAIO_VISUAL
	s.height = RAIO_VISUAL * 2.0
	m.mesh = s
	m.scale = Vector3(1.0, 1.0, 1.4)                       # gota alongada no sentido do voo (−Z)
	m.material_override = MaguVisual.brasa(7.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.5, 0.15)
	luz.light_energy = 0.8
	luz.omni_range = 2.5
	luz.shadow_enabled = false
	luz.light_volumetric_fog_energy = 0.0                  # a névoa volumétrica do cenário acenderia em BLOCOS (grade de froxels) em volta da luz
	add_child(luz)


func _physics_process(dt: float) -> void:
	_vida -= dt
	if _vida <= 0.0:
		queue_free()
		return
	vel.y -= MaguRegras.GRAVIDADE * dt
	var de := global_position
	var para := de + vel * dt
	if com_dano:
		for amostra: Vector3 in [de.lerp(para, 0.5), para]:
			for a in MaguAcerto.alvos(get_tree(), autor):
				if AlvosDeGolpe.distancia_ao_corpo(a, amostra) <= MaguRegras.GOTA_RAIO_DE_ACERTO:
					_respingar(amostra)
					return
	var excluir: Array[RID] = []
	if autor is CollisionObject3D:
		excluir.append((autor as CollisionObject3D).get_rid())
	var dir := vel.normalized()
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, para + dir * 0.2, 1, excluir))
	if not hit.is_empty():
		_respingar(hit.position)
		return
	global_position = para
	if vel.length_squared() > 0.01:
		global_basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT)
	_brasa -= dt
	if _brasa <= 0.0:
		_brasa = 0.08
		MaguBrasas.solta(get_tree(), global_position)


func _respingar(onde: Vector3) -> void:
	MaguExplosao.criar(get_tree().current_scene, onde, MaguRegras.GOTA_RAIO_DE_RESPINGO)
	MaguVisual.som(get_tree(), "magu_explosao", onde, -9.0)
	if com_dano:
		for a in MaguAcerto.perto(get_tree(), autor, onde, MaguRegras.GOTA_RAIO_DE_RESPINGO):
			var dano := MaguRegras.V_DANO_GOTA
			if teto.is_valid():
				dano = float(teto.call(a, dano))
			MaguAcerto.ferir(autor, a, dano, onde, MaguAcerto.empurrao_de(a, onde, MaguRegras.EMPURRAO["V_GOTA"]))
	queue_free()
