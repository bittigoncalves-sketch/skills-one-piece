extends SceneTree
## Captura a habilidade real com urso e pirata do Modo História.
func _init() -> void:
	_rodar.call_deferred()

func quadro_ate(campo: Node, tempo: float) -> void:
	while is_instance_valid(campo) and float(campo.get("_t")) < tempo:
		await physics_frame

func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var caminho := "res://art_src/validation/yami_buraco_negro/" + nome + ".png"
	var erro := root.get_texture().get_image().save_png(caminho)
	print("CAPTURA_YAMI ", caminho, " status=", erro)

func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art_src/validation/yami_buraco_negro"))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_yami_buraco.json")
	root.get_node("GameFlow").start_story()
	for i in 1200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	var jogador = current_scene.jogador_local()
	if jogador == null:
		push_error("Sem jogador")
		quit(1)
		return
	jogador.global_position = Vector3(0, 2, -24)
	jogador.velocity = Vector3.ZERO
	for i in 60:
		await physics_frame
	var origem: Vector3 = jogador.global_position
	var bib := BibliotecaDeModelos.padrao()
	var animal = load("res://src/historia/animais/animal_da_ilha.gd").new()
	animal.montar(bib, "dawn_animal_urso", bib.ficha_de_animal("dawn_animal_urso"), {})
	current_scene.add_child(animal)
	animal.global_position = origem + Vector3(3.5, -0.6, -6.5)
	animal.health = 10000
	animal.max_health = 10000
	var pirata = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	pirata.montar(DadosEastBlue.ficha_do_modelo("mp_pirate_pirate4").duplicate(true), "mp_pirate_pirate4")
	current_scene.add_child(pirata)
	pirata.global_position = origem + Vector3(-3.5, -0.6, -6.5)
	pirata.health = 10000
	pirata.max_health = 10000
	var hud := current_scene.get("_hud") as CanvasLayer
	if hud != null:
		hud.visible = false
	var camera := Camera3D.new()
	current_scene.add_child(camera)
	var centro := origem + Vector3(0, 0, -6.5)
	camera.global_position = centro + Vector3(8, 6.5, 13)
	camera.look_at(centro + Vector3.UP * 1.2, Vector3.UP)
	camera.fov = 60
	camera.current = true
	await foto("01_antes")
	var classe = load("res://src/combat/akumas/akuma_efeito.gd")
	var campo = classe.criar(jogador, "yami_yami", "C", true, Vector3.FORWARD, Vector3.ZERO, origem, 6001)
	await quadro_ate(campo, 0.6)
	await foto("02_succao")
	await quadro_ate(campo, 1.6)
	await foto("03_espaguetificacao")
	await quadro_ate(campo, 4.05)
	await foto("04_explosao")
	await quadro_ate(campo, 4.6)
	await foto("05_liberacao")
	quit()
