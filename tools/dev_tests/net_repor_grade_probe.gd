extends SceneTree
## Host e cliente em processos separados; o teste espelha posições de propósito.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	await process_frame
	var host := OS.get_environment("SOP_REPOR_ROLE") == "host"
	var porta := int(OS.get_environment("SOP_REPOR_PORTA")) if not OS.get_environment("SOP_REPOR_PORTA").is_empty() else 24628
	var mundo := Node3D.new()
	mundo.name = "MundoTeste"
	root.add_child(mundo)
	current_scene = mundo
	var grade := GradeVoxel.new()
	grade.name = "Grade"
	mundo.add_child(grade)
	grade.set_process(false)
	grade.definir(Vector3i.ZERO, TiposDeBloco.PEDRA)
	var j1 := Node3D.new()
	j1.name = "Anfitriao"
	j1.add_to_group("player")
	mundo.add_child(j1)
	j1.position = Vector3(0, 1, 0)
	var j2 := Node3D.new()
	j2.name = "Convidado"
	j2.add_to_group("player")
	mundo.add_child(j2)
	j2.position = Vector3(2, 1, 0)
	var probe = load("res://tools/dev_tests/fixtures/repor_grade_rpc.gd").new()
	probe.name = "ReporRPC"
	probe.grade = grade
	probe.anfitriao = j1
	probe.convidado = j2
	root.add_child(probe)
	var peer := ENetMultiplayerPeer.new()
	if host:
		peer.set_bind_ip("127.0.0.1")
	var erro := peer.create_server(porta, 2) if host else peer.create_client("127.0.0.1", porta)
	if erro != OK:
		push_error("Falha ao abrir ENet: %s" % error_string(erro))
		quit(1)
		return
	root.multiplayer.multiplayer_peer = peer
	if host:
		print("REPOR_REDE_HOST_PRONTO")
	else:
		root.multiplayer.connected_to_server.connect(probe.comecar_como_cliente)
		root.multiplayer.connection_failed.connect(func() -> void: push_error("Falha na conexão"); quit(1))
	await create_timer(35.0).timeout
	push_error("Tempo esgotado no teste de rede")
	quit(1)
