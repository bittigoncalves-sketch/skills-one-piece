extends SceneTree
## Pirata/marinheiro NASCIDOS DO MAPA real (remaster) perto do jogador, atacando. Fotos em SAIDA.
func _q(n: int) -> void:
	for i in n: await physics_frame
func _foto(n: String) -> void:
	await _q(1)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SAIDA") + "/mapa_%s.png" % n)
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "user://test_inimigos_mapa.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_inimigos_mapa.json"))
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await physics_frame
		if get_first_node_in_group("player") != null and i > 200: break
	await _q(120)
	var p: Node3D = get_first_node_in_group("player")
	p.set_meta("damage_immune", true)
	for ponto in [Vector3(3000, 6, -140), Vector3(3002, 6, 6)]:
		p.global_position = ponto
		p.velocity = Vector3.ZERO
		await _q(240)
		var todos: Array = []
		_coletar(current_scene, todos)
		var achados := {}
		for h in todos:
			var id := str(h.modelo_visual_id)
			achados[id] = int(achados.get(id, 0)) + 1
		print("NO_MAPA em ", ponto, " ", achados)
		var alvo: Node3D = null
		for h in todos:
			if str(h.modelo_visual_id).ends_with("_ref") and (alvo == null or h.global_position.distance_to(p.global_position) < alvo.global_position.distance_to(p.global_position)):
				alvo = h
		if alvo == null:
			print("SEM_ALVO"); continue
		print("alvo=", alvo.modelo_visual_id, " em ", alvo.global_position)
		var dir: Vector3 = (p.global_position - alvo.global_position)
		dir.y = 0
		p.global_position = alvo.global_position + dir.normalized() * 4.0 + Vector3.UP * 0.5
		p.look_at(Vector3(alvo.global_position.x, p.global_position.y, alvo.global_position.z), Vector3.UP)
		var tag := str(alvo.modelo_visual_id).trim_prefix("pi_").trim_suffix("_ref")
		# Câmera própria, de lado, no jogo real: o inimigo do mapa golpeia e fotografamos quadro a quadro
		var cam := Camera3D.new()
		current_scene.add_child(cam)
		var lat: Vector3 = alvo.global_basis.x
		var centro: Vector3 = alvo.global_position + Vector3(0, 1.0, 0)
		cam.global_position = centro + lat * 3.2 + Vector3(0, 0.3, 0)
		cam.look_at(centro)
		cam.current = true
		alvo.set("_olhar_para", alvo.global_position - alvo.global_basis.z * 3.0)
		await _q(30)
		alvo.tocar_clipe("punch_right", 1.0)
		for k in 12:
			await _q(2)
			await _foto("%s_4_soco_%02d" % [tag, k])
		cam.queue_free()
	print("FIM")
	quit()
func _coletar(no: Node, saida: Array) -> void:
	if no is PersonagemMinePiece:
		saida.append(no)
	for c in no.get_children():
		_coletar(c, saida)
