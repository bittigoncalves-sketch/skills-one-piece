extends "res://tools/dev_tests/test_golpes_proprios.gd"
## Segurar fora das Zoans nativas (13/12): Girafa (Z/X/C) para no preparo; a Flor do Buda (X) só brota na soltura.
##   godot --headless --path . --script tools/dev_tests/test_segurar_girafa_e_flor.gd


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://segurar_girafa.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	jogador.set_meta("damage_immune", true)
	# o relógio do dia fica parado: a virada reaplica a progressão salva e trocaria a fruta posta à força pelo teste
	for n in root.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("ciclo_dia_noite.gd"):
			n.set_process(false)
	modo.equipar_fruta(jogador, "ushi_ushi_giraffe")
	await quadros(90)
	var ctrl: Node = jogador.get_node("FrutaMinePiece")
	for t: String in ["Z", "X", "C"]:
		ctrl = jogador.get_node("FrutaMinePiece")            # a virada do dia reequipa a fruta e recria o controlador
		jogador.energy = 3000.0
		ctrl.usar_tecla(t, true)
		await esperar(1.0)
		var u: Node = ctrl.ushi
		ok(u.ativo and u.fase == 1 and u.segurada, "Girafa %s: armado no preparo depois de 1 s (ativo=%s fase=%d)" % [t, u.ativo, u.fase])
		ctrl.usar_tecla(t, false)
		await esperar(2.5)
		ok(not is_instance_valid(u) or (not u.ativo and not ctrl.ativo), "Girafa %s: soltou, golpeou e liberou o corpo" % t)
		await esperar(4.0)
	modo.equipar_fruta(jogador, "hito_hito_daibutsu")
	await quadros(90)
	ctrl = jogador.get_node("FrutaMinePiece")
	ctrl.transformar(false)                                  # a Flor exige o Buda transformado
	await quadros(60)
	jogador.energy = 3000.0
	ctrl.usar_tecla("X", true)
	await esperar(1.0)
	ok(not ctrl.flor_de_buda.ativo, "Flor: com a tecla presa ainda não brotou")
	ctrl.usar_tecla("X", false)
	ok(ctrl.flor_de_buda.ativo, "Flor: brota na soltura")
	await esperar(4.0)
	print("test_segurar_girafa_e_flor: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
