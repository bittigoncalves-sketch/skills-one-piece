extends SceneTree
## O servidor observa o kanabo do convidado e a execução da técnica Z.
func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://seiryu_host.json")
	root.get_node("GameFlow").create_room_historia()
	var jogador = null
	var arma_viu := false
	var golpe_viu := false
	var pegada_viu := false
	for i in 2100:
		await physics_frame
		if current_scene == null:
			continue
		var jogadores := current_scene.get_node_or_null("Players")
		if jogadores == null:
			continue
		for p in jogadores.get_children():
			if p.name != &"1":
				jogador = p
		if not is_instance_valid(jogador):
			continue
		var c = jogador.get_node_or_null("FrutaMinePiece")
		if c != null and c.get("akuma") != null:
			var a = c.akuma.kanabo_seiryu
			if is_instance_valid(a) and a.disponivel() and a.arma.get_parent() == jogador._rig.item_handle:
				arma_viu = true
			var golpe = c.akuma._golpe_vivo("Z")
			if golpe != null:
				golpe_viu = true
				if is_instance_valid(a) and a.disponivel() and is_instance_valid(jogador._rig.item_handle_l):
					var frente: Vector3 = -a.arma.global_basis.z.normalized()
					var erro: float = jogador._rig.item_handle_l.global_position.distance_to(a.arma.global_position + frente * 0.08)
					var rumo := Vector3(golpe.dir.x, 0, golpe.dir.z).normalized()
					pegada_viu = pegada_viu or (erro < 0.04 and frente.dot(rumo) > 0.98)
		if arma_viu and golpe_viu and pegada_viu:
			break
	print("SEIRYU_REDE_HOST arma=", arma_viu, " golpe=", golpe_viu, " pegada=", pegada_viu)
	for i in 300:
		await physics_frame
	quit(0 if arma_viu and golpe_viu and pegada_viu else 1)
