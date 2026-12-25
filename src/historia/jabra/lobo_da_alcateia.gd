extends CharacterBody3D
## Um lobo da alcateia: persegue o inimigo mais perto do dono, morde e some no fim do tempo. Não tem vida (é invocação
## curta) e ninguém colide com ele (camada 0). O dano sai pelo funil do jogo, com o DONO como autor: XP e revide vão para ele.
const DANO := 5.0
const ENTRE_MORDIDAS := 1.4
const CONTATO_DA_MORDIDA := 0.3      # s dentro do clipe `Bite` (quadro 9)
const ALCANCE := 1.5                 # m na horizontal
const RAIO_DE_CACA := 18.0           # só caça quem está perto do DONO
const CORRIDA := 9.0
const PASSO := 3.0
const LONGE_DEMAIS := 30.0

var dono: Player
var modelo := ""
var lado := 1.0
var vida := 20.0
var parceiros: Array[Node3D] = []
var alvo: Node3D
var mordidas := 0                    # quantas acertaram (o teste lê)
var _anim: AnimationPlayer
var _surgindo := 0.55
var _sumindo := -1.0
var _recarga_da_mordida := 0.0
var _contato := -1.0
var _procura := 0.0


func _ready() -> void:
	add_to_group("lobos_da_alcateia")
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = 0.5
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.35
	capsula.height = 1.0
	forma.shape = capsula
	forma.position.y = 0.5
	add_child(forma)
	var visual := (load(modelo) as PackedScene).instantiate() as Node3D
	visual.rotation.y = PI                          # o GLB olha para +Z; o lobo anda para −Z
	add_child(visual)
	_anim = visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for nome: String in ["Idle", "Walk", "Run"]:
		_anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_anim.play("Spawn")
	VidaDoNpc.instalar(self, visual)


func no_chao(ponto: Vector3) -> Vector3:
	var raio := PhysicsRayQueryParameters3D.create(ponto + Vector3.UP * 2.0, ponto + Vector3.DOWN * 8.0, 1)
	raio.exclude = [dono.get_rid()]
	var hit := dono.get_world_3d().direct_space_state.intersect_ray(raio)
	return hit["position"] if not hit.is_empty() else ponto


func olhar_para(rumo: Vector3) -> void:
	var plano := Vector3(rumo.x, 0, rumo.z)
	if plano.length_squared() > 0.0001:
		global_basis = Basis.looking_at(plano.normalized())


func _physics_process(delta: float) -> void:
	if not is_instance_valid(dono) or not dono.is_inside_tree():
		queue_free()
		return
	if _sumindo >= 0.0:
		_sumindo -= delta
		if _sumindo < 0.0:
			queue_free()
		return
	vida -= delta
	if vida <= 0.0:
		_sumindo = 0.4
		_anim.play("Vanish")
		return
	_recarga_da_mordida -= delta
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	if _surgindo > 0.0:
		_surgindo -= delta
		_andar(Vector3.ZERO, 0.0)
		return
	if _contato >= 0.0:                             # mordida em curso
		_contato -= delta
		if _contato < 0.0:
			_morder()
	_procura -= delta
	if _procura <= 0.0 or (alvo != null and not (is_instance_valid(alvo) and pode_morder(alvo))):
		_procura = 0.4
		alvo = escolher_alvo()
	var destino := _pes_do_dono() + dono.global_basis.x * 1.6 * lado
	var velocidade := 0.0
	if is_instance_valid(alvo):
		destino = alvo.global_position
		velocidade = 0.0 if _no_alcance(alvo) else CORRIDA
	else:
		var falta := Vector2(destino.x - global_position.x, destino.z - global_position.z).length()
		velocidade = CORRIDA if falta > 5.0 else (PASSO if falta > 1.0 else 0.0)
	if global_position.distance_to(_pes_do_dono()) > LONGE_DEMAIS:
		global_position = no_chao(_pes_do_dono() + dono.global_basis.x * 1.6 * lado)
		velocity = Vector3.ZERO
		return
	var rumo := destino - global_position
	rumo.y = 0.0
	if velocidade > 0.0 or is_instance_valid(alvo):
		olhar_para(rumo)
	_andar(rumo.normalized(), velocidade)
	if is_instance_valid(alvo) and _no_alcance(alvo) and _recarga_da_mordida <= 0.0:
		_recarga_da_mordida = ENTRE_MORDIDAS
		_contato = CONTATO_DA_MORDIDA
		_anim.play("Bite", 0.08)
	elif not (_anim.current_animation == "Bite" and _anim.is_playing()):
		var clipe := "Run" if velocidade >= CORRIDA else ("Walk" if velocidade > 0.0 else "Idle")
		if _anim.assigned_animation != clipe or not _anim.is_playing():
			_anim.play(clipe, 0.12)


func _andar(rumo: Vector3, velocidade: float) -> void:
	velocity.x = rumo.x * velocidade
	velocity.z = rumo.z * velocidade
	move_and_slide()
	if velocidade > 0.0 and is_on_floor() and is_on_wall():
		velocity.y = 7.5                            # sobe o degrau


func _pes_do_dono() -> Vector3:
	return (dono.get("_char_model") as Node3D).global_position


func _no_alcance(n: Node3D) -> bool:
	var plano := Vector2(n.global_position.x - global_position.x, n.global_position.z - global_position.z).length()
	if plano <= ALCANCE and absf(n.global_position.y - global_position.y) < 2.5:
		return true
	return AlvosDeGolpe.distancia_ao_corpo(n, global_position + Vector3.UP * 0.6 - global_basis.z * 0.7) <= 0.9


## Inimigo vivo que não é do jogador. Marinheiro é poupado quando o jogador é da Marinha.
static func pode_morder(n: Node) -> bool:
	if not (n is Node3D) or not n.is_inside_tree() or not n.is_in_group("enemy") or not n.has_method("take_damage"):
		return false
	if n.has_meta("membro_tripulacao") or n.is_in_group("pets_historia") or n.is_in_group("invocados_do_jogador"):
		return false
	if n is PersonagemMinePiece and Reputacao.lado_do_jogador == Reputacao.MARINHA \
			and str((n as PersonagemMinePiece).ficha.get("faccao", "")) == "marinha":
		return false
	if n.has_method("vivo"):
		return bool(n.call("vivo"))
	return not ("health" in n) or float(n.get("health")) > 0.0


## REGRA DE ALVO (ajustável): o inimigo mais perto DESTE lobo, entre os que estão perto do dono; um alvo já pego
## pelo outro lobo "vale 6 m a mais", então a dupla se divide quando há mais de um inimigo e se junta quando só há um.
func escolher_alvo() -> Node3D:
	var melhor: Node3D = null
	var menor := INF
	var centro := _pes_do_dono()
	for n in get_tree().get_nodes_in_group("enemy"):
		if not pode_morder(n):
			continue
		var candidato := n as Node3D
		if candidato.global_position.distance_to(centro) > RAIO_DE_CACA:
			continue
		var nota := global_position.distance_to(candidato.global_position)
		for outro in parceiros:
			if outro != self and is_instance_valid(outro) and outro.alvo == candidato:
				nota += 6.0
		if nota < menor:
			menor = nota
			melhor = candidato
	return melhor


func _morder() -> void:
	if not is_instance_valid(alvo) or not pode_morder(alvo) or not _no_alcance(alvo):
		return
	var rumo := alvo.global_position - global_position
	rumo.y = 0.0
	var dado := CombatResolver.aplicar(alvo, DANO, 0, 0.0, global_position, rumo.normalized() * 3.0 + Vector3.UP * 0.5,
		0.2, 0.0, false, null, dono)
	if dado > 0.0:
		mordidas += 1
