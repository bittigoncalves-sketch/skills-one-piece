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
	var frente: Vector3 = Vector3(g.direcao().x, 0.0, g.direcao().z).normalized()
	var lado := frente.cross(Vector3.UP).normalized()
	# Terreno com COLINAS em anel (centro plano), tipos variados: a onda do V precisa subir e descer com o relevo.
	var grade = load("res://src/voxel/grade_voxel.gd").new()
	current_scene.add_child(grade)
	var c0: Vector3i = grade.celula_em(p)
	for x in range(-22, 23):
		for z in range(-22, 23):
			var r := sqrt(float(x * x + z * z))
			var h := 0 if r < 3.0 else int(round(1.2 + 1.8 * sin(r * 0.55) * cos(float(x) * 0.25)))
			for y in range(0, maxi(h, 0)):
				var tipo: int = grade.GRAMA if y == h - 1 else grade.TERRA
				grade.definir(Vector3i(c0.x + x, c0.y + y, c0.z + z), tipo)
	await quadros(90)                                          # a colisão da grade é montada em segundo plano
	var chao_teste := GuraVisual.chao(self, p + Vector3(8, 3, 0), [jogador.get_rid()], 6.0, 12.0)
	print("CHAO_COLINA y=", chao_teste.y, " (plano em ", p.y, ")")
	g.iniciar("V")
	await quadros(65)
	g.soltar("V")
	for i in 4:
		await quadros(22)
		await foto("Vcolina" + str(i), p + Vector3.UP * 6.0 + lado * 9.0 - frente * 9.0, p + frente * 4.0)
	await quadros(280)
	# Z mirado para CIMA (efeito manual: a mira real vem da câmera).
	var classe = load("res://src/combat/gura/gura_efeito.gd")
	var cima: Vector3 = (frente * 0.55 + Vector3.UP * 0.83).normalized()
	jogador.global_position = p
	var e = classe.criar(jogador, g, "Z", false)
	e.soltar(cima)
	await quadros(14)
	await foto("Zcima", p + Vector3.UP * 3.0 + lado * 10.0 - frente * 2.0, p + frente * 3.0 + Vector3.UP * 6.0)
	quit(0)
