class_name AssentosDasCasas
extends Node
# ============================================================================
#  CADEIRAS E CAMAS DAS CASAS (27/11/2026) — E perto de uma cadeira senta; E perto de uma
#  cama deita. Levantar: E de novo, ou qualquer tecla de movimento / pulo.
#
#  Os marcadores (`Cadeira_<i>`, `Cama_<i>`) vêm do GLB (`tools/blender/casas_vila.py`):
#  posição = topo do assento / do cobertor; a FRENTE do nó (−Z) = para onde a pessoa olha na
#  cadeira, e onde fica a CABECEIRA na cama. `CasasInterativas.registrar_modelo` os entrega aqui.
#
#  Mesmo molde da `Montaria` (mesmos ganchos no Player: `assento.atualizar` antes da
#  locomoção, `assento.levantar(true)` ao morrer/respawn), por já ter provado que dá para
#  tirar o corpo da física sem mexer na locomoção: o controlador zera a colisão do jogador,
#  posiciona o quadril, gira o rig e devolve tudo ao levantar. A pose dos membros mora em
#  `AssentoPoses` (meta `assento_pose` lida pelo `ProceduralAnimator`).
#
#  Rede: `net_assento` (1 sentado, 2 deitado) e `net_assento_yaw` replicam o estado; a cópia
#  remota o desenha em `Player._apresentar_assento_remoto`. Deitar não cura nada (não foi pedido).
# ============================================================================

signal aviso(texto: String)

const ALCANCE := 2.3
const ALTURA_MAX := 1.7
const GRACA := 0.45
## Quadril acima do assento / do cobertor (a junta do quadril fica acima da superfície).
const QUADRIL_CADEIRA := 0.14
const QUADRIL_CAMA := 0.17
## Na cama o quadril fica um pouco para o lado dos pés do centro, para a cabeça cair no travesseiro.
const RECUO_NA_CAMA := 0.1

var jogador_de: Callable
var hud: Node
## Marcadores: {no: Node3D, tipo: "cadeira"|"cama"}.
var marcadores: Array[Dictionary] = []

var jogador: CharacterBody3D
var _marcador: Dictionary = {}
var _tempo := 0.0
var _camada := 0
var _mascara := 0
var _ponto_anterior := Vector3.ZERO
var _modelo_basis := Basis.IDENTITY
var _modelo_pos := Vector3.ZERO


func registrar(no: Node3D, tipo: String) -> void:
	for m in marcadores:
		if m["no"] == no:
			return
	marcadores.append({"no": no, "tipo": tipo})


## Esquece os marcadores de ilhas já descarregadas.
func podar() -> void:
	marcadores.assign(marcadores.filter(func(m: Dictionary) -> bool: return is_instance_valid(m["no"])))


func ativo() -> bool:
	return is_instance_valid(jogador)


func tipo_ativo() -> String:
	return str(_marcador.get("tipo", "")) if ativo() else ""


# ------------------------------------------------------------------------------------ E (HUD)
func _jogador() -> CharacterBody3D:
	return jogador_de.call() if jogador_de.is_valid() else null


## O marcador mais perto ao alcance do jogador ({} se não há).
func candidato() -> Dictionary:
	var j := _jogador()
	if not is_instance_valid(j):
		return {}
	var melhor := {}
	var distancia := ALCANCE
	for m in marcadores:
		var no := _no_vivo(m["no"])
		if not is_instance_valid(no) or not no.is_inside_tree():
			continue
		var d := Vector2(j.global_position.x - no.global_position.x, j.global_position.z - no.global_position.z).length()
		var dy := absf(j.global_position.y - no.global_position.y)
		if d < distancia and dy <= ALTURA_MAX + (0.3 if m["tipo"] == "cama" else 0.0):
			melhor = m
			distancia = d
	return melhor


func dica() -> String:
	if ativo():
		return "E ou mover-se — levantar"
	var c := candidato()
	if c.is_empty():
		return ""
	return "E — sentar" if c["tipo"] == "cadeira" else "E — deitar"


func interagir() -> bool:
	if ativo():
		levantar()
		return true
	var c := candidato()
	if c.is_empty():
		return false
	return usar(c)


# ------------------------------------------------------------------------------------ entrar
func usar(m: Dictionary) -> bool:
	var j := _jogador()
	if ativo() or not is_instance_valid(j) or not j.is_multiplayer_authority():
		return false
	if not j.corpo_livre_para_golpe() or j.esta_atacando() or j._voo.ativo() or j.esquivando():
		aviso.emit("Termine a ação atual para %s" % ("sentar" if m["tipo"] == "cadeira" else "deitar"))
		return false
	var modelo: Node3D = j.get("_char_model")
	if modelo == null or j.get("_proc_anim") == null:
		return false
	jogador = j
	_marcador = m
	_tempo = 0.0
	_ponto_anterior = j.global_position
	_modelo_basis = modelo.basis
	_modelo_pos = modelo.position
	_camada = j.collision_layer
	_mascara = j.collision_mask
	j.collision_layer = 0
	j.collision_mask = 0
	j.velocity = Vector3.ZERO
	j.assento = self
	j.set_meta("assento_pose", "sentado" if m["tipo"] == "cadeira" else "deitado")
	j.tree_exiting.connect(_jogador_saindo, CONNECT_ONE_SHOT)
	_posicionar(0.0)
	aviso.emit("%s  ·  E ou qualquer tecla de movimento para levantar" % ("Sentado" if m["tipo"] == "cadeira" else "Deitado"))
	return true


## Gira o rig, desenha a pose e põe o quadril no ponto certo. Chamado todo quadro.
func _posicionar(delta: float) -> void:
	var j := jogador
	var no := _no_vivo(_marcador["no"])
	if no == null:
		return                          # a casa sumiu (ilha descarregada): quem a limpa é o fluxo de levantar
	var modelo: Node3D = j.get("_char_model")
	var frente := -no.global_basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length() > 0.001 else Vector3.FORWARD
	var deitado: bool = _marcador["tipo"] == "cama"
	j.net_assento = 2 if deitado else 1
	if deitado:
		# De costas: gira 90° em X (cabeça para +Z, rosto para cima) e depois leva a cabeça à cabeceira.
		var yaw := atan2(frente.x, frente.z)
		j.net_assento_yaw = yaw
		var escala := modelo.global_basis.get_scale()
		modelo.global_basis = (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI * 0.5)).scaled(escala)
	else:
		j.net_assento_yaw = atan2(-frente.x, -frente.z)
		modelo.global_basis = Basis(Vector3.UP, atan2(-frente.x, -frente.z)).scaled(modelo.global_basis.get_scale())
	var anim: Node = j.get("_proc_anim")
	anim.update(Vector3.ZERO, true, false, delta, 0.0)
	var quadril: Node3D = anim._n.get("Torso")
	var alvo := no.global_position
	if deitado:
		alvo += -frente * RECUO_NA_CAMA + Vector3.UP * QUADRIL_CAMA
	else:
		alvo += Vector3.UP * QUADRIL_CADEIRA
	if quadril != null:
		j.global_position += alvo - quadril.global_position
	else:
		j.global_position = alvo
	j.velocity = Vector3.ZERO
	HurtboxDeCombate.sincronizar(j)


## Chamado pela etapa de locomoção do Player. true = o corpo é nosso neste quadro.
func atualizar(delta: float) -> bool:
	if not ativo():
		return false
	var j := jogador
	var atordoado: bool = j._fsm != null and j._fsm.state != null and j._fsm.state.name == "Stunned"
	if j.health <= 0.0 or j._arremesso.ativo() or atordoado or j.get_meta("is_frozen", false) \
			or j.get_meta("custom_pose", "") == "knockdown" or not is_instance_valid(_marcador["no"]):
		levantar(true)
		return false
	_tempo += delta
	if _tempo > GRACA and _quer_levantar():
		levantar()
		return false
	_posicionar(delta)
	return true


func _quer_levantar() -> bool:
	if hud != null and hud.has_method("is_menu_open") and hud.is_menu_open():
		return false
	for tecla: Key in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SPACE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		if Input.is_physical_key_pressed(tecla):
			return true
	return false


# ------------------------------------------------------------------------------------ sair
func levantar(forcar := false) -> bool:
	if not ativo():
		return false
	var j := jogador
	var no := _no_vivo(_marcador.get("no"))
	var tipo := str(_marcador.get("tipo", ""))
	var ponto: Variant = _ponto_livre(j, no, tipo) if is_instance_valid(no) else null
	if j.tree_exiting.is_connected(_jogador_saindo):
		j.tree_exiting.disconnect(_jogador_saindo)
	var modelo: Node3D = j.get("_char_model")
	if is_instance_valid(modelo):
		modelo.basis = _modelo_basis
		modelo.position = _modelo_pos
	j.collision_layer = _camada
	j.collision_mask = _mascara
	j.assento = null
	j.net_assento = 0
	j.remove_meta("assento_pose")
	j.velocity = Vector3.ZERO
	if j.is_inside_tree():
		j.global_position = ponto if ponto is Vector3 else _ponto_anterior
	HurtboxDeCombate.sincronizar(j)
	jogador = null
	_marcador = {}
	if not forcar:
		aviso.emit("De pé")
	return true


func _jogador_saindo() -> void:
	jogador = null
	_marcador = {}


## Onde levantar: na cadeira, o próprio lugar em que sentou; se estiver ocupado (ou na cama), o primeiro ponto livre em volta (frente e lados da cadeira; lados e pé da cama); senão onde o jogador estava.
func _ponto_livre(j: CharacterBody3D, no: Node3D, tipo: String) -> Variant:
	if not j.is_inside_tree():
		return null
	var frente := -no.global_basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length() > 0.001 else Vector3.FORWARD
	var lado := Vector3.UP.cross(frente).normalized()
	var base := no.global_position
	base.y = _ponto_anterior.y
	var candidatos: Array[Vector3] = []
	if tipo == "cadeira":
		# 27/11/2026 (pedido do dono): levanta NO MESMO LUGAR em que sentou; só se aí houver colisão sobra o primeiro ponto livre ao redor.
		candidatos.append(base)
		for d: Vector3 in [frente * 0.9, lado * 0.9, -lado * 0.9, frente * 1.4, -frente * 0.9]:
			candidatos.append(base + d)
	else:
		for d: Vector3 in [lado * 1.15, -lado * 1.15, -frente * 1.5, lado * 1.6, -lado * 1.6]:
			candidatos.append(base + d)
	candidatos.append(_ponto_anterior)
	# Mesma cápsula do jogador (raio 0,5): com a de 0,38 o ponto "livre" ainda esbarrava na mesa e o corpo era empurrado depois.
	var forma: Shape3D = CapsuleShape3D.new()
	(forma as CapsuleShape3D).radius = 0.5
	(forma as CapsuleShape3D).height = 1.6
	var centro := Vector3.UP * 0.95
	var colisor: CollisionShape3D = j.get("_colisor")
	if is_instance_valid(colisor) and colisor.shape != null:
		forma = colisor.shape
		centro = colisor.global_position - j.global_position
	var espaco := j.get_world_3d().direct_space_state
	for p in candidatos:
		var consulta := PhysicsShapeQueryParameters3D.new()
		consulta.shape = forma
		consulta.transform.origin = p + centro + Vector3.UP * 0.08      # folga: a cápsula pousada no chão encostaria nele e tudo pareceria ocupado
		consulta.exclude = [j.get_rid()]
		consulta.collision_mask = 1
		if espaco.intersect_shape(consulta, 1).is_empty():
			return p
	return null

## Nó guardado numa lista que pode ter sido liberado (ilha descarregada): `as Node3D` num objeto liberado dá erro e ABORTA a função
## (antes de 03/12/2026 isso travava portas/assentos/objetos depois de sair da Ilha Inicial). Confere a validade ANTES do cast.
static func _no_vivo(v: Variant) -> Node3D:
	return v as Node3D if is_instance_valid(v) else null
