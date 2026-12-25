extends SceneTree
## Captura o ator criado pela própria missão no convés, com a arte instalada.
const SAIDA := "res://art_src/alvida_boss/validacao"
func _init() -> void: _rodar.call_deferred()
func frames(n: int) -> void:
	for i in n: await physics_frame
func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var caminho := ProjectSettings.globalize_path(SAIDA.path_join(nome + ".png"))
	root.get_texture().get_image().save_png(caminho)
	print("CAPTURA_ALVIDA_CONVES ", caminho)
func _rodar() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_alvida_conves.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_alvida_conves.json"))
	root.get_node("GameFlow").start_story()
	var jogador = null
	var missao = null
	for i in 2400:
		await physics_frame
		jogador = get_first_node_in_group("player")
		if jogador != null and current_scene != null and current_scene.get("missao_da_alvida") != null:
			missao = current_scene.missao_da_alvida
			break
	if jogador == null or missao == null:
		push_error("Missão não carregou")
		quit(1); return
	missao._montar_palco()
	missao._comecar_o_duelo()
	await frames(6)
	var chefe = missao.chefe
	if chefe == null or chefe.modelo_visual_id != "sop_alvida_boss":
		push_error("A missão não carregou o modelo novo")
		quit(1); return
	missao.set_process(false)
	missao.set_physics_process(false)
	chefe.set_physics_process(false)
	chefe.cerebro.set_physics_process(false)
	jogador.velocity = Vector3.ZERO
	jogador.set_physics_process(false)
	var camera := Camera3D.new()
	camera.fov = 45.0
	current_scene.add_child(camera)
	var centro: Vector3 = chefe.global_position + Vector3.UP * (float(chefe.altura_base) * 0.52)
	camera.global_position = centro + Vector3(-5.5, 1.0, 2.4)
	camera.look_at(centro)
	camera.make_current()
	await frames(10)
	await foto("04_chefe_no_conves")
	var anim: AnimationPlayer = chefe.get("_anim")
	anim.play("sword_overhead")
	anim.advance(0.3)
	anim.pause()
	await frames(3)
	await foto("05_chefe_golpe_no_conves")
	print("CAPTURA_ALVIDA_CONVES pronto")
	quit(0)
