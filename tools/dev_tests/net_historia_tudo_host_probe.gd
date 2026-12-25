extends SceneTree
## Lado anfitrião: observa no SERVIDOR o que o convidado faz (frutas, espada, guarda, canhões) e manda um prêmio de abate.
func _init() -> void:
	rodar.call_deferred()

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_host_tudo.json")
	DirAccess.remove_absolute("user://coop_host_tudo.json")
	root.get_node("GameFlow").create_room_historia()
	for i in 600: await physics_frame
	var cena: Node = current_scene
	var pc: Node = null
	for i in 36000:
		await physics_frame
		for n in cena.get_node("Players").get_children():
			if n.name != &"1": pc = n
		if pc != null: break
	ok(pc != null, "HOST: o convidado entrou")
	if pc == null:
		quit(1)
		return
	var barco: CharacterBody3D = load("res://src/historia/navios/barco.gd").new()
	barco.configurar(MapaMontador.biblioteca_em_uso(), "galeao_pirata", Vector3(12, 14, 26))
	barco.name = "barco_de_teste"
	cena._raiz_do_mapa.add_child(barco)
	barco.global_position = Vector3(40, 2, 0)
	barco.set_physics_process(false)
	var tripulacao: Array[String] = ["a", "b", "c", "d"]
	var fonte := GDScript.new()
	fonte.source_code = "extends StaticBody3D\nvar golpes := 0.0\nvar health := 1000.0\nfunc take_damage(a, _o = Vector3.ZERO, _k = Vector3.ZERO, _h = 0.0):\n\tgolpes += a\n"
	fonte.reload()
	var alvo := StaticBody3D.new()
	alvo.set_script(fonte)
	alvo.name = "alvo_de_canhao"
	alvo.add_to_group("enemy")
	cena._raiz_do_mapa.add_child(alvo)
	var frutas := {}
	var espada := false
	var guarda := false
	var piloto := false
	var premiado := false
	var t := 0
	var fantasma: Node = null
	var vida_vista := 0.0
	var golpeado := false
	var sumiu := false
	var espada_no: Node = null
	while t < 36000 and not root.multiplayer.get_peers().is_empty() and is_instance_valid(pc):
		await physics_frame
		t += 1
		if not is_instance_valid(pc): break
		if t == 600:
			premiado = true
			cena._premiar_convidados(3, 0, ["sonda"])
		var f := str(pc.current_fruit_id)
		if not f.is_empty(): frutas[f] = true
		if espada_no == null: espada_no = pc.get_node_or_null("EspadaDaHistoria")
		if espada_no != null and espada_no.ativa: espada = true
		if pc.combate_direcional != null and pc.combate_direcional.estado == 5: guarda = true
		for n in get_nodes_in_group("enemy"):
			if n.has_meta("do_convidado"):
				if fantasma == null:
					fantasma = n
					vida_vista = n.health
				elif not golpeado and t % 30 == 0 and n.global_position.distance_to(pc.global_position) < 8.0:
					golpeado = true
					n.take_damage(6.0, cena.jogador_local().global_position)
		if golpeado and not is_instance_valid(fantasma): sumiu = true
		# fase dos canhões: o convidado pede o leme; o casco vai até ele e um alvo fica no través
		if FileAccess.file_exists("user://coop_fase_canhao") and not piloto:
			barco.global_position += pc.global_position - barco.posto()
			cena._navegacao.tripulacao = tripulacao
			if barco.has_meta("piloto"):
				piloto = true
				alvo.global_position = barco.global_position + barco.global_basis.x * 20.0
	print("HOST: frutas vistas no corpo do convidado (%d): %s" % [frutas.size(), ",".join(frutas.keys())])
	ok(premiado, "HOST: mandou o prêmio de abate")
	ok(espada, "HOST: a espada do convidado está no corpo dele no servidor")
	ok(guarda, "HOST: a guarda do convidado subiu no servidor")
	ok(piloto, "HOST: o convidado assumiu o leme")
	ok(float(alvo.get("golpes")) > 0.0, "HOST: o canhão pedido pelo convidado acertou o alvo (dano %.0f)" % float(alvo.get("golpes")))
	ok(golpeado and vida_vista > 0.0, "HOST: viu o inimigo de missão do convidado e o feriu")
	ok(sumiu, "HOST: o corpo sumiu quando o inimigo do convidado saiu")
	quit(0)
