extends SceneTree
## SONDA DO CO-OP (30/11/2026) — HOST: a técnica Z da SUNA pedida pelo convidado causa dano REAL num inimigo do anfitrião.
##   godot --headless --path . --script tools/dev_tests/net_historia_suna_host_probe.gd      e depois      ... net_historia_suna_client_probe.gd
## Um anel de "inimigos" que contam o dano a 3 e 6 m em volta do convidado (a lâmina vai para onde ele mira).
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
	modo.set("progresso_forcado", "user://coop_host.json")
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
	ok(convidado != "", "HOST: o convidado entrou e nasceu (id %s)" % convidado)
	var fonte := GDScript.new()
	fonte.source_code = "extends StaticBody3D\nvar golpes := 0.0\nvar health := 100.0\nfunc take_damage(a, _o = Vector3.ZERO, _k = Vector3.ZERO, _h = 0.0):\n\tgolpes += a\n\thealth -= a\n"
	fonte.reload()
	var pc = jogadores.get_node_or_null(convidado)
	var centro: Vector3 = (pc as Node3D).global_position
	var anel: Array = []
	var n := 0
	for dist in [1.5, 3.0, 6.0, 20.0]:         # 1,5 m (aura do V da Magu, raio 2,2) e 20 m (sem câmera a mira cai a 20 m: chuva da Magu C, tridentes da Hie Z)
		for ang in 24:
			var d := StaticBody3D.new()
			d.set_script(fonte)
			d.name = "anel_%d" % n
			n += 1
			d.add_to_group("enemy")
			var forma := CollisionShape3D.new()                     # as skills genéricas acertam por sobreposição de corpo: o inimigo de teste precisa de colisão
			var caixa := BoxShape3D.new()
			caixa.size = Vector3(1.2, 3.0, 1.2)
			forma.shape = caixa
			d.add_child(forma)
			current_scene._raiz_do_mapa.add_child(d)
			d.global_position = centro + Vector3(cos(ang * TAU / 24.0), 0.0, sin(ang * TAU / 24.0)) * dist
			anel.append(d)
	# V (Ground Secco, SOP_TECLA=V no cliente): não dá dano, converte blocos em AREIA. Põe uma placa de PEDRA sob o convidado e conta quantos blocos viram areia.
	var modo_v := OS.get_environment("SOP_TECLA").to_upper() == "V"
	var grade: Node = null
	var placa_a := Vector3i.ZERO
	var placa_b := Vector3i.ZERO
	if modo_v:
		var arv := current_scene.get_tree()
		var gs := arv.get_nodes_in_group(&"grade_voxel")
		grade = gs[0] if gs.size() > 0 else null
		if grade == null:                                       # a fixture da baseplate não tem blocos: cria uma grade (como test_suna_suna_jogo)
			grade = load("res://src/voxel/grade_voxel.gd").new()
			current_scene.add_child(grade)
		if grade != null:
			var c0: Vector3i = grade.celula_em(centro)
			placa_a = Vector3i(c0.x - 20, c0.y - 2, c0.z - 20)
			placa_b = Vector3i(c0.x + 20, c0.y - 2, c0.z + 20)
			grade.preencher(placa_a, placa_b, 3)               # 3 = PEDRA (TiposDeBloco)
			await physics_frame
		print("HOST: grades no mundo = %d, placa de pedra em %s..%s" % [gs.size(), str(placa_a), str(placa_b)])
	var dano := 0.0
	var skills := 0
	var lamina := false
	for i in (0 if modo_v else 1500):                            # 25 s: o convidado pede o Z em ~5 s
		await physics_frame
		if is_instance_valid(pc):
			skills = maxi(skills, pc._get_skills_container().get_child_count())
			var cc = pc.get_node_or_null("FrutaMinePiece")
			if OS.get_environment("SOP_DIAG") == "1" and i % 60 == 0 and cc != null and cc.magu != null:
				print("DIAG magu t=%d ativo=%s seg=%s forma=%s monstro=%s energia=%.0f" % [i, str(cc.magu.ativo), str(cc.magu.segurando), str(cc.magu._forma_resta), str(is_instance_valid(cc.magu._monstro)), pc.energy])
			if cc != null and ((cc.suna_nova != null and cc.suna_nova.ativo) or (cc.hie != null and cc.hie.ativo) or (cc.magu != null and cc.magu.ativo)):
				lamina = true
		dano = 0.0
		for d in anel:
			dano += float(d.get("golpes"))
		if dano > 0.0:
			break
	print("HOST: efeitos na caixa de skills do convidado (máx.) = %d, dano total no anel = %.1f" % [skills, dano])
	if modo_v:
		var areia := 0
		for i in 900:                                           # a onda do V converte conforme avança e depois a areia volta: guarda o MÁXIMO visto
			await physics_frame
			if i % 15 == 0 and grade != null:
				var agora := 0
				for x in range(placa_a.x, placa_b.x + 1):
					for z in range(placa_a.z, placa_b.z + 1):
						if grade.obter(Vector3i(x, placa_a.y, z)) == 4:      # 4 = AREIA
							agora += 1
				areia = maxi(areia, agora)
		print("HOST: blocos virados em areia pelo V do convidado = %d" % areia)
		ok(areia > 0, "HOST: o V do convidado converteu blocos do mundo do anfitrião em areia (%d)" % areia)
		print("net_historia_suna_host_probe: %d falhas" % falhas)
		quit(1 if falhas > 0 else 0)
		return
	ok(lamina or dano > 0.0, "HOST: a Suna NOVA do convidado rodou no servidor (lâmina %s)" % str(lamina))
	ok(dano > 0.0, "HOST: a técnica do convidado (SOP_TECLA, Z por padrão) causou DANO REAL em inimigo do anfitrião (%.1f)" % dano)
	if OS.get_environment("SOP_DOIS") == "1":                    # 2 convidados: espera o 2º e confere que o servidor tem os 3 jogadores
		for i in 1800:
			if jogadores.get_child_count() >= 3:
				break
			await physics_frame
		ok(jogadores.get_child_count() >= 3, "HOST: com 2 convidados o servidor tem os 3 jogadores (%d)" % jogadores.get_child_count())
	print("net_historia_suna_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
