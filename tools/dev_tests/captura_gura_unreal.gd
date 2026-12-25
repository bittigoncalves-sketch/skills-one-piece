extends SceneTree
## Captura os quatro golpes no cenário de teste da história (requer renderização gráfica).
var jogador

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame

func foto(nome: String, de: Vector3, para: Vector3) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 640)
	vp.world_3d = jogador.get_world_3d()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 58.0
	vp.add_child(cam)
	cam.global_position = de
	cam.look_at(para)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/gura_unreal_" + nome + ".png")
	print("CAPTURA /tmp/gura_unreal_" + nome + ".png")
	vp.queue_free()

func foto_jogador(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/gura_unreal_" + nome + "_camera.png")
	print("CAPTURA /tmp/gura_unreal_" + nome + "_camera.png")

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("É necessário um display gráfico")
		quit(1)
		return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://gura_captura_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = 3500.0)
	var prog = current_scene.get("progressao")
	prog.fruta = "gura_gura"
	prog.fruta_ativa = true
	prog.skills["fruta"] = 1
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "gura_gura")
	await quadros(20)
	var g = jogador.get_node("FrutaMinePiece").gura
	var p: Vector3 = jogador.global_position
	var frente: Vector3 = g.direcao()
	var lado := frente.cross(Vector3.UP).normalized()
	for t: String in ["Z", "X", "C", "V"]:
		jogador.global_position = p
		jogador.velocity = Vector3.ZERO
		g.iniciar(t)
		await quadros(65)
		g.soltar(t)
		await quadros(40 if t == "V" else (16 if t != "X" else 10))
		await foto_jogador(t)
		var centro: Vector3 = p + Vector3.UP + frente * (3.8 if t == "C" else 2.5)
		if t == "V":
			await foto(t, p + Vector3.UP * 13.0 + lado * 7.0 - frente * 7.0, p)
		else:
			await foto(t, p + Vector3.UP * 3.0 + lado * 9.0 + frente * 1.5, centro)
		await quadros(50)
	quit(0)
