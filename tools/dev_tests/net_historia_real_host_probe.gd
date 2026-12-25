extends SceneTree
## SONDA DO CO-OP COM O MAPA REAL (30/11/2026) — LADO HOST. Suba primeiro (porta 24565 fixa), depois net_historia_real_client_probe.gd. Sem `mapa_forcado`:
## carrega a história de verdade e MOVE um inimigo real (do grupo "enemy" sob a raiz do mapa); o convidado tem de ver algum nó se mover ~4 m.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://coop_host_real.json")
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	for i in 7200:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_node_or_null("1") != null:
			break
	ok(jogadores != null and jogadores.get_node_or_null("1") != null, "HOST(real): a história de verdade carregou e o anfitrião nasceu")
	print("HOST(real): esperando o convidado...")
	var convidado := ""
	for i in 36000:
		await physics_frame
		if jogadores.get_child_count() >= 2:
			for n in jogadores.get_children():
				if n.name != &"1":
					convidado = str(n.name)
			break
	ok(convidado != "", "HOST(real): o convidado entrou (id %s)" % convidado)
	var raiz: Node3D = current_scene._raiz_do_mapa
	var inimigos: Array[Node3D] = []
	for n in get_nodes_in_group("enemy"):
		if n is Node3D and raiz.is_ancestor_of(n):
			inimigos.append(n)
	print("HOST(real): %d inimigos sob a raiz do mapa" % inimigos.size())
	ok(inimigos.size() > 0, "HOST(real): há inimigos de verdade no mapa para espelhar")
	for i in 900:                                                # o retrato completo (5 s) chega ao convidado
		await physics_frame
	if not inimigos.is_empty():
		var jc := jogadores.get_node_or_null(convidado) as Node3D
		var e := inimigos[0]
		for n in inimigos:                                          # o mais PERTO do convidado: é o que a ilha dele carregou
			if jc != null and n.global_position.distance_to(jc.global_position) < e.global_position.distance_to(jc.global_position):
				e = n
		print("HOST(real): movendo %s (a %.1f m do convidado)" % [String(raiz.get_path_to(e)), e.global_position.distance_to(jc.global_position) if jc != null else -1.0])
		var inicio := Time.get_ticks_msec()
		while jogadores.get_child_count() >= 2 and Time.get_ticks_msec() - inicio < 840000:      # vai e volta 4 m ENQUANTO o convidado estiver ligado (ele leva minutos para montar tudo)
			e.global_position += Vector3(4.0, 0.0, 0.0)
			for i in 300:
				await physics_frame
			e.global_position -= Vector3(4.0, 0.0, 0.0)
			for i in 300:
				await physics_frame
	for i in 60:
		await physics_frame
	print("net_historia_real_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
