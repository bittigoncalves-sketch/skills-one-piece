extends SceneTree
## Co-op: o convidado vê o navio do anfitrião (com a vida) e o companheiro que o segue. Lado HOST (17/12/2026); depois suba net_historia_navio_client_probe.gd.
func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_host_navio.json")
	DirAccess.remove_absolute("user://coop_host_navio.json")
	root.get_node("GameFlow").create_room_historia()
	for i in 1200: await physics_frame
	var cena: Node = current_scene
	var prog = cena.progressao
	var bib := MapaMontador.biblioteca_em_uso()
	var barco: CharacterBody3D = load("res://src/historia/navios/barco.gd").new()
	print(("PASS " if barco.configurar(bib, "galeao_pirata", Vector3(12, 14, 26)) else "FALHA ") + "HOST: o barco se monta")
	barco.name = "barco_de_teste"
	cena._raiz_do_mapa.add_child(barco)
	barco.global_position = cena.jogador_local().global_position + Vector3(14, 2, 0)
	barco.set_physics_process(false)
	var Recrutamento: GDScript = load("res://src/historia/tripulantes/recrutamento.gd")
	var id: String = Recrutamento.gravar_humano(prog, "pi_zoro_ref", "Zoro", 420.0, {})
	Recrutamento.entrar_na_tripulacao(prog, id)
	print("HOST(navio): esperando")
	for i in 36000:
		await physics_frame
		var j: Node = cena.get_node_or_null("Players")
		if j != null and j.get_child_count() >= 2: break
	for i in 600: await physics_frame
	# LEME do convidado: o casco vai para junto dele; o pedido e o comando têm de chegar.
	var guest: Node3D = null
	for n in cena.get_node("Players").get_children():
		if n.name != &"1": guest = n
	barco.global_position += guest.global_position - barco.posto()
	var pegou := false
	var comandou := false
	for i in 900:
		await physics_frame
		pegou = pegou or barco.has_meta("piloto")
		comandou = comandou or barco.get("_acelerador") > 0.5
		if comandou: break
	print(("PASS " if pegou else "FALHA ") + "HOST: o convidado assumiu o leme")
	print(("PASS " if comandou else "FALHA ") + "HOST: o comando do convidado move o leme do barco")
	for i in 240: await physics_frame
	print(("PASS " if not barco.has_meta("piloto") else "FALHA ") + "HOST: o leme ficou livre quando o convidado soltou")
	barco.definir_pilotado(false)
	var companheiros := get_nodes_in_group("pets_historia")
	print(("PASS " if not companheiros.is_empty() else "FALHA ") + "HOST: o companheiro tem corpo (%d)" % companheiros.size())
	barco.take_damage(200.0)
	var perigos: Node = load("res://src/historia/mar/perigos_do_mar.gd").new()
	perigos.name = "PerigosDeTeste"
	cena.add_child(perigos)
	var onda: Node3D = perigos.surgir("tsunami", barco)
	onda.set_physics_process(false)
	var vento: Node3D = perigos.surgir("furacao", barco)
	vento.set_physics_process(false)
	print("HOST(navio): casco %.0f / %.0f" % [barco.health, barco.max_health])
	for i in int(OS.get_environment("SOP_ESPERA") if OS.get_environment("SOP_ESPERA") != "" else "1500"): await physics_frame
	quit(0)
