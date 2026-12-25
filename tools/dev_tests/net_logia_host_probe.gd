extends SceneTree
## SONDA DE REDE (02/12/2026) — HOST: a mecânica única das logias (Goro/Pika/Moku) roda no SERVIDOR e manda só a APRESENTAÇÃO ao convidado.
##   godot --headless --path . --script tools/dev_tests/net_logia_host_probe.gd &
##   godot --headless --path . --script tools/dev_tests/net_logia_client_probe.gd      (suba DEPOIS do host)
## O host dispara 4 acertos do Goro (descarga), 3 do Moku (fumaça) e 2 da Pika (eco) com o jogador do convidado como autor.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://net_logia_host.json")
	root.get_node("GameFlow").create_room_historia()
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
	var pc = jogadores.get_node_or_null(convidado)
	for i in 600:
		await physics_frame        # o convidado termina de equipar e abrir o RPC
	var ctl = pc.get_node_or_null("FrutaMinePiece")
	ok(ctl != null and ctl.has_method("mostrar_logia"), "HOST: o controlador do convidado sabe replicar as logias")
	var fonte := GDScript.new()
	fonte.source_code = "extends StaticBody3D\nvar health := 100000.0\nfunc take_damage(a, _o = Vector3.ZERO, _k = Vector3.ZERO, _h = 0.0):\n\thealth -= a\n"
	fonte.reload()
	var alvo := StaticBody3D.new()
	alvo.set_script(fonte)
	alvo.add_to_group("enemy")
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.2, 3.0, 1.2)
	forma.shape = caixa
	alvo.add_child(forma)
	current_scene._raiz_do_mapa.add_child(alvo)
	alvo.global_position = (pc as Node3D).global_position + Vector3(0, 0, -4)
	var M = load("res://src/combat/frutas_mine_piece/mecanica_logia.gd")
	pc.set("current_fruit_id", M.GORO)
	for i in 4:
		M.ao_ferir(pc, alvo, 10.0, alvo.global_position)
		for k in 12:
			await physics_frame      # espaçado: o indicador de cada carga precisa viver ao menos um quadro no convidado
	await create_timer(2.0).timeout
	pc.set("current_fruit_id", M.MOKU)
	for i in 3:
		M.ao_ferir(pc, alvo, 10.0, alvo.global_position)
		for k in 12:
			await physics_frame
	await create_timer(2.0).timeout
	pc.set("current_fruit_id", M.PIKA)
	for i in 2:
		M.ao_ferir(pc, alvo, 10.0, alvo.global_position)
		for k in 12:
			await physics_frame
	var VF = load("res://src/combat/frutas_mine_piece/vfx_fruta_mine_piece.gd")
	VF.som(pc, "res://assets/mine_piece/frutas/pika/sons/pika_yasakani_disparo.wav", (pc as Node3D).global_position, 1.0)
	ok(alvo.health < 100000.0, "HOST: o dano das mecânicas foi aplicado no servidor (%.0f)" % (100000.0 - alvo.health))
	await create_timer(6.0).timeout
	print("net_logia_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
