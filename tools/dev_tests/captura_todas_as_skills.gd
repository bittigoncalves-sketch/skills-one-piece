extends "res://tools/dev_tests/captura_golpes_proprios.gd"
## Folha de TODAS as teclas das frutas que não têm golpes próprios (as do mod e as de controlador próprio): uma linha por tecla, 6 instantes, de lado.
##   SOP_SCRIPT=captura_todas_as_skills.gd SOP_LIMITE=2400 bash tools/dev_tests/run_captura_golpes.sh [fruta ...]
## Saída: art_src/validation/skills_todas/<fruta>.png. A Yami fica de fora (o dono pediu para não mexer nela).
const PASTA := "res://art_src/validation/skills_todas/"
const QUANDO := [0.1, 0.25, 0.45, 0.7, 1.1, 1.6]


func rodar() -> void:
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_todas.json"))      # save da própria captura: a espada da Pika alterna a cada uso
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_todas.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for def in McConquistas.definicoes().values():
		if def != null:
			for criterio in def.criterios:
				avancos.award(def, criterio)
	jogador.set_meta("damage_immune", true)
	for n in root.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("ciclo_dia_noite.gd"):
			n.set_process(false)
	var hud := current_scene.get("_hud") as CanvasLayer
	if hud != null:
		hud.visible = false
	camera = Camera3D.new()
	current_scene.add_child(camera)
	camera.fov = 62
	var catalogo: GDScript = load("res://src/combat/frutas_mine_piece/catalogo.gd")
	var frutas: Array = []
	for lista: Array in [(load("res://src/combat/frutas_do_mod/frutas_do_mod.gd") as GDScript).get_script_constant_map().FRUTAS, catalogo.call("ids")]:
		for f: String in lista:
			if not frutas.has(f) and not MOMENTOS.has(f) and f != "yami_yami":
				frutas.append(f)
	var pedidas := OS.get_cmdline_user_args()
	jogador.global_position = Vector3(0.0, 1.6, -24.0)
	await quadros(60)
	var inicio: Vector3 = jogador.global_position
	var base_da_cena := current_scene.get_children()      # o que já existia: o resto é sobra de golpe e sai antes da próxima tecla
	for f: String in frutas:
		if not pedidas.is_empty() and not (f in pedidas):
			continue
		var teclas: Array = []
		modo.equipar_fruta(jogador, f)
		await quadros(45)
		var ctrl: Node = jogador.get_node_or_null("FrutaMinePiece")
		if ctrl != null and ctrl.has_method("mapa_de_teclas"):
			teclas = ctrl.mapa_de_teclas().keys()
		if ctrl != null:
			var numeros: Dictionary = ctrl.mapa_de_teclas()
			print("MAPA ", f, " ", numeros)
		if teclas.is_empty():
			print("SEMCTRL ", f)
			continue
		var fotos: Array[Image] = []
		for t: String in teclas:
			modo.equipar_fruta(jogador, "rocket")                  # controlador novo a cada tecla: nada da anterior atrapalha
			await quadros(10)
			jogador.global_position = inicio
			jogador.velocity = Vector3.ZERO
			modo.equipar_fruta(jogador, f)
			await quadros(45)
			ctrl = jogador.get_node_or_null("FrutaMinePiece")
			jogador.energy = 3000.0
			base = jogador.global_position
			var modelo := jogador.get("_char_model") as Node3D
			solo = modelo.global_position
			d = Vector3.FORWARD.rotated(Vector3.UP, float(jogador.get("_yaw")))
			lado = Vector3(-d.z, 0.0, d.x)
			boneco(4.0)
			await quadros(2)
			camera.current = true
			camera.global_position = solo - lado * 6.0 + d * 1.6 + Vector3.UP * 2.2
			camera.look_at(solo + d * 1.6 + Vector3.UP * 1.5, Vector3.UP)
			var do_jogo := jogador.get("_cam") as Camera3D
			do_jogo.current = true                       # a mira das técnicas sai da câmera ATIVA: a de captura só assume na hora da foto
			ctrl.usar_tecla(t, true)
			var agora := 0.0
			for quando: float in QUANDO:
				await esperar(quando - agora)
				agora = quando
				if quando >= 0.25 and is_instance_valid(ctrl):
					ctrl.usar_tecla(t, false)
				camera.current = true
				await RenderingServer.frame_post_draw
				var q := root.get_texture().get_image()
				do_jogo.current = true
				q.resize(640, 360)
				q.convert(Image.FORMAT_RGB8)
				q = q.get_region(Rect2i(140, 0, 360, 360))
				q.resize(180, 180)
				fotos.append(q)
			await esperar(1.5)
			for n in current_scene.get_children():
				if not base_da_cena.has(n) and n != jogador and n != camera:
					n.queue_free()
			var arma: Node = jogador.get_node_or_null("EspadaDaHistoria")
			if arma != null and arma.ativa:
				print("ARMA ", f, " ", t, " espada de fruta=", arma.espada_de_fruta())
			var prog: Object = current_scene.get("progressao")
			if prog != null and str(prog.get("espada_da_fruta")) != "":
				print("ESPADA NO SAVE ", f, " ", t, " = ", prog.get("espada_da_fruta"))
			print("FOTO ", f, " ", t)
		var folha := Image.create_empty(180 * QUANDO.size(), 180 * teclas.size(), false, Image.FORMAT_RGB8)
		for i in fotos.size():
			folha.blit_rect(fotos[i], Rect2i(0, 0, 180, 180), Vector2i((i % QUANDO.size()) * 180, (i / QUANDO.size()) * 180))
		folha.save_png(ProjectSettings.globalize_path(PASTA + f + ".png"))
		print("FOLHA ", f, " ", ",".join(teclas))
	print("CAPTURA_GOLPES OK")
	quit(0)
