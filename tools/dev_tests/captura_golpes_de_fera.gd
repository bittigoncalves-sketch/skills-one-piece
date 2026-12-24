extends SceneTree
## Fotos dos golpes de uma fera no fim do aviso, com jogador real no Modo História.
##   SOP_SCRIPT=captura_golpes_de_fera.gd flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_golpes.sh white_walkie lapahn
const PASTA := "res://art_src/validation/areas_de_perigo/"


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	var modo: GDScript = load("res://src/historia/ModoHistoria.gd")
	modo.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	modo.progresso_forcado = "user://foto_feras.json"
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	for i in 1500:
		await physics_frame
		if i > 100 and current_scene != null and current_scene.has_method("jogador_local"):
			j = current_scene.jogador_local()
			if j != null:
				break
	var golpes: GDScript = load("res://src/historia/bosses/feras/golpes_de_fera.gd")
	var bib: Object = MapaMontador.biblioteca_em_uso()
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.fov = 60
	for curto in OS.get_cmdline_user_args():
		var id := "fera_" + curto
		var fotos: Array[Image] = []
		for nome: String in golpes.TABELA[id].golpes:
			var b: Node3D = load("res://src/historia/bosses/feras/fera_da_ilha.gd").new()
			b.montar(bib, id, bib.ficha_de_animal(id), {"id": "foto", "especie": id, "quantidade": 1, "centro": Vector3(0, 0, -10), "meio": Vector3(60, 30, 60),
				"base": Basis.IDENTITY, "ficha": bib.ficha_de_animal(id)})
			b.position = Vector3(0, 1, -22)
			b.ponto_de_origem = b.position
			current_scene.add_child(b)
			b._yaw = 0.0
			for i in 20:
				await physics_frame
			j.global_position = b.global_position + Vector3(0, 0, 8)
			j.set_meta("damage_immune", true)
			b.combate.iniciar(nome, j)
			var momento := 0
			while b.combate.golpe == nome and momento < 2:
				j.global_position = Vector3(0, j.global_position.y, -14)
				j.velocity = Vector3.ZERO
				cam.look_at_from_position(b.global_position + Vector3(9, 8.5, 22), b.global_position + Vector3(0, 1.0, 5))
				cam.make_current()
				await physics_frame
				if b.combate.etapa == "aviso" and b.combate.t > b.combate._duracao * [0.62, 0.95][momento]:
					momento += 1
					await RenderingServer.frame_post_draw
					var img := root.get_texture().get_image()
					img.resize(640, 360)
					img.convert(Image.FORMAT_RGB8)
					fotos.append(img)
			b.queue_free()
			await physics_frame
		var linhas := ceili(fotos.size() / 4.0)
		var folha := Image.create(2560, 360 * linhas, false, Image.FORMAT_RGB8)
		for i in fotos.size():
			folha.blit_rect(fotos[i], Rect2i(0, 0, 640, 360), Vector2i((i % 4) * 640, (i / 4) * 360))
		folha.save_png(PASTA + curto + ".png")
		print("FOTO ", curto, " ", golpes.TABELA[id].golpes.keys())
	modo.mapa_forcado = ""
	modo.progresso_forcado = ""
	print("CAPTURA_GOLPES OK")
	quit()
