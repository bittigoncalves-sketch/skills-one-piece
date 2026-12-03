class_name MaguMonstro
extends Node3D
## O MONSTRO DE LAVA (V da Magu Magu, 29/11/2026): o jogador vira um monstro de 2 m com esqueleto de 10 ossos (`monstrolava.glb`, UV2 = brilho calculado
## no Blender). O corpo de blocos some (meta `magu_monstro`); o monstro segue os pés do jogador e se anima por código (as mesmas poses da Unreal):
## respirar, andar pesado (balanço, inclinação, braços em oposição), braços abertos no ar e o ARREMESSO dos dois braços (recuo → snap).
## Eixos do esqueleto (espaço do osso): X = frente, Y = cima, Z = direita. Girar em Z por +φ leva um braço pendurado para a FRENTE.

const OSSOS := ["Root", "Spine", "Chest", "Head", "UpperArm_L", "ForeArm_L", "Hand_L", "UpperArm_R", "ForeArm_R", "Hand_R"]
const PAIS := {"Spine": "Root", "Chest": "Spine", "Head": "Chest", "UpperArm_L": "Chest", "ForeArm_L": "UpperArm_L", "Hand_L": "ForeArm_L",
	"UpperArm_R": "Chest", "ForeArm_R": "UpperArm_R", "Hand_R": "ForeArm_R"}
const EIXO_Z := Vector3(0, 0, 1)        # lateral: frente/trás dos braços e inclinação do tronco
const EIXO_X := Vector3(1, 0, 0)        # frente: abrir/fechar os braços e balançar de lado

var dono: Player
var com_dano := true
var _sk: Skeleton3D
var _idx := {}                          # nome → índice
var _repouso := {}                      # nome → Transform3D global (espaço do esqueleto) no repouso
var _t := 0.0
var _fase := 0.0
var _arremesso := -1.0
var _ultima := Vector3.ZERO
var _vel_h := 0.0
var _trilha := 0.0


static func criar(quem: Player, dano: bool) -> MaguMonstro:
	var m := MaguMonstro.new()
	m.dono = quem
	m.com_dano = dano
	quem.get_tree().current_scene.add_child(m)
	return m


func _ready() -> void:
	var corpo := MaguVisual.peca("monstrolava")
	if corpo == null:
		return
	add_child(corpo)
	var sks := corpo.find_children("*", "Skeleton3D", true, false)
	if not sks.is_empty():
		_sk = sks[0]
		for n: String in OSSOS:
			var i := _sk.find_bone(n)
			if i >= 0:
				_idx[n] = i
				_repouso[n] = _sk.get_bone_global_rest(i)
	_posicionar()
	if is_instance_valid(dono):
		dono.set_meta("magu_monstro", true)                # esconde o corpo de blocos (ver `Player._atualizar_visibilidade_corpo`)
		dono._atualizar_visibilidade_corpo()
		_ultima = dono.global_position


func _exit_tree() -> void:
	if is_instance_valid(dono) and dono.is_inside_tree():
		dono.remove_meta("magu_monstro")
		dono._atualizar_visibilidade_corpo()


func arremessar() -> void:
	_arremesso = 0.0


## Mundo: a mão do monstro (`lado` 0 = esquerda, 1 = direita). Sem esqueleto, um ponto ao lado do corpo.
func mao(lado: int) -> Vector3:
	var nome := "Hand_L" if lado == 0 else "Hand_R"
	if _sk != null and _idx.has(nome):
		return _sk.global_transform * _sk.get_bone_global_pose(_idx[nome]).origin
	return global_position + global_basis.x * (-1.2 if lado == 0 else 1.2) + Vector3.UP * 0.5 - global_basis.z * 0.6


func _pes() -> Vector3:
	var c := ControladorFrutaMinePiece.de(dono)
	return c.pe() if c != null else dono.global_position - Vector3.UP * 0.9


func _posicionar() -> void:
	if not is_instance_valid(dono):
		return
	global_position = _pes()
	var yaw: float = dono._char_model.global_rotation.y if dono._char_model != null else dono.global_rotation.y
	global_rotation = Vector3(0.0, yaw, 0.0)
	visible = dono._camera == null or not dono._camera.em_primeira_pessoa()


func _process(dt: float) -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	_posicionar()
	var p := dono.global_position
	var v := Vector2(p.x - _ultima.x, p.z - _ultima.z).length() / maxf(dt, 0.0001)
	_ultima = p
	_vel_h = lerpf(_vel_h, v, 1.0 - exp(-10.0 * dt))
	_t += dt
	_trilha -= dt
	if _trilha <= 0.0 and _vel_h > 0.5 and dono.is_on_floor():       # o chão queima por onde o monstro passa
		_trilha = 0.3
		MaguChao.queimar(get_tree(), _pes(), 1.6)
	_fase = fmod(_fase + dt * (0.8 + _vel_h * 0.13 * 0.1), 1.0)
	if _sk != null:
		_animar(dt)


# ---- FK em espaço do esqueleto: gira o osso e tudo que pende dele em torno da cabeça do osso (igual ao `FMonsterPose` da Unreal)
func _debaixo(osso: String, raiz: String) -> bool:
	var n := osso
	while n != "":
		if n == raiz:
			return true
		n = str(PAIS.get(n, ""))
	return false


func _gira(g: Dictionary, osso: String, eixo: Vector3, graus: float) -> void:
	if not g.has(osso) or is_zero_approx(graus):
		return
	var q := Basis(eixo, deg_to_rad(graus))
	var pivo: Vector3 = g[osso].origin
	for k: String in g:
		if _debaixo(k, osso):
			var tr: Transform3D = g[k]
			tr.origin = pivo + q * (tr.origin - pivo)
			tr.basis = q * tr.basis
			g[k] = tr


func _move(g: Dictionary, osso: String, d: Vector3) -> void:
	for k: String in g:
		if _debaixo(k, osso):
			var tr: Transform3D = g[k]
			tr.origin += d
			g[k] = tr


func _animar(dt: float) -> void:
	var g: Dictionary = _repouso.duplicate()
	var andando := clampf(_vel_h / 4.5, 0.0, 1.3)              # 0 parado .. 1 andando .. 1,3 correndo
	var no_ar: bool = is_instance_valid(dono) and not dono.is_on_floor()
	if no_ar:
		andando = 0.0
	# arremesso: env = quanto os braços estão na pose do arremesso; rel = do recuo (0) ao arremesso solto (1)
	var env := 0.0
	var rel := 0.0
	if _arremesso >= 0.0:
		_arremesso += dt
		var w := MaguRegras.GOTA_RECUO
		var rl := 0.18
		var tot := MaguRegras.GOTA_ANIMACAO
		if _arremesso < w:
			env = smoothstep(0.0, 1.0, _arremesso / w)
		elif _arremesso < w + rl:
			env = 1.0
			rel = smoothstep(0.0, 1.0, (_arremesso - w) / rl)
		elif _arremesso < tot:
			env = 1.0 - smoothstep(0.0, 1.0, (_arremesso - w - rl) / (tot - w - rl))
			rel = 1.0
		else:
			_arremesso = -1.0
	var livre := 1.0 - env
	# respirar (sempre)
	var br := sin(TAU * _t / 2.4)
	_move(g, "Spine", Vector3(0, 0.012 * br, 0))
	_gira(g, "Chest", EIXO_Z, -1.4 * br)
	_gira(g, "Head", EIXO_Z, 1.2 * br)
	# andar pesado
	var p := sin(TAU * _fase)
	var c := cos(TAU * _fase)
	_move(g, "Spine", Vector3(0, -0.04 * andando * absf(c), 0))
	_gira(g, "Chest", EIXO_X, 5.0 * andando * p)
	_gira(g, "Head", EIXO_X, -3.0 * andando * p)
	_gira(g, "Chest", EIXO_Z, -(5.0 * minf(andando, 1.0) + 12.0 * maxf(0.0, andando - 1.0)))
	var balanco := 22.0 * andando * livre
	_gira(g, "UpperArm_R", EIXO_Z, -balanco * p)
	_gira(g, "UpperArm_L", EIXO_Z, balanco * p)
	_gira(g, "ForeArm_R", EIXO_Z, (8.0 + 14.0 * maxf(0.0, p)) * andando * livre)
	_gira(g, "ForeArm_L", EIXO_Z, (8.0 + 14.0 * maxf(0.0, -p)) * andando * livre)
	# braços para fora: parado, balançam de leve; no ar, abrem
	var fora := ((30.0 if no_ar else 3.0 + 1.6 * br)) * livre
	_gira(g, "UpperArm_R", EIXO_X, -fora)
	_gira(g, "UpperArm_L", EIXO_X, fora)
	# arremesso: recua os braços (e inclina para trás), depois dispara os dois para a frente e para cima
	if env > 0.0:
		_gira(g, "Chest", EIXO_Z, -lerpf(-9.0, 15.0, rel) * env)
		_move(g, "Spine", Vector3(0.10 * rel * env, -0.06 * rel * env, 0))
		_gira(g, "Head", EIXO_Z, -lerpf(-6.0, 8.0, rel) * env)
		var pitch := lerpf(55.0, -85.0, rel) * env            # +: para trás, −: para a frente (como na Unreal)
		var fore := lerpf(-25.0, -8.0, rel) * env
		var abre := lerpf(28.0, 12.0, rel) * env
		for lado: String in ["R", "L"]:
			_gira(g, "UpperArm_" + lado, EIXO_Z, -pitch)
			_gira(g, "ForeArm_" + lado, EIXO_Z, -fore)
			_gira(g, "Hand_" + lado, EIXO_Z, 30.0 * rel * env)
		_gira(g, "UpperArm_R", EIXO_X, -abre)
		_gira(g, "UpperArm_L", EIXO_X, abre)
	# global → local: os pais primeiro
	for n: String in OSSOS:
		if not _idx.has(n):
			continue
		var pai: String = str(PAIS.get(n, ""))
		var local: Transform3D = (g[pai] as Transform3D).affine_inverse() * (g[n] as Transform3D) if pai != "" and g.has(pai) else g[n]
		var i: int = _idx[n]
		_sk.set_bone_pose_position(i, local.origin)
		_sk.set_bone_pose_rotation(i, local.basis.get_rotation_quaternion())
