extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## FERAS DO LOTE 3 no MAPA REAL (24/12/2026): komainu, besouro-hércules e Leão Gordo nas ilhas que já existiam.
## Rodar: TETO_S=590 tools/dev_tests/testar.sh test_feras_ilhas_antigas. Com SOP_FOTO=<pasta> (run_captura_npcs.sh) também fotografa cada covil.
func lugares() -> Array:
	return [["fera_komainu", "ilha_vila_shimotsuki", Vector3(3684, 0, 564)], ["fera_besouro_hercules", "ilha_acampamento_pirata", Vector3(3682, 0, -484)],
	["fera_leao_gordo", "ilha_acampamento_bandido", Vector3(2294, 0, -468)]]


func rodar() -> void:
	var Ilhas = load("res://src/historia/ilhas/ilhas.gd")
	var caminho := "user://teste_feras_antigas.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", caminho)
	root.get_node("GameFlow").start_story()
	var p: CharacterBody3D = null
	for i in 3000:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("_streaming") != null and current_scene.get("_npcs") != null and current_scene.get("_animais") != null:
			break
	ok(p != null, "o modo história subiu")
	if p == null:
		quit(1)
		return
	await quadros(60)
	p.set_meta("damage_immune", true)
	var cena = current_scene
	for l: Array in lugares():
		print("=== %s em %s" % [l[0], l[1]])
		var covil: Vector3 = l[2]
		await cena._streaming.garantir(str(l[1]))
		p.global_position = covil + Vector3(0, 14, 30)
		p.velocity = Vector3.ZERO
		await quadros(200)
		if OS.has_environment("SOP_FOTO"):
			await fotografar(cena, p, str(l[0]))
			continue
		var moradores := get_nodes_in_group("enemy").filter(func(n) -> bool: return n is Node3D and not n is AnimalDaIlha and Vector2(n.global_position.x - covil.x, n.global_position.z - covil.z).length() < 34.0)
		ok(moradores.is_empty(), "nenhum pirata ou bandido no covil %s" % str(moradores.map(func(n) -> String: return "%s a %.0f m" % [n.name, Vector2(n.global_position.x - covil.x, n.global_position.z - covil.z).length()])))
		await um_chefe(cena, p, Ilhas.niveis(str(l[1])), str(l[0]), covil)
		var barras: Array = root.find_children("*", "BarrasDeChefes", true, false)
		if not barras.is_empty():
			var na_tela: Array = barras[0].chefes_a_mostrar().filter(func(n) -> bool: return n.global_position.distance_to(p.global_position) > 200.0)
			ok(na_tela.is_empty(), "nenhuma barra de chefe de outra ilha %s" % str(na_tela.map(func(n) -> String: return str(n.name))))
		else:
			ok(false, "achou as barras de chefe no HUD")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	print("FERAS_ILHAS_ANTIGAS falhas=%d" % falhas)
	quit(1 if falhas else 0)


func fotografar(cena: Node, p: CharacterBody3D, especie: String) -> void:
	var achadas: Array = cena._animais.animais.filter(func(a) -> bool: return is_instance_valid(a) and a.especie == especie)
	if achadas.is_empty():
		print("CAPTURA sem %s" % especie)
		return
	var b: AnimalDaIlha = achadas[0]
	p.global_position = b.global_position + Vector3(4.0, 1.2, 8.0)
	await quadros(30)
	b.combate.iniciar(str(b.combate.tabela.golpes.keys()[0]), p)
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.fov = 60.0
	cam.global_position = b.global_position + Vector3(11.0, 5.5, 13.0)
	cam.look_at(b.global_position + Vector3(0, 2.0, 1.5))
	cam.make_current()
	for i in 60:
		await physics_frame
		if b.combate.etapa == "aviso" and b.combate.t > b.combate._duracao * 0.6:
			break
	cam.make_current()
	await process_frame
	await RenderingServer.frame_post_draw
	var arq := OS.get_environment("SOP_FOTO").path_join(especie + ".jpg")
	print("CAPTURA %s %s" % [arq, error_string(root.get_texture().get_image().save_jpg(arq, 0.85))])
	cam.queue_free()
