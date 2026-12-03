extends SceneTree
## Captura as FASES de X/C/V da Mera (carga → nascimento → trajeto → impacto), de uma câmera lateral. Requer renderização gráfica
## (display invisível: ver docs/VILA_INICIAL_REORGANIZADA.md). Saída: /tmp/mera_fogo_<golpe>_<fase>.png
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
	vp.get_texture().get_image().save_png("/tmp/mera_fogo_" + nome + ".png")
	print("CAPTURA " + nome)
	vp.queue_free()
func rodar() -> void:
	Engine.max_physics_steps_per_frame = 1       # 1 quadro desenhado = 1 tick de física: as fases saem onde o código diz (a renderização por software é lenta)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://mapas/historia/baseplate.json")
	modo.set("progresso_forcado", "user://mera_captura_fogo.json")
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
	var base := Vector3(-114.0, 0.0, 66.0)
	var solo := PhysicsRayQueryParameters3D.create(base + Vector3.UP * 60.0, base + Vector3.DOWN * 60.0, GradeVoxel.CAMADA_MUNDO | 1)
	var bate: Dictionary = jogador.get_world_3d().direct_space_state.intersect_ray(solo)
	base.y = (bate.position.y if not bate.is_empty() else p.y) + 0.3
	jogador.global_position = base
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	c._recargas.clear()
	var vista_de := base + lado * 4.0 + Vector3.UP * 14.0 - f * 12.0
	var vista_para := base + f * 8.0
	c.usar_tecla("C", true)
	await quadros(30)
	c.usar_tecla("C", false)
	var etapas := [30, 45, 75, 150, 180, 240]
	var i := 1
	for n in etapas:
		await quadros(n)
		await foto("C_" + str(i), vista_de, vista_para)
		i += 1
	print("FIM")
	quit(0)
