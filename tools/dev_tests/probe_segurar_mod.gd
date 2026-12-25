extends "res://tools/dev_tests/test_golpes_proprios.gd"
## Sonda: nas Zoans do mod (Buda, Fênix), a técnica fica ativa enquanto a tecla está presa?


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://sonda_segurar.json")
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
	for f in ["hito_hito_daibutsu", "tori_tori_phoenix"]:
		modo.equipar_fruta(jogador, f)
		await quadros(60)
		var ctrl: Node = jogador.get_node("FrutaMinePiece")
		for t: String in ctrl.mapa_de_teclas():
			jogador.energy = 3000.0
			ctrl.usar_tecla(t, true)
			var linha := "%s %s n=%d" % [f, t, int(ctrl.mapa_de_teclas().get(t, 0))]
			for s in [0.2, 1.0, 2.5]:
				await esperar(s)
				linha += " | preso ativo=%s pose=%s" % [ctrl.ativo, str(jogador.get_meta("custom_pose", ""))]
			ctrl.usar_tecla(t, false)
			await esperar(0.5)
			linha += " || solto ativo=%s" % ctrl.ativo
			print(linha)
			await esperar(4.0)
	quit(0)
