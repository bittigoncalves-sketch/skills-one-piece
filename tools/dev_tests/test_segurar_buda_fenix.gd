extends "res://tools/dev_tests/test_golpes_proprios.gd"
## Buda e Fênix usam as técnicas do mod: o que acontece com a tecla presa? Mede dano no alvo DURANTE o segurar e DEPOIS da soltura.
##   godot --headless --path . --script tools/dev_tests/test_segurar_buda_fenix.gd


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://segurar_buda.json")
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
	DanoDaHistoria.ligar_para(true)
	for n in root.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("ciclo_dia_noite.gd"):
			n.set_process(false)
	for f: String in ["tori_tori_phoenix", "hito_hito_daibutsu"]:
		var so := OS.get_environment("SOP_FRUTAS")
		if so != "" and not (f in so.split(",")):
			continue
		modo.equipar_fruta(jogador, "neko_neko_leopard")
		await quadros(30)
		modo.equipar_fruta(jogador, f)
		await quadros(90)
		var chaves: Array = jogador.get_node("FrutaMinePiece").mapa_de_teclas().keys()
		for t: String in chaves:
			modo.equipar_fruta(jogador, "neko_neko_leopard")      # controlador limpo por tecla
			await quadros(30)
			modo.equipar_fruta(jogador, f)
			await quadros(60)
			var ctrl: Node = jogador.get_node("FrutaMinePiece")
			jogador.energy = 3000.0
			var e0: float = jogador.energy
			var a := alvo(3.0, 0.0)
			await quadros(2)
			ctrl.usar_tecla(t, true)
			await esperar(1.5)
			var carregando: bool = ctrl.get("_carga_vfx") != null
			var preso := [a.recebido, e0 - jogador.energy, str(jogador.get_meta("custom_pose", ""))]
			if not is_instance_valid(ctrl):
				print("SEG %s %s: a tecla trocou a forma/controlador" % [f, t])
				continue
			ctrl.usar_tecla(t, false)
			await esperar(2.0)
			print("SEG %s %s: preso dano=%.0f energia=%.0f carga=%s pose=%s | solto dano=%.0f energia=%.0f" % [f, t, preso[0], preso[1], carregando, preso[2],
				a.recebido, e0 - jogador.energy])
			if is_instance_valid(a):
				a.queue_free()
			await esperar(3.0)
	print("test_segurar_buda_fenix: fim")
	quit(0)
