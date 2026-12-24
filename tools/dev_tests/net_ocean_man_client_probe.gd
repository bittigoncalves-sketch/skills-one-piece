extends SceneTree
## Co-op do OCEAN MAN, CONVIDADO: vê o próprio Stand e a própria técnica. Suba DEPOIS do host (`run_net_ocean_man.sh`).
var falhas := 0
var FRUTA := OS.get_environment("SOP_FRUTA") if OS.get_environment("SOP_FRUTA") != "" else "ocean_man"
var TECLA := OS.get_environment("SOP_TECLA").to_upper() if OS.get_environment("SOP_TECLA") != "" else "C"

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente_ocean.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", FRUTA)
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	for i in 3000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto:
			break
	var eu = null
	for i in 600:
		await physics_frame
		eu = current_scene.jogador_local()
		if eu != null and eu.perfil_de_frutas != null:
			break
	ok(eu != null and str(eu.get("current_fruit_id")) == FRUTA, "CONVIDADO: nasceu com a fruta nativa (%s)" % (str(eu.get("current_fruit_id")) if eu != null else "?"))
	for i in 400:
		await physics_frame
	var ctrl = eu.get_node_or_null("FrutaMinePiece")
	ok(ctrl != null and ctrl.get("akuma") != null, "CONVIDADO: controlador da fruta existe")
	for i in 300:
		await physics_frame
	ok(eu.find_child("StandOceanMan", true, false) != null, "CONVIDADO: vê o próprio Stand")
	eu.set("_yaw", 0.0)
	var cena := false
	ctrl._pedir("tecla_x", true)
	ctrl._pedir("tecla_x", false)
	for i in 300:
		await physics_frame
		for g in get_nodes_in_group("golpe_de_akuma"):
			if g.tecla == "X" and g.palco != null and g.palco.cena != null and g.palco.stand.visible:
				cena = true
	ok(cena, "CONVIDADO: vê o Stand executar o X")
	for i in 120:
		await physics_frame
	print("=== convidado: %d falhas ===" % falhas)
	quit(1 if falhas else 0)
