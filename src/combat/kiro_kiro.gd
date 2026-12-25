extends Node
## Técnicas autorais Kiro Kiro: Z Soco Pesado (também aéreo) e X Pisão Mortal.
## O servidor valida, cobra e causa dano; os demais peers reproduzem poses e ondas.

const ID := "kiro_kiro"
const NUMEROS := {"Z": 1201, "X": 1202}
const DADOS := {
	"Z": {"nome": "Soco Pesado", "custo": 120.0, "recarga": 4.5},
	"X": {"nome": "Pisão Mortal", "custo": 180.0, "recarga": 7.0},
}
const ALCANCE_Z := 26.0
const VELOCIDADE_Z := 38.0
const ANEIS_Z := 6
const INTERVALO_ANEIS_Z := 0.09
const RAIO_INICIAL_Z := 0.22
const RAIO_FINAL_Z := 1.65
const ALCANCE_X := MundoMinePiece.ALTURA_JOGADOR * 2.0
const DURACAO_ONDA_X := 0.82
const VELOCIDADE_X := ALCANCE_X / DURACAO_ONDA_X
const ESPESSURA_ACERTO := 0.7
const POSE_Z_PREP := {"Torso": Vector3(0.12, -0.08, 0), "UpperArm_R": Vector3(0.78, 0.0, -0.48), "UpperArm_L": Vector3(-0.2, 0, 0.16)}
const POSE_Z := {"Torso": Vector3(-0.16, 0, 0), "UpperArm_R": Vector3(-1.55, 0, -0.22), "UpperArm_L": Vector3(0.2, 0, 0.12)}
const POSE_Z_RECUP := {"Torso": Vector3(-0.04, 0, 0), "UpperArm_R": Vector3(-0.42, 0, 0.08), "UpperArm_L": Vector3(0.0, 0, 0.08)}
const POSE_X_PREP := {"Torso": Vector3(-0.12, 0, 0), "Thigh_R": Vector3(0.65, 0, 0), "UpperArm_R": Vector3(-0.5, 0, -0.18), "UpperArm_L": Vector3(-0.2, 0, 0.18)}
const POSE_X := {"Torso": Vector3(0.18, 0, 0), "Thigh_R": Vector3(-0.75, 0, 0), "UpperArm_R": Vector3(-0.3, 0, -0.18), "UpperArm_L": Vector3(-0.3, 0, 0.18)}
const POSE_X_RECUP := {"Torso": Vector3(0.0, 0, 0), "Thigh_R": Vector3(0.08, 0, 0), "UpperArm_R": Vector3(-0.1, 0, 0), "UpperArm_L": Vector3(0.0, 0, 0)}

var controlador: Node
var ativo := false
var tecla := ""
var tempo := 0.0
var duracao := 0.0
var spec: DamageSpec
var direcao := Vector3.FORWARD
var mira_cliente := Vector3.ZERO
var origem := Vector3.ZERO
var _feridos := {}
var _pose_fase := ""


func iniciar(t: String) -> bool:
	var a: Player = controlador.ator
	if not NUMEROS.has(t) or not controlador.servidor() or ativo or controlador.ativo \
			or not controlador.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe():
		return false
	var d: Dictionary = DADOS[t]
	var numero := int(NUMEROS[t])
	if controlador.recarga_da_tecnica(numero) > 0.0 or a.energy + 0.001 < float(d.custo):
		return false
	var chao_pisado := _ponto_do_pisao() if t == "X" else Vector3.ZERO
	if t == "X" and not chao_pisado.is_finite():
		return false # Só o Z fica liberado no ar; o pisão precisa encontrar o solo.
	a.gastar_energia(float(d.custo))
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(numero, float(d.recarga))
	controlador.selecao = numero
	controlador.ativo = true
	a.set_meta(ControladorFrutaMinePiece.META, controlador.get_instance_id())
	tecla = t
	tempo = 0.0
	duracao = 0.98 if t == "Z" else 1.15
	origem = chao_pisado if t == "X" else _origem_do_golpe(t)
	direcao = _mirada()
	_feridos.clear()
	var escala := a.escala_de_dano_da_fruta(ID)
	spec = Balance.novo(ID, t, escala)
	if spec == null:
		controlador.ativo = false
		return false
	PoderDaFruta.ativacao(a, ID, float(d.custo))
	_pose_fase = t + "_PREP"
	controlador.mostrar_kiro_pose(_pose_fase)
	if t == "Z":
		# O impacto começa junto ao punho; a sequência visual e a hitbox avançam em 3D.
		for i in ANEIS_Z:
			var atraso := 0.20 + INTERVALO_ANEIS_Z * float(i)
			var camada := i
			var alcance_visual := _alcance_visual_z()
			get_tree().create_timer(atraso).timeout.connect(func() -> void:
				if is_instance_valid(self) and ativo and tecla == "Z":
					controlador.mostrar_kiro_onda(origem, direcao, true, camada, alcance_visual))
	else:
		var ponto_impacto := origem
		get_tree().create_timer(0.32).timeout.connect(func() -> void:
			if is_instance_valid(self) and ativo and tecla == "X":
				controlador.mostrar_kiro_onda(ponto_impacto, Vector3.UP, false, 0, ALCANCE_X))
	ativo = true
	return true


func _physics_process(dt: float) -> void:
	if not ativo:
		return
	var a: Player = controlador.ator
	if not is_instance_valid(a) or not controlador.fruta_ativa() or a.morrendo:
		cancelar()
		return
	var ant := tempo
	tempo += dt
	_atualizar_fase()
	if tecla == "Z":
		_processar_anel_z(ant, tempo)
	else:
		_processar_anel_x(ant, tempo)
	if tempo >= duracao:
		cancelar()


func _processar_anel_z(ant: float, atual: float) -> void:
	if atual < 0.20:
		return
	var ataque_t := atual - 0.20
	var alcance := minf(ALCANCE_Z, ataque_t * VELOCIDADE_Z)
	var ataque_ant := maxf(0.0, ant - 0.20)
	var anterior := minf(ALCANCE_Z, ataque_ant * VELOCIDADE_Z)
	var centro := origem + direcao * alcance
	var raio := lerpf(RAIO_INICIAL_Z, RAIO_FINAL_Z, alcance / ALCANCE_Z)
	var centro_ant := origem + direcao * anterior
	var raio_ant := lerpf(RAIO_INICIAL_Z, RAIO_FINAL_Z, anterior / ALCANCE_Z)
	for alvo in AlvosDeGolpe.todos(get_tree()):
		if not _alvo_valido(alvo) or _feridos.has(alvo):
			continue
		var p := AlvosDeGolpe.centro(alvo)
		var local := p - centro
		var axial := absf(local.dot(direcao))
		var radial := (local - direcao * local.dot(direcao)).length()
		var local_ant := p - centro_ant
		var axial_ant := absf(local_ant.dot(direcao))
		var radial_ant := (local_ant - direcao * local_ant.dot(direcao)).length()
		if minf(axial, axial_ant) > 0.75 or minf(absf(radial - raio), absf(radial_ant - raio_ant)) > ESPESSURA_ACERTO:
			continue
		if _parede_entre(origem, p):
			continue
		_ferir(alvo, centro, direcao * 13.0 + Vector3.UP * 2.2, 0.32)


func _processar_anel_x(ant: float, atual: float) -> void:
	if atual < 0.32:
		return
	var centro := origem
	var ataque_t := atual - 0.32
	var raio := minf(ALCANCE_X, ataque_t * VELOCIDADE_X)
	var ataque_ant := maxf(0.0, ant - 0.32)
	var raio_ant := minf(ALCANCE_X, ataque_ant * VELOCIDADE_X)
	for alvo in AlvosDeGolpe.todos(get_tree()):
		if not _alvo_valido(alvo) or _feridos.has(alvo):
			continue
		var p := AlvosDeGolpe.centro(alvo)
		var dist := Vector2(p.x - centro.x, p.z - centro.z).length()
		var altura := absf(p.y - centro.y)
		if altura > 3.0 or minf(absf(dist - raio), absf(dist - raio_ant)) > ESPESSURA_ACERTO:
			continue
		if _parede_entre(centro + Vector3.UP * 0.2, p):
			continue
		var empurrao := Vector3(p.x - centro.x, 0.0, p.z - centro.z).normalized() * 9.0 + Vector3.UP * 6.0
		_ferir(alvo, centro, empurrao, 0.42)


func _alvo_valido(alvo: Node) -> bool:
	var a: Player = controlador.ator
	return is_instance_valid(alvo) and alvo is Node3D and alvo != a \
		and MundoMinePiece.atacavel(a, alvo) and not CombatResolver.e_fogo_amigo(alvo, a)


func _parede_entre(de: Vector3, para: Vector3) -> bool:
	if de.distance_squared_to(para) < 0.0001:
		return false
	var a: Player = controlador.ator
	var q := PhysicsRayQueryParameters3D.create(de, para, 1, [a.get_rid()])
	for _i in 48:
		var hit := a.get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty():
			return false
		var no: Variant = hit.get("collider")
		if no is CharacterBody3D or (no is Node and AlvosDeGolpe.e_alvo(no)):
			var excluidos: Array[RID] = q.exclude
			excluidos.append(hit.rid)
			q.exclude = excluidos
			continue
		return true
	return true


func _ferir(alvo: Node3D, centro: Vector3, empurrao: Vector3, atordoar: float) -> void:
	_feridos[alvo] = true
	CombatResolver.aplicar(alvo, spec.dano, spec.cast_id, spec.teto, centro, empurrao, atordoar, 0.0, false, null, controlador.ator)
	controlador.mostrar_kiro_acerto(AlvosDeGolpe.centro(alvo), empurrao.normalized())


func _alcance_visual_z() -> float:
	var a: Player = controlador.ator
	var query := PhysicsRayQueryParameters3D.create(origem, origem + direcao * 24.0, 1, [a.get_rid()])
	for _i in 48:
		var hit := a.get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			return 24.0
		var no: Variant = hit.get("collider")
		if no is CharacterBody3D or (no is Node and AlvosDeGolpe.e_alvo(no)):
			var excluidos: Array[RID] = query.exclude
			excluidos.append(hit.rid)
			query.exclude = excluidos
			continue
		return clampf(origem.distance_to(hit.position), 0.0, 24.0)
	return 24.0


func _origem_do_golpe(t: String) -> Vector3:
	var a: Player = controlador.ator
	var model := a.get("_char_model") as Node3D
	if model != null:
		var joint := model.find_child("Hand_R" if t == "Z" else "Foot_R", true, false) as Node3D
		if joint != null:
			return joint.global_position
	return a.global_position + Vector3.UP * (0.8 if t == "Z" else 0.0)


func _ponto_do_pisao() -> Vector3:
	var a: Player = controlador.ator
	var pes: Vector3 = controlador.pe()
	var q := PhysicsRayQueryParameters3D.create(pes + Vector3.UP * 0.4, pes - Vector3.UP * 1.5, 1, [a.get_rid()])
	var hit := a.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position if not hit.is_empty() else Vector3.INF


func _mirada() -> Vector3:
	var a: Player = controlador.ator
	var rumo: Vector3 = controlador.olhar() if a._is_authority else (mira_cliente if mira_cliente.length_squared() > 0.001 else RosaDosVentos.frente(a.net_facing))
	return rumo.normalized() if rumo.length_squared() > 0.001 else -a.global_basis.z.normalized()


func _atualizar_fase() -> void:
	var proxima := ""
	if tecla == "Z":
		proxima = "Z_PREP" if tempo < 0.20 else ("Z" if tempo < 0.72 else "Z_RECUP")
	else:
		proxima = "X_PREP" if tempo < 0.32 else ("X" if tempo < 0.68 else "X_RECUP")
	if proxima != _pose_fase:
		_pose_fase = proxima
		controlador.mostrar_kiro_pose(proxima)


func cancelar() -> void:
	if not ativo:
		return
	ativo = false
	if spec != null:
		CombatResolver.encerrar(spec.cast_id)
		spec = null
	if is_instance_valid(controlador):
		controlador.ativo = false
		_pose_fase = ""
		controlador.mostrar_kiro_pose("")
		var a: Player = controlador.ator
		if is_instance_valid(a) and int(a.get_meta(ControladorFrutaMinePiece.META, 0)) == controlador.get_instance_id():
			a.remove_meta(ControladorFrutaMinePiece.META)


func estado(t: String) -> Dictionary:
	var d: Dictionary = DADOS[t]
	var a: Player = controlador.ator
	var n := int(NUMEROS[t])
	return {"nome": d.nome, "tecla": t, "selecionada": ativo and tecla == t, "custo": d.custo,
		"recarga": controlador.recarga_da_tecnica(n), "recarga_total": d.recarga,
		"sem_energia": a.energy + 0.001 < float(d.custo), "bloqueada": a.max_energy + 0.001 < float(d.custo)}


func estados() -> Array:
	return [estado("Z"), estado("X")]


func _exit_tree() -> void:
	cancelar()
