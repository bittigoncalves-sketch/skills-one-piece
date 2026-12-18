extends SceneTree
## SONDA DO CO-OP (06/12/2026) — HOST de Yami/Mori/Riki NATIVAS (SOP_FRUTA, SOP_TECLA): o C (Buraco Negro) do convidado roda no SERVIDOR: fere, PUXA o inimigo e tira blocos da grade do host.
##   godot --headless --path . --script tools/dev_tests/net_historia_yami_host_probe.gd &
##   (depois) godot --headless --path . --script tools/dev_tests/net_historia_yami_client_probe.gd
var falhas := 0
var FRUTA := OS.get_environment("SOP_FRUTA") if OS.get_environment("SOP_FRUTA") != "" else "yami_yami"
var TECLA := OS.get_environment("SOP_TECLA").to_upper() if OS.get_environment("SOP_TECLA") != "" else "C"

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func vazias(centro: Vector3i) -> int:
	var q := 0
	for x in range(centro.x - 20, centro.x + 21):
		for z in range(centro.z - 20, centro.z + 21):
			for y in range(centro.y - 3, centro.y + 2):
				var p := (Vector3(x, y, z) + Vector3.ONE * 0.5) * GradeVoxel.BLOCO
				var g := SunaAcerto.grade(current_scene.get_tree(), p)
				if g != null and g.obter(Vector3i(x, y, z)) == GradeVoxel.AR:
					q += 1
	return q

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_host_yami.json")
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
	var fonte := GDScript.new()
	fonte.source_code = "extends CharacterBody3D\nvar golpes := 0.0\nvar health := 100000.0\nfunc _ready():\n\tadd_to_group(AlvosDeGolpe.GRUPO)\n\tcollision_layer = 1\n\tcollision_mask = 1\n\tvar c := CollisionShape3D.new()\n\tvar s := CapsuleShape3D.new()\n\ts.radius = 0.4\n\ts.height = 1.7\n\tc.shape = s\n\tadd_child(c)\nfunc _physics_process(dt):\n\tvelocity.y -= 25.0 * dt\n\tvelocity.x *= 0.95\n\tvelocity.z *= 0.95\n\tmove_and_slide()\nfunc take_damage(a, _o = Vector3.ZERO, _k = Vector3.ZERO, _h = 0.0):\n\tgolpes += a\n\thealth -= a\n"
	fonte.reload()
	var centro: Vector3 = pc.global_position
	var yaw_frente := Vector3(0, 0, -1)
	var alvo := CharacterBody3D.new()
	alvo.set_script(fonte)
	alvo.name = "AlvoYamiCoop"
	current_scene.add_child(alvo)
	var ponto_c: Vector3 = centro + yaw_frente * 6.5 + Vector3(0, 1.2, 0)
	alvo.global_position = centro + yaw_frente * 6.5 + Vector3(5.0, 0.2, 0)
	if TECLA == "V":          # V: em volta do conjurador (centro = ele)
		ponto_c = centro + Vector3(0, 1.5, 0)
		alvo.global_position = centro + Vector3(0, 0.2, -4.0)
	elif TECLA == "C" and FRUTA == "riki_riki":      # pisão: esfera de 6,5 m em volta de quem pisa
		alvo.global_position = centro + Vector3(0, 0.2, -3.0)
	elif TECLA != "C":        # Z/X: à frente
		alvo.global_position = centro + yaw_frente * (float(OS.get_environment("SOP_ALVO")) if OS.get_environment("SOP_ALVO") != "" else 5.0) + Vector3(0, 0.2, 0)
	var c0 := GradeVoxel.celula_em(centro)
	var c_ini := GradeVoxel.celula_em(centro)
	if get_nodes_in_group(GradeVoxel.GRUPO).is_empty():      # o mapa de teste não tem mundo voxel no host: chão de grama sob o convidado
		var g := GradeVoxel.new()
		current_scene.add_child(g)
		g.preencher(Vector3i(c_ini.x - 20, c_ini.y - 1, c_ini.z - 20), Vector3i(c_ini.x + 20, c_ini.y - 1, c_ini.z + 20), GradeVoxel.GRAMA)
	var grades := get_nodes_in_group(GradeVoxel.GRUPO)
	print("HOST: grades no grupo = %d; célula abaixo do convidado = %d (centro %s)" % [grades.size(), (SunaAcerto.grade(self, centro).obter(c0 + Vector3i.DOWN) if SunaAcerto.grade(self, centro) != null else -1), str(centro)])
	var antes := vazias(c0)
	var d0 := Vector2(alvo.global_position.x - ponto_c.x, alvo.global_position.z - ponto_c.z).length()
	print("HOST: antes — vazias %d, distância do alvo ao centro do buraco %.2f" % [antes, d0])
	var barreira := OS.get_environment("SOP_BARRIER")
	if barreira != "":
		var arquivo := FileAccess.open(barreira, FileAccess.WRITE)
		arquivo.store_string("pronto")
		arquivo.close()
	var dmin := d0
	var desl := 0.0
	var execs := {}
	var v_dentro := 0.0      # maior velocidade do alvo EM DIREÇÃO ao centro (o boneco pode ficar preso em geometria do mapa de teste)
	var capturado := false
	var lancado := false
	var fragmentos_ejetados := false
	for i in 1500:
		await physics_frame
		capturado = capturado or (alvo.has_meta("captura_vento") and alvo.process_mode == Node.PROCESS_MODE_DISABLED)
		lancado = lancado or alvo.has_meta("arremesso_vento")
		var d := Vector2(alvo.global_position.x - ponto_c.x, alvo.global_position.z - ponto_c.z).length()
		dmin = minf(dmin, d)
		var rumo := Vector2(ponto_c.x - alvo.global_position.x, ponto_c.z - alvo.global_position.z)
		if rumo.length() > 0.05:
			v_dentro = maxf(v_dentro, Vector2(alvo.velocity.x, alvo.velocity.z).dot(rumo.normalized()))
		desl = maxf(desl, centro.distance_to(pc.global_position))
		for e in current_scene.get_children():
			if (e.get_script() != null and e.get_script().get_global_name() == "AkumaEfeito"):
				execs[str(e.name)] = true
				fragmentos_ejetados = fragmentos_ejetados or not e.find_children("FragmentoEjetado*", "MeshInstance3D", true, false).is_empty()
				if OS.get_environment("SOP_DEPURA") != "" and i % 25 == 0:
					print("   q%d alvo=%s vel=%s convidado=%s" % [i, str(alvo.global_position.snapped(Vector3.ONE * 0.1)), str(alvo.velocity.snapped(Vector3.ONE * 0.1)), str(pc.global_position.snapped(Vector3.ONE * 0.1))])
		for golpe in get_nodes_in_group("golpe_de_akuma"):          # golpes próprios (13/12): a classe é o efeito
			execs[str(golpe.name)] = true
		if i > (900 if TECLA == "V" else 400) and float(alvo.get("golpes")) > 0.0 and (i > 1000 or (TECLA != "V" and i > 700)):
			break
	var depois := vazias(c0)
	print("HOST: o convidado (cópia) se afastou no máx. %.2f m; executores vistos: %s" % [desl, str(execs.keys())])
	print("HOST: depois — vazias %d, menor distância %.2f, dano %.1f" % [depois, dmin, float(alvo.get("golpes"))])
	ok(not execs.is_empty(), "HOST: o efeito do golpe do convidado nasceu no servidor")
	ok(float(alvo.get("golpes")) > 0.0, "HOST: o %s do convidado causou DANO REAL no servidor (%.1f)" % [TECLA, float(alvo.get("golpes"))])
	if TECLA == "Z":
		ok(desl >= (float(OS.get_environment("SOP_ANDAR")) if OS.get_environment("SOP_ANDAR") != "" else 3.0), "HOST: o convidado SE MOVEU pela investida (a cópia dele andou %.1f m)" % desl)
	var gravidade := FRUTA == "yami_yami" and TECLA in ["C", "V"]
	if gravidade:
		ok(dmin < d0 - 1.5 or v_dentro > 8.0, "HOST: o convidado PUXOU o inimigo para o centro (%.2f → %.2f m; vel. máx. para o centro %.1f m/s)" % [d0, dmin, v_dentro])
	if gravidade:
		ok(depois > antes, "HOST: o C do convidado tirou blocos da grade do servidor (%d → %d vazias)" % [antes, depois])
	if FRUTA == "yami_yami" and TECLA == "C":
		ok(capturado, "HOST: o alvo ficou imobilizado pelo Buraco Negro")
		ok(lancado, "HOST: o alvo foi liberado pela explosão")
		ok(fragmentos_ejetados, "HOST: o estouro devolveu visualmente fragmentos dos blocos sugados")
	print("HOST_VAZIAS_DELTA=%d" % (depois - antes))
	for i in 600:
		await physics_frame
	print("net_historia_yami_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
