class_name MaguCabeca
extends Node3D
## Z da Magu: a CABEÇA DE CÃO de lava, do tamanho do jogador. SEGURANDO a tecla ela aparece parada à frente (cresce) e acompanha a mira;
## ao soltar o jogador avança com ela, que perfura (1 acerto por alvo) e DETONA no fim (`Z_TEMPO_DA_CABECA`).

enum Fase { SEGURANDO, AVANCANDO }

var dono: Node3D
var com_dano := true
var fase := Fase.SEGURANDO
var mira := Vector3.FORWARD            # direção horizontal (mundo) da frente da cabeça
var _idade := 0.0
var _t_avanco := 0.0
var _acertados := {}
const ESCALA := 2.2                    # tamanho da malha (palma ≈ 1 m na Unreal)
signal detonou(onde: Vector3)


static func criar(quem: Node3D, dano: bool) -> MaguCabeca:
	var c := MaguCabeca.new()
	c.dono = quem
	c.com_dano = dano
	quem.get_tree().current_scene.add_child(c)
	return c


func _ready() -> void:
	var p := MaguVisual.peca("cabecacao")
	if p != null:
		add_child(p)
	_seguir()


func soltar() -> void:
	fase = Fase.AVANCANDO
	_t_avanco = 0.0


func centro() -> Vector3:
	return dono.global_position + Vector3.UP * 1.0 + _horizontal() * MaguRegras.Z_A_FRENTE if is_instance_valid(dono) else global_position


func _horizontal() -> Vector3:
	var h := Vector3(mira.x, 0.0, mira.z)
	return h.normalized() if h.length_squared() > 0.0001 else Vector3.FORWARD


func _seguir() -> void:
	if not is_instance_valid(dono):
		return
	var h := _horizontal()
	global_position = centro()
	global_basis = Basis.looking_at(h, Vector3.UP)
	scale = Vector3.ONE * ESCALA * (MaguRegras.escala_segurando(_idade, MaguRegras.PREPARO["Z"]) if fase == Fase.SEGURANDO else 1.0)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	_idade += dt
	if fase == Fase.AVANCANDO:
		_t_avanco += dt
	_seguir()
	if fase != Fase.AVANCANDO:
		return
	if com_dano:
		for a in MaguAcerto.alvos(get_tree(), dono):
			if not _acertados.has(a.get_instance_id()) and AlvosDeGolpe.distancia_ao_corpo(a, global_position) <= MaguRegras.Z_RAIO_DO_PUNHO:
				_acertados[a.get_instance_id()] = true
				MaguAcerto.ferir(dono, a, MaguRegras.Z_DANO_PERFURAR, global_position, MaguAcerto.empurrao_de(a, global_position, MaguRegras.EMPURRAO["Z"]))
	if _t_avanco >= MaguRegras.Z_TEMPO_DA_CABECA:
		_detonar()


func _detonar() -> void:
	var onde := global_position
	MaguExplosao.criar(get_tree().current_scene, onde, MaguRegras.Z_RAIO_DE_DETONAR)
	MaguVisual.som(get_tree(), "magu_explosao", onde)
	if com_dano:
		for a in MaguAcerto.perto(get_tree(), dono, onde, MaguRegras.Z_RAIO_DE_DETONAR):
			MaguAcerto.ferir(dono, a, MaguRegras.Z_DANO_DETONAR, onde, MaguAcerto.empurrao_de(a, onde, MaguRegras.EMPURRAO["Z"]))
	detonou.emit(onde)
	queue_free()
