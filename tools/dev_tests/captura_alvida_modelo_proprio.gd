extends SceneTree
## Visualização experimental da arte na cena real do Modo História.
const SAIDA := "res://art_src/alvida_boss/validacao"
func _init() -> void:
	_rodar.call_deferred()
func frames(n: int) -> void:
	for i in n: await physics_frame
func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var caminho := ProjectSettings.globalize_path(SAIDA.path_join(nome + ".png"))
	root.get_texture().get_image().save_png(caminho)
	print("CAPTURA_ALVIDA ", caminho)
func _rodar() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_alvida_modelo_proprio.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_alvida_modelo_proprio.json"))
	root.get_node("GameFlow").start_story()
	await frames(150)
	var jogador = get_first_node_in_group("player")
	if jogador == null:
		push_error("Jogador não carregou")
		quit(1); return
	var ficha: Dictionary = load("res://src/historia/east_blue/dados_east_blue.gd").ficha("alvida")
	var chefe = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	chefe.montar(ficha, str(ficha.modelo))
	current_scene.add_child(chefe)
	chefe.global_position = Vector3(0, 1.0, -3.0)
	chefe.set_physics_process(false)
	if chefe.cerebro != null: chefe.cerebro.set_physics_process(false)
	var anterior: Node = chefe.get("_modelo")
	chefe.remove_child(anterior)
	anterior.queue_free()
	var documento := GLTFDocument.new()
	var estado := GLTFState.new()
	if documento.append_from_file("res://art_src/alvida_boss/alvida_animada_teste.glb", estado) != OK:
		push_error("Não foi possível carregar GLB experimental")
		quit(1); return
	var visual := documento.generate_scene(estado) as Node3D
	visual.name = "Modelo"
	visual.scale = Vector3.ONE * (float(chefe.altura_base) / (42.1 / 16.0))
	chefe.add_child(visual)
	chefe.set("_modelo", visual)
	var anim := visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
	chefe.set("_anim", anim)
	anim.play("idle_loop")
	jogador.global_position = Vector3(-2.0, 1.0, -2.8)
	jogador.velocity = Vector3.ZERO
	await frames(10)
	var camera := Camera3D.new()
	camera.fov = 38.0
	current_scene.add_child(camera)
	camera.global_position = Vector3(-3.5, 3.4, -9.2)
	camera.look_at(Vector3(-0.6, 2.0, -3.0))
	camera.make_current()
	await frames(10)
	await foto("01_escala_cena")
	camera.global_position = Vector3(0.0, 2.3, -7.0)
	camera.look_at(Vector3(0, 2.0, -3.0))
	await frames(8)
	await foto("02_frente_idle")
	anim.play("sword_overhead")
	anim.advance(0.3)
	anim.pause()
	await frames(4)
	await foto("03_ataque")
	print("CAPTURA_ALVIDA pronto")
	quit(0)
