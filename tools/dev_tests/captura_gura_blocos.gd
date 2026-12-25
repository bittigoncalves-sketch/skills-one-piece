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

func contar_audio() -> Dictionary:
	var tocando := 0
	var vidro := 0
	for n in current_scene.get_children():
		if n is AudioStreamPlayer3D and n.playing:
			tocando += 1
			if n.stream != null and n.stream.resource_path.ends_with("gura_vidro.wav"):
				vidro += 1
	return {"tocando": tocando, "vidro": vidro}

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
	# Grade voxel de verdade sob o jogador, com tipos diferentes para ver a cor dos detritos.
	var grade = load("res://src/voxel/grade_voxel.gd").new()
	current_scene.add_child(grade)
	var c0: Vector3i = grade.celula_em(p)
	c0.y -= 1
	for x in range(-19, 20):
		for z in range(-19, 20):
			var tipo: int = grade.TERRA if (x + z) % 3 == 0 else (grade.AREIA if (x + z) % 3 == 1 else grade.PEDRA)
			grade.definir(c0 + Vector3i(x, 0, z), tipo)
	await quadros(30)
	var antes := 0
	for x in range(-19, 20):
		for z in range(-19, 20):
			if grade.obter(c0 + Vector3i(x, 0, z)) == grade.AR: antes += 1
	# Tremor medido: maior deslocamento da câmera do jogador (metros) enquanto cada golpe acontece.
	var base_h: float = jogador._cam.h_offset
	var base_v: float = jogador._cam.v_offset
	var maximo := {"Z": 0.0, "V": 0.0}
	for t: String in ["Z", "V"]:
		g.iniciar(t)
		await quadros(65)
		g.soltar(t)
		for i in 60:
			await physics_frame
			await process_frame
			var d := maxf(absf(jogador._cam.h_offset - base_h), absf(jogador._cam.v_offset - base_v))
			maximo[t] = maxf(maximo[t], d)
		if t == "Z":
			await quadros(5)
	print("TREMOR_MAX Z=", maximo["Z"], " V=", maximo["V"], " (base ", base_h, ",", base_v, ")")
	await quadros(240)
	g.iniciar("V")
	await quadros(65)
	g.soltar("V")
	await quadros(2)
	print("AUDIO_LANCAR ", contar_audio())
	for i in 5:
		await quadros(20)
		var cena_part := 0
		for n in current_scene.get_children():
			if n is CPUParticles3D: cena_part += 1
		print("V t=", i, " particulas=", cena_part, " audio=", contar_audio())
		await foto("Vb" + str(i), p + Vector3.UP * 7.0 + lado * 5.0 - frente * 5.0, p + frente * 4.0)
	var depois := 0
	for x in range(-19, 20):
		for z in range(-19, 20):
			if grade.obter(c0 + Vector3i(x, 0, z)) == grade.AR: depois += 1
	print("BLOCOS_QUEBRADOS ", depois - antes)
	quit(0)
