extends SceneTree
## Camada de vida dos NPCs (22/12/2026): movimento e volta ao repouso por família, e custo por quadro.
## Uso: tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/test_animacao_npcs.gd

var falhas := 0
const DT := 1.0 / 60.0

func ok(c: bool, o_que: String) -> void:
	print(("  ok    " if c else "  FALHA ") + o_que)
	if not c:
		falhas += 1


## Corpo de NPC só com o que a camada lê: dono + modelo .glb.
func _npc(id: String) -> Node3D:
	var corpo := Node3D.new()
	var m := (load("res://mapas/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	m.name = "Modelo"
	m.scale = Vector3.ONE * 0.75
	corpo.add_child(m)
	root.add_child(corpo)
	return corpo


func _ligar(corpo: Node3D) -> VidaDoNpc:
	var v := VidaDoNpc.instalar(corpo, corpo.get_node("Modelo") as Node3D)
	if v != null:
		v.set_process(false)          # o teste anda o relógio na mão
	return v


## Anda a camada `s` segundos (e o corpo a `vel`); devolve o maior desvio do repouso (graus) e a maior variação de altura.
func _rodar(v: VidaDoNpc, s: float, vel := Vector3.ZERO) -> Vector2:
	var pico := 0.0
	var esc := 0.0
	var base := v._base.basis.inverse()
	for i in int(s / DT):
		v.dono.position += vel * DT
		v.avancar(DT)
		pico = maxf(pico, rad_to_deg(v.desvio()))
		esc = maxf(esc, absf((v.pivo.transform.basis * base).get_scale().y - 1.0))      # no espaço do pai: o pivô pode ter eixo Z para cima
	return Vector2(pico, esc)


func _init() -> void:
	await process_frame
	seed(22)          # as fases são sorteadas: semente fixa para as comparações "não começam juntos" não falharem por azar
	print("-- humanoides e selvagens (.glb)")
	for id in ["pi_alvida_ref", "pi_bandit_f1", "pi_chouchou", "pi_suzume"]:
		var c := _npc(id)
		var v := _ligar(c)
		ok(v != null, "%s: tem pivô livre (%s)" % [id, v.pivo.name if v != null else "-"])
		if v == null:
			continue
		var repouso := v.pivo.transform
		var m := c.get_node("Modelo") as Node3D
		var giro_do_modelo := m.transform
		var parado := _rodar(v, 8.0)
		ok(parado.x > 0.5 and parado.x < 6.0 and parado.y > 0.01, "%s parado respira (%.1f°, altura ±%.1f%%)" % [id, parado.x, parado.y * 100.0])
		var andando := _rodar(v, 1.0, Vector3(0, 0, -4.0))
		ok(andando.x > 2.0, "%s arranca inclinando (%.1f°)" % [id, andando.x])
		var parando := _rodar(v, 0.4)
		ok(parando.x > 2.0, "%s passa do ponto ao parar (%.1f°)" % [id, parando.x])
		v.golpe(0.5)
		var golpe := _rodar(v, 0.55)
		ok(golpe.x > 3.0, "%s antecipa e lança o golpe (%.1f°)" % [id, golpe.x])
		ok(m.transform == giro_do_modelo, "%s: o nó do tranco (`Modelo`) não é tocado" % id)
		PresoNoCombo.prender(c, 5.0)
		_rodar(v, 0.1)
		ok(v.pivo.transform.is_equal_approx(repouso), "%s preso: repouso exato" % id)
		PresoNoCombo.liberar(c)
		c.visible = false
		_rodar(v, 0.1)
		ok(v.pivo.transform.is_equal_approx(repouso), "%s invisível: repouso" % id)
		c.visible = true
		# morte com clipe: a camada só afunda no fim
		v.morrer(true, 1.6)
		for i in 60:
			v._process(DT)
		ok(rad_to_deg(v.desvio()) < 0.1, "%s morrendo com clipe: não gira por cima do clipe" % id)
		v.reviver()
		v.set_process(false)
		ok(v.pivo.transform.is_equal_approx(repouso), "%s renasce em repouso" % id)
		v.morrer(false, 1.6)
		var caiu := 0.0
		for i in 90:
			v._process(DT)
			caiu = maxf(caiu, rad_to_deg(v.desvio()))
		ok(caiu > 75.0, "%s sem clipe: tomba (%.0f°)" % [id, caiu])
		v.reviver()
		v.set_process(false)
		c.free()

	print("-- ataque detectado pelo clipe, e fase por instância")
	var a := _npc("pi_bandit_f1")
	var b := _npc("pi_bandit_f1")
	var va := _ligar(a)
	var vb := _ligar(b)
	for c in [a, b]:
		(c.find_child("AnimationPlayer", true, false) as AnimationPlayer).play("idle")
	_rodar(va, 0.5)
	_rodar(vb, 0.5)
	ok(absf(va.pivo.transform.basis.get_scale().y - vb.pivo.transform.basis.get_scale().y) > 0.0005, "dois iguais não respiram juntos")
	var pa: float = va.anim.current_animation_position
	var pb: float = vb.anim.current_animation_position
	ok(absf(pa - pb) > 0.05, "o clipe parado de cada um começa noutro ponto (%.2f s × %.2f s)" % [pa, pb])
	va.anim.play("punch_right")
	va.avancar(DT)
	ok(va._golpe_t >= 0.0, "o clipe de soco dispara a antecipação")
	a.set_meta(ReacaoDeGolpe.META, Engine.get_physics_frames() + 600)
	_rodar(va, 1.5)
	ok(absf(va._inclina) < 0.2, "paralisado: sem inclinação nova")
	a.free()
	b.free()

	print("-- queda de quem some (morador, aliado, selvagem, peça do mapa, boneco)")
	var mundo := Node3D.new()
	root.add_child(mundo)
	var rig_corpo := Node3D.new()
	mundo.add_child(rig_corpo)
	var rig := PlayerRig.new()
	rig_corpo.add_child(rig)
	rig.montar_em(rig_corpo)
	rig.montar("base")
	rig.dessincronizar()
	var f := VidaDoNpc.queda(rig_corpo, rig.modelo(), Vector3(0, 0, -3))
	ok(f != null, "o rig (morador/aliado/boneco) deixa uma cópia")
	if f != null:
		var malhas := f.find_children("*", "MeshInstance3D", true, false).size()
		var originais := rig.modelo().find_children("*", "MeshInstance3D", true, false).size()
		ok(malhas == originais and malhas > 0, "cópia inteira: %d malhas de %d" % [malhas, originais])
		ok(f.find_children("*", "CollisionObject3D", true, false).is_empty(), "sem colisão")
		var ossos := rig.modelo().find_children("*", "Skeleton3D", true, false)
		if not ossos.is_empty():
			var a_sk := ossos[0] as Skeleton3D
			var b_sk := f.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			var iguais := true
			for i in a_sk.get_bone_count():
				iguais = iguais and a_sk.get_bone_pose(i).is_equal_approx(b_sk.get_bone_pose(i))
			ok(iguais, "a cópia mantém a pose dos ossos")
		rig_corpo.free()
		for i in 60:
			f._process(DT)
		var tomb := rad_to_deg(f.global_transform.basis.y.angle_to(Vector3.UP))
		ok(tomb > 70.0 and f.global_transform.basis.y.z > 0.5, "tomba para longe do golpe (%.0f°)" % tomb)
		for i in 90:
			if is_instance_valid(f) and not f.is_queued_for_deletion():
				f._process(DT)
		ok(f.is_queued_for_deletion(), "afunda e se apaga")
	await process_frame

	var peca := InimigoDoMapa.new()
	var m := (load("res://mapas/modelos/pi_bandit_f1.glb") as PackedScene).instantiate() as Node3D
	m.name = "Modelo"
	peca.add_child(m)
	mundo.add_child(peca)
	peca.take_damage(9999.0, Vector3(0, 0, 4))
	ok(not peca.visible and get_node_count_in_group(VidaDoNpc.GRUPO_DE_QUEDA) == 1, "peça parada do mapa: some e deixa a queda")

	print("-- animais")
	var bicho := Node3D.new()
	var caixa := MeshInstance3D.new()
	caixa.mesh = BoxMesh.new()
	caixa.position.y = 0.5
	bicho.add_child(caixa)
	mundo.add_child(bicho)
	var an := AnimadorDeAnimal.new()
	an.montar(bicho, "quadrupede", 1.0, 1.5)
	var base := bicho.transform
	var respira := 0.0
	for i in 200:
		an.animar(DT, Vector3.ZERO, 1.0, 4.0, "parado", 0.0)
		respira = maxf(respira, absf(bicho.scale.y - 1.0))
	ok(respira > 0.008, "bicho parado respira (%.1f%%)" % (respira * 100.0))
	an.atacar()
	var recuo := 0.0
	var avanco := 0.0
	for i in 40:
		an.animar(DT, Vector3.ZERO, 1.0, 4.0, "parado", 0.0)
		recuo = minf(recuo, bicho.position.z - base.origin.z)
		avanco = maxf(avanco, bicho.position.z - base.origin.z)
	ok(recuo < -0.1 and avanco > 0.2, "investida: recua %.2f m antes de avançar %.2f m" % [-recuo, avanco])
	an.morrer()
	var meio := 0.0
	for i in 90:
		an.animar(DT, Vector3.ZERO, 1.0, 4.0, "morto", 0.0)
		if i == 14:
			meio = bicho.rotation.z
	ok(meio < PI * 0.2 and absf(bicho.rotation.z - PI * 0.5) < 0.06, "morte acelera (%.0f° a 0,25 s) e assenta de lado (%.0f°)" % [rad_to_deg(meio), rad_to_deg(bicho.rotation.z)])
	an.reviver()
	ok(bicho.transform.is_equal_approx(base), "bicho renasce em repouso")

	print("-- humanoide correndo")
	var p := PersonagemMinePiece.new()
	p.montar(DadosEastBlue.ficha("arlong"), "mp_arlong")
	root.add_child(p)
	var chao := StaticBody3D.new()
	var piso := CollisionShape3D.new()
	var placa := BoxShape3D.new()
	placa.size = Vector3(200, 1, 200)
	piso.shape = placa
	piso.position.y = -0.5
	chao.add_child(piso)
	root.add_child(chao)
	p.cerebro.set_physics_process(false)
	var tocado := {}
	for vel in [1.8, 4.5, 3.6, 0.0]:
		for i in 30:
			p.andar(Vector3(0, 0, -vel))
			await physics_frame
		tocado[vel] = p._clipe_atual
	ok(tocado[1.8].begins_with("walk") and tocado[4.5].begins_with("sprint") and tocado[3.6].begins_with("sprint") and tocado[0.0].begins_with("idle"),
		"1,8 m/s anda, 4,5 m/s corre (folga até 3,4), parado fica parado: %s" % str(tocado.values()))
	p.free()
	chao.free()

	print("-- bichos com esqueleto: chefes, bestas, lobo")
	var bib := BibliotecaDeModelos.padrao()
	for caso in [["gorila_rei", "res://src/historia/bosses/gorila_rei/gorila_rei_da_ilha.gd"],
			["harpia_-_animated_low_poly", "res://src/historia/bosses/harpia/harpia_da_ilha.gd"],
			["dawn_animal_javali_rei", "res://src/historia/dawn/eventos/javali_rei_da_ilha.gd"]]:
		var id: String = caso[0]
		if not bib.tem(id) or bib.ficha_de_animal(id).is_empty():
			ok(false, "%s: está no catálogo" % id)
			continue
		var chefe: AnimalDaIlha = (load(caso[1]) as GDScript).new()
		chefe.montar(bib, id, bib.ficha_de_animal(id), {})
		chefe.set_physics_process(false)
		root.add_child(chefe)
		var clipes: bool = chefe.animador.tem_clipes()
		var v := chefe.get_node_or_null("VidaDoNpc") as VidaDoNpc
		if not clipes:
			for i in 200:
				chefe.animador.animar(DT, Vector3.ZERO, 1.0, 4.0, "parado", 0.0)
			ok(absf(chefe.animador._modelo.scale.y / chefe.animador._base_escala.y - 1.0) > 0.0, "%s: malha única, respira no animador próprio" % id)
			chefe.free()
			continue
		ok(v != null and v.pivo != chefe.animador._modelo, "%s: camada no esqueleto (%s), fora do nó do animador" % [id, v.pivo.name if v != null else "-"])
		if v == null:
			chefe.free()
			continue
		v.set_process(false)
		var repouso := v.pivo.transform
		var parado := _rodar(v, 8.0)
		ok(parado.x > 0.3 and parado.y > 0.004, "%s parado respira e troca o peso (%.1f°, ±%.1f%%)" % [id, parado.x, parado.y * 100.0])
		var peso := _rodar(v, 1.0, Vector3(0, 0, -4.0))
		ok(peso.x > 1.0 and peso.x < 8.0, "%s arranca inclinando, menos que um homem (%.1f°)" % [id, peso.x])
		_rodar(v, 2.0)
		if v.dor_propria:
			chefe.health -= 1.0
			var antes: float = v.pivo.transform.basis.get_scale().y
			var achatou := 0.0
			for i in 20:
				v.avancar(DT)
				achatou = maxf(achatou, antes - v.pivo.transform.basis.get_scale().y)
			ok(achatou > 0.0, "%s sem clipe de dano: encolhe ao perder vida" % id)
		else:
			ok(chefe.animador.tem_clipe_de_dano(), "%s: a dor é o clipe de dano dele" % id)
		var combate: Node = chefe.combate
		if id == "gorila_rei":
			combate.golpe = "teste"
		elif id.begins_with("harpia"):
			combate.fase = "teste"
		else:
			combate.golpe = "teste"
		_rodar(v, 0.1)
		ok(v.pivo.transform.is_equal_approx(repouso), "%s: golpe do kit em curso, repouso" % id)
		if id.begins_with("harpia"):
			combate.fase = ""
		else:
			combate.golpe = ""
		_rodar(v, 1.0)
		chefe.estado = AnimalDaIlha.Estado.MORTO
		_rodar(v, 0.1)
		ok(v.pivo.transform.is_equal_approx(repouso), "%s morto: repouso, quem anima é o clipe de morte" % id)
		chefe.free()

	const Marinho := preload("res://src/historia/bestas_mar/animador.gd")
	for id in ["besta_mar_bovina", "besta_mar_girafa", "besta_mar_javali", "besta_mar_serpente"]:
		if not bib.tem(id):
			ok(false, "%s: está no catálogo" % id)
			continue
		var fases: Array = []
		var tem_dor := false
		for i in 2:
			var besta := bib.instanciar(id)
			root.add_child(besta)
			var ma := Marinho.new()
			ma.montar(besta)
			ma.avancar(DT)
			fases.append(ma.player.current_animation_position)
			tem_dor = ma.player.has_animation("recebendo_dano")
			besta.free()
		ok(absf(fases[0] - fases[1]) > 0.02 and tem_dor, "%s: idle fora de fase (%.2f × %.2f s) e clipe de dor próprio" % [id, fases[0], fases[1]])

	var lobo: CharacterBody3D = load("res://src/historia/jabra/lobo_da_alcateia.gd").new()   # load: preload puxa o Player antes dos autoloads
	lobo.modelo = "res://assets/models/jabra/CH_Lobo_Branco.glb"
	lobo.set_physics_process(false)
	root.add_child(lobo)
	lobo.set_physics_process(false)
	var vl := lobo.get_node_or_null("VidaDoNpc") as VidaDoNpc
	ok(vl != null, "lobo da alcateia: camada ligada")
	if vl != null:
		vl.set_process(false)
		ok(_rodar(vl, 6.0).y > 0.008, "lobo parado respira")
	lobo.free()

	print("-- pets")
	for caso in [["gaivota", "res://src/historia/pets/gaivota.gd"], ["caranguejo", "res://src/historia/pets/caranguejo.gd"]]:
		var pet: CharacterBody3D = (load(caso[1]) as GDScript).new()
		root.add_child(pet)
		pet.set_physics_process(false)
		var no: Node3D = pet.animador._corpo
		var y0 := [INF, -INF]
		var t0_ := pet.animador._tempo as float
		for i in 240:
			if caso[0] == "gaivota":
				pet.animador.animar(DT, {}, 0.0, 0.0, 0.0)
				var e := no.scale.y
				y0 = [minf(y0[0], e), maxf(y0[1], e)]
			else:
				pet.animador.animar(DT, Vector3.ZERO, true, 0.0)
				y0 = [minf(y0[0], no.position.y), maxf(y0[1], no.position.y)]
		ok(y0[1] - y0[0] > 0.01 and t0_ > 0.0, "%s parado respira (variação %.3f) com fase sorteada" % [caso[0], y0[1] - y0[0]])
		if caso[0] == "caranguejo":
			var pico := 0.0
			for i in 40:
				pet.animador.animar(DT, Vector3(3, 0, 0), true, 0.0)
				pico = maxf(pico, absf(pet.animador._arrancada))
			for i in 120:
				pet.animador.animar(DT, Vector3.ZERO, true, 0.0)
			ok(pico > 0.02 and absf(pet.animador._arrancada) < 0.01, "caranguejo pende ao arrancar (%.1f°) e volta" % rad_to_deg(pico))
		pet.free()

	print("-- aliado, tripulante e NPC da ilha correndo")
	for caso in [["res://src/historia/navios/tripulante_humano.gd", "_clipes"], ["res://src/historia/npcs/npc_da_ilha.gd", "_anim_remaster"]]:
		var quem: Node = (load(caso[0]) as GDScript).new()
		var mc := (load("res://mapas/modelos/pi_bandit_f1.glb") as PackedScene).instantiate() as Node3D
		root.add_child(mc)
		var ap := mc.find_child("AnimationPlayer", true, false) as AnimationPlayer
		quem.set(caso[1], ap)
		var tocados: Array = []
		for v: float in [1.5, 5.5, 3.6, 0.0]:
			if caso[1] == "_clipes":
				quem.call("definir_velocidade", v)
			else:
				quem.call("_animar_remaster", Vector3(0, 0, -v))
			tocados.append(str(ap.current_animation))
		ok(tocados == ["walk", "sprint", "sprint", "idle"], "%s: %s" % [caso[0].get_file(), tocados])
		quem.free()
		mc.free()

	print("-- atores de cena (cutscenes) e pet que morre")
	for caso in [["res://src/historia/arco_de_ilha.gd", "mp_gin"], ["res://src/historia/buggy_cais/chegada_do_buggy.gd", "mp_buggy"], ["res://src/historia/arco_de_ilha.gd", "npc_boodle"]]:
		var cena: Node3D = (load(caso[0]) as GDScript).new()
		cena.set("biblioteca", bib)
		var ator: Node3D = cena.call("_modelo", caso[1])
		root.add_child(ator)
		var v_ator := ator.get_node_or_null("VidaDoNpc") as VidaDoNpc
		if v_ator != null:
			v_ator.set_process(false)
		ok(v_ator != null and _rodar(v_ator, 6.0).y > 0.008, "ator de cena %s (%s): respira" % [caso[1], caso[0].get_file()])
		ator.free()
		cena.free()
	var companhia: Node3D = (load("res://src/historia/pets/companhia.gd") as GDScript).new()
	root.add_child(companhia)
	companhia.set_process(false)
	companhia.set_physics_process(false)
	for caso in ["res://src/historia/pets/gaivota.gd", "res://src/historia/pets/caranguejo.gd"]:
		var pet: CharacterBody3D = (load(caso) as GDScript).new()
		root.add_child(pet)
		pet.set_physics_process(false)
		var antes := get_nodes_in_group(VidaDoNpc.GRUPO_DE_QUEDA).size()
		companhia.get("_fora")["x"] = pet
		companhia.call("_ao_morrer", "x")
		var depois := get_nodes_in_group(VidaDoNpc.GRUPO_DE_QUEDA).size()
		ok(depois == antes + 1 and not (pet.get("visual") as Node3D).visible, "%s morto: deixa a queda no lugar do sumiço seco" % caso.get_file())
		pet.free()
	companhia.free()

	print("-- convidado do co-op")
	var espelho := EspelhoDeEntidades.new()
	var raiz := Node3D.new()
	root.add_child(raiz)
	espelho.raiz = raiz
	root.add_child(espelho)
	espelho.set_physics_process(false)
	var aliado := espelho._fantoche_de_aliado("aliado|pi_bandit_f1|Teste|100")
	raiz.add_child(aliado)
	var va2 := aliado.get_node_or_null("VidaDoNpc") as VidaDoNpc
	ok(va2 != null, "companheiro do anfitrião: camada ligada no convidado")
	var bicho2 := AnimalDaIlha.new()
	bicho2.montar(bib, "bear", bib.ficha_de_animal("bear"), {})
	bicho2.process_mode = Node.PROCESS_MODE_DISABLED
	bicho2.set_meta("chave_coop", "~x")
	raiz.add_child(bicho2)
	var pose := func() -> float:
		return (bicho2.animador._ap.current_animation_position if bicho2.animador.tem_clipes() else bicho2.animador._modelo.position.y)
	for i in 30:                                 # a velocidade é amaciada (posições a 10 Hz): meio segundo basta
		espelho._animar_fantoche(bicho2, Vector3(0, 0, -1.0), DT)
	ok(not bicho2.animador.tem_clipes() or bicho2.animador._atual == "andando", "bicho do convidado anda quando o espelho o desloca")
	for i in 45:
		espelho._animar_fantoche(bicho2, Vector3.ZERO, DT)
	ok(not bicho2.animador.tem_clipes() or bicho2.animador._atual == "parado", "e volta ao parado")
	var rede := ENetMultiplayerPeer.new()
	rede.create_client("127.0.0.1", 45999)
	espelho.multiplayer.multiplayer_peer = rede
	var marca := espelho._marcador("~y", 0, Vector3.ZERO)
	ok(marca.get_node_or_null("VidaDoNpc") != null, "marcador do convidado: camada ligada")
	espelho._mostrar_vida("~y", 100.0)
	espelho._mostrar_vida("~y", 80.0)
	ok(marca.has_meta("ferido_coop_ms"), "o convidado nota o dano")
	var quedas := get_node_count_in_group(VidaDoNpc.GRUPO_DE_QUEDA)
	espelho._remover(1, PackedStringArray(["~y"]))
	ok(get_node_count_in_group(VidaDoNpc.GRUPO_DE_QUEDA) == quedas + 1, "quem some depois de apanhar cai, não some seco")
	espelho.multiplayer.multiplayer_peer = null
	espelho.free()
	raiz.free()

	print("-- custo (80 humanoides andando)")
	var turma: Array = []
	for i in 80:
		var c := _npc("pi_bandit_f1")
		turma.append(_ligar(c))
	for v: VidaDoNpc in turma:
		v.avancar(DT)
	var voltas := 120
	var t0 := Time.get_ticks_usec()
	for q in voltas:
		for v: VidaDoNpc in turma:
			v.dono.position.z -= 0.05
			v.avancar(DT)
	var us := float(Time.get_ticks_usec() - t0) / voltas
	print("  todos perto: %.0f µs/quadro (%.1f µs por NPC)" % [us, us / 80.0])
	ok(us < 2000.0, "custo de 80 perto abaixo de 2 ms/quadro")
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position = Vector3(0, 2, 500)
	cam.current = true
	await process_frame
	t0 = Time.get_ticks_usec()
	for q in voltas:
		for v: VidaDoNpc in turma:
			v._process(DT)
	us = float(Time.get_ticks_usec() - t0) / voltas
	print("  todos longe (> %d m): %.0f µs/quadro (%.1f µs por NPC)" % [int(VidaDoNpc.LONGE), us, us / 80.0])
	ok(us < 500.0, "longe custa quase nada")
	ok((turma[0] as VidaDoNpc).desvio() < 0.001, "longe: repouso")

	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
