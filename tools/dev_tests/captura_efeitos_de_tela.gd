extends "res://tools/dev_tests/captura_golpes_proprios.gd"
## Os efeitos de tela pela câmera do JOGADOR: antes, três instantes do quadro de impacto, dois do borrão e a faísca de carga cheia.
##   SOP_SCRIPT=captura_efeitos_de_tela.gd bash tools/dev_tests/run_captura_golpes.sh
const Tela := preload("res://src/combat/apresentacao/efeitos_de_tela.gd")


func foto() -> Image:
	jogador._cam.current = true
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(640, 360)
	img.convert(Image.FORMAT_RGB8)
	return img


func parado_em(q: float) -> void:
	for e in jogador._cam.get_children():
		if e.get_script() == Tela:
			e._t = q * e._dur
			e._animar()
			e.set_process(false)


func rodar() -> void:
	root.size = Vector2i(1280, 720)
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_golpes.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	await equipar("the_world")
	jogador.global_position = Vector3(0.0, 1.6, -24.0)
	await quadros(40)
	base = jogador.global_position
	solo = c.pe()
	d = s._horizontal()
	lado = Vector3(-d.z, 0.0, d.x)
	boneco(5.0, mira_ao_lado(5.0))
	boneco(9.0, -2.0)
	await quadros(10)
	print("FOTO permitido=", PerfilGrafico.efeitos_de_tela(), " câmera=", jogador._cam)
	PerfilGrafico._nivel_em_uso = PerfilGrafico.Modo.MODERNO          # a máquina de foto cai no modo batata
	jogador._cam.current = true
	await quadros(2)
	var fotos: Array[Image] = [await foto()]
	for q: float in [0.15, 0.45, 0.8]:
		Tela._ultimo_impacto = -100000
		Tela.impacto(jogador)
		parado_em(q)
		await quadros(2)
		fotos.append(await foto())
	Tela.zoom(jogador, 1.0, 0.4)
	parado_em(0.35)
	await quadros(2)
	fotos.append(await foto())
	for e in jogador._cam.get_children():
		if e.get_script() == Tela:
			e.queue_free()
	Tela.brilho(jogador, jogador.global_position + Vector3.UP * 0.9)
	await quadros(6)
	fotos.append(await foto())
	# prancha das fitas: oito projéteis em arco, um elemento por linha
	var A := preload("res://src/combat/apresentacao/apresentacao_de_golpe.gd")
	var cam2 := Camera3D.new()
	current_scene.add_child(cam2)
	cam2.global_position = solo + Vector3(0, 32.0, 6.0)
	cam2.look_at(solo + Vector3(0, 32.0, 0))
	cam2.global_position = solo + Vector3(0, 5.0, 9.0)
	cam2.look_at(solo)
	for par: Array in [[Color("ff5a3c"), Color("ffd23c")], [Color("9adfff"), Color.WHITE], [Color("9b30ff"), Color("1b0a2f")]]:
		AkumaVisual.onda(self, solo + Vector3(-5.0 + fotos.size() % 3 * 0.0, 0, 0), 4.0, par[0], par[1], 0.5)
		await quadros(8)
		AkumaVisual.onda(self, solo + Vector3(5.0, 0, 0), 4.0, par[0], par[1], 0.5)
		await quadros(7)
		cam2.current = true
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		im.resize(640, 360)
		im.convert(Image.FORMAT_RGB8)
		fotos.append(im)
		await quadros(40)
	cam2.global_position = solo + Vector3(0, 32.0, 6.0)
	cam2.look_at(solo + Vector3(0, 32.0, 0))
	for lote: Array in [["atsu_atsu", "yuki_yuki", "ocean_man", "hierophant_green", "bomu_bomu"], ["uta_uta", "horo_horo", "susu_susu", "the_world", "imu"], ["pika_pika", "riki_riki", "mochi_mochi", "gomu_gomu", "goro_goro"]]:
		var nos := []
		for i in lote.size():
			var no := MeshInstance3D.new()
			no.mesh = SphereMesh.new()
			no.scale = Vector3.ONE * 0.3
			current_scene.add_child(no)
			no.global_position = solo + Vector3(-5.0, 35.0 - i * 1.5, 0)
			var par: Array = AkumaRegras.cores(lote[i])
			A.trilha(no, lote[i], par[0], par[1], 0.6)
			nos.append(no)
		for k in 20:
			for no: Node3D in nos:
				no.global_position += Vector3(0.5, 0, 0)
			await quadros(1)
		cam2.current = true
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.resize(640, 360)
		img.convert(Image.FORMAT_RGB8)
		fotos.append(img)
		for no: Node3D in nos:
			no.queue_free()
		await quadros(30)
	var folha := Image.create_empty(1920, 1440, false, Image.FORMAT_RGB8)
	for i in fotos.size():
		folha.blit_rect(fotos[i], Rect2i(0, 0, 640, 360), Vector2i((i % 3) * 640, (i / 3) * 360))
	folha.save_png(ProjectSettings.globalize_path(SAIDA + "efeitos_de_tela.png"))
	print("CAPTURA_GOLPES OK")
	quit(0)
