class_name MaguBraco
extends Node3D
## O BRAÇO DE LAVA que nasce do OMBRO DIREITO do jogador (Magu nova, 29/11/2026). O braço de verdade some e este cresce no lugar:
##   C — braço erguido (4× o 1º segmento do braço, ~1,2 m) que segue a pose do braço; os meteoros saem da PONTA dele (`ponta`).
##   X — braço GIGANTE (~6,3 m, punho de ~2,6 m) apontando para a mira; ao soltar, ESTE MESMO braço se solta do ombro e voa como foguete (`voar`).
## Fases: SEGURANDO (preso ao ombro) → VOANDO (X) | RECOLHENDO (C) → some. `com_dano` só no servidor; cópias nos outros peers são só visuais.

enum Fase { SEGURANDO, VOANDO, RECOLHENDO }
const L1 := 0.30                       # m: 1º segmento do braço do jogador (ombro → cotovelo)
const RECOLHER := 0.3                  # s

signal explodiu(onde: Vector3)

var dono: Node3D
var gigante := false
var com_dano := true
var fase := Fase.SEGURANDO
var alfa := 0.0                        # 0..1: quanto o braço já cresceu
var crescer := 0.45                    # s para crescer
var mira := Vector3.FORWARD            # X: direção do braço (mundo)
var ponta := Vector3.ZERO              # ponta do braço INTEIRO (mundo): de onde saem os meteoros e o punho
var dano_x := MaguRegras.X_DANO
var _malha: Node3D
var _ombro: Node3D
var _topo := 1.89
var _esc := 1.0                        # escala de comprimento do braço inteiro
var _vel := 0.0
var _dir := Vector3.UP
var _percorrido := 0.0


static func criar(quem: Node3D, grande: bool, grow: float, dano: bool) -> MaguBraco:
	var b := MaguBraco.new()
	b.dono = quem
	b.gigante = grande
	b.crescer = grow
	b.com_dano = dano
	quem.get_tree().current_scene.add_child(b)
	return b


func _ready() -> void:
	_malha = MaguVisual.peca("bracogigante" if gigante else "bracolava")
	if _malha != null:
		add_child(_malha)
		for m: MeshInstance3D in MaguVisual.malhas(_malha):
			_topo = maxf(0.1, m.get_aabb().end.y)            # a malha tem o comprimento ao longo de +Y (ombro na origem)
	_esc = 1.0 if gigante else MaguRegras.C_BRACO_MULTIPLO * L1 / _topo
	var anim = dono.get("_proc_anim") if is_instance_valid(dono) else null
	_ombro = anim.no_do_papel("UpperArm_R") if anim != null else null
	_atualizar(0.0)


func _exit_tree() -> void:
	_devolver_braco()


func _devolver_braco() -> void:
	if is_instance_valid(_ombro):
		_ombro.visible = true


func recolher() -> void:
	if fase == Fase.SEGURANDO:
		fase = Fase.RECOLHENDO


## Solta o braço do ombro e o faz voar para `direcao` (X). É o MESMO nó: mesma malha, escala e rotação, sem salto.
func voar(direcao: Vector3, velocidade: float) -> void:
	_atualizar(0.0)
	_dir = direcao.normalized()
	_vel = velocidade
	fase = Fase.VOANDO
	_devolver_braco()                                      # o braço do jogador volta NO MESMO quadro


func _basis_do_braco() -> Basis:
	if gigante or fase == Fase.VOANDO:
		return Basis(Quaternion(Vector3.UP, _dir if fase == Fase.VOANDO else mira.normalized()))
	if is_instance_valid(_ombro):
		return (_ombro.global_basis.orthonormalized() * Basis(Vector3.RIGHT, PI))    # o braço de lava segue a pose do braço (que pende em −Y)
	return Basis(Quaternion(Vector3.UP, Vector3.UP))


func _atualizar(dt: float) -> void:
	if fase == Fase.SEGURANDO:
		alfa = minf(1.0, alfa + dt / maxf(crescer, 0.05))
	elif fase == Fase.RECOLHENDO:
		alfa = maxf(0.0, alfa - dt / RECOLHER)
	if fase != Fase.VOANDO:
		var base := _basis_do_braco()
		var origem := _ombro.global_position if is_instance_valid(_ombro) else (dono.global_position + Vector3.UP * 1.4 if is_instance_valid(dono) else global_position)
		global_transform = Transform3D(base, origem)
		if is_instance_valid(_ombro):
			_ombro.visible = alfa < 0.1                    # o braço de verdade some assim que o de lava aparece
	var g := MaguRegras.braco_crescimento(alfa) if fase != Fase.VOANDO else 1.0
	var largura := _esc * lerpf(0.55, 1.0, g)
	if _malha != null:
		_malha.scale = Vector3(largura, _esc * g, largura)
	ponta = global_position + global_basis.y.normalized() * (_esc * _topo)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono) and fase != Fase.VOANDO:
		queue_free()
		return
	if fase == Fase.VOANDO:
		_voar(dt)
		return
	_atualizar(dt)
	if fase == Fase.RECOLHENDO and alfa <= 0.0:
		queue_free()


func _voar(dt: float) -> void:
	var passo := _vel * dt
	var de := ponta
	var para := de + _dir * passo
	if com_dano:
		for amostra: Vector3 in [de.lerp(para, 0.5), para]:
			for a in MaguAcerto.alvos(get_tree(), dono):
				if AlvosDeGolpe.distancia_ao_corpo(a, amostra) <= MaguRegras.X_RAIO_DE_ACERTO:
					_explodir(amostra)
					return
	var excluir: Array[RID] = []
	if dono is CollisionObject3D:
		excluir.append((dono as CollisionObject3D).get_rid())
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, para + _dir * 0.6, 1, excluir))
	if not hit.is_empty():
		_explodir(hit.position)
		return
	global_position += _dir * passo
	ponta = para
	_percorrido += passo
	if _percorrido >= MaguRegras.X_ALCANCE:
		_explodir(para)


## Cópia remota: o servidor mandou onde o braço explodiu.
func forcar_explosao(onde: Vector3) -> void:
	if fase == Fase.VOANDO:
		_explodir(onde)


func _explodir(onde: Vector3) -> void:
	var cena := get_tree().current_scene
	MaguExplosao.criar(cena, onde, MaguRegras.X_RAIO_DE_EXPLOSAO)
	MaguVisual.som(get_tree(), "magu_explosao", onde)
	if com_dano:
		for a in MaguAcerto.perto(get_tree(), dono, onde, MaguRegras.X_RAIO_DE_EXPLOSAO):
			MaguAcerto.ferir(dono, a, dano_x, onde, MaguAcerto.empurrao_de(a, onde, MaguRegras.EMPURRAO["X"]))
	explodiu.emit(onde)
	queue_free()
