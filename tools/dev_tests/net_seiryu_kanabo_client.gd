extends SceneTree
## O convidado nasce com Seiryu, confere o socket e envia a técnica Z.
func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://seiryu_client.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", "uo_uo_seiryu")
	if not root.get_node("GameFlow").join_room("127.0.0.1"):
		print("SEIRYU_REDE_CLIENT falha_join")
		quit(1)
		return
	var eu = null
	var c = null
	for i in 1800:
		await physics_frame
		if current_scene == null or not current_scene.has_method("jogador_local"):
			continue
		eu = current_scene.jogador_local()
		if not is_instance_valid(eu):
			continue
		c = eu.get_node_or_null("FrutaMinePiece")
		if c != null and c.get("akuma") != null and is_instance_valid(c.akuma.kanabo_seiryu) and c.akuma.kanabo_seiryu.disponivel():
			break
	var ok: bool = c != null and c.get("akuma") != null and is_instance_valid(c.akuma.kanabo_seiryu) and c.akuma.kanabo_seiryu.disponivel()
	if ok:
		for i in 180:
			await physics_frame
		c._pedir("tecla_z", true)
		for i in 3:
			await physics_frame
		c._pedir("tecla_z", false)
		for i in 180:
			await physics_frame
	print("SEIRYU_REDE_CLIENT arma=", ok)
	quit(0 if ok else 1)
