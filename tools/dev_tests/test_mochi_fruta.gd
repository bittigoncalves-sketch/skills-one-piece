extends SceneTree
## Mochi Mochi (19/12): combo do clique, Z longo, X prende, C rola e esmaga, V acumula e fecha o casulo, F roda (anda, fere e desfaz).
const PROGRESSO := "user://test_mochi_fruta.json"
var falhas := 0
var total := 0
var j: Node3D
var boneco: Node3D
var nativa: Node
var controlador: Node

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	print("  ", "ok    " if c else "FALHA ", m)
	if not c:
		falhas += 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func preparar(dist: float) -> void:
	for g in get_nodes_in_group("golpe_de_akuma"):
		g.cancelar()
	nativa.cancelar()
	controlador._recargas.clear()
	j.max_energy = 500.0
	j.energy = 500.0
	boneco.combate_direcional.cancelar(&"teste")
	boneco.remove_meta("akuma_controle_ate")
	j.global_position = Vector3(0, j.global_position.y, 0)
	j.set("velocity", Vector3.ZERO)
	j.set("_yaw", 0.0)
	j.set("_pitch", 0.0)
	boneco.global_position = Vector3(0, j.global_position.y, -dist)
	boneco.set("velocity", Vector3.ZERO)
	await quadros(30)
	await mirar()

## Põe a cruz no alvo (a câmera nasce inclinada e no ombro).
func mirar() -> void:
	for i in 6:
		var de: Vector3 = j._cam.global_position
		var quer: Vector3 = (boneco.global_position - de).normalized()
		var tem: Vector3 = nativa._mira()
		j.set("_pitch", float(j.get("_pitch")) + asin(quer.y) - asin(tem.y))
		j.set("_yaw", float(j.get("_yaw")) + wrapf(atan2(-quer.x, -quer.z) - atan2(-tem.x, -tem.z), -PI, PI))
		j._update_pivot()
		await quadros(3)

func _inimigo_real(onde: Vector3) -> Node3D:
	var ficha: Dictionary = DadosEastBlue.ficha_do_modelo("mp_pirate_pirate1").duplicate()
	ficha["vida"] = 4000.0
	ficha["alcance_de_perseguicao"] = 70.0
	var p := PersonagemMinePiece.new()
	p.montar(ficha, "mp_pirate_pirate1")
	p.renasce = false
	p.position = onde
	p.ponto_de_origem = onde
	current_scene.add_child(p)
	return p

func _tecla(k: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = apertada
	Input.parse_input_event(e)

func _golpe(t: String) -> Node:
	var v := get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == t)
	return v.front() if not v.is_empty() else null

func _braco_fora(m: Node3D) -> bool:
	return ["UpperArm_L", "UpperArm_R"].any(func(n: String) -> bool: return not (m.find_child(n, true, false) as Node3D).visible)


func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	j = get_first_node_in_group("player")
	boneco = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 100000.0
	boneco.position = Vector3(0, 0.8, -3)
	current_scene.add_child(boneco)
	await quadros(30)
	var prog = current_scene.get("progressao")
	prog.fruta = "mochi_mochi"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	modo.equipar_fruta(j, "mochi_mochi")
	await quadros(30)
	controlador = j.get_node("FrutaMinePiece")
	nativa = controlador.akuma
	var hud: Array = nativa.estados().map(func(e: Dictionary) -> String: return e.tecla)
	ok(hud == ["Z", "X", "C", "V", "F"], "HUD com Z X C V F (veio %s)" % str(hud))
	var modelo: Node3D = j.call("modelo_visual")

	# corpo devolvido logo depois do golpe
	var anim = j.get("_rig").procedural()
	for par in [["Z", 70], ["X", 70], ["V", 300]]:
		await preparar(30.0)
		nativa.iniciar(par[0])
		if par[0] != "X":
			nativa.soltar(par[0])
		await quadros(par[1])
		ok(anim.get("_baked") == null and str(j.get_meta("custom_pose", "")) == "", "%s: corpo normal depois de %.1f s" % [par[0], par[1] / 60.0])
		await quadros(200)

	# clique: quatro golpes
	await preparar(2.2)
	var danos: Array[float] = []
	var bracos := []
	for i in 4:
		var a: float = boneco.health
		ok(nativa.iniciar("M1"), "clique %d sai" % (i + 1))
		var lados := {}
		for q in 40:
			await physics_frame
			for n in ["UpperArm_L", "UpperArm_R"]:
				if not (modelo.find_child(n, true, false) as Node3D).visible:
					lados[n] = true
		bracos.append(lados.keys())
		ok(lados.size() == 1 and not _braco_fora(modelo), "clique %d: um braço some e volta (%s)" % [i + 1, lados.keys()])
		danos.append(a - float(boneco.health))
		boneco.global_position = Vector3(0, boneco.global_position.y, -2.2)
	ok(danos.all(func(d: float) -> bool: return d > 0.0), "os quatro acertam (%s)" % str(danos))
	ok(bracos[0] != bracos[1], "clique: os dois primeiros usam braços diferentes")
	ok(danos[3] > danos[0] * 1.6, "o quarto é o pesado")
	# recuo do clique: cada soco empurra e os quatro continuam acertando
	await preparar(2.0)
	var longe := boneco.global_position
	var recuos: Array[float] = []
	var acertos := 0
	for n in 4:
		var vida0: float = boneco.health
		var z0 := boneco.global_position.z
		nativa.iniciar("M1")
		await quadros(32)
		recuos.append(snappedf(z0 - boneco.global_position.z, 0.01))
		if float(boneco.health) < vida0:
			acertos += 1
	ok(recuos[0] >= 0.4 and recuos[1] >= 0.4 and recuos[3] >= 3.0 and acertos == 4, "clique empurra %s m e acerta os quatro (%d)" % [recuos, acertos])
	await quadros(120)

	# Z
	await preparar(13.0)
	var antes: float = boneco.health
	var casa := boneco.global_position
	ok(nativa.iniciar("Z"), "Z começa")
	await quadros(150)
	ok(float(boneco.health) == antes and _golpe("Z") != null, "Z: com a tecla presa não dispara")
	nativa.soltar("Z")
	var sumiu := false
	for q in 40:
		await physics_frame
		sumiu = sumiu or _braco_fora(modelo)
	ok(sumiu, "Z: o braço some durante o soco")
	await quadros(150)
	ok(float(boneco.health) < antes, "Z acerta a 13 m (dano %.0f)" % (antes - float(boneco.health)))
	ok(boneco.global_position.distance_to(casa) > 2.0, "Z lança para trás (%.1f m)" % boneco.global_position.distance_to(casa))
	ok(_golpe("Z") == null, "Z termina")
	await preparar(25.0)
	antes = boneco.health
	nativa.iniciar("Z")
	nativa.soltar("Z")
	await quadros(150)
	ok(float(boneco.health) == antes, "Z não passa dos 16 m")
	ok(not _braco_fora(modelo), "Z: o braço volta")
	# mira: pega quem está a até 2,5 m do centro da mira, e não quem está a 5 m
	for par in [[1.8, true], [5.0, false]]:
		await preparar(12.0)
		boneco.global_position.x = par[0]
		await quadros(3)
		antes = boneco.health
		nativa.iniciar("Z")
		nativa.soltar("Z")
		await quadros(120)
		ok((float(boneco.health) < antes) == par[1], "Z: alvo a %.1f m do centro da mira %s" % [par[0], "é atingido" if par[1] else "fica de fora"])
	# no ar: suspenso enquanto segura, cai depois de soltar
	await preparar(30.0)
	var chao_y := j.global_position.y
	j.global_position.y += 6.0
	nativa.iniciar("Z")
	await quadros(5)
	var alto := j.global_position.y
	_tecla(KEY_W, true)
	await quadros(90)
	_tecla(KEY_W, false)
	ok(absf(j.global_position.y - alto) < 0.05 and Vector2(j.global_position.x, j.global_position.z).length() < 0.3, "Z no ar: parado (%.2f m de queda, %.2f m de lado)" % [alto - j.global_position.y, Vector2(j.global_position.x, j.global_position.z).length()])
	# X só do chão
	nativa.soltar("Z")
	controlador._recargas.clear()
	await quadros(60)
	j.global_position.y = chao_y + 4.0
	await quadros(1)
	ok(not nativa.iniciar("X"), "X: recusado no ar")
	await quadros(150)
	ok(j.global_position.y < chao_y + 0.3, "depois do Z solto o corpo cai")

	# X
	await preparar(12.0)
	antes = boneco.health
	casa = boneco.global_position
	GramaInterativa._clareiras.clear()
	ok(nativa.iniciar("X"), "X começa no chão")
	await quadros(100)
	ok(GramaInterativa._clareiras.size() == 1 and (GramaInterativa._clareiras[0].de as Vector3).distance_to(GramaInterativa._clareiras[0].ate) > 15.0, "X: a grama abre no caminho inteiro")
	ok(float(boneco.health) < antes, "X: a onda chega a 12 m")
	boneco.set("velocity", Vector3(8, 0, 0))
	await quadros(30)
	ok(Vector2(boneco.global_position.x - casa.x, boneco.global_position.z - casa.z).length() < 0.6, "X: alvo preso")
	ok(boneco.get_node_or_null("MochiLaco") != null, "X: mochi nas pernas")
	await quadros(240)

	# C: sem inimigo é só a roda; encostando num, ataca
	await preparar(40.0)
	ok(nativa.iniciar("C"), "C começa")
	await quadros(60)
	ok(not modelo.visible and nativa.piloto == _golpe("C"), "C: vira roda dirigível")
	nativa.iniciar("C")
	await quadros(20)
	ok(modelo.visible and nativa.piloto == null, "C de novo desfaz, sem atacar")
	await preparar(40.0)
	boneco.global_position = Vector3(200, boneco.global_position.y, 0)      # fora do caminho: a roda anda sozinha
	nativa.iniciar("C")
	await quadros(300)
	ok(nativa.piloto != null, "C: segue rolando aos 5 s")
	await quadros(90)
	ok(nativa.piloto == null and modelo.visible, "C: acaba sozinha aos 6 s")
	await preparar(30.0)
	casa = j.global_position
	nativa.iniciar("C")
	await quadros(60)
	ok(j.global_position.distance_to(casa) > 6.0, "C: sai andando sozinha (%.1f m em 1 s, sem tecla)" % j.global_position.distance_to(casa))
	nativa.iniciar("C")
	await preparar(8.0)
	antes = boneco.health
	casa = j.global_position
	var alvo_em := boneco.global_position
	nativa.iniciar("C")
	await quadros(100)
	ok(antes - float(boneco.health) >= 100.0, "C: ao encontrar o inimigo, pancada (dano %.0f)" % (antes - float(boneco.health)))
	ok(j.global_position.distance_to(casa) < 1.0, "C: o usuário volta para onde começou (%.1f m)" % j.global_position.distance_to(casa))
	boneco.set("velocity", Vector3(8, 0, 0))
	await quadros(30)
	ok(Vector2(boneco.global_position.x - alvo_em.x, boneco.global_position.z - alvo_em.z).length() < 2.0 and boneco.get_node_or_null("MochiLaco") != null, "C: inimigo preso (%.1f m do lugar)" % Vector2(boneco.global_position.x - alvo_em.x, boneco.global_position.z - alvo_em.z).length())
	var parado_em := boneco.global_position
	boneco.set("velocity", Vector3(8, 0, 0))
	await quadros(30)
	ok(boneco.global_position.distance_to(parado_em) < 0.1, "C: segue preso 1 s depois")
	ok(modelo.visible and nativa.piloto == null and str(j.get_meta("custom_pose", "")) == "", "C: corpo devolvido")
	ok(controlador.recarga_da_tecnica(nativa.numero_de("C")) > 8.0, "C: recarga conta depois")
	await quadros(240)

	# V
	await preparar(9.0)
	antes = boneco.health
	ok(nativa.iniciar("V"), "V começa")
	casa = boneco.global_position
	for q in 280:
		boneco.set("velocity", Vector3(0, 0, 6))        # o inimigo tenta vir para cima do jogador
		await physics_frame
		if _golpe("V") != null and _golpe("V").voltas_do_canal >= 1:          # preso, o V repete; soltar depois de uma volta dá o soco final
			nativa.soltar("V")
		if q == 120:
			ok((boneco as Node3D).find_children("*", "MeshInstance3D", true, false).any(func(m): return m.material_overlay != null and m.material_overlay is StandardMaterial3D and m.material_overlay.albedo_color.r > 0.9 and m.material_overlay.albedo_color.b < 0.2), "V: inimigo em amarelo")
	ok(Vector2(boneco.global_position.x - casa.x, boneco.global_position.z - casa.z).length() < 0.6, "V: inimigo parado onde foi atingido (%.2f m)" % Vector2(boneco.global_position.x - casa.x, boneco.global_position.z - casa.z).length())
	var d := antes - float(boneco.health)
	ok(d > 80.0 and d <= 2 * 16 * 9.0 + 60.0 + 1.0, "V: rajada e final, no limite (dano %.0f)" % d)
	ok(boneco.get_node_or_null("MochiCasulo") != null, "V: casulo fecha")
	await quadros(300)
	ok(boneco.get_node_or_null("MochiCasulo") == null and _golpe("V") == null, "V: casulo rompe e o golpe termina")

	# V: soltar no meio corta ali; o punho nasce no meio do furo da rosquinha
	await preparar(9.0)
	antes = boneco.health
	nativa.iniciar("V")
	await quadros(100)
	var v_: Node = _golpe("V")
	var pior := 0.0
	for i in v_._aneis.size():
		var anel: MeshInstance3D = v_._aneis[i]
		pior = maxf(pior, (anel.global_transform * anel.mesh.get_aabb().get_center()).distance_to(v_._lugar(i)))
		var c0: Vector3 = anel.mesh.get_aabb().get_center()
		var furo := INF
		for s in anel.mesh.get_surface_count():
			for p in anel.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				furo = minf(furo, Vector2(p.y - c0.y, p.z - c0.z).length())
		if i == 0:
			print("  (furo da rosquinha: raio %.2f m da peça)" % furo)
		pior = maxf(pior, 0.0 if furo > 0.1 else 1.0)
	ok(pior < 0.02, "V: os socos saem do centro do furo (desvio %.3f)" % pior)
	nativa.soltar("V")
	await quadros(25)
	var no_corte: float = boneco.health
	ok(no_corte < antes, "V: bateu enquanto segurava (dano %.0f)" % (antes - no_corte))
	await quadros(200)
	ok(float(boneco.health) == no_corte and _golpe("V") == null, "V: soltou, parou — sem mais socos nem soco final")
	ok(not PresoNoCombo.preso(boneco) and nativa.piloto == null and str(j.get_meta("custom_pose", "")) == "", "V: corte solta o alvo e o corpo")

	# V mira sozinho no inimigo à frente, mesmo com a cruz fora dele
	await preparar(9.0)
	boneco.global_position = Vector3(3.0, boneco.global_position.y, -9.0)
	await quadros(10)
	antes = boneco.health
	nativa.iniciar("V")
	await quadros(280)
	nativa.soltar("V")
	ok(antes - float(boneco.health) > 80.0, "V: auxílio de mira acerta o inimigo ao lado da cruz (dano %.0f)" % (antes - float(boneco.health)))
	await quadros(300)

	# inimigo de verdade (com cérebro): X e V têm de pará-lo e impedir que aja
	for par in [["X", 90], ["V", 90]]:
		await preparar(30.0)
		boneco.global_position = Vector3(200, boneco.global_position.y, 0)
		var real := _inimigo_real(Vector3(0, j.global_position.y, -8.0))
		await quadros(20)
		real.global_position = Vector3(0, real.global_position.y, -8.0)
		nativa.iniciar(par[0])
		await quadros(par[1])
		ok(PresoNoCombo.preso(real) and real.interrompido(), "%s: inimigo real preso e sem agir" % par[0])
		var parado: Vector3 = real.global_position
		var vida: float = j.health
		await quadros(50)
		ok(Vector2(real.global_position.x - parado.x, real.global_position.z - parado.z).length() < 0.1, "%s: não se mexe (%.2f m)" % [par[0], Vector2(real.global_position.x - parado.x, real.global_position.z - parado.z).length()])
		ok(float(j.health) >= vida, "%s: não fere o jogador enquanto preso" % par[0])
		nativa.soltar(par[0])
		await quadros(420)
		ok(not PresoNoCombo.preso(real) if is_instance_valid(real) else true, "%s: depois solta" % par[0])
		if is_instance_valid(real):
			real.free()

	# F
	await preparar(8.0)
	antes = boneco.health
	ok(nativa.iniciar("F"), "F começa")
	await quadros(30)
	ok(not modelo.visible and nativa.piloto != null, "F: roda ligada")
	casa = j.global_position
	_tecla(KEY_W, true)
	await quadros(70)
	_tecla(KEY_W, false)
	ok(j.global_position.distance_to(casa) > 7.0, "F: rola depressa (%.1f m em 1,2 s)" % j.global_position.distance_to(casa))
	d = antes - float(boneco.health)
	ok(d > 0.0 and d < 40.0, "F: um acerto na passagem (dano %.0f)" % d)
	nativa.iniciar("F")
	await quadros(20)
	ok(modelo.visible and nativa.piloto == null, "F de novo desfaz")
	ok(controlador.recarga_da_tecnica(nativa.numero_de("F")) > 6.0, "F: recarga conta ao encerrar")
	print("=== mochi mochi: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
