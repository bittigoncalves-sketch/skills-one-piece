extends SceneTree
## Fotos dos golpes Z/X/C/V de kits nativos (AkumaRegras) no baseplate, janela oculta: tools/dev_tests/run_captura_kits_akuma.sh [fruta ...]
## Saída: art_src/validation/identidade_frutas/<fruta>_<tecla>.png
const SAIDA := "res://art_src/validation/identidade_frutas/"
const PADRAO: Array[String] = ["neko_neko_leopard", "neko_neko_sabertiger", "uo_uo_seiryu"]


func _init() -> void:
	_rodar.call_deferred()


func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var erro := root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SAIDA + nome + ".png"))
	print("FOTO ", nome, " erro=", erro)


func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var frutas: Array[String] = []
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			frutas.append(a)
	if frutas.is_empty():
		frutas = PADRAO
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_kits_akuma.json")
	root.get_node("GameFlow").start_story()
	for i in 1200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	var jogador = current_scene.jogador_local()
	if jogador == null:
		print("CAPTURA_KITS sem jogador")
		quit(1)
		return
	jogador.global_position = Vector3(0, 2, -24)
	jogador.velocity = Vector3.ZERO
	jogador.set("health", 100000)
	for i in 60:
		await physics_frame
	var origem: Vector3 = jogador.global_position
	var hud := current_scene.get("_hud") as CanvasLayer
	if hud != null:
		hud.visible = false
	var camera := Camera3D.new()
	current_scene.add_child(camera)
	camera.fov = 60
	camera.current = true
	camera.global_position = origem + Vector3(7.0, 4.5, 9.0)
	camera.look_at(origem + Vector3(0, 1.2, -7.0), Vector3.UP)
	var classe = load("res://src/combat/akumas/akuma_efeito.gd")
	var id := 7000
	for f in frutas:
		for tecla in ["Z", "X", "C", "V"]:
			jogador.global_position = origem
			var fx = classe.criar(jogador, f, tecla, true, Vector3.FORWARD, Vector3.ZERO, origem, id)
			id += 1
			for i in (14 if tecla in ["X", "Z"] else 40):
				await physics_frame
			await foto("%s_%s" % [f, tecla])
			for i in 150:
				await physics_frame
			if is_instance_valid(fx):
				fx.queue_free()
	print("CAPTURA_KITS OK")
	quit(0)
