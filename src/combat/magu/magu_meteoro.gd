class_name MaguMeteoro
extends Node3D
## Meteoro do C: um punho de magma que SAI DA PONTA do braço de lava, SOBE para a frente em ARCO (parábola) e cai no ponto da mira.
## `teto`: Callable(alvo, quer) → dano permitido (o teto por alvo da chuva inteira mora no controlador).

var autor: Node3D
var vel := Vector3.ZERO
var com_dano := true
var teto := Callable()
var _vida := 8.0
var _brasa := 0.0
const RAIO := 0.9 * MaguRegras.C_ESCALA          # esfera de acerto: palma × escala


static func lancar(quem: Node3D, origem: Vector3, velocidade: Vector3, dano: bool, limite := Callable()) -> MaguMeteoro:
	var m := MaguMeteoro.new()
	m.autor = quem
	m.vel = velocidade
	m.com_dano = dano
	m.teto = limite
	quem.get_tree().current_scene.add_child(m)
	m.global_position = origem
	return m


func _ready() -> void:
	var p := MaguVisual.peca("punhometeoro")
	if p != null:
		# punho de ~1,6 m com a cauda de rocha (ao longo de Z, para TRÁS) encurtada a 45 %: em arco ele lê como um cometa. (Na Unreal, que caía em linha
		# reta, a cauda ia a 12 % e o rastro era uma coluna de chama; em arco o rastro são as brasas.)
		var k := 2.0
		p.scale = Vector3(k, k, k * 0.45)
		add_child(p)
	_orientar()


func _orientar() -> void:
	if vel.length_squared() > 0.01:
		global_basis = Basis.looking_at(vel.normalized(), Vector3.UP if absf(vel.normalized().y) < 0.98 else Vector3.RIGHT)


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
				if AlvosDeGolpe.distancia_ao_corpo(a, amostra) <= RAIO:
					_explodir(amostra)
					return
	var excluir: Array[RID] = []
	if autor is CollisionObject3D:
		excluir.append((autor as CollisionObject3D).get_rid())
	var dir := vel.normalized()
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, para + dir * RAIO * 0.5, 1, excluir))
	if not hit.is_empty() and vel.y < 0.0:                  # só cai no chão depois do topo do arco (saindo da ponta do braço ele não bate em si)
		_explodir(hit.position)
		return
	global_position = para
	_orientar()
	_brasa -= dt
	if _brasa <= 0.0:
		_brasa = 0.06
		MaguBrasas.solta(get_tree(), global_position - dir * 0.8)


func _explodir(onde: Vector3) -> void:
	MaguExplosao.criar(get_tree().current_scene, onde, MaguRegras.C_RAIO_DE_EXPLOSAO)
	MaguVisual.som(get_tree(), "magu_meteoro", onde, -4.0)
	if com_dano:
		for a in MaguAcerto.perto(get_tree(), autor, onde, MaguRegras.C_RAIO_DE_EXPLOSAO):
			var dano := MaguRegras.C_DANO_METEORO
			if teto.is_valid():
				dano = float(teto.call(a, dano))
			MaguAcerto.ferir(autor, a, dano, onde, MaguAcerto.empurrao_de(a, onde, MaguRegras.EMPURRAO["C"]))
	queue_free()
