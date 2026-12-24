extends SceneTree
## Lado CONVIDADO de net_historia_navio_host_probe.gd.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c: falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente_navio.json")
	root.get_node("GameFlow").join_room("127.0.0.1", int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565)
	for i in 2400:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado"): break
	for i in 720: await physics_frame
	var tecla := func(codigo: int, apertada: bool) -> void:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertada
		Input.parse_input_event(e)
	var acoes := current_scene.get_node("AcoesDoConvidado")
	var no_leme := false
	for i in 600:                                        # o host leva o casco até este corpo; pede o leme até ser aceito
		if i % 30 == 0 and not acoes.ativo():
			tecla.call(KEY_Y, true)
			tecla.call(KEY_Y, false)
		await physics_frame
		if acoes.ativo():
			no_leme = true
			break
	ok(no_leme, "CONVIDADO: assumiu o leme com Y")
	tecla.call(KEY_W, true)
	for i in 90: await physics_frame
	tecla.call(KEY_W, false)
	tecla.call(KEY_Y, true)
	tecla.call(KEY_Y, false)
	for i in 30: await physics_frame
	ok(not acoes.ativo() and current_scene.jogador_local().navegacao == null, "CONVIDADO: soltou o leme com Y")
	for i in 780: await physics_frame
	var espelho := current_scene.get_node_or_null("EspelhoDeEntidades")
	ok(espelho != null, "CONVIDADO: tem o espelho")
	var navio: Node = null
	var aliado: Node = null
	for n in espelho.raiz.get_children():
		var r := n.get_node_or_null("VidaCoop") as Label3D
		if r == null: continue
		var k := str(n.get_meta("chave_coop", ""))
		if k.ends_with("barco_de_teste"): navio = n
		if n.get_node_or_null("Nome") != null and str((n.get_node("Nome") as Label3D).text) == "Zoro": aliado = n
	ok(navio != null and not navio.find_children("*", "MeshInstance3D", true, false).is_empty(), "CONVIDADO: o navio do anfitrião aparece com o casco")
	if navio != null:
		var texto: String = navio.get_node("VidaCoop").text
		var partes := texto.trim_prefix("❤ ").split(" / ")
		ok(partes.size() == 2 and int(partes[0]) < int(partes[1]), "CONVIDADO: a vida do navio aparece e acompanha o dano (%s)" % texto)
	ok(aliado != null and not aliado.find_children("*", "MeshInstance3D", true, false).is_empty(), "CONVIDADO: o companheiro aparece com nome e corpo")
	if aliado != null:
		print("CONVIDADO: companheiro %s" % str(aliado.get_node("VidaCoop").text))
	var efeitos: Array = espelho.raiz.get_children().filter(func(n): return n.has_meta("efeito_coop") and n.find_children("*", "MeshInstance3D", true, false).size() > 0)
	ok(efeitos.size() == 2, "CONVIDADO: vê o tsunami e o furacão (%d)" % efeitos.size())
	for n in espelho.alvos_conhecidos():
		if n == navio or n == aliado:
			ok(false, "CONVIDADO: o golpe não escolhe navio/companheiro")
	if DisplayServer.get_name() != "headless" and navio != null:      # com display: foto do que o convidado vê
		var cam := Camera3D.new()
		current_scene.add_child(cam)
		cam.global_position = navio.global_position + Vector3(34, 26, 34)
		cam.look_at(navio.global_position + Vector3.UP * 12)
		cam.make_current()
		for i in 20: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("SOP_FOTOS") + "/10_convidado.png")
	print("net_historia_navio_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
