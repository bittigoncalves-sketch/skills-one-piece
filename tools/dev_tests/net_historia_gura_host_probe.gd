extends SceneTree
## SONDA DO CO-OP (01/12/2026) — HOST da GURA: a técnica pedida pelo convidado (SOP_TECLA=Z/X/C/V) dá dano REAL no servidor e, no V, quebra blocos.
##   godot --headless --path . --script tools/dev_tests/net_historia_gura_host_probe.gd &
##   SOP_FRUTA=gura_gura SOP_TECLA=Z godot --headless --path . --script tools/dev_tests/net_historia_gura_client_probe.gd
## Um anel de "inimigos" que contam o dano a 3, 6 e 12 m em volta do convidado. No V põe uma placa de PEDRA sob ele e conta os blocos que viram AR.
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
	modo.set("progresso_forcado", "user://coop_host_gura.json")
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
	var tecla := OS.get_environment("SOP_TECLA").to_upper() if OS.get_environment("SOP_TECLA") != "" else "Z"
	var grade: Node = null
	var a := Vector3i.ZERO
	var b := Vector3i.ZERO
	if tecla == "V":
		grade = load("res://src/voxel/grade_voxel.gd").new()
		current_scene.add_child(grade)
		var c0: Vector3i = grade.celula_em(centro)
		c0.y -= 1
		a = Vector3i(c0.x - 20, c0.y, c0.z - 20)
		b = Vector3i(c0.x + 20, c0.y, c0.z + 20)
		grade.preencher(a, b, 3)                                # 3 = PEDRA
		await physics_frame
	var dano := 0.0
	var efeito := false
	var quebrados := 0
	var limite := 2400 if tecla == "V" else 1500                # o V dura 5 s depois do impacto
	for i in limite:
		await physics_frame
		var cc = pc.get_node_or_null("FrutaMinePiece") if is_instance_valid(pc) else null
		if cc != null and cc.get("gura") != null and (cc.gura.segurando != "" or is_instance_valid(cc.gura.efeito)):
			efeito = true
		dano = 0.0
		for d in anel:
			dano += float(d.get("golpes"))
		if grade != null and i % 20 == 0:
			var q := 0
			for x in range(a.x, b.x + 1):
				for z in range(a.z, b.z + 1):
					if grade.obter(Vector3i(x, a.y, z)) == 0:
						q += 1
			quebrados = maxi(quebrados, q)
		if tecla != "V" and dano > 0.0:
			break
		if tecla == "V" and i > 1500 and dano > 0.0:
			break
	print("HOST: tecla %s, dano total no anel = %.1f, blocos quebrados = %d" % [tecla, dano, quebrados])
	ok(efeito or dano > 0.0, "HOST: a Gura do convidado rodou no servidor")
	ok(dano > 0.0, "HOST: a técnica %s do convidado causou DANO REAL no servidor (%.1f)" % [tecla, dano])
	if tecla == "V":
		ok(quebrados > 0 and quebrados <= 24, "HOST: o V do convidado quebrou blocos do mundo com teto de 24 (%d)" % quebrados)
	for i in 120:
		await physics_frame
	print("net_historia_gura_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
