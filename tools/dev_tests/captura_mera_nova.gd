extends SceneTree
## Captura as FASES de X/C/V da Mera (carga → nascimento → trajeto → impacto), de uma câmera lateral. Requer renderização gráfica
## (display invisível: ver docs/VILA_INICIAL_REORGANIZADA.md). Saída: /tmp/mera_nova_<golpe>_<fase>.png
var jogador
func _init() -> void:
	rodar.call_deferred()
func quadros(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame
func foto(nome: String, de: Vector3, para: Vector3) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(800, 500)
	vp.world_3d = jogador.get_world_3d()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 60.0
	vp.add_child(cam)
	cam.global_position = de
	cam.look_at(para)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/mera_nova_" + nome + ".png")
	print("CAPTURA " + nome)
	vp.queue_free()
func rodar() -> void:
	Engine.max_physics_steps_per_frame = 1       # 1 quadro desenhado = 1 tick de física: as fases saem onde o código diz (a renderização por software é lenta)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://mera_captura.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = 3500.0)
	var prog = current_scene.get("progressao")
	prog.fruta = "mera_mera"; prog.fruta_ativa = true
	prog.skills["fruta"] = 1; prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "mera_mera")
	await quadros(20)
	var c = jogador.get_node("FrutaMinePiece")
	var m = c.mera
	var p: Vector3 = jogador.global_position
	var f: Vector3 = Vector3(m.direcao().x, 0.0, m.direcao().z).normalized()
	var lado := f.cross(Vector3.UP).normalized()
	var base := p
	var parede := StaticBody3D.new()               # o golpe explode aqui (sem alvo ele voaria até o alcance máximo)
	parede.collision_layer = GradeVoxel.CAMADA_MUNDO
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(14.0, 8.0, 0.6)
	forma.shape = caixa
	parede.add_child(forma)
	current_scene.add_child(parede)
	parede.global_position = base + f * 13.0 + Vector3.UP * 3.0
	parede.look_at(parede.global_position + f)
	for t in (OS.get_environment("SOP_TECLAS").split(",") if OS.get_environment("SOP_TECLAS") != "" else ["X", "C", "V"]):
		jogador.global_position = base
		jogador.velocity = Vector3.ZERO
		c._recargas.clear()
		var vista_de := base + lado * 7.0 + Vector3.UP * 2.2 - f * 1.0
		var vista_para := base + f * (7.0 if t != "V" else 8.0) + Vector3.UP * (1.4 if t != "V" else 3.0)
		if t == "V":
			vista_de = base + lado * 15.0 + Vector3.UP * 4.5 - f * 2.0
		if t == "C":
			vista_de = base + lado * 9.0 + Vector3.UP * 7.0 - f * 3.0
			vista_para = base + f * 8.0
		c.usar_tecla(t, true)
		await quadros(30 if t != "V" else 70)
		await foto(t + "_1_carga", vista_de, vista_para)
		await quadros(60 if t == "V" else 0)
		c.usar_tecla(t, false)
		var fases: Array = {"X": [4, 4, 4, 6, 8, 12], "C": [10, 14, 24, 150], "V": [4, 6, 6, 8, 10, 14, 20]}[t]
		var i := 2
		for n in fases:
			await quadros(n)
			await foto(t + "_" + str(i) + "_fase", vista_de, vista_para)
			i += 1
		await quadros(220)
	print("FIM")
	quit(0)
