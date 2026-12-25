extends SceneTree
## Em jogo real: veste a roupa (aparência → slot), tira do slot e confere que o corpo foi remontado; grava antes/depois.
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_vestes_jogo.json")
	get_root().get_node("GameFlow").start_story()
	for i in 150: await physics_frame
	var p: Node3D = get_first_node_in_group("player")
	var prog: ProgressaoDoPersonagem = current_scene.get("progressao")
	var I := InventarioMinecraft
	prog.aparencia["roupa"] = "marinheiro_listrado"
	prog.aparencia["calca"] = "escura"
	prog.inventario.mudou.emit()
	for i in 20: await physics_frame
	var m0: Node = p.modelo_visual()
	await _foto("0_inicial")
	# TIRAR: slot → cursor → mochila
	prog.inventario.clique(I.ARMADURA_INI + 1, 0)
	prog.inventario.clique(I.MOCHILA_INI, 0)
	for i in 30: await physics_frame
	var m1: Node = p.modelo_visual()
	print("TIROU roupa=", prog.aparencia["roupa"], " couro=", prog.pontos_de_couro(), " remontou=", m1 != m0, " na_mochila=", prog.inventario.contar("veste:roupa:marinheiro_listrado"))
	await _foto("1_sem_casaco")
	# VESTIR de novo: mochila → cursor → slot do peito
	prog.inventario.clique(I.MOCHILA_INI, 0)
	prog.inventario.clique(I.ARMADURA_INI + 1, 0)
	for i in 30: await physics_frame
	var m2: Node = p.modelo_visual()
	print("VESTIU roupa=", prog.aparencia["roupa"], " couro=", prog.pontos_de_couro(), " remontou=", m2 != m1, " meta=", p.get_meta("armadura_veste", -1))
	await _foto("2_com_casaco")
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	quit()
func _foto(n: String) -> void:
	for i in 3: await physics_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SAIDA") + "/veste_%s.png" % n)
