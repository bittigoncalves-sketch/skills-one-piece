extends SceneTree
## Cada forma Zoan no corpo do jogador (parado, três quartos de frente), numa folha: a referência das peças parciais dos golpes.
## Rodar fora da tela: SOP_SCRIPT=captura_formas_zoan_lado.gd tools/dev_tests/run_captura_golpes.sh
const FRUTAS := ["neko_neko_leopard", "neko_neko_sabertiger", "uo_uo_seiryu", "ryu_ryu_brachiosaurus", "ryu_ryu_pachycephalosaurus",
	"ryu_ryu_pteranodon", "batto_batto", "inu_inu_wolf",
	"inu_inu_okuchi_no_makami", "tori_tori_phoenix", "supa_supa", "ushi_ushi_giraffe"]


func _init() -> void:
	_rodar.call_deferred()


func arvore(n: Node, nivel: int) -> void:
	var malhas := n.get_children().filter(func(f: Node) -> bool: return f is MeshInstance3D).size()
	print("RIG ", "  ".repeat(nivel), n.name, " (", n.get_class(), ") malhas=", malhas)
	for f in n.get_children():
		if not f is MeshInstance3D:
			arvore(f, nivel + 1)


func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_formas.json")
	root.get_node("GameFlow").start_story()
	for i in 200:
		await physics_frame
	var jogador = get_first_node_in_group("player")
	jogador.global_position = Vector3(0, 1.6, -24)
	for i in 60:
		await physics_frame
	arvore(jogador.get("_char_model"), 0)
	var hud := current_scene.get("_hud") as CanvasLayer
	if hud != null:
		hud.visible = false
	var camera := Camera3D.new()
	current_scene.add_child(camera)
	camera.fov = 50
	var forma: GDScript = load("res://src/minecraft/forma_zoan.gd")
	var vista := OS.get_environment("SOP_VISTA")           # "frente" | "costas": de perto, para conferir textura face a face
	var folha := Image.create_empty(1600 if vista != "" else 1280, 1440, false, Image.FORMAT_RGB8)
	var frente: Vector3 = -(jogador.get("_char_model") as Node3D).global_basis.z.normalized()
	var lado := Vector3(-frente.z, 0.0, frente.x)
	for i in FRUTAS.size():
		forma.aplicar(jogador, FRUTAS[i], 1)
		camera.current = true
		camera.global_position = jogador.global_position + frente * 3.6 + lado * 2.4 + Vector3.UP * 1.0
		camera.look_at(jogador.global_position + Vector3.UP * 0.35, Vector3.UP)
		if vista != "":
			camera.global_position = jogador.global_position + frente * (3.3 if vista == "frente" else -3.3) + Vector3.UP * 0.7
			camera.look_at(jogador.global_position + Vector3.UP * 0.35, Vector3.UP)
		for q in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.resize(1280, 720)
		img.convert(Image.FORMAT_RGB8)
		var larg := 400 if vista != "" else 320
		var alt := 480 if vista != "" else 360
		img = img.get_region(Rect2i(340, 0, 600, 720) if vista != "" else Rect2i(320, 0, 640, 720))
		img.resize(larg, alt)
		folha.blit_rect(img, Rect2i(0, 0, larg, alt), Vector2i((i % 4) * larg, (i / 4) * alt))
		forma.aplicar(jogador, FRUTAS[i], 0)
	if vista == "":
		folha.crop(1280, 1080)
	folha.save_png(ProjectSettings.globalize_path("res://art_src/validation/golpes_proprios/_formas%s.png" % ("" if vista == "" else "_" + vista + "__full")))
	print("CAPTURA_GOLPES OK")
	quit(0)
