extends SceneTree
## Yami Yami, Mori Mori e Riki Riki em CÓDIGO NATIVO (06/12/2026, sem Skills Builder): os 12 golpes ferem, Yami puxa, Mori prende, Riki atira, a passiva da Riki vale.
##   godot --headless --path . --script tools/dev_tests/test_akumas_nativas.gd
var total := 0
var falhas := 0
var jogador
var alvos_criados: Array = []


class Alvo extends CharacterBody3D:
	var health := 5000.0
	var hits := 0
	var recebido := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 1
		collision_mask = 1
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		col.shape = cap
		add_child(col)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c2 := CollisionShape3D.new()
		c2.shape = cap
		hb.add_child(c2)
	func _physics_process(dt: float) -> void:
		velocity.y -= 25.0 * dt
		velocity.x *= 0.92
		velocity.z *= 0.92
		move_and_slide()
	func take_damage(valor: float, _origem: Vector3, _rec: Vector3, _stun: float) -> void:
		hits += 1
		recebido += valor
		health -= valor


func _init() -> void:
	rodar.call_deferred()


func ok(valor: bool, texto: String) -> void:
	total += 1
	if not valor:
		falhas += 1
	print(("PASS " if valor else "FALHA ") + texto)


func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame


func alvo_em(pos: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = pos
	alvos_criados.append(a)
	return a


func limpar() -> void:
	for a in alvos_criados:
		if is_instance_valid(a):
			a.queue_free()
	alvos_criados.clear()
	await quadros(2)


func equipar(modo, id: String) -> Node:
	var prog = current_scene.get("progressao")
	prog.fruta = id
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, id)
	await quadros(15)
	return jogador.get_node("FrutaMinePiece")


func disparar(c: Node, t: String) -> bool:
	c._recargas.clear()
	jogador.energy = 3000.0
	return toque(c, t)


## Zoans: segurar arma o golpe; um toque é apertar e soltar.
func toque(c: Node, t: String) -> bool:
	var foi: bool = c.akuma.iniciar(t)
	if foi and (c.akuma.fruta_id in c.akuma.ZOANS or AkumaRegras.golpe(c.akuma.fruta_id, t).has("rajada")) and not AkumaRegras.golpe(c.akuma.fruta_id, t).get("segurar", false):
		c.akuma.soltar(t)
	return foi


func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://akumas_nativas_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for d in McConquistas.definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)

	# ---- regras puras
	# Frutas com golpes próprios (13/12/2026) são cobertas por `test_golpes_proprios.gd`: aqui só os kits de 4 tipos.
	var antigas: Array = AkumaRegras.FRUTAS.filter(func(f: String) -> bool: return not AkumaRegras.golpe(f, "Z").is_empty() and str(AkumaRegras.golpe(f, "Z").tipo) != "golpe")      # a Shiro (Codex) não tem Z
	for f in antigas:
		for t in ["Z", "X", "C", "V"]:
			var g := AkumaRegras.golpe(f, t)
			ok(not g.is_empty() and AkumaRegras.numero(f, t) > 1000 and g.has("custo") and g.has("recarga") and g.has("nome"), "%s %s: ficha completa" % [f, t])
	ok(AkumaRegras.permitido(35.0, 12.0, 40.0) == 5.0 and AkumaRegras.permitido(40.0, 12.0, 40.0) == 0.0, "teto por alvo")
	var passiva := AkumaRegras.passiva("riki_riki")
	ok(is_equal_approx(float(passiva.escala), 1.3) and passiva.dano > 1.0 and passiva.defesa < 1.0, "Riki: corpo 1,3, mais dano, menos defesa")
	ok(AkumaRegras.passiva("yami_yami").is_empty(), "Yami e Mori sem passiva")
	ok(not SkillsPublicadas.ativo(), "o Skills Builder está desligado por padrão")

	# ---- uma fruta por vez (SOP_FRUTAS="mori_mori" testa só ela; SOP_DEPURA=1 imprime posições)
	var so := OS.get_environment("SOP_FRUTAS")
	for f in antigas:
		if so != "" and not (f in so):
			continue
		var c := await equipar(modo, f)
		var s = c.akuma
		ok(s != null and is_instance_valid(s) and s.fruta_id == f, "%s: módulo nativo" % f)
		ok(c.paralelas == null, "%s: sem técnicas do mod em paralelo" % f)
		var mapa: Dictionary = c.mapa_de_teclas()
		ok(mapa.get("Z", 0) == AkumaRegras.numero(f, "Z") and mapa.get("V", 0) == AkumaRegras.numero(f, "V"), "%s: Z/X/C/V mapeadas" % f)
		var est: Array = c.estado_das_tecnicas()
		ok(est.size() == 4 and str(est[0].nome) == str(AkumaRegras.golpe(f, "Z").nome), "%s: HUD com os 4 nomes" % f)
		if f == "riki_riki":
			ok(is_equal_approx(float(jogador.get_meta("passiva_dano", 1.0)), 1.25) and float(jogador.get_meta("resistencia_de_forma", 1.0)) > 1.2, "Riki: passiva aplicada ao jogador")
		else:
			ok(not jogador.has_meta("passiva_dano"), "%s: sem passiva no jogador" % f)
		await testar_golpes(c, f)
		await limpar()
	print("test_akumas_nativas: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)


func testar_golpes(c: Node, f: String) -> void:
	var s = c.akuma
	jogador.global_position = Vector3(0.0, 1.6, -24.0)       # o ponto de partida do baseplate é um pedestal de 2,5 m: os alvos cairiam dele; aqui o chão é plano
	jogador.velocity = Vector3.ZERO
	for i in 240:                                          # o jogador nasce no ar: espera pousar, senão o alvo fica a 1,6 m do chão e o teste mede o vazio
		if jogador.is_on_floor():
			break
		await quadros(1)
	jogador.velocity = Vector3.ZERO
	await quadros(5)
	var pos: Vector3 = jogador.global_position
	var d: Vector3 = s._horizontal()
	var perp := Vector3(-d.z, 0.0, d.x)
	# ---- Z: investida
	var a := alvo_em(pos + d * 3.5)
	await quadros(3)
	var antes: Vector3 = jogador.global_position
	if OS.get_environment("SOP_DEPURA") == "1":
		print("  [depura] chao=%s y=%s alvo.y=%s" % [jogador.is_on_floor(), jogador.global_position.y, a.global_position.y])
	ok(disparar(c, "Z"), "%s Z: dispara" % f)
	ok(not disparar_de_novo(c, "Z"), "%s Z: a recarga impede repetir" % f)
	await quadros(8)
	if OS.get_environment("SOP_DEPURA") == "1":
		print("  [depura] jogador=%s alvo=%s d=%s controla=%s" % [jogador.global_position, a.global_position, d, s.controla_movimento()])
	ok(s.controla_movimento() or a.hits > 0, "%s Z: o corpo corre pela investida" % f)
	await quadros(60)
	ok(a.hits >= 1 and a.recebido > 0.0, "%s Z: feriu o alvo no caminho (%.0f)" % [f, a.recebido])
	ok(a.hits == 1, "%s Z: fere UMA vez cada alvo (%d)" % [f, a.hits])
	ok(jogador.global_position.distance_to(antes) > 2.0, "%s Z: o jogador avançou %.1f m" % [f, jogador.global_position.distance_to(antes)])
	await limpar()
	jogador.global_position = pos
	jogador.velocity = Vector3.ZERO
	await quadros(5)
	# ---- X: projétil
	var ax := alvo_em(pos + d * 9.0 + Vector3.UP * 0.3)
	ax.global_position.y = pos.y
	await quadros(3)
	ok(disparar(c, "X"), "%s X: dispara" % f)
	if f == "yami_yami":                                   # X da Yami (09/12/2026): SEGURA, suga, absorve, e soltar dispara
		var d0 := ax.global_position.distance_to(jogador.global_position)
		await quadros(40)
		ok(s.segurando == "X" and is_instance_valid(s._esfera), "Yami X: segurando, a esfera existe na palma")
		ok(YamiImunidade.ativa(jogador), "Yami X: o usuário fica imune enquanto segura")
		ok(ax.global_position.distance_to(jogador.global_position) < d0 - 1.0, "Yami X: o inimigo é SUGADO (%.1f → %.1f m)" % [d0, ax.global_position.distance_to(jogador.global_position)])
		var antes_abs: float = s._esfera.absorvido
		var vida0: float = jogador.health
		jogador.take_damage(120.0, pos + perp * 6.0)
		ok(is_equal_approx(jogador.health, vida0) and s._esfera.absorvido >= antes_abs + 119.0, "Yami X: o golpe é recusado e ABSORVIDO (%.0f)" % s._esfera.absorvido)
		var esf = s._esfera                                     # sem tipo: tipar YamiEsfera puxa Player.gd (FruitNet) para a compilação do --script
		s.soltar("X")
		await quadros(150)
		ok(s.segurando == "" and not YamiImunidade.ativa(jogador), "Yami X: soltou, a imunidade acabou")
		ok(ax.hits >= 1 and ax.recebido >= (float(AkumaRegras.golpe(f, "X").dano) + 119.0) * 0.45, "Yami X: o estouro liberou o dano do golpe + o absorvido, já com o ×0,5 da campanha (%.0f; sem o absorvido seria ~55)" % ax.recebido)
		ok(not is_instance_valid(esf) or esf.estado == 2, "Yami X: a esfera terminou")
	else:
		await quadros(80)
		ok(ax.hits >= 1 and ax.recebido > 0.0, "%s X: o projétil feriu (%.0f)" % [f, ax.recebido])
	await limpar()
	# ---- C: área
	var ac := alvo_em(pos + (d * 3.0 + perp * 1.5 if f == "riki_riki" else d * 6.5 + perp * 3.0))      # a Riki bate em volta do corpo (raio 6,5 m)
	await quadros(3)
	var centro_c := pos + d * 6.5 if f != "riki_riki" else pos
	var dist0 := ac.global_position.distance_to(centro_c)
	ok(disparar(c, "C"), "%s C: dispara" % f)
	await quadros(70)
	var dist1 := ac.global_position.distance_to(centro_c)
	match f:
		"yami_yami":                                       # C (09/12/2026): Pântano Negro — segura, a massa se espalha, fere, e soltar LIBERA para cima
			await quadros(60)
			ok(s.segurando == "C" and is_instance_valid(s._pantano) and YamiImunidade.ativa(jogador), "Yami C: segurando; a massa existe e o usuário está imune")
			ok(s._pantano.raio_atual > 7.0 and s._pantano.raio_atual <= float(AkumaRegras.golpe(f, "C").raio), "Yami C: a massa se ESPALHOU (%.1f m)" % s._pantano.raio_atual)
			var vy_antes: float = ac.velocity.y
			s.soltar("C")
			await quadros(2)
			ok(s.segurando == "" and not YamiImunidade.ativa(jogador), "Yami C: soltou — a imunidade acabou")
			ok(ac.velocity.y > 8.0 and ac.velocity.y > vy_antes, "Yami C: a liberação lança o inimigo PARA CIMA (%.1f m/s)" % ac.velocity.y)
		"mori_mori": ok(absf(dist1 - dist0) < 1.0 and ac.hits >= 1, "Mori C: as raízes PRENDEM o inimigo (%.1f → %.1f m)" % [dist0, dist1])
		"riki_riki": ok(dist1 > dist0 + 1.0 or ac.velocity.length() > 3.0, "Riki C: o pisão ATIRA o inimigo (%.1f → %.1f m)" % [dist0, dist1])
		_:                                                 # kits novos (09/12/2026): C de campo/projéteis — o alvo no meio TEM de ser ferido
			ok(ac.hits >= 1, "%s C (%s): feriu o alvo (%d acertos, dano %.0f)" % [f, str(AkumaRegras.golpe(f, "C").tipo), ac.hits, ac.recebido])
			if f == "mero_mero":
				ok(ac.has_meta("mero_petrificado"), "Mero C: o alvo atingido fica PETRIFICADO (película + coração)")
	ok(ac.hits >= 1 and ac.recebido > 0.0, "%s C: feriu (%.0f)" % [f, ac.recebido])
	await quadros(260)
	await limpar()
	# ---- V: ultimate em área
	var av := alvo_em(pos + d * 5.0 + perp * 2.0)
	await quadros(3)
	ok(disparar(c, "V"), "%s V: dispara" % f)
	await quadros(400)
	ok(av.hits >= 1 and av.recebido > 0.0, "%s V: feriu (%.0f em %d golpes)" % [f, av.recebido, av.hits])
	ok(av.recebido < 400.0, "%s V: o teto por alvo segura o dano total (%.0f)" % [f, av.recebido])
	await quadros(120)
	var restos := 0
	for n in current_scene.get_children():
		var sc: Script = n.get_script()
		if sc != null and sc.get_global_name() == "AkumaEfeito":
			restos += 1
	ok(restos == 0, "%s: nenhum efeito sobra na cena (%d)" % [f, restos])
	if f == "yami_yami":
		await testar_yami_extra(c, pos)


func disparar_de_novo(c: Node, t: String) -> bool:
	return toque(c, t)


class AnimalFalso extends CharacterBody3D:
	var health := 10.0
	var _visual: Node3D
	func _ready() -> void:
		add_to_group("animais")
		_visual = Node3D.new()
		add_child(_visual)
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		_visual.add_child(m)


class PlantaFalsa extends Node3D:
	var corpo: StaticBody3D
	var derrubada := false
	var _modelo: Node3D
	var _camada := 1
	var _mascara := 1
	var _sensor = null
	func _ready() -> void:
		add_to_group("vegetacao_coletavel")
		corpo = StaticBody3D.new()
		add_child(corpo)
		_modelo = Node3D.new()
		_modelo.name = "Modelo"
		corpo.add_child(_modelo)
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		_modelo.add_child(m)


## Decisões do dono de 09/12/2026 (D1/D2/D3): corpo parado (X suspenso, C cai), animais/plantas afundam (plantas somem 30 s), jogador preso pela esfera.
func testar_yami_extra(c: Node, pos: Vector3) -> void:
	var s = c.akuma
	await limpar()
	# ---- D1: X no AR — suspenso (nem anda nem cai)
	jogador.global_position = pos + Vector3.UP * 6.0
	jogador.velocity = Vector3.ZERO
	await quadros(2)
	var p0: Vector3 = jogador.global_position
	ok(disparar(c, "X"), "Yami D1: X dispara no ar")
	await quadros(40)
	var p1: Vector3 = jogador.global_position
	ok(Vector2(p1.x - p0.x, p1.z - p0.z).length() < 0.1 and absf(p1.y - p0.y) < 0.1, "Yami D1: segurando o X no AR o corpo fica SUSPENSO (Δxz %.2f, Δy %.2f)" % [Vector2(p1.x - p0.x, p1.z - p0.z).length(), p1.y - p0.y])
	s.soltar("X")
	await quadros(200)
	await limpar()
	# ---- D1: C no AR — parado na horizontal, mas CAI
	jogador.global_position = pos + Vector3.UP * 6.0
	jogador.velocity = Vector3.ZERO
	await quadros(2)
	p0 = jogador.global_position
	ok(disparar(c, "C"), "Yami D1: C dispara no ar")
	await quadros(20)
	p1 = jogador.global_position
	ok(Vector2(p1.x - p0.x, p1.z - p0.z).length() < 0.1 and p1.y < p0.y - 0.3, "Yami D1: segurando o C o corpo fica parado na horizontal e CAI (Δxz %.2f, Δy %.2f)" % [Vector2(p1.x - p0.x, p1.z - p0.z).length(), p1.y - p0.y])
	s.soltar("C")
	await quadros(30)
	await limpar()
	jogador.global_position = pos
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	# ---- D3: animal e planta dentro do Pântano afundam; planta some e volta
	ok(is_equal_approx(YamiAfundaveis.restaura_s, 30.0) and is_equal_approx(YamiAfundaveis.RESTAURA_PADRAO_S, 30.0), "Yami D3: a planta fica ausente 30 s (padrão)")
	YamiAfundaveis.restaura_s = 1.5                      # o teste só encurta a espera; o 30 s acima é o valor de jogo
	var animal := AnimalFalso.new()
	var planta := PlantaFalsa.new()
	current_scene.add_child(animal)
	current_scene.add_child(planta)
	animal.global_position = pos + Vector3(3.0, 0.0, 0.0)
	planta.global_position = pos + Vector3(-3.0, 0.0, 0.0)
	await quadros(3)
	ok(disparar(c, "C"), "Yami D3: C dispara")
	await quadros(110)
	ok(animal._visual.position.y < -0.4, "Yami D3: o animal AFUNDA (visual y %.2f)" % animal._visual.position.y)
	ok(planta._modelo.position.y < -1.0, "Yami D3: a planta AFUNDA (modelo y %.2f)" % planta._modelo.position.y)
	ok(animal.health == 10.0, "Yami D3: o Pântano não fere o animal (vida %.0f)" % animal.health)
	s.soltar("C")
	await quadros(70)
	ok(not planta._modelo.visible and planta.corpo.collision_layer == 0, "Yami D3: na liberação a planta some e perde a colisão")
	ok(absf(animal._visual.position.y) < 0.05 and animal.health > 0.0, "Yami D3: o animal volta à pose e continua vivo (y %.2f)" % animal._visual.position.y)
	await quadros(140)
	ok(planta._modelo.visible and planta.corpo.collision_layer == 1 and absf(planta._modelo.position.y) < 0.01, "Yami D3: a planta VOLTA intacta no ponto original")
	YamiAfundaveis.restaura_s = 30.0
	animal.queue_free()
	planta.queue_free()
	await limpar()
	# ---- D2: jogador preso pela esfera — não age, é levado até ela e solta ao cancelar
	var bola := Node3D.new()
	current_scene.add_child(bola)
	bola.global_position = jogador.global_position + Vector3(9.0, 1.5, 0.0)
	var d_ini: float = jogador.global_position.distance_to(bola.global_position)
	var Prisao = load("res://src/combat/akumas/yami_prisao.gd")                 # dinâmico: tipar YamiPrisao puxa Player.gd (FruitNet) para a compilação do --script
	var prisao = Prisao.prender(jogador, bola)
	ok(prisao != null and jogador.esta_capturado_pelo_vento() and not jogador.corpo_livre_para_golpe(), "Yami D2: o jogador preso fica sem poder agir")
	await quadros(50)
	ok(jogador.global_position.distance_to(bola.global_position) < d_ini - 4.0, "Yami D2: o preso é LEVADO até a esfera (%.1f → %.1f m)" % [d_ini, jogador.global_position.distance_to(bola.global_position)])
	prisao.cancelar()
	await quadros(2)
	ok(not jogador.esta_capturado_pelo_vento() and jogador.corpo_livre_para_golpe(), "Yami D2: ao soltar o jogador volta a agir")
	var prisao2 = Prisao.prender(jogador, bola)
	bola.queue_free()
	await quadros(3)
	ok(not jogador.esta_capturado_pelo_vento(), "Yami D2: se a esfera some, o preso é solto sozinho (nunca fica preso para sempre)")
	prisao2 = null
	await limpar()
