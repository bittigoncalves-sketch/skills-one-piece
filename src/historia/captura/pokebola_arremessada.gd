extends Node3D
## A bola em voo (CapturaDeInimigos.arremessar): varre o trecho do quadro contra o mundo e contra os corpos capturáveis.
## Acertou um corpo → `captura.acertou(alvo)` (captura ou mensagem) e some; acertou o cenário ou ficou longe → quica e some.
## AbstractArrow.tick: por tick de 0,05 s, atrito 0,99 e gravidade 0,05 blocos/tick² (= 17,6 m/s² com o bloco de 0,88 m).
const TICK := 0.05
const ATRITO_POR_TICK := 0.99
const GRAVIDADE := 0.05 * 0.88 / (0.05 * 0.05)
const RAIO_MINIMO := 0.7
const VIDA := 5.0

var captura: Node
var dono: Node3D
var velocidade := Vector3.ZERO
## Potência 1,0 do arco: o "crítico" (rastro de faíscas, como a flecha crítica).
var critica := false
## A carta (04/12/2026): voo RETO — sem gravidade e sem atrito; some ao passar de `alcance` metros (um sopro de fumaça).
var reta := false
var alcance := INF
var _percorrido := 0.0
var _restante := VIDA
var _rastro := 0.0
var _visual: Node3D
const GIRO := 22.0                     # rad/s: a carta voa girando deitada, como carta arremessada


func _ready() -> void:
	name = "CartaArremessada"
	_visual = CartaDeCapturaVisual.montar(1.5, 0.35)          # bola cúbica, um pouco maior para ler no voo
	add_child(_visual)


## O primeiro obstáculo de CENÁRIO entre os pontos. Corpo que leva dano (jogador, inimigo, bicho) não conta aqui: quem
## decide o acerto neles é a varredura por alvo logo abaixo.
func _cenario(de: Vector3, para: Vector3) -> Dictionary:
	var consulta := PhysicsRayQueryParameters3D.create(de, para, 1)
	var excluir: Array[RID] = []
	if dono is CollisionObject3D:
		excluir.append((dono as CollisionObject3D).get_rid())
	for _i in 6:
		consulta.exclude = excluir
		var hit := get_world_3d().direct_space_state.intersect_ray(consulta)
		if hit.is_empty() or not (hit.collider is Node and (hit.collider as Node).has_method("take_damage")):
			return hit
		excluir.append((hit.collider as CollisionObject3D).get_rid())
	return {}


func _physics_process(delta: float) -> void:
	_restante -= delta
	if _restante <= 0.0:
		queue_free()
		return
	if not reta:
		velocidade *= pow(ATRITO_POR_TICK, delta / TICK)
		velocidade.y -= GRAVIDADE * delta
	_percorrido += velocidade.length() * delta
	if _percorrido > alcance:
		McVisual.particula(get_tree(), "minecraft:cloud", McVec3.de_godot(global_position), 4, 0.05, 0.05, 0.05, 0.02)
		queue_free()
		return
	var de := global_position
	var para := de + velocidade * delta
	var parede := _cenario(de, para)
	var fim: Vector3 = parede.position if not parede.is_empty() else para
	var melhor: Node3D = null
	var melhor_t := INF
	var candidatos: Array[Node] = []
	for grupo in CapturaDeInimigos.GRUPOS_DE_ALVO:          # 04/12/2026: os moradores da Dawn também (antes só inimigo, bicho e besta do mar)
		candidatos.append_array(get_tree().get_nodes_in_group(grupo))
	for alvo in candidatos:
		if alvo == dono or not CapturaDeInimigos.e_alvo(alvo):
			continue
		var centro := AlvosDeGolpe.centro(alvo as Node3D)
		var altura := float(alvo.call("altura")) if alvo.has_method("altura") else 1.8
		var ponto := Geometry3D.get_closest_point_to_segment(centro, de, fim)
		if centro.distance_to(ponto) <= maxf(RAIO_MINIMO, altura * 0.5):
			var t := de.distance_to(ponto)
			if t < melhor_t:
				melhor_t = t
				melhor = alvo
	if melhor != null:
		global_position = fim
		McVisual.som(get_tree(), "entity.arrow.hit", McVec3.de_godot(fim), 1.0, 1.0)
		if captura != null and is_instance_valid(captura):
			captura.acertou(melhor)
		queue_free()
		return
	global_position = fim
	_visual.rotate_object_local(Vector3(1, 0.4, 0.2).normalized(), delta * GIRO * 0.5)          # o cubo tomba no ar
	if critica:
		_rastro -= delta
		if _rastro <= 0.0:
			_rastro = TICK
			McVisual.particula(get_tree(), "minecraft:crit", McVec3.de_godot(global_position), 2, 0.05, 0.05, 0.05, 0.1)
	if not parede.is_empty():
		queue_free()      # quicou no cenário
