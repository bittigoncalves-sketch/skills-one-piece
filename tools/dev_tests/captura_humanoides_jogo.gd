extends SceneTree
## Pirata e marinheiro do remaster DENTRO do jogo (Modo História, câmera do jogador): parados, andando e socando.
func _q(n: int) -> void:
	for i in n: await physics_frame
func _foto(n: String) -> void:
	await _q(2)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SAIDA") + "/hum_%s.png" % n)
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_hum_jogo.json")
	root.get_node("GameFlow").start_story()
	await _q(160)
	var p: Node3D = get_first_node_in_group("player")
	p.set_meta("damage_immune", true)
	var frente: Vector3 = -p.global_basis.z
	var lado: Vector3 = p.global_basis.x
	var lista: Array[Node3D] = []
	var i := 0
	for par in [["pirate", 0], ["pirate", 1], ["marine", 0], ["marine", 1]]:
		var h := PersonagemMinePiece.new()
		h.set_meta("semente_da_variante", par[1])
		h.montar(DadosEastBlue.ficha(par[0]).duplicate(true), str(DadosEastBlue.ficha(par[0]).get("modelo", "")))
		h.position = p.global_position + frente * 5.0 + lado * (-3.6 + i * 2.4)
		current_scene.add_child(h)
		h.look_at(p.global_position, Vector3.UP)
		lista.append(h)
		print(par, " -> ", h.modelo_visual_id)
		i += 1
	await _q(60)
	await _foto("1_parados")
	for h in lista:
		h.tocar_clipe("punch_right", 1.0)
	await _q(8)
	await _foto("2_socando")
	print("FIM")
	quit()
