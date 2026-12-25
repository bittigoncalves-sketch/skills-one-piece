extends SceneTree
## CUSTO DE CPU da fauna e dos eventos da Dawn (04/12/2026), headless: tempo de _process e _physics_process por quadro no mapa real,
## jogador no meio da ilha. Não mede GPU (headless não desenha) — só a IA/física dos bichos que a meta acrescentou.
func _init() -> void: _r.call_deferred()
func fr(n: int) -> void:
	for i in n: await physics_frame

func _amostra(rotulo: String, n := 600) -> void:
	var proc := 0.0
	var fis := 0.0
	var pico := 0.0
	var picos := []
	var jog: Node3D = get_first_node_in_group("player")
	var t_ant := Time.get_ticks_usec()
	for i in n:
		jog.set("health", 1.0e6)                    # protegido a cada quadro (a progressão repõe a vida máxima ao trocar de ilha)
		await physics_frame
		var agora := Time.get_ticks_usec()
		var f := (agora - t_ant) / 1000.0           # tempo REAL entre quadros de física (o monitor do Godot só atualiza 1×/s)
		t_ant = agora
		proc += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		fis += f
		pico = maxf(pico, f)
		if f > 16.0:
			picos.append("q%d=%.0f" % [i, f])
	var bichos := 0
	var ativos := 0
	for a in get_nodes_in_group("animais"):
		if str(a.get("especie")).begins_with("dawn_animal_"):
			bichos += 1
			if a.is_physics_processing():
				ativos += 1
	print("    vida do jogador %.0f, ilha %s" % [float(get_first_node_in_group("player").get("health")), current_scene.call("ilha_povoada")])
	print("CPU %-26s processo %.2f ms  física %.2f ms (pico %.2f)  bichos da Dawn %d (com física %d)" % [rotulo, proc / n, fis / n, pico, bichos, ativos])
	print("    quadros > 16 ms: %d %s" % [picos.size(), str(picos.slice(0, 12))])

func _r() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_cpu_fauna_dawn.json")
	root.get_node("GameFlow").start_story()
	await fr(240)
	var p: Node3D = get_first_node_in_group("player")
	var ev: EventosDaDawn = current_scene.get("eventos_da_dawn")
	ev.agenda_ligada = false
	# Jogador protegido: no nível 1 (24 de vida) o chefe/lobos o matavam durante a medição e o renascer na Ilha Inicial
	# trocava a ilha povoada — o pico medido era dessa troca, não do evento (04/12/2026).
	p.set("max_health", 1.0e6)
	p.set("health", 1.0e6)
	await _amostra("ilha inicial (referência)")
	p.global_position = ev.ponto(Vector2(0, -60)) + Vector3.UP * 2.0
	await fr(1200)
	await _amostra("Dawn, sem evento")
	for id in ["javali_rei", "estouro"]:
		var t0 := Time.get_ticks_usec()
		ev.forcar(id)
		print("INICIO %s: %.1f ms" % [id, (Time.get_ticks_usec() - t0) / 1000.0])
		await fr(1)
		await _amostra("Dawn + " + id)
		ev._terminar()
		await fr(200)
	current_scene.get("ciclo_dia_noite").definir_hora(23.0)
	ev.noite_forcada = 1
	var t1 := Time.get_ticks_usec()
	ev.forcar("matilha")
	print("INICIO matilha: %.1f ms" % ((Time.get_ticks_usec() - t1) / 1000.0))
	await fr(1)
	await _amostra("Dawn + matilha (noite)")
	ev._terminar()
	await fr(200)
	await _amostra("Dawn, sem evento (de novo)")
	modo.set("progresso_forcado", "")
	quit()
