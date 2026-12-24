extends SceneTree
# ============================================================================
#  DAWN — BLOCOS 2 e 3 (04/12/2026, docs/DAWN_O_QUE_FALTA.md), na cena REAL do Modo História. Cadeia depois do trabalho da Dadan:
#    bando do Bluejam (Gray Terminal) → tesouro dos irmãos (árvore oca) → incêndio (resgatar 5) → copos de sakê → bandeira do Sabo
#    → treino do Garp (corrida ao topo do Colubo) → piratas do Ruivo (mesa do bar). A partida está em `test_dawn_bloco1`.
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_dawn_blocos_2_3.gd
# ============================================================================
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["o_bando_do_bluejam", "o_tesouro_dos_irmaos", "o_incendio", "os_copos_de_sake", "o_barco_do_sabo", "o_treino_do_garp", "os_piratas_do_ruivo"]
var falhas := 0
var oks := 0
var cena
var prog: ProgressaoDoPersonagem
var j: Node3D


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


func _ir(p: Vector3, quadros := 30) -> void:
	j.global_position = p
	j.set("velocity", Vector3.ZERO)
	await q(quadros)


func _aceitar(m: String) -> bool:
	return prog.aceitar_missao(m)


func _entregar(m: String) -> bool:
	return prog.entregar_missao(m)


## Bate em `alvo` a cada 0,3 s de relógio até cair (chefe = 10 barras com 1 s de pausa entre elas).
func _derrubar(alvo: Node, dano := 500.0) -> int:
	var golpes := 0
	while is_instance_valid(alvo) and not alvo.has_meta("bluejam_caiu") and golpes < 120:
		alvo.call("take_damage", dano, j.global_position)
		golpes += 1
		await create_timer(0.3).timeout
	return golpes


func _rodar() -> void:
	var arq := "user://test_dawn_blocos_2_3.json"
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
	cena = current_scene
	prog = cena.get("progressao")
	j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	for m in ["o_bandido_higuma", "recado_do_prefeito", "trabalho_da_dadan"]:
		prog.missoes[m] = {"estado": Missoes.ENTREGUE, "abates": int(Missoes.dados(m)["meta"])}
	prog.ilhas_visitadas.append(Ilhas.COMERCIO)

	print("\n-- a tabela --")
	var anterior := "trabalho_da_dadan"
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and Missoes.dados(m)["depois_de"] == anterior and Missoes.dados(m)["ilha"] == Ilhas.COMERCIO
		anterior = m
	ok("7 missões em cadeia, uma por vez, até o Ruivo", em_ordem and Missoes.dados("a_partida")["depois_de"] == "os_piratas_do_ruivo")
	for t in ["npc_garp", "npc_dogra", "npc_magra"]:
		var n: NpcDaIlha = null
		for x in (cena.get("_npcs") as NpcsDaIlha).npcs:
			if is_instance_valid(x) and x.tipo == t:
				n = x
		ok("%s no mapa e dá missão" % t, n != null and n.loja() != null and NpcDaIlha.ficha(t).has("missao"))
	ok("pular a ordem vale entre NPCs (tesouro antes do Bluejam)", _aceitar("o_tesouro_dos_irmaos"))
	prog.missoes.erase("o_tesouro_dos_irmaos")

	print("\n-- 1. o bando do Bluejam --")
	var gt: GrayTerminal = cena.get("gray_terminal")
	ok("aceita", _aceitar("o_bando_do_bluejam"))
	await _ir(GrayTerminal.CENTRO + Vector3(0, 40, 70), 200)
	ok("longe do Gray Terminal ninguém nasce", gt.bando.is_empty())
	await _ir(GrayTerminal.CENTRO + Vector3(0, 30, 20), 200)
	ok("chegando, nascem 6 (%d)" % gt.bando.size(), gt.bando.size() == 6)
	var porchemy: PersonagemMinePiece = null
	for p in gt.bando:
		if str(p.ficha.get("nome")) == "Porchemy":
			porchemy = p
	ok("o Porchemy é o chefe, com 4× a vida", porchemy != null and bool(porchemy.ficha.get("chefe")) and float(porchemy.ficha["vida"]) >= 60.0)
	ok("hostis (facção raid:) e marcados", gt.bando.all(func(p): return str(p.ficha["faccao"]).begins_with("raid:") and p.is_in_group("objetivo_de_missao")))
	var dois: Array = gt.bando.slice(0, 2)
	for p in dois:
		await _derrubar(p)
	await q(5)
	ok("2 derrubados contam (%s)" % Missoes.contagem("o_bando_do_bluejam", prog), prog.abates_da_missao("o_bando_do_bluejam") == 2)
	await _ir(GrayTerminal.CENTRO + Vector3(0, 40, 200), 60)
	ok("indo embora, os vivos somem", gt.bando.is_empty())
	await _ir(GrayTerminal.CENTRO + Vector3(0, 30, 20), 200)
	ok("na volta nascem só os 4 que faltam (%d)" % gt.bando.size(), gt.bando.size() == 4)
	for p in gt.bando.duplicate():
		await _derrubar(p)
	await q(5)
	ok("6 → pronta", prog.estado_da_missao("o_bando_do_bluejam") == Missoes.PRONTA)
	ok("a Dadan paga", _entregar("o_bando_do_bluejam"))

	print("\n-- 2. o tesouro dos irmãos --")
	var lugares: LugaresDeHistoria = cena.get("lugares_de_historia")
	ok("aceita (Dogra)", _aceitar("o_tesouro_dos_irmaos"))
	var arvore: Node3D = lugares.pontos["o_tesouro_dos_irmaos"]
	await q(3)
	ok("o lugar tem marcador", arvore.is_in_group("objetivo_de_missao"))
	await _ir(arvore.global_position + Vector3(0, 20, 30), 200)
	ok("perto, o chão do lugar foi medido (y %.1f)" % arvore.global_position.y, bool(arvore.get_meta("chao_medido")) and arvore.global_position.y < 39.0)
	await _ir(arvore.global_position + Vector3(1.0, 1.0, 0.0), 20)
	ok("dica do E: \"%s\"" % lugares.dica(), lugares.dica().contains("árvore oca"))
	ok("E → encontrado e a cena toca", lugares.interagir() and lugares.cena.rodando())
	lugares.cena.pular()
	await q(5)
	ok("pronta; a cena limpou os objetos", prog.estado_da_missao("o_tesouro_dos_irmaos") == Missoes.PRONTA and lugares._objetos.is_empty())
	ok("o Dogra paga (800 moedas)", _entregar("o_tesouro_dos_irmaos"))

	print("\n-- 3. o incêndio --")
	ok("aceita", _aceitar("o_incendio"))
	await _ir(GrayTerminal.CENTRO + Vector3(0, 30, 20), 200)
	ok("chegando, o lixão pega fogo: %d focos, %d presos" % [gt.focos.size(), gt.presos.size()], gt.queimando and gt.focos.size() == GrayTerminal.FOCOS.size() and gt.presos.size() == 5)
	for i in 400:                                        # a cutscene de entrega da missão anterior guarda e DEVOLVE a imunidade do teste ao acabar
		if not CenaCinematografica.alguma_rodando(self):
			break
		await create_timer(0.05).timeout
	j.remove_meta("damage_immune")
	var vida0 := float(j.get("health"))
	await _ir(gt.focos[0].global_position + Vector3.UP, 60)
	ok("as chamas queimam (vida %.1f → %.1f)" % [vida0, float(j.get("health"))], float(j.get("health")) < vida0)
	j.set_meta("damage_immune", true)
	if j.has_method("heal"):
		j.call("heal", 999.0)
	var preso: Node3D = gt.presos[0]
	await _ir(preso.global_position + Vector3(1.0, 1.0, 0.0), 10)
	ok("E tira o morador", gt.dica() != "" and gt.interagir() and prog.abates_da_missao("o_incendio") == 1)
	gt.tempo_restante = 0.01
	await q(5)
	ok("o tempo acaba: o fogo apaga e a contagem zera", not gt.queimando and prog.abates_da_missao("o_incendio") == 0 and prog.estado_da_missao("o_incendio") == Missoes.ACEITA)
	await q(10)
	ok("parado ali, não reacende sozinho", not gt.queimando)
	await _ir(GrayTerminal.CENTRO + Vector3(0, 40, 120), 30)
	await _ir(GrayTerminal.CENTRO + Vector3(0, 30, 20), 30)
	ok("de volta, recomeça com 5 presos", gt.queimando and gt.presos.size() == 5)
	for c in gt.presos.duplicate():
		await _ir(c.global_position + Vector3(1.0, 1.0, 0.0), 6)
		gt.interagir()
	ok("5 resgatados → pronta e o fogo apaga", prog.estado_da_missao("o_incendio") == Missoes.PRONTA and not gt.queimando)
	ok("a Dadan paga", _entregar("o_incendio"))

	print("\n-- 4. copos de sakê e 5. a bandeira do Sabo --")
	for m in ["os_copos_de_sake", "o_barco_do_sabo"]:
		ok("aceita %s" % m, _aceitar(m))
		var no: Node3D = lugares.pontos[m]
		await _ir(no.global_position + Vector3(0, 20, 30), 200)
		await _ir(no.global_position + Vector3(1.0, 1.0, 0.0), 20)
		ok("chão medido e E vale (%s)" % lugares.dica(), bool(no.get_meta("chao_medido")) and lugares.interagir())
		lugares.cena.pular()
		await q(5)
		ok("pronta e entregue", prog.estado_da_missao(m) == Missoes.PRONTA and _entregar(m))

	print("\n-- 6. o treino do Garp --")
	var tg: TreinoDoGarp = cena.get("treino_do_garp")
	var garp: Node3D = tg._garp()
	ok("o Garp está na praça", garp != null and Vector2(garp.global_position.x - 2250, garp.global_position.z - 165).length() < 20.0)
	ok("aceita", _aceitar("o_treino_do_garp"))
	await _ir(garp.global_position + Vector3(2, 1, 2), 20)
	await _ir(garp.global_position + Vector3(0, 1, -20), 20)
	ok("sair da roda do Garp larga a corrida", tg.estado == TreinoDoGarp.Estado.CORRENDO and tg.tempo_restante > 80.0)
	tg.tempo_restante = 0.01
	await q(5)
	ok("tempo estourado → punho do amor", tg.estado == TreinoDoGarp.Estado.PUNIDO and prog.estado_da_missao("o_treino_do_garp") == Missoes.ACEITA)
	await _ir(garp.global_position + Vector3(2, 1, 2), 20)
	ok("de volta à roda, pode tentar de novo", tg.estado == TreinoDoGarp.Estado.ESPERANDO)
	await _ir(garp.global_position + Vector3(0, 1, -20), 20)
	await _ir(TreinoDoGarp.TOPO + Vector3(0, 60, 40), 200)
	await _ir(Vector3(TreinoDoGarp.TOPO.x, tg.topo.global_position.y + 1.0, TreinoDoGarp.TOPO.z), 20)
	ok("no topo do Colubo a tempo → pronta (topo y %.1f)" % tg.topo.global_position.y, prog.estado_da_missao("o_treino_do_garp") == Missoes.PRONTA)
	ok("o Garp paga", _entregar("o_treino_do_garp"))

	print("\n-- 7. os piratas do Ruivo --")
	ok("aceita (Makino)", _aceitar("os_piratas_do_ruivo"))
	var mesa: Node3D = lugares.pontos["os_piratas_do_ruivo"]
	var makino: Node3D = null
	for x in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if is_instance_valid(x) and x.tipo == "npc_makino":
			makino = x
	ok("a mesa fica dentro do bar, perto da Makino (%.1f m)" % mesa.global_position.distance_to(makino.global_position), mesa.global_position.distance_to(makino.global_position) < 7.0)
	await _ir(mesa.global_position + Vector3(0.5, 0.5, 0.0), 30)
	ok("E à mesa → a história e a cena (com o bando do Shanks)", lugares.interagir() and lugares.cena.rodando())
	print("     objetos da cena: ", lugares._objetos.size())
	lugares.cena.pular()
	await q(5)
	ok("pronta e entregue → a partida liberada", _entregar("os_piratas_do_ruivo") and prog.aceitar_missao("a_partida"))

	print("\nDAWN_BLOCOS_2_3 %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
