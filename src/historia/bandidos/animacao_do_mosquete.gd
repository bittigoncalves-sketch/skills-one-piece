class_name AnimacaoDoMosquete
extends RefCounted
# ============================================================================
#  CLIPES DO MOSQUETE (26/11/2026) — criados no jogo sobre o esqueleto do modelo (mesmos ossos das animações do mod), numa biblioteca própria
#  `mosquete`: `mosquete/mirar` (pose sustentada, laço) e `mosquete/recarregar` (DURAÇÃO_DA_RECARGA s: coronha ao chão, pólvora da bolsa,
#  três socadas da vareta, volta à mira). Ângulos em graus (Euler X = erguer o braço para a frente; o osso `itemMainHand` gira ao contrário
#  para o cano acompanhar). Arma na mão direita (`itemMainHand`); a esquerda a apoia e faz o serviço de recarga.
# ============================================================================
const BIBLIOTECA := "mosquete"
const MIRAR := "mosquete/mirar"
const RECARREGAR := "mosquete/recarregar"
const DURACAO_DA_RECARGA := 2.4

# pose = {osso: Vector3(x, y, z) graus}
const POSE_MIRA := {"right_arm": Vector3(75, 10, 0), "left_arm": Vector3(80, -35, 0), "itemMainHand": Vector3(-75, 10, 0), "torso": Vector3(0, 0, 0)}
const POSE_BAIXA := {"right_arm": Vector3(20, 0, 0), "left_arm": Vector3(15, 30, 0), "itemMainHand": Vector3(70, 0, 0), "torso": Vector3(8, 0, 0)}


static func _pose(base: Dictionary, troca: Dictionary) -> Dictionary:
	var p := base.duplicate()
	p.merge(troca, true)
	return p


## (tempo, pose) da recarga. A mão esquerda: bolsa → boca do cano → três socadas → sacar a vareta → mira.
static func quadros_da_recarga() -> Array:
	var cano_alto := Vector3(130, -15, 0)
	var cano_baixo := Vector3(100, -15, 0)
	return [
		[0.00, POSE_MIRA],
		[0.30, POSE_BAIXA],
		[0.60, _pose(POSE_BAIXA, {"left_arm": cano_alto})],
		[0.80, _pose(POSE_BAIXA, {"left_arm": cano_baixo})],
		[1.05, _pose(POSE_BAIXA, {"left_arm": cano_alto})],
		[1.30, _pose(POSE_BAIXA, {"left_arm": cano_baixo})],
		[1.55, _pose(POSE_BAIXA, {"left_arm": cano_alto})],
		[1.80, _pose(POSE_BAIXA, {"left_arm": cano_baixo})],
		[2.05, _pose(POSE_BAIXA, {"left_arm": cano_alto})],
		[DURACAO_DA_RECARGA, POSE_MIRA],
	]


## Posição de cada osso no clipe de repouso do modelo (um clipe só de rotação ZERA a posição dos ossos que ele cita: o corpo afundava 0,5 m).
static func _posicoes_de_repouso(anim: AnimationPlayer, raiz: Node, ossos: Dictionary) -> Dictionary:
	var saida := {}
	for nome in anim.get_animation_list():
		if not str(nome).begins_with("idle"):
			continue
		var a := anim.get_animation(nome)
		for i in a.get_track_count():
			if a.track_get_type(i) != Animation.TYPE_POSITION_3D or a.track_get_key_count(i) == 0:
				continue
			for osso: String in ossos:
				if ossos[osso] != null and a.track_get_path(i) == NodePath(str(raiz.get_path_to(ossos[osso]))):
					saida[osso] = a.track_get_key_value(i, 0)
		break
	for osso: String in ossos:
		if not saida.has(osso) and ossos[osso] != null:
			saida[osso] = (ossos[osso] as Node3D).position
	return saida


static func _clipe(quadros: Array, duracao: float, laco: bool, raiz: Node, ossos: Dictionary, repouso: Dictionary) -> Animation:
	var a := Animation.new()
	a.length = duracao
	a.loop_mode = Animation.LOOP_LINEAR if laco else Animation.LOOP_NONE
	for nome: String in POSE_MIRA:
		var osso: Node = ossos.get(nome)
		if osso == null:
			continue
		var ip := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(ip, NodePath(str(raiz.get_path_to(osso))))
		a.position_track_insert_key(ip, 0.0, repouso[nome])
		var i := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(i, NodePath(str(raiz.get_path_to(osso))))
		for q in quadros:
			var e: Vector3 = (q[1] as Dictionary)[nome]
			a.rotation_track_insert_key(i, float(q[0]), Quaternion.from_euler(e * (PI / 180.0)))
	return a


## Instala os dois clipes no `AnimationPlayer` do modelo. Devolve false se o esqueleto não tem os ossos.
static func instalar(anim: AnimationPlayer) -> bool:
	if anim == null:
		return false
	if anim.has_animation_library(BIBLIOTECA):
		return true
	var raiz := anim.get_node_or_null(anim.root_node)
	if raiz == null:
		return false
	var ossos := {}
	for nome: String in POSE_MIRA:
		ossos[nome] = raiz.find_child(nome, true, false)
	if ossos["right_arm"] == null or ossos["left_arm"] == null:
		return false
	var repouso := _posicoes_de_repouso(anim, raiz, ossos)
	var lib := AnimationLibrary.new()
	lib.add_animation("mirar", _clipe([[0.0, POSE_MIRA], [0.4, POSE_MIRA]], 0.4, true, raiz, ossos, repouso))
	lib.add_animation("recarregar", _clipe(quadros_da_recarga(), DURACAO_DA_RECARGA, false, raiz, ossos, repouso))
	anim.add_animation_library(BIBLIOTECA, lib)
	return true
