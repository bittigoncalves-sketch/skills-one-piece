extends SceneTree
# ============================================================================
#  DAWN — BLOCO 1 (04/12/2026, docs/DAWN_O_QUE_FALTA.md), na cena REAL do Modo História:
#    • o prefeito Woop Slap na praça e o bando da Dadan (Dadan, Dogra, Magra) no esconderijo, de pé no chão;
#    • cadeia: Higuma → recado do prefeito (falar com a Dadan) → 3 feras do Colubo → a partida (Senhor dos Mares no píer);
#    • a fera surge só com a missão aceita e o jogador na ponta do píer; vencida, a missão fica pronta; entregue, a bússola aponta a 4ª ilha.
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_dawn_bloco1.gd
# ============================================================================
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
var falhas := 0
var oks := 0


func ok(msg: String, cond: bool) -> void:
	if cond:
		oks += 1
	else:
		falhas += 1
	print(("  ✅ " if cond else "  ❌ ") + msg)


func q(n: int) -> void:
	for i in n:
		await process_frame


func _init() -> void:
	_rodar.call_deferred()


func _npc(cena: Node, tipo: String) -> NpcDaIlha:
	for n in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if is_instance_valid(n) and n.tipo == tipo:
			return n
	return null


func _ir(j: Node3D, p: Vector3) -> void:
	j.global_position = p
	j.set("velocity", Vector3.ZERO)
	await q(20)


func _rodar() -> void:
	var arq := "user://test_dawn_bloco1.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await create_timer(4.0).timeout
	var cena = current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var npcs: NpcsDaIlha = cena.get("_npcs")
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)

	print("\n-- a tabela --")
	ok("as 3 missões existem na Dawn", ["recado_do_prefeito", "trabalho_da_dadan", "a_partida"].all(func(m): return Missoes.existe(m) and Missoes.dados(m)["ilha"] == Ilhas.COMERCIO))
	ok("em cadeia: Higuma → recado → Dadan … → Ruivo → partida", Missoes.dados("recado_do_prefeito")["depois_de"] == "o_bandido_higuma"
		and Missoes.dados("trabalho_da_dadan")["depois_de"] == "recado_do_prefeito" and Missoes.dados("a_partida")["depois_de"] == "os_piratas_do_ruivo")
	ok("a partida dá a rota da 4ª ilha (%s)" % Ilhas.nome(Ilhas.QUARTA), Missoes.dados("a_partida")["premio"] == "ilha_quarta" and Ilhas.existe(Ilhas.QUARTA))

	print("\n-- os NPCs no mapa --")
	var ilha := func(n: Node3D) -> String: return str(cena.call("Ilhas_ilha_em", n.global_position))
	for t in ["npc_woop_slap", "npc_dadan", "npc_dogra", "npc_magra"]:
		var n := _npc(cena, t)
		ok("%s existe na Dawn" % t, n != null and ilha.call(n) == Ilhas.COMERCIO)
	var woop := _npc(cena, "npc_woop_slap")
	var dadan := _npc(cena, "npc_dadan")
	ok("o prefeito está na praça do moinho (Foosha)", woop != null and Vector2(woop.global_position.x - 2250, woop.global_position.z - 165).length() < 20.0)
	ok("o bando está no esconderijo do Colubo", dadan != null and Vector2(dadan.global_position.x - 2175, dadan.global_position.z + 25).length() < 15.0)

	print("\n-- antes do Higuma: já pode (19/12/2026) --")
	ok("o recado (outro NPC) pode ser aceito antes do Higuma", prog.aceitar_missao("recado_do_prefeito"))
	prog.missoes.erase("recado_do_prefeito")
	prog.missoes["o_bandido_higuma"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.ilhas_visitadas.append(Ilhas.COMERCIO)

	print("\n-- 1. o recado do prefeito --")
	await _ir(j, woop.global_position - woop.global_basis.z * 2.0 + Vector3.UP)
	ok("na Dawn, a da vez do prefeito é o recado", woop.loja().call("atual", prog) == "recado_do_prefeito")
	ok("E no prefeito abre a conversa", npcs.interagir())
	cena.get("_hud").call("fechar_loja") if cena.get("_hud").has_method("fechar_loja") else null
	ok("aceita o recado", prog.aceitar_missao("recado_do_prefeito"))
	await _ir(j, dadan.global_position - dadan.global_basis.z * 2.0 + Vector3.UP)
	ok("E na Dadan entrega o recado", npcs.interagir() and prog.estado_da_missao("recado_do_prefeito") == Missoes.PRONTA)
	cena.get("_hud").call("fechar_loja") if cena.get("_hud").has_method("fechar_loja") else null
	ok("o prefeito paga (1500 XP, 150 moedas)", prog.entregar_missao("recado_do_prefeito"))

	print("\n-- Dogra e Magra falam --")
	var dogra := _npc(cena, "npc_dogra")
	await _ir(j, dogra.global_position - dogra.global_basis.z * 1.5 + Vector3.UP)
	npcs.interagir()
	cena.get("_hud").call("fechar_loja") if cena.get("_hud").has_method("fechar_loja") else null
	var fala: String = (dogra.get("_fala") as Label3D).text if dogra.get("_fala") is Label3D else str(dogra.get("_fala").get("text"))
	ok("o Dogra fala ao E (agora com a missão do tesouro): \"%s\"" % fala.left(60), not fala.is_empty())

	print("\n-- 2. ninguém come de graça --")
	ok("aceita o trabalho da Dadan", prog.aceitar_missao("trabalho_da_dadan"))
	var animal: AnimalDaIlha = null
	var coelho: AnimalDaIlha = null
	await _ir(j, Vector3(2230, 30, -60))
	for i in 200:
		await q(5)
		for a in root.find_children("*", "AnimalDaIlha", true, false):
			if a.especie in cena.get("FERAS_DO_COLUBO") and animal == null:
				animal = a
			elif a.especie == "dawn_animal_coelho" and coelho == null:
				coelho = a
		if animal != null and coelho != null:
			break
	ok("há feras no Colubo (%s)" % (animal.especie if animal != null else "nenhuma"), animal != null)
	if coelho != null:
		cena.call("_ao_abater_animal", coelho)
		ok("coelho não conta como fera", prog.abates_da_missao("trabalho_da_dadan") == 0)
	for i in 3:
		if animal != null:
			cena.call("_ao_abater_animal", animal)
	ok("3 feras abatidas → pronta (%s)" % Missoes.contagem("trabalho_da_dadan", prog), prog.estado_da_missao("trabalho_da_dadan") == Missoes.PRONTA)
	ok("a Dadan paga", prog.entregar_missao("trabalho_da_dadan"))

	print("\n-- 3. a partida --")
	var sm: SenhorDosMares = cena.get("senhor_dos_mares")
	ok("o Senhor dos Mares achou o píer (ponta %s)" % str(sm.ponta), sm != null and sm.ponta != Vector3.INF)
	ok("a ponta é a do píer da Foosha, mar adentro", sm.ponta.z > 270.0 and absf(sm.ponta.x - 2215.0) < 3.0 and sm.ponto_no_mar.z > sm.ponta.z + 20.0)
	await _ir(j, sm.ponta + Vector3.UP)
	ok("sem a missão aceita, nada surge", not is_instance_valid(sm.besta))
	ok("a partida espera a cadeia dos blocos 2 e 3", not prog.aceitar_missao("a_partida"))
	for m in ["o_bando_do_bluejam", "o_tesouro_dos_irmaos", "o_incendio", "os_copos_de_sake", "o_barco_do_sabo", "o_treino_do_garp", "os_piratas_do_ruivo"]:
		prog.missoes[m] = {"estado": Missoes.ENTREGUE, "abates": int(Missoes.dados(m)["meta"])}      # (testados em test_dawn_blocos_2_3)
	ok("a Makino dá a partida", prog.aceitar_missao("a_partida"))
	await _ir(j, sm.ponta + Vector3(0, 1, -30))
	ok("marcador na ponta do píer", sm.get("_marca").is_in_group("objetivo_de_missao"))
	ok("longe da ponta ainda não surge", not is_instance_valid(sm.besta))
	await _ir(j, sm.ponta + Vector3.UP)
	await q(10)
	var b: Node3D = sm.besta
	ok("na ponta, a fera surge", is_instance_valid(b))
	if is_instance_valid(b):
		ok("nome e vida próprios (%s, %d)" % [b.get("ficha")["nome"], int(b.get("max_health"))], b.get("ficha")["nome"] == "Senhor dos Mares" and is_equal_approx(float(b.get("max_health")), SenhorDosMares.VIDA))
		ok("é chefe (barra no topo) e inimiga", b.is_in_group(BarrasDeChefes.GRUPO) and b.is_in_group("enemy") and bool(b.get("agressiva")))
		ok("no mar, diante do píer", Vector2(b.global_position.x - sm.ponto_no_mar.x, b.global_position.z - sm.ponto_no_mar.z).length() < 6.0)
		ok("%.1f× a serpente comum" % (b.get("modelo") as Node3D).scale.x, is_equal_approx((b.get("modelo") as Node3D).scale.x, SenhorDosMares.ESCALA))
		ok("o marcador sai quando ela surge", not sm.get("_marca").is_in_group("objetivo_de_missao"))
		var xp0 := prog.xp + prog.nivel * 1000000
		var golpes := 0
		while str(b.get("estado")) != "morto" and golpes < 90:      # chefe = 10 barras e 1 s sem perder vida depois de cada uma (`VidaEmBarras`)
			b.call("take_damage", 500.0, j.global_position)
			golpes += 1
			await create_timer(0.3).timeout
		await q(5)
		print("     caiu com %d golpes de 500" % golpes)
		ok("vencida → pronta", prog.estado_da_missao("a_partida") == Missoes.PRONTA)
		ok("e dá o XP de besta", prog.xp + prog.nivel * 1000000 > xp0)
	ok("entregar à Makino", prog.entregar_missao("a_partida"))
	ok("rota da 4ª ilha liberada", bool(prog.desbloqueios.get("ilha_quarta", false)))
	var bussola: Control = null
	for c in cena.get("_hud").get_children():            # a bússola de ILHA (a de missão e a do localizador usam o mesmo script, sem caixa)
		if c.has_method("destino_ativo") and (c.get("caixa") as Rect2).has_area():
			bussola = c
	print("     destinos: ", bussola.get("destinos") if bussola != null else "sem bússola de ilha")
	ok("a bússola aponta a %s" % Ilhas.nome(Ilhas.QUARTA), bussola != null and bussola.call("destino_ativo")[0] == Ilhas.QUARTA)
	prog.salvar(arq)
	var salvo := ProgressaoDoPersonagem.carregar(arq)
	ok("o desbloqueio vai para o save", bool(salvo.desbloqueios.get("ilha_quarta", false)))

	print("\nDAWN_BLOCO1 %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
