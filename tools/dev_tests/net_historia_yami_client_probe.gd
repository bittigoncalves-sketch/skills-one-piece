extends SceneTree
## SONDA DO CO-OP (06/12/2026) — CONVIDADO de Yami/Mori/Riki NATIVAS: solta o C e confere que a SUA cópia da grade também perdeu blocos (réplica pela semente).
## Suba DEPOIS do host.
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
	modo.set("progresso_forcado", "user://coop_cliente_yami.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", FRUTA)
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	for i in 3000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto:
			break
	var eu = null
	for i in 600:
		await physics_frame
		eu = current_scene.jogador_local()
		if eu != null and eu.perfil_de_frutas != null:
			break
	ok(eu != null and str(eu.get("current_fruit_id")) == FRUTA, "CONVIDADO: nasceu com a fruta nativa (%s)" % (str(eu.get("current_fruit_id")) if eu != null else "?"))
	for i in 400:
		await physics_frame
	var barreira := OS.get_environment("SOP_BARRIER")
	if barreira != "":
		for i in 6000:
			if FileAccess.file_exists(barreira):
				break
			await physics_frame
		if not FileAccess.file_exists(barreira):
			ok(false, "CONVIDADO: o host não concluiu a preparação")
			quit(1)
			return
	if OS.get_environment("SOP_TESTE_MOV") != "":
		var q0: Vector3 = eu.global_position
		eu.global_position = q0 + Vector3(4, 0, 0)
		for i in 30:
			await physics_frame
		print("CONVIDADO: teleporte de 4 m → depois de 30 quadros estou a %.2f m do ponto inicial" % q0.distance_to(eu.global_position))
		q0 = eu.global_position
		eu.velocity = Vector3(0, 0, -10)
		await physics_frame
		print("CONVIDADO: velocity setada; após 1 quadro vel=%s pos moveu %.3f" % [str(eu.velocity), q0.distance_to(eu.global_position)])
		print("CONVIDADO: protegido=%s livre=%s capturado_vento=%s" % [str(ConversaComNpc.protegido(eu)), str(eu.corpo_livre_para_golpe()), str(eu.esta_capturado_pelo_vento())])
		var ms := {}
		for m in eu.get_meta_list():
			ms[m] = eu.get_meta(m)
		print("CONVIDADO: metas=%s" % str(ms).left(500))
		print("CONVIDADO: grupos=%s mov_ok=%s" % [str(eu.get_groups()), str(eu.get("capacidades").can_move) if eu.get("capacidades") != null and "can_move" in eu.get("capacidades") else "?"])
		print("CONVIDADO: process_mode=%s physics_proc=%s can_process=%s" % [str(eu.process_mode), str(eu.is_physics_processing()), str(eu.can_process())])
		quit(0)
		return
	var c0 := GradeVoxel.celula_em(eu.global_position)
	var antes := vazias(c0)
	eu.set("_yaw", 0.0)
	print("CONVIDADO: pitch da câmera antes = %.3f" % float(eu.get("_pitch")))
	eu.set("_pitch", 0.0)
	eu.call("_update_pivot")
	var ctrl = eu.get_node_or_null("FrutaMinePiece")               # a tecla vai ao servidor por `_pedir` (como a Suna)
	var nativa := ctrl != null and ctrl.get("akuma") != null
	ok(ctrl != null, "CONVIDADO: o controlador existe (módulo nativo: %s)" % nativa)
	var p_ini: Vector3 = eu.global_position
	ctrl._pedir("tecla_" + TECLA.to_lower(), true)
	var presa := int(OS.get_environment("SOP_SEGURAR")) if OS.get_environment("SOP_SEGURAR") != "" else 3      # quadros com a tecla presa
	for i in presa:
		await physics_frame
	if presa > 30:
		ok(eu.has_meta("akg_retido"), "CONVIDADO: vê o próprio golpe armado enquanto segura")
	ctrl._pedir("tecla_" + TECLA.to_lower(), false)
	if presa > 30:
		for i in 30:
			await physics_frame
		ok(not eu.has_meta("akg_retido") and not (nativa and ctrl.akuma.paralisa()), "CONVIDADO: soltou e voltou a andar")
	var depois := antes
	var desl := Vector2(eu.global_position.x - p_ini.x, eu.global_position.z - p_ini.z).length()
	var execs := {}
	var viu_espaguete := false
	for i in (1300 if TECLA == "V" else 900):
		await physics_frame
		if FRUTA == "yami_yami" and TECLA == "C":
			var espelho = current_scene.get_node_or_null("EspelhoDeEntidades")
			if espelho != null:
				for fantoche in espelho.alvos_visuais_de_combate():
					if "AlvoYamiCoop" in str(fantoche.get_meta("chave_coop", "")):
						for mesh in fantoche.find_children("*", "MeshInstance3D", true, false):
							if not (mesh as Node3D).basis.is_equal_approx(Basis.IDENTITY):
								viu_espaguete = true
		desl = maxf(desl, p_ini.distance_to(eu.global_position))
		for e in current_scene.get_children():
			if (e.get_script() != null and e.get_script().get_global_name() == "AkumaEfeito") and not execs.has(e.name):
				execs[e.name] = i
				print("CONVIDADO: efeito %s (sem dano) nasceu no quadro %d" % [e.name, i])
		for golpe in get_nodes_in_group("golpe_de_akuma"):
			if not execs.has(golpe.name):
				execs[golpe.name] = i
				print("CONVIDADO: golpe %s (com_dano=%s) nasceu no quadro %d" % [golpe.name, str(golpe.com_dano), i])
		if i % 30 == 0:
			depois = vazias(c0)
	print("CONVIDADO: vazias %d → %d; me afastei no máx. %.2f m" % [antes, depois, desl])
	ok(not execs.is_empty(), "CONVIDADO: a minha cópia do efeito apareceu (visual, sem dano)")
	if TECLA == "Z":
		ok(desl >= (float(OS.get_environment("SOP_ANDAR")) if OS.get_environment("SOP_ANDAR") != "" else 3.0), "CONVIDADO: o MEU corpo correu pela investida (%.1f m)" % desl)
	if FRUTA == "yami_yami" and TECLA in ["C", "V"]:
		ok(depois > antes, "CONVIDADO: a MINHA cópia da grade também perdeu blocos (%d → %d)" % [antes, depois])
	if FRUTA == "yami_yami" and TECLA == "C":
		ok(viu_espaguete, "CONVIDADO: o fantoche do inimigo foi alongado durante o campo")
	print("CLIENTE_VAZIAS_DELTA=%d" % (depois - antes))
	for i in 600:
		await physics_frame
	print("net_historia_yami_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
