extends SceneTree
# ============================================================================
#  VILA SYRUP — o arco do Kuro, do começo ao fim, no jogo (headless). docs/SYRUP_VILLAGE_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_syrup_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["o_mentiroso", "o_plano_do_mordomo", "a_ladeira", "os_gatos_de_guarda", "o_capitao_kuro", "o_going_merry"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDoKuro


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


func _npc(tipo: String) -> NpcDaIlha:
	for x in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if is_instance_valid(x) and x.tipo == tipo:
			return x
	return null


func _chefe() -> PersonagemMinePiece:
	for p in arco.inimigos:
		if is_instance_valid(p) and bool(p.get_meta("arco_chefe", false)):
			return p
	return null


func _esperar_cenas() -> void:
	for i in 600:
		if not CenaCinematografica.alguma_rodando(self) and not bool(j.get_meta("em_cena", false)):
			return
		await create_timer(0.05).timeout


func _chefes() -> Array:
	return arco.inimigos.filter(func(p) -> bool: return is_instance_valid(p) and bool(p.get_meta("arco_chefe", false)) and not p.has_meta("arco_caiu"))


func _usar(nome: String, missao: String) -> void:
	await _ir(arco.ponto(nome) + Vector3(0, 1.5, 12), 60)
	await _ir(arco.ponto(nome) + Vector3(0, 1.0, 0), 10)
	ok("dica: \"%s\"" % arco.dica(), arco.dica().begins_with("E — "))
	ok("E → conta e toca a cena", arco.interagir() and arco.cena.rodando())
	await q(5)
	arco.cena.pular()
	await q(10)
	ok("%s: pronta e entregue" % missao, arco._objetos.is_empty() and prog.entregar_missao(missao))


func _derrubar(alvo: Node) -> void:
	var golpes := 0
	while is_instance_valid(alvo) and not alvo.has_meta("arco_caiu") and golpes < 200:
		alvo.call("take_damage", 500.0, j.global_position)
		golpes += 1
		await create_timer(0.3).timeout


func _esperar_chegada(nome: String) -> void:
	for i in 100:
		await _ir(arco.ponto(nome) + Vector3(4, 1.5, 14), 2)
		await create_timer(0.1).timeout
		if not arco.inimigos.is_empty():
			return


func _rodar() -> void:
	var arq := "user://test_syrup_arco.json"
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
	arco = cena.get("arco_do_kuro")

	print("\n-- a tabela e a ilha --")
	var anterior := "rumo_a_syrup"
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and Missoes.dados(m)["depois_de"] == anterior and Missoes.dados(m)["ilha"] == Ilhas.SEXTA
		anterior = m
	ok("6 missões em cadeia depois de Orange Town", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("a partida de Orange Town libera a rota", Missoes.dados("rumo_a_syrup").get("premio", "") == "ilha_sexta" and prog.desbloqueios.has("ilha_sexta"))
	prog.missoes["rumo_a_syrup"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("rumo_a_syrup") and prog.desbloqueios["ilha_sexta"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_sexta"] == true)
	cena.call("ir_a_ilha", Ilhas.SEXTA)
	await create_timer(12.0).timeout
	await _ir(Vector3(4420, 12, -1050 + 80), 60)
	await create_timer(3.0).timeout
	for t in ["npc_usopp", "npc_kaya", "npc_merry"]:
		var n := _npc(t)
		ok("%s no mapa e dá missão" % t, n != null and n.loja() != null)
	ok("o jogador fica no chão da ilha (y %.1f)" % j.global_position.y, j.global_position.y > -1.0 and j.global_position.y < 24.0)

	print("\n-- 1. o mentiroso --")
	ok("aceita (Usopp)", prog.aceitar_missao("o_mentiroso"))
	await _usar("portao", "o_mentiroso")
	print("\n-- 2. o plano do mordomo --")
	ok("aceita (Usopp)", prog.aceitar_missao("o_plano_do_mordomo"))
	await _usar("falesia", "o_plano_do_mordomo")
	await _esperar_cenas()

	print("\n-- 3. a ladeira --")
	ok("aceita (Usopp)", prog.aceitar_missao("a_ladeira"))
	await _esperar_chegada("ladeira")
	ok("a praia está abaixo e o alto acima da ladeira (%.1f < %.1f < %.1f)" % [arco.ponto("praia").y, arco.ponto("ladeira").y, arco.ponto("falesia").y],
		arco.ponto("praia").y + 2.0 < arco.ponto("falesia").y)
	ok("1ª leva: 4 Gatos Negros, sem chefe (%d)" % arco.inimigos.size(), arco.leva == 1 and arco.inimigos.size() == 4 and _chefes().is_empty())
	ok("inimigos em cima da rampa", arco.inimigos.all(func(p) -> bool: return p.global_position.y > arco.ponto("praia").y - 1.0))
	for onda in [2, 3]:
		for p in arco.inimigos.duplicate():
			await _derrubar(p)
		for i in 120:
			await create_timer(0.1).timeout
			if arco.leva == onda and not arco.inimigos.is_empty():
				break
		ok("leva %d sobe (%d inimigos)" % [onda, arco.inimigos.size()], arco.leva == onda and arco.inimigos.size() == (5 if onda == 2 else 4))
	var jango := _chefe()
	ok("o Jango vem na última", jango != null)
	if jango != null:
		await _derrubar(jango)
	ok("Jango caído conta", prog.estado_da_missao("a_ladeira") == Missoes.PRONTA and prog.entregar_missao("a_ladeira"))
	await create_timer(0.5).timeout
	ok("a luta zera", arco.leva == 0 and arco.inimigos.is_empty())

	print("\n-- 4. os gatos de guarda --")
	ok("aceita (Merry)", prog.aceitar_missao("os_gatos_de_guarda"))
	await _esperar_chegada("estrada")
	ok("Sham e Buchi, dois chefes (%d)" % _chefes().size(), _chefes().size() == 2)
	if _chefes().size() == 2:
		await _derrubar(_chefes()[0])
		await create_timer(0.5).timeout
		ok("caiu um: o outro continua de pé", _chefes().size() == 1 and prog.estado_da_missao("os_gatos_de_guarda") == Missoes.ACEITA)
		await _derrubar(_chefes()[0])
	ok("os dois caídos contam", prog.estado_da_missao("os_gatos_de_guarda") == Missoes.PRONTA and prog.entregar_missao("os_gatos_de_guarda"))

	print("\n-- 5. o capitão Kuro --")
	ok("aceita (Kaya)", prog.aceitar_missao("o_capitao_kuro"))
	await _esperar_chegada("jardim")
	var kuro := _chefe()
	ok("o Kuro no jardim", kuro != null)
	if kuro != null:
		ok("vida do Kuro escalada pelo nível (%.0f)" % float(kuro.ficha["vida"]),
			is_equal_approx(float(kuro.ficha["vida"]), ArcoDeIlha.vida_de_chefe("", 180.0 * ArcoDoKuro.VIDA_KURO)))
		await _derrubar(kuro)
	ok("Kuro caído conta", prog.estado_da_missao("o_capitao_kuro") == Missoes.PRONTA and prog.entregar_missao("o_capitao_kuro"))

	print("\n-- 6. o Going Merry --")
	await _esperar_cenas()
	ok("aceita (Merry)", prog.aceitar_missao("o_going_merry"))
	await _usar("pier", "o_going_merry")

	print("\nSYRUP_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
