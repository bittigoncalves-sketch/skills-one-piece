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
	# Captura da MIXAGEM FINAL (bus Master): prova que há sinal saindo do motor, mesmo sem placa de som.
	var captura := AudioEffectCapture.new()
	captura.buffer_length = 1.0
	AudioServer.add_bus_effect(0, captura)
	await quadros(30)
	captura.clear_buffer()
	await quadros(10)
	var silencio := 0.0
	var n0 := captura.get_frames_available()
	for f in captura.get_buffer(n0):
		silencio = maxf(silencio, maxf(absf(f.x), absf(f.y)))
	print("AUDIO_BASE_SILENCIO pico=", silencio, " frames=", n0)
	for t: String in ["Z", "V"]:
		g.iniciar(t)
		await quadros(65)
		captura.clear_buffer()
		g.soltar(t)
		var pico := 0.0
		var energia := 0.0
		var total := 0
		for i in 90:
			await physics_frame
			await process_frame
			var n := captura.get_frames_available()
			for f in captura.get_buffer(n):
				var v := maxf(absf(f.x), absf(f.y))
				pico = maxf(pico, v)
				energia += v * v
				total += 1
		print("AUDIO_MIXAGEM ", t, " pico=", pico, " rms=", sqrt(energia / maxf(total, 1)), " frames=", total)
		await quadros(250)
	quit(0)
