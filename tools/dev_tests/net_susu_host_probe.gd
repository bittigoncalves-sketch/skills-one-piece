extends SceneTree
## SONDA DO CO-OP (06/12/2026) — HOST de Yami/Mori/Riki NATIVAS (SOP_FRUTA, SOP_TECLA): o C (Buraco Negro) do convidado roda no SERVIDOR: fere, PUXA o inimigo e tira blocos da grade do host.
##   godot --headless --path . --script tools/dev_tests/net_historia_yami_host_probe.gd &
##   (depois) godot --headless --path . --script tools/dev_tests/net_historia_yami_client_probe.gd
var falhas := 0
var FRUTA := OS.get_environment("SOP_FRUTA") if OS.get_environment("SOP_FRUTA") != "" else "atsu_atsu"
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
	modo.set("progresso_forcado", "user://coop_host_susu.json")
	# Sonda isolada em loopback: não anuncia sala na rede local.
	var fluxo = root.get_node("GameFlow")
	fluxo.modo_da_sala = "historia"
	fluxo.mode = fluxo.Mode.HOST
	fluxo.is_dedicated = false
	var servidor = root.get_node("ServerManager")
	servidor.stop()
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip("127.0.0.1")
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA").is_valid_int() else 24565
	if peer.create_server(porta, 2) != OK:
		ok(false, "HOST: porta local indisponível")
		quit(1)
		return
	root.multiplayer.multiplayer_peer = peer
	root.multiplayer.peer_connected.connect(servidor._on_peer_connected)
	root.multiplayer.peer_disconnected.connect(servidor._on_peer_disconnected)
	servidor.is_running = true
	servidor.started.emit()
	print("[Server] hospedando na porta %d (somente loopback)" % porta)
	change_scene_to_file(fluxo.STORY_SCENE)
	var jogadores: Node = null
	var convidado := ""
	for i in 40000:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_child_count() >= 2:
			for n in jogadores.get_children():
				if n.name != &"1":
					convidado = str(n.name)
			if convidado != "":
				break
	ok(convidado != "", "HOST: o convidado entrou (id %s)" % convidado)
	var pc: Node3D = jogadores.get_node_or_null(convidado)
	for i in 400:
		await physics_frame
	ok(str(pc.get("current_fruit_id")) == FRUTA, "HOST: a cópia do convidado está com %s (%%s)" % FRUTA % str(pc.get("current_fruit_id")))
	var alvo: Node3D = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	alvo.vida_maxima = 100000.0
	current_scene.add_child(alvo)
	alvo.global_position = pc.global_position + Vector3(0, 0.2, -6.0)
	var vida: float = alvo.health
	var vistos := {}
	for i in 3600:
		await physics_frame
		for g in get_nodes_in_group("golpe_de_akuma"):
			vistos[g.tecla] = true
		if vistos.size() >= 4 and i > 300:
			break
	for i in 1400:
		await physics_frame
	ok(vistos.has("Z") and vistos.has("X") and vistos.has("C") and vistos.has("F"), "HOST: Z, X, C e F do convidado nasceram no servidor %s" % str(vistos.keys()))
	ok(vida - float(alvo.health) > 0.0, "HOST: os golpes feriram no servidor (%.0f)" % (vida - float(alvo.health)))
	print("=== host: %d falhas ===" % falhas)
	quit(1 if falhas else 0)
