class_name MiraESoru
extends Node
# ============================================================================
#  MIRA (Tab) e SORU (R) — vendidos pelo Barba Negra (19/12/2026, pedido do dono).
#  MIRA: trava no inimigo mais próximo e PUXA a câmera para ele (o mouse continua valendo); sai no Tab, na morte do alvo ou longe demais.
#        Como todo golpe e o corpo a corpo miram pela câmera, eles passam a acertar sem mudar em nada.
#  SORU: sem mira, teleporta para onde a cruz aponta; com mira, para as costas do alvo (do lado oposto ao jogador) e o paralisa 0,5 s.
#  Vale para o jogador desta máquina. Convidado de co-op fica de fora (a posição dele é do servidor) — gatilho: quando o co-op vender habilidades.
# ============================================================================

const NOME := "MiraESoru"
const ALCANCE_DA_MIRA := 40.0
const SOLTA_ALEM_DE := 60.0
const PUXAO := 9.0                # por segundo: quanto a câmera fecha no alvo
const ALCANCE_DO_SORU := 25.0
const ATRAS := 1.4
const PARALISA := 0.5
const CUSTO_DO_SORU := ProgressaoDoPersonagem.CUSTO_DO_SORU
const RECARGA_DO_SORU := 2.0

var jogador: CharacterBody3D
var alvo: Node3D
var _marca: Label3D
var _pronto_em_ms := 0


static func de(j: Node) -> MiraESoru:
	var n := j.get_node_or_null(NOME) as MiraESoru
	if n == null:
		n = MiraESoru.new()
		n.name = NOME
		n.jogador = j
		j.add_child(n)
	return n


## Liga no inimigo mais próximo; ligada, desliga. Devolve o que dizer ao jogador ("" = nada).
func alternar() -> String:
	if alvo != null:
		soltar()
		return "Mira desligada"
	var melhor: Node3D
	var menor := ALCANCE_DA_MIRA
	for a in AkumaAcerto.alvos(get_tree(), jogador):
		var d := a.global_position.distance_to(jogador.global_position)
		if d < menor and _vivo(a):
			menor = d
			melhor = a
	if melhor == null:
		return "Nenhum inimigo por perto"
	alvo = melhor
	_marca = Label3D.new()
	_marca.text = "◇"
	_marca.font_size = 96
	_marca.outline_size = 14
	_marca.modulate = Color(1.0, 0.25, 0.2)
	_marca.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marca.no_depth_test = true
	_marca.fixed_size = true
	_marca.pixel_size = 0.0007
	add_child(_marca)
	_marca.top_level = true
	_marca.global_position = AlvosDeGolpe.centro(alvo)
	return "Mira ligada"


func soltar() -> void:
	alvo = null
	if is_instance_valid(_marca):
		_marca.queue_free()
	_marca = null


static func _vivo(a: Node3D) -> bool:
	if not is_instance_valid(a) or not a.is_inside_tree() or not a.visible or a.is_queued_for_deletion():
		return false
	if a.get("morrendo") == true or a.get("morto") == true:
		return false
	var vida: Variant = a.get("health")
	return vida == null or float(vida) > 0.0


func _physics_process(dt: float) -> void:
	if alvo == null:
		return
	if not is_instance_valid(alvo) or not _vivo(alvo) or alvo.global_position.distance_to(jogador.global_position) > SOLTA_ALEM_DE \
			or jogador.get("morrendo") == true:
		soltar()
		return
	_marca.global_position = AlvosDeGolpe.centro(alvo)
	_virar_camera(1.0 - exp(-PUXAO * dt))


## Aproxima a cruz da tela do alvo (a câmera é sobre o ombro: o ângulo sai DELA, não do jogador). `quanto` 1 = de uma vez.
func _virar_camera(quanto: float) -> void:
	var cam: Camera3D = jogador.get("_cam")
	if cam == null or not is_instance_valid(alvo):
		return
	var d := AlvosDeGolpe.centro(alvo) - cam.global_position
	var plano := Vector2(d.x, d.z).length()
	if plano < 0.5:
		return
	var yaw: float = jogador.get("_yaw")
	var pitch: float = jogador.get("_pitch")
	var lim: Vector2 = jogador.call("limites_de_pitch")
	jogador.set("_yaw", lerp_angle(yaw, atan2(-d.x, -d.z), quanto))
	jogador.set("_pitch", clampf(lerpf(pitch, atan2(d.y, plano), quanto), lim.x, lim.y))
	jogador.call("_update_pivot")


## Segundos até o Soru poder ser usado de novo (0 = pronto).
func recarga_restante() -> float:
	return maxf(0.0, (_pronto_em_ms - Time.get_ticks_msec()) / 1000.0)


## R. Devolve o que dizer ao jogador ("" = deu certo ou nada a dizer).
func soru() -> String:
	if Time.get_ticks_msec() < _pronto_em_ms or jogador.get("morrendo") == true:      # a recarga o ícone mostra
		return ""
	if not jogador.corpo_livre_para_golpe():
		return "Soru indisponível agora (atordoado, escalando ou pilotando)"
	if jogador.energy + 0.001 < CUSTO_DO_SORU:
		return "Sem energia para o Soru"
	var com_alvo := alvo != null and is_instance_valid(alvo) and _vivo(alvo)
	var destino := _atras_do_alvo() if com_alvo else _onde_aponta()
	if destino.distance_to(jogador.global_position) < 1.0:
		return "Sem espaço para o Soru nessa direção"
	_pronto_em_ms = Time.get_ticks_msec() + int(RECARGA_DO_SORU * 1000.0)
	jogador.gastar_energia(CUSTO_DO_SORU)
	var de := jogador.global_position
	var corpo := SoruEfeito.copiar_corpo(jogador)      # antes de mover
	jogador.global_position = destino
	jogador.velocity = Vector3.ZERO
	SoruEfeito.tocar(jogador, corpo, de, destino)
	if com_alvo:
		if not AkumaGolpe.imune_a_prisao(alvo):
			PresoNoCombo.prender(alvo, PARALISA)
		_virar_camera(1.0)
	return ""


func _atras_do_alvo() -> Vector3:
	var fora := alvo.global_position - jogador.global_position
	fora.y = 0.0
	fora = fora.normalized() if fora.length_squared() > 0.01 else -jogador.global_basis.z
	var centro := AlvosDeGolpe.centro(alvo)
	var onde := centro + fora * ATRAS
	var parede := _raio(centro, onde)
	if not parede.is_empty():
		onde = (parede.position as Vector3) - fora * 0.45
	return _pousar(onde, centro)


func _onde_aponta() -> Vector3:
	var cam: Camera3D = jogador.get("_cam")
	var frente := -cam.global_basis.z
	var olhos := jogador.global_position + Vector3.UP * 0.7
	var de := cam.global_position + frente * maxf(0.0, (olhos - cam.global_position).dot(frente))
	var ate := de + frente * ALCANCE_DO_SORU
	var hit := _raio(de, ate)
	var onde := ate
	if not hit.is_empty():
		onde = (hit.position as Vector3) + (hit.normal as Vector3) * 0.55
		if (hit.normal as Vector3).y > 0.7:            # chão: os pés nele
			onde = (hit.position as Vector3) + Vector3.UP * (_meia_altura() + 0.05)
	# não atravessa nada no caminho do próprio corpo
	var no_caminho := _raio(olhos, onde)
	if not no_caminho.is_empty() and (no_caminho.normal as Vector3).y < 0.7:
		onde = (no_caminho.position as Vector3) + (no_caminho.normal as Vector3) * 0.55
	onde = _sem_entalar(onde)
	return onde if onde.distance_to(jogador.global_position) >= 1.0 else _por_cima(frente)


## Degrau, cerca ou parede baixa logo à frente: o Soru salta por cima em vez de recusar (19/12/2026: parecia travado mesmo recarregado).
## Só o que não dá para passar nem 4 m acima continua barrando.
func _por_cima(frente: Vector3) -> Vector3:
	var casa := jogador.global_position
	var rumo := Vector3(frente.x, 0.0, frente.z)
	rumo = rumo.normalized() if rumo.length_squared() > 0.001 else -jogador.global_basis.z
	for sobe: float in [1.5, 2.8, 4.0]:
		var alto := casa + Vector3.UP * sobe
		if not _raio(casa, alto).is_empty():      # teto baixo
			break
		var fim := alto + rumo * ALCANCE_DO_SORU
		var hit := _raio(alto, fim)
		if not hit.is_empty():
			fim = (hit.position as Vector3) - rumo * 0.6
		if casa.distance_to(Vector3(fim.x, casa.y, fim.z)) < 2.0:
			continue
		var onde := _pousar(fim, alto)
		if onde.distance_to(casa) >= 1.0:
			return onde
	return casa


## Põe os pés no chão abaixo do ponto (se houver um por perto).
func _pousar(onde: Vector3, referencia: Vector3) -> Vector3:
	var chao := _raio(Vector3(onde.x, referencia.y + 1.0, onde.z), Vector3(onde.x, referencia.y - 12.0, onde.z))
	if not chao.is_empty():
		onde.y = (chao.position as Vector3).y + _meia_altura() + 0.05
	return _sem_entalar(onde)


## Se o corpo não cabe no destino (parede, tronco, degrau), recua pelo caminho até o primeiro lugar onde cabe, em vez de desistir
## (19/12/2026: 6 de 200 tentativas no mapa real não saíam do lugar, caladas).
func _sem_entalar(onde: Vector3) -> Vector3:
	var casa := jogador.global_position
	for recuo in 12:
		var ponto := onde.lerp(casa, recuo / 12.0)
		for sobe in [0.0, 0.4, 0.9, 1.5]:
			var t := Transform3D(jogador.global_basis, ponto + Vector3.UP * sobe)
			if not jogador.test_move(t, Vector3.UP * 0.01, null, 0.001, true):
				return t.origin
	return casa


func _meia_altura() -> float:
	var chao := _raio(jogador.global_position, jogador.global_position + Vector3.DOWN * 2.0)
	return jogador.global_position.y - (chao.position as Vector3).y if jogador.is_on_floor() and not chao.is_empty() else 0.9


func _raio(de: Vector3, ate: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(de, ate, 1)
	var fora: Array[RID] = [jogador.get_rid()]
	for a in AkumaAcerto.alvos(get_tree(), jogador):
		if a is CollisionObject3D:
			fora.append((a as CollisionObject3D).get_rid())
	q.exclude = fora
	return jogador.get_world_3d().direct_space_state.intersect_ray(q)

