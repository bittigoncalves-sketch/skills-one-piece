extends SceneTree
## Cutscenes de TODAS as missões (03/12/2026): o gatilho (`CenasDeMissao`) e a cena genérica (`CenaDeMissao`) para cada missão da tabela,
## com o NPC de verdade (NpcDaIlha do tipo da ficha) num mundinho; e a entrega SOLO (NPC longe). --headless, relógio acelerado.
const Missoes := preload("res://src/historia/missoes/missoes.gd")
var falhas := 0
var total := 0


func _init() -> void:
	rodar.call_deferred()


func ok(c: bool, t: String) -> void:
	total += 1
	if not c:
		falhas += 1
	print(("  ✅ " if c else "  ❌ ") + t)


func quadros(n: int) -> void:
	for i in n:
		await process_frame


func ate(cond: Callable, limite_s: float) -> bool:
	var fim := Time.get_ticks_msec() + int(limite_s * 1000.0)
	while not cond.call() and Time.get_ticks_msec() < fim:
		await process_frame
	return cond.call()


func rodar() -> void:
	# --- arte e som ---
	ok(ResourceLoader.exists("res://assets/audio/missoes/moedas.ogg"), "efeito existe: moedas")
	for nome in ["missao_aceita", "missao_cumprida", "missao_cumprida_solo", "trilha_oferta", "trilha_entrega"]:
		ok(not ResourceLoader.exists("res://assets/audio/missoes/%s.ogg" % nome), "SEM música (pedido do dono, 03/12): %s não existe" % nome)
	for nome in ["faixa_titulo", "cartao_recompensa", "icone_xp", "icone_moedas", "icone_objetivo", "icone_barco", "icone_pao", "icone_item"]:
		ok(PainelDeMissao.textura(nome) != null, "arte existe: " + nome)

	# --- títulos e recompensas lidos da tabela ---
	ok(CenaDeMissao.titulo_da_missao("treino") == "MISSÃO 1" and CenaDeMissao.titulo_da_missao("alvida_no_navio") == "MISSÃO 5", "campanha numerada (1 e 5)")
	ok(CenaDeMissao.titulo_da_missao("cesto_de_bananas") == "MISSÃO · ILHA DOS MACACOS", "missão de ilha leva o nome da ilha (%s)" % CenaDeMissao.titulo_da_missao("cesto_de_bananas"))
	ok(CenaDeMissao.recompensas("treino").size() == 1, "treino (0 XP, 100 moedas desde 17/12): só o cartão das moedas (%d)" % CenaDeMissao.recompensas("treino").size())
	ok(CenaDeMissao.recompensas("pesca_do_cais").size() == 3, "pesca do cais: XP + moedas + barco")

	# --- gatilho ---
	var prog := ProgressaoDoPersonagem.new()
	var j := CharacterBody3D.new()
	j.name = "Jogador"
	var pedidos: Array = []
	var gat := CenasDeMissao.new()
	gat.progressao = prog
	gat.jogador_de = func() -> Node3D: return j
	gat.tocador = func(m: String, a: String) -> bool:
		pedidos.append([m, a])
		return true
	root.add_child(gat)
	root.add_child(j)
	gat.set_process(false)
	prog.missoes["cesto_de_bananas"] = {"estado": "entregue", "abates": 1}
	gat.observar()
	ok(gat.pendentes().is_empty(), "1ª leitura (save carregado) não pede nada")
	prog.missoes["treino"] = {"estado": "aceita", "abates": 0}
	prog.missoes["rei_da_selva"] = {"estado": "aceita", "abates": 0}
	prog.missoes["resgate_do_bau"] = {"estado": "aceita", "abates": 0}
	gat.observar()
	ok(gat.pendentes().size() == 1 and gat.pendentes()[0].missao == "treino" and gat.pendentes()[0].ato == "oferta",
		"aceitar ao vivo pede a OFERTA; missão de evento e o Baú (cena própria) não (%s)" % str(gat.pendentes()))
	gat._tentar_tocar()
	ok(pedidos.is_empty(), "respiro: não toca no mesmo instante da mudança")
	gat._relogio += CenasDeMissao.RESPIRO
	j.set_meta("is_frozen", true)
	gat._tentar_tocar()
	ok(pedidos.is_empty(), "jogador preso (duelo/cena): espera")
	j.set_meta("is_frozen", false)
	gat._tentar_tocar()
	ok(pedidos == [["treino", "oferta"]], "jogador livre: toca (%s)" % str(pedidos))
	prog.missoes["rei_da_selva"] = {"estado": "entregue", "abates": 1}
	gat.observar()
	ok(gat.pendentes().size() == 1 and gat.pendentes()[0].ato == "entrega", "missão de evento entregue: pede a ENTREGA")
	gat.observar()
	ok(gat.pendentes().size() == 1, "não repete")
	gat._relogio += CenasDeMissao.ESPERA_MAXIMA + 1.0
	gat._tentar_tocar()
	ok(pedidos.size() == 1 and gat.pendentes().is_empty(), "pedido velho demais é descartado")
	# --- oferta ao CHEGAR (treino: aceito e entregue de uma vez no fim da 1ª sessão; a oferta é ao chegar perto do instrutor) ---
	var prog2 := ProgressaoDoPersonagem.new()
	var pedidos2: Array = []
	var gat2 := CenasDeMissao.new()
	gat2.progressao = prog2
	gat2.jogador_de = func() -> Node3D: return j
	gat2.tocador = func(m: String, a: String) -> bool:
		pedidos2.append([m, a])
		return true
	root.add_child(gat2)
	gat2.set_process(false)
	var instrutor := NpcDaIlha.new()
	instrutor.tipo = "npc_treinador"
	root.add_child(instrutor)
	instrutor.global_position = Vector3(30, 0, 0)
	j.global_position = Vector3.ZERO
	await quadros(2)
	gat2.observar()
	gat2._tentar_tocar()
	ok(pedidos2.is_empty(), "treino: longe do instrutor, nada")
	j.global_position = Vector3(27, 0, 0)
	gat2.observar()
	gat2._relogio += CenasDeMissao.RESPIRO
	gat2._tentar_tocar()
	ok(pedidos2 == [["treino", "oferta"]], "treino: chegar perto do instrutor toca a OFERTA (%s)" % str(pedidos2))
	ok("treino" in (prog2.dados_de(CenasDeMissao.SISTEMA).get("ofertas_vistas", []) as Array), "a oferta vista fica no save")
	gat2.observar()
	gat2._tentar_tocar()
	ok(pedidos2.size() == 1, "não repete (nem recarregando: está no save)")
	gat2.queue_free()
	instrutor.queue_free()
	gat.queue_free()
	j.queue_free()

	# --- mundinho ---
	var mundo := Node3D.new()
	mundo.name = "Mundo"
	root.add_child(mundo)
	var chao := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(200, 1, 200)
	forma.shape = caixa
	chao.add_child(forma)
	chao.position.y = -0.5
	mundo.add_child(chao)
	var cam_do_jogo := Camera3D.new()
	mundo.add_child(cam_do_jogo)
	cam_do_jogo.current = true
	var cena := CenaDeMissao.new()
	mundo.add_child(cena)
	var jog := CharacterBody3D.new()
	jog.name = "Jogador"
	mundo.add_child(jog)
	cena.jogador_de = func() -> Node3D: return jog
	var fins: Array = []
	cena.acabou.connect(func(m: String, a: String, p: bool) -> void: fins.append([m, a, p]))
	Engine.time_scale = 8.0

	for id: String in Missoes.TABELA:
		if id in CenasDeMissao.COM_CENA_PROPRIA:
			continue
		var d := Missoes.dados(id)
		var npc := NpcDaIlha.new()
		npc.tipo = str(d.npc)
		mundo.add_child(npc)
		npc.global_position = Vector3.ZERO
		jog.global_position = Vector3(2.0, 0, 1.5)
		await quadros(2)
		if not bool(d.get("por_evento", false)):
			ok(cena.tocar_missao(id, CenaDeMissao.OFERTA), "%s: OFERTA começa" % id)
			await quadros(3)
			ok(cena.painel != null and cena.painel.tem_titulo() and bool(jog.get_meta("is_frozen", false)), "%s: título na tela e jogador travado" % id)
			await ate(func() -> bool: return cena.cena._i == 3 and cena._feito.has("objetivo"), 20.0)
			ok(cena.painel != null and cena.painel.quantos_cartoes() == 1, "%s: cartão do objetivo" % id)
			await ate(func() -> bool: return not cena.rodando(), 20.0)
			ok(fins.back() == [id, "oferta", false], "%s: oferta terminou sozinha" % id)
		ok(cena.tocar_missao(id, CenaDeMissao.ENTREGA) and not cena.solo, "%s: ENTREGA com o NPC" % id)
		ok(bool(npc.get_meta("em_cena", false)), "%s: o NPC sabe que está em cena (não sobrescreve o gesto)" % id)
		var n_rec := CenaDeMissao.recompensas(id).size()
		await ate(func() -> bool: return cena.cena._i == 2, 20.0)
		ok(cena.painel != null and cena.painel.quantos_cartoes() == n_rec, "%s: %d cartões de recompensa" % [id, n_rec])
		ok(cena.moedas.size() == (CenaDeMissao.MOEDAS if int(d.get("ouro", 0)) > 0 else 0), "%s: moedas só se paga moedas" % id)
		await ate(func() -> bool: return not cena.rodando(), 20.0)
		await quadros(2)
		ok(fins.back() == [id, "entrega", false] and not bool(jog.get_meta("is_frozen", false)) and cena.painel == null and cena.moedas.is_empty()
			and not npc.has_meta("em_cena"),
			"%s: entrega acabou e devolveu tudo" % id)
		npc.queue_free()
		await quadros(2)

	# --- lugar livre: uma parede entre o NPC e o jogador → o jogador vai para outro lado, no chão ---
	var npc_p := NpcDaIlha.new()
	npc_p.tipo = "npc_treinador"
	mundo.add_child(npc_p)
	npc_p.global_position = Vector3.ZERO
	var parede := StaticBody3D.new()
	var fp := CollisionShape3D.new()
	var bp := BoxShape3D.new()
	bp.size = Vector3(0.4, 3.0, 4.0)
	fp.shape = bp
	parede.add_child(fp)
	mundo.add_child(parede)
	parede.global_position = Vector3(1.6, 1.5, 0.0)
	jog.global_position = Vector3(4.0, 0, 0.0)
	await quadros(3)
	ok(cena.tocar_missao("treino", CenaDeMissao.ENTREGA), "entrega com parede no caminho começa")
	await quadros(3)
	var dir := Vector3(jog.global_position.x, 0, jog.global_position.z).normalized()
	ok(dir.dot(Vector3.RIGHT) < 0.9 and absf(jog.global_position.y) < 0.3, "o jogador NÃO foi posto atrás da parede (dir %s, y %.2f)" % [str(dir), jog.global_position.y])
	cena.pular()
	await quadros(3)
	parede.queue_free()
	npc_p.queue_free()
	await quadros(2)

	# --- SOLO: o NPC longe ---
	var longe := NpcDaIlha.new()
	longe.tipo = "npc_macaco_vigia"
	mundo.add_child(longe)
	longe.global_position = Vector3(60, 0, 0)
	jog.global_position = Vector3(0, 0, 0)
	await quadros(2)
	ok(not cena.tocar_missao("rei_da_selva", CenaDeMissao.OFERTA), "oferta sem o NPC por perto não toca")
	var pos_antes := jog.global_position
	ok(cena.tocar_missao("rei_da_selva", CenaDeMissao.ENTREGA) and cena.solo, "entrega com o NPC longe = SOLO")
	await quadros(3)
	ok(jog.global_position.distance_to(pos_antes) < 0.2, "solo: o jogador não é teletransportado")
	await ate(func() -> bool: return not cena.rodando(), 20.0)
	await quadros(2)
	ok(fins.back() == ["rei_da_selva", "entrega", false] and not bool(jog.get_meta("is_frozen", false)), "solo terminou e devolveu o jogador")
	# pular no meio
	ok(cena.tocar_missao("rei_da_selva", CenaDeMissao.ENTREGA), "de novo")
	await quadros(30)
	cena.pular()
	await quadros(3)
	var sobras := mundo.find_children("MoedaDaCena", "", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	ok(fins.back()[2] == true and sobras.is_empty() and not jog.has_meta("pose_de_skill"), "pular: nada sobra, jogador sem pose")
	ok(not CenaCinematografica.alguma_rodando(self), "nenhuma cutscene marcada como rodando")
	Engine.time_scale = 1.0
	print("%d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
