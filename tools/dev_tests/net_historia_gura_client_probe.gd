extends SceneTree
## SONDA DO CO-OP (01/12/2026) — CONVIDADO da GURA: pede a técnica (SOP_TECLA, Z por padrão) e confere que os EFEITOS VISUAIS chegam pela rede
## (cópias `GuraEfeito` sem dano) e, no V, que os blocos quebrados pelo servidor somem também na grade DELE. Suba DEPOIS do host.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func efeitos_visuais() -> int:
	var total := 0
	for no in current_scene.get_children():
		if no.get_script() != null and no.get_script().get_global_name() == "GuraEfeito":
			total += 1
	return total

## Células vazias na camada y=0..1 em volta de `centro` (40×40), cada uma na grade que a contém (o mundo real tem várias).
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
	modo.set("progresso_forcado", "user://coop_cliente_gura.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", "gura_gura")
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
	ok(eu != null and eu.perfil_de_frutas != null, "CONVIDADO: nasceu com a Gura equipada")
	print("CONVIDADO AUTORIDADE jogador=%d sync=%d" % [eu.get_multiplayer_authority(), eu.get_node("Sync").get_multiplayer_authority()])
	for i in 300:
		await physics_frame
	var ctrl = eu.get_node_or_null("FrutaMinePiece")
	ok(ctrl != null and ctrl.get("gura") != null, "CONVIDADO: o controlador da fruta tem a Gura")
	var tecla := OS.get_environment("SOP_TECLA").to_upper() if OS.get_environment("SOP_TECLA") != "" else "Z"
	# O convidado tem o terreno REAL (várias grades, uma por ilha): o evento "bloco" quebra o bloco na grade que o contém.
	# Mede o mundo dele: células vazias na altura do chão, ao redor do jogador, antes e depois.
	var base := Vector3i.ZERO
	var antes := 0
	if tecla == "V":
		base = GradeVoxel.celula_em(eu.global_position)
		antes = vazias(base)
	ctrl._pedir("tecla_" + tecla.to_lower(), true)
	for i in 60:
		await physics_frame
	ctrl._pedir("tecla_" + tecla.to_lower(), false)
	var maximo := 0
	var quebrados := 0
	for i in (1500 if tecla == "V" else 600):
		await physics_frame
		maximo = maxi(maximo, efeitos_visuais())
		if tecla == "V" and i % 20 == 0:
			quebrados = maxi(quebrados, vazias(base) - antes)
		if tecla == "V" and i > 500 and maximo > 0 and quebrados > 0:
			break
	print("CONVIDADO: tecla %s, cópias visuais da Gura vistas (máx.) = %d, blocos quebrados no mundo local = %d (vazias antes %d)" % [tecla, maximo, quebrados, antes])
	ok(maximo > 0, "CONVIDADO: os efeitos visuais da Gura chegaram pela rede (%d)" % maximo)
	if tecla == "V":
		ok(quebrados > 0 and quebrados <= 24, "CONVIDADO: os blocos quebrados pelo servidor sumiram também no mundo do convidado, com teto de 24 (%d)" % quebrados)
		var registros: Array[Dictionary] = []
		for no in get_nodes_in_group(GradeVoxel.GRUPO):
			var grade := no as GradeVoxel
			if grade == null:
				continue
			for celulas: Dictionary in grade._blocos_de_fruta.values():
				for cel: Vector3i in celulas:
					registros.append({"grade": grade, "celula": cel, "valor": int(celulas[cel])})
		ok(not registros.is_empty(), "CONVIDADO: os blocos recebidos têm registros de reposição")
		eu.global_position += Vector3(160, 30, 160)
		eu.velocity = Vector3.ZERO
		eu.set_physics_process(false)            # não cair/respawnar durante a medição de distância
		for i in 1800:
			await physics_frame
			if i in [0, 300, 900, 1799]:
				print("CONVIDADO REPOSIÇÃO i=%d registros=%d jogadores=%s" % [i, registros.size(), str(get_nodes_in_group("player").map(func(p): return [str(p.name), p.global_position]))])
			if registros.all(func(r: Dictionary) -> bool: return is_instance_valid(r.grade) and r.grade.obter(r.celula) == int(r.valor)):
				break
		ok(not registros.is_empty() and registros.all(func(r: Dictionary) -> bool: return is_instance_valid(r.grade) and r.grade.obter(r.celula) == int(r.valor)),
			"CONVIDADO: seus blocos voltam quando os jogadores se afastam")
	print("net_historia_gura_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
