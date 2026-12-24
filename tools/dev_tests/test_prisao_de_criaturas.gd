extends SceneTree
## Prisão por técnica (`PresoNoCombo`: Mero, Soru, esgrima V, Mochi) em quem tem cérebro PRÓPRIO: feras, Gorila-rei, Javali-Rei, Harpia, selvagem e
## besta do mar (23/12/2026). Preso no meio do aviso: perde o golpe, não anda e não fere; solto, volta a lutar. Controle: livre, ele fere.
## E a pausa por dano (chefe): o relógio do golpe e o clipe param juntos.
const PROG := "user://test_prisao_de_criaturas.json"
var j: Node3D
var centro := Vector3.ZERO
var falhas := 0
var medindo := false
func _init() -> void:
	rodar.call_deferred()
func ok(c: bool, m: String) -> void:
	print("  ", "ok    " if c else "FALHA ", m)
	falhas += int(not c)
func q(n: int) -> void:
	for i in n:
		await physics_frame
func bicho(id: String, classe: String, dist: float) -> Node3D:
	var bib: BibliotecaDeModelos = MapaMontador.biblioteca_em_uso()
	var a = load(classe).new()
	var ficha := bib.ficha_de_animal(id)
	a.montar(bib, id, ficha, {"id": "s", "especie": id, "quantidade": 1, "centro": centro, "meio": Vector3(40, 30, 40), "base": Basis.IDENTITY, "ficha": ficha})
	a.position = centro + Vector3(dist, 0.5, 0)
	a.ponto_de_origem = a.position
	current_scene.add_child(a)
	a.alvo = j
	a.max_health = 100000.0
	a.health = 100000.0
	return a
func jog() -> void:
	j.global_position = centro
	j.set("velocity", Vector3.ZERO)
	j.remove_meta("damage_immune")
	if j.max_health < 1000.0 and medindo:          # o nível recalcula a vida máxima no meio da luta: isso não é dano
		j.max_health = 1000.0
		j.health = 1000.0
func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROG)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROG))
	var prog = load("res://src/historia/progressao.gd").carregar(PROG)
	prog.corpo = "masculino"
	prog.salvar(PROG)
	root.get_node("GameFlow").start_story()
	for i in 900:
		await physics_frame
		if get_first_node_in_group("player") != null: break
	await q(150)
	j = get_first_node_in_group("player")
	centro = j.global_position
	var F := "res://src/historia/bosses/feras/fera_da_ilha.gd"
	for c: Array in [["fera_urso_tigre", F, "mordida", 6.0], ["fera_tigre_elefante", F, "pisao", 6.0], ["fera_tartaruga_vaca", F, "queda", 6.0],
			["gorila_rei", "res://src/historia/bosses/gorila_rei/gorila_rei_da_ilha.gd", "giro", 3.0],
			["dawn_animal_javali_rei", "res://src/historia/dawn/eventos/javali_rei_da_ilha.gd", "pisada", 3.0]]:
		for modo_p: String in ["livre", "preso", "ferido"]:
			var a = await _novo(c)
			a.combate.iniciar(c[2], j)
			for i in 120:
				jog()
				await physics_frame
				if a.combate.etapa == "aviso": break
			await q(10)
			medindo = true
			j.max_health = 1000.0
			j.health = 1000.0
			var ap: AnimationPlayer = a.combate.get("_ap")
			if modo_p == "ferido":
				a.take_damage(10.0, centro)
				await q(2)
				var t0: float = a.combate.t
				var an0 := ap.current_animation_position
				await q(8)
				ok(a.combate.t == t0 and absf(ap.current_animation_position - an0) < 0.001, "%s ferido: vermelho e gesto param juntos (relógio %.3f→%.3f, clipe %.3f→%.3f)" % [c[0], t0, a.combate.t, an0, ap.current_animation_position])
				var retomou := false
				for i in 60:
					jog()
					await physics_frame
					retomou = retomou or (a.combate.t != t0 and ap.speed_scale > 0.0)
				ok(retomou, "%s ferido: o golpe retoma" % c[0])
			else:
				if modo_p == "preso": PresoNoCombo.prender(a, 2.0)
				var de: Vector3 = a.global_position
				var andou := 0.0
				var dano := 0.0
				for i in 115:
					jog()
					await physics_frame
					andou = maxf(andou, Vector2(a.global_position.x - de.x, a.global_position.z - de.z).length())
					dano += (1000.0 - j.health) if j.max_health >= 1000.0 else 0.0
					j.health = 1000.0
				if modo_p == "livre":
					ok(dano > 0.0, "%s livre: fere (controle, %.1f)" % [c[0], dano])
				else:
					ok(dano == 0.0 and andou < 0.2 and not a.combate.ativo(), "%s preso: não anda, não fere, perde o golpe (%.2f m, dano %.1f)" % [c[0], andou, dano])
					for i in 600:
						jog()
						await physics_frame
						dano += (1000.0 - j.health) if j.max_health >= 1000.0 else 0.0
						j.health = 1000.0
						if dano > 0.0: break
					ok(dano > 0.0, "%s solto: volta a lutar" % c[0])
			a.queue_free()
			await q(5)
	medindo = false
	# Harpia: o preparo da investida
	var h = bicho("harpia_-_animated_low_poly", "res://src/historia/bosses/harpia/harpia_da_ilha.gd", 14.0)
	await q(30)
	h.combate.reagir(j)
	for i in 300:
		jog()
		await physics_frame
		if h.combate.ativo(): break
	ok(h.combate.ativo(), "harpia livre: começa a agir (controle, fase %s)" % h.combate.fase)
	PresoNoCombo.prender(h, 2.0)
	var onde_h: Vector3 = h.global_position
	j.health = j.max_health
	var fugiu_h := 0.0
	for i in 110:
		jog()
		await physics_frame
		fugiu_h = maxf(fugiu_h, h.global_position.distance_to(onde_h))
	ok(not h.combate.ativo() and fugiu_h < 0.2 and j.health >= j.max_health, "harpia presa: parada e sem golpe (%.2f m)" % fugiu_h)
	h.queue_free()
	await q(5)
	for nome: String in ["selvagem", "besta"]:
		for preso: bool in [false, true]:
			var n: Node3D
			var onde := centro + Vector3(7, 0.5, 0)
			if nome == "selvagem":
				n = load("res://src/historia/captura/personagem_selvagem.gd").new()
				n.montar("dadan")
				n.position = onde
				n.casa = onde
				n.jogador_de = func() -> Node3D: return j
				current_scene.add_child(n)
				n.call("_provocar")
			else:
				var bib := BibliotecaDeModelos.padrao()
				n = load("res://src/historia/bestas_mar/besta_do_mar.gd").new()
				n.montar(bib, "besta_mar_bovina", {"tamanho": bib.tamanho_padrao("besta_mar_bovina"), "rotacao_graus": Vector3.ZERO})
				onde = centro + Vector3(float(n.ficha.alcance) + 8.0, 0.5, 0)
				n.position = onde
				current_scene.add_child(n)
				n.origem = onde
				n.praia = onde
				n.alvo_de = func() -> Node3D: return j
				n.alvo = j
				n.agressiva = true
				n.mudar("idle")
			n.set("max_health", 100000.0)
			n.set("health", 100000.0)
			await q(30)
			j.health = j.max_health
			if preso: PresoNoCombo.prender(n, 4.0)
			var de := n.global_position
			var andou := 0.0
			var feriu := 0
			for i in 220:
				jog()
				await physics_frame
				andou = maxf(andou, Vector2(n.global_position.x - de.x, n.global_position.z - de.z).length())
				if j.health < j.max_health:
					feriu += 1
					j.health = j.max_health
			if preso:
				ok(andou < 0.2 and feriu == 0, "%s preso: não anda nem fere (%.2f m, %d)" % [nome, andou, feriu])
			else:
				ok(andou > 1.0, "%s livre: anda (controle, %.2f m, feriu %d)" % [nome, andou, feriu])
			n.queue_free()
			await q(20)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROG))
	print("=== prisão de criaturas: %d falha(s) ===" % falhas)
	quit(1 if falhas else 0)


func _novo(c: Array) -> Node3D:
	jog()
	var a = bicho(c[0], c[1], float(c[3]))
	for i in 30:
		jog()
		await physics_frame
	a.combate.cancelar()
	a.global_position = centro + Vector3(float(c[3]), 0.5, 0)
	return a
