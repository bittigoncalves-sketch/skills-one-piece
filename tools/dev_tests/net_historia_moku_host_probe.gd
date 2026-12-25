extends SceneTree
## SONDA DO CO-OP (02/12/2026) — HOST da MOKU nova: o que o convidado pede (SOP_TECLA=Z/X/C/V/F) roda no SERVIDOR.
##   SOP_TECLA=C godot --headless --path . --script tools/dev_tests/net_historia_moku_host_probe.gd &
##   SOP_TECLA=C godot --headless --path . --script tools/dev_tests/net_historia_moku_client_probe.gd
## Z/X/C/V: anel de "inimigos" a 3, 6 e 12 m conta o dano real. C: o corpo do convidado vira fumaça (meta) no servidor.
## F: a forma de fumaça liga no servidor, drena energia e desliga sozinha pelo limite de tempo.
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
	modo.set("progresso_forcado", "user://coop_host_moku.json")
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
	for dist in [3.0, 6.0, 12.0]:
		for ang in 24:
			var d := StaticBody3D.new()
			d.set_script(fonte)
			d.name = "anel_%d" % n
			n += 1
			d.add_to_group("enemy")
			var forma := CollisionShape3D.new()
			var caixa := BoxShape3D.new()
			caixa.size = Vector3(1.2, 3.0, 1.2)
			forma.shape = caixa
			d.add_child(forma)
			current_scene._raiz_do_mapa.add_child(d)
			d.global_position = centro + Vector3(cos(ang * TAU / 24.0), 0.0, sin(ang * TAU / 24.0)) * dist
			anel.append(d)
	var tecla := OS.get_environment("SOP_TECLA").to_upper() if OS.get_environment("SOP_TECLA") != "" else "C"
	if tecla == "CEGO":
		await _cego(pc)
		return
	var dano := 0.0
	var rodou := false
	var c_fumaca := false
	var f_ligou := false
	var f_desligou := false
	var energia_min := INF
	var v_movido := false
	var limite := 1500 if tecla != "F" else int((MokuRegras.F_DURACAO + 6.0) * 60.0)
	for i in limite:
		await physics_frame
		var cc = pc.get_node_or_null("FrutaMinePiece") if is_instance_valid(pc) else null
		var m = cc.get("moku") if cc != null else null
		if m != null and (m.segurando != "" or m.investida > 0.0):
			rodou = true
		if m != null and tecla == "V" and is_instance_valid(m.ultimo) and not v_movido:
			v_movido = true                  # o V cai no chão mirado (até 26 m): o anel vai para onde a nuvem nasceu
			var cv: Vector3 = m.ultimo.global_position
			for k in anel.size():
				var d: Node3D = anel[k]
				var r := 2.0 + 10.0 * float(k % 3) / 2.0
				d.global_position = Vector3(cv.x, centro.y, cv.z) + Vector3(cos(k * 0.7), 0.0, sin(k * 0.7)) * r
		if is_instance_valid(pc) and pc.get_meta("moku_c_fumaca", false):
			c_fumaca = true
		if m != null and m.corpo.ativo:
			f_ligou = true
			energia_min = minf(energia_min, pc.energy)
		elif f_ligou:
			f_desligou = true
		dano = 0.0
		for d in anel:
			dano += float(d.get("golpes"))
		if tecla in ["Z", "X", "C"] and dano > 0.0 and i > 200:
			break
		if tecla == "F" and f_desligou:
			break
	print("HOST: tecla %s, dano no anel = %.1f, corpo em fumaça no C = %s, F ligou/desligou = %s/%s" % [tecla, dano, c_fumaca, f_ligou, f_desligou])
	if tecla == "F":
		ok(f_ligou, "HOST: o F do convidado ligou a forma de fumaça no servidor")
		ok(f_desligou, "HOST: a forma desligou sozinha pelo limite de %.0f s" % MokuRegras.F_DURACAO)
	else:
		ok(rodou or dano > 0.0, "HOST: a Moku do convidado rodou no servidor")
		ok(dano > 0.0, "HOST: a técnica %s do convidado causou DANO REAL no servidor (%.1f)" % [tecla, dano])
		if tecla == "C":
			ok(c_fumaca, "HOST: no C o corpo do convidado virou fumaça também no servidor")
	for i in 900:                       # o convidado ainda está medindo: sair cedo derruba a sessão dele no meio
		await physics_frame
	print("net_historia_moku_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)


## CEGO: o HOST (outro jogador) solta um V da Moku em cima do convidado pelo caminho real (`_lancar` + evento "soltar").
## Quem confere é o convidado, com tela: a nuvem de OUTRO deve deixar a tela dele quase branca.
func _cego(pc: Node3D) -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	var hp: Node3D = current_scene.get_node("Players").get_node("1")
	var prog = current_scene.get("progressao")
	prog.fruta = "moku_moku"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	physics_frame.connect(func() -> void:
		if is_instance_valid(hp): hp.capacidades.can_use_fruit = true)
	modo.equipar_fruta(hp, "moku_moku")
	for i in 60:
		await physics_frame
	var m = hp.get_node("FrutaMinePiece").get("moku")
	ok(m != null, "HOST: o anfitrião está com a Moku")
	for i in 200:                                  # o convidado já está pronto e com tela
		await physics_frame
	m = hp.get_node("FrutaMinePiece").get("moku")      # o controlador da fruta é recriado depois de equipar: pegar de novo
	var alvo: Vector3 = pc.global_position
	var ponto := Vector3(alvo.x, alvo.y - 1.0, alvo.z)
	var d: Vector3 = (ponto - hp.global_position).normalized()
	m.ultimo = m._lancar("V", hp, d, ponto, true)
	m.controlador.mostrar_moku("soltar", {"tecla": "V", "dir": d, "ponto": ponto})
	ok(is_instance_valid(m.ultimo), "HOST: V do anfitrião lançado sobre o convidado")
	for i in 120:
		await physics_frame
	var veu := root.get_node_or_null("MokuVeu")
	var forca_host: float = float(veu.get("_forca")) if veu != null else 0.0
	print("HOST: CEGO — força do véu NO ANFITRIÃO (dono do V, fora da nuvem ou dentro) = %.2f" % forca_host)
	if DisplayServer.get_name() != "headless":
		ok(forca_host <= 0.16, "HOST: o dono do V NÃO fica cego (%.2f)" % forca_host)
		var arq := OS.get_environment("SOP_FOTO_HOST")
		if arq != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(arq)
	for i in 780:
		await physics_frame
	print("net_historia_moku_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
