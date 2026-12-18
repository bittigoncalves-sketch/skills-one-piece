extends SceneTree
## Visita cada grupo de piratas do mapa real e conta os corpos (todos devem ser pi_pirate_*_ref).
func _q(n: int) -> void:
	for i in n: await physics_frame
func _coletar(no: Node, saida: Array) -> void:
	if no is PersonagemMinePiece: saida.append(no)
	for c in no.get_children(): _coletar(c, saida)
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "user://test_censo.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_censo.json"))
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await physics_frame
		if get_first_node_in_group("player") != null and i > 200: break
	await _q(60)
	var p: Node3D = get_first_node_in_group("player")
	p.set_meta("damage_immune", true)
	var total := {}
	for g in OS.get_environment("GRUPOS").split(";"):
		var c := g.split(",")
		p.global_position = Vector3(float(c[0]), float(c[1]), float(c[2]))
		p.velocity = Vector3.ZERO
		await _q(200)
		var todos: Array = []
		_coletar(current_scene, todos)
		for h in todos:
			var id := str(h.modelo_visual_id)
			if id.begins_with("pi_pirate") or id.begins_with("pi_marine"):
				total[id] = int(total.get(id, 0)) + 0
		var cont := {}
		for h in todos:
			var id := str(h.modelo_visual_id)
			if id.begins_with("pi_pirate") or id.begins_with("pi_marine"): cont[id] = int(cont.get(id, 0)) + 1
		print("CENSO em ", g, " ", cont)
	print("FIM")
	quit()
