extends "res://tools/dev_tests/test_golpes_proprios.gd"
## SEGURAR A TECLA = SEGURAR O GOLPE (13/12, pedido do dono): em toda tecla de Zoan nativa, o golpe fica armado enquanto a tecla está presa,
## sai na soltura (ou sozinho no teto) e a carga cheia reforça o dano. Toque curto continua igual.
##   godot --headless --path . --script tools/dev_tests/test_segurar_zoans.gd


func vivo_de(t: String) -> Node:
	return s._golpe_vivo(t)


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://segurar_zoans.json")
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
	var primeira := true
	for f: String in load("res://src/combat/akumas/akuma_nativa.gd").get_script_constant_map().ZOANS:
		var so := OS.get_environment("SOP_FRUTAS")
		if so != "" and not (f in so.split(",")):
			continue
		await equipar(f)
		if primeira:
			primeira = false
			jogador.global_position = Vector3(0.0, 1.6, -24.0)
			await quadros(90)
			base = jogador.global_position
			solo = c.pe()
		d = s._horizontal()
		lado = Vector3(-d.z, 0.0, d.x)
		for t: String in AkumaRegras.GOLPES[f]:
			if AkumaRegras.golpe(f, t).get("segurar", false):
				continue                                      # esses já tinham carga própria
			await preparar()
			var a := alvo(2.0, 0.0)
			await quadros(2)
			jogador.energy = 3000.0
			if not s.iniciar(t):
				ok(false, "%s %s: dispara segurando" % [f, t])
				continue
			await esperar(0.9)
			var g := vivo_de(t)
			if OS.get_environment("SOP_DEPURAR") != "":
				print("DEP ", g, " ", g.get_script().resource_path if g != null else "", " ret=", g.retencao if g != null else "?", " t=", g.t if g != null else -1.0, " fim=", g._fim_em if g != null else -1.0)
			ok(g != null and g.retido and a.hits == 0, "%s %s: armado enquanto a tecla está presa (retido=%s, acertos=%d)" % [f, t, g != null and g.retido, a.hits])
			ok(jogador.has_meta("akg_retido") and str(jogador.get_meta("custom_pose", "")) != "", "%s %s: o corpo fica na pose de preparo" % [f, t])
			s.soltar(t)
			await esperar(0.1)
			ok(not jogador.has_meta("akg_retido") and (not is_instance_valid(g) or not g.retido), "%s %s: a soltura dispara" % [f, t])
			ok(s.segurando == "" and not s.paralisa(), "%s %s: o jogador volta a andar depois de soltar" % [f, t])
			await esperar(5.5)                              # os campos dos Lobos duram até 5 s e sujariam a próxima medida
		await preparar()
	# teto: sem soltar, sai sozinho; e a carga cheia reforça o dano
	await equipar("neko_neko_leopard")
	d = s._horizontal()
	lado = Vector3(-d.z, 0.0, d.x)
	await preparar()
	var toque := alvo(2.0)
	await quadros(2)
	usar("Z")
	await esperar(2.0)
	var dano_do_toque: float = toque.recebido
	await preparar()
	var cheio := alvo(2.0)
	await quadros(2)
	s.iniciar("Z")
	await esperar(4.5)
	ok(cheio.hits > 0 and not jogador.has_meta("akg_retido"), "sem soltar, o golpe sai sozinho no teto")
	ok(dano_do_toque > 0.0 and absf(cheio.recebido - dano_do_toque) < 1.0, "segurar não muda o dano (toque %.1f, segurado %.1f)" % [dano_do_toque, cheio.recebido])
	# a fruta é reequipada com a tecla presa (virada do dia): nada pode ficar armado
	await preparar()
	jogador.energy = 3000.0
	s.iniciar("Z")
	await esperar(0.4)
	ok(jogador.has_meta("akg_retido"), "armado antes de reequipar")
	modo.equipar_fruta(jogador, "uo_uo_seiryu")             # outra fruta: o controlador antigo some
	await quadros(30)
	ok(not jogador.has_meta("akg_retido") and get_nodes_in_group("golpe_de_akuma").is_empty(), "reequipar no meio solta tudo")
	c = jogador.get_node("FrutaMinePiece")
	s = c.akuma
	await preparar()
	ok(get_nodes_in_group("golpe_de_akuma").is_empty(), "nada sobra na cena")
	print("test_segurar_zoans: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
