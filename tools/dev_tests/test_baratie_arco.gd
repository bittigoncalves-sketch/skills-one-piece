extends SceneTree
# ============================================================================
#  BARATIE — o arco do Don Krieg, do começo ao fim, no jogo (headless). docs/BARATIE_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_baratie_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["um_prato_de_comida", "a_defesa_do_baratie", "o_comandante_gin", "o_don_krieg", "rumo_ao_all_blue"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDoKrieg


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
	var arq := "user://test_baratie_arco.json"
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
	arco = cena.get("arco_do_krieg")

	print("\n-- a tabela e o navio --")
	var anterior := ""
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and str(Missoes.dados(m).get("depois_de", "")) == anterior and Missoes.dados(m)["ilha"] == Ilhas.SETIMA
		anterior = m
	ok("5 missões em cadeia", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("o Going Merry libera a rota", Missoes.dados("o_going_merry").get("premio", "") == "ilha_setima" and prog.desbloqueios.has("ilha_setima"))
	prog.missoes["o_going_merry"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("o_going_merry") and prog.desbloqueios["ilha_setima"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_setima"] == true)
	cena.call("ir_a_ilha", Ilhas.SETIMA)
	await create_timer(12.0).timeout
	await q(60)
	ok("chega no convés, não no mar (y %.2f)" % j.global_position.y, j.global_position.y > 1.8 and j.global_position.y < 6.0
		and Vector2(j.global_position.x - 5000.0, j.global_position.z + 1050.0).length() < 40.0)
	for t in ["npc_zeff", "npc_sanji_baratie"]:
		var n := _npc(t)
		ok("%s no mapa e dá missão" % t, n != null and n.loja() != null)
		ok("%s com os pés no convés (y %.2f)" % [t, n.global_position.y if n != null else -9.0], n != null and absf(n.global_position.y - 2.25) < 0.4)
	for d: Array in [["proa", Vector2(0, 17)], ["leste", Vector2(25, 0)], ["oeste", Vector2(-25, 0)], ["popa", Vector2(0, -27)]]:
		await _ir(Vector3(5000 + d[1].x, 6.0, -1050 + d[1].y), 90)
		ok("o convés segura o jogador em %s (y %.2f)" % [d[0], j.global_position.y], j.global_position.y > 1.9 and j.global_position.y < 4.0)

	print("\n-- 1. um prato de comida --")
	ok("aceita (Sanji)", prog.aceitar_missao("um_prato_de_comida"))
	await _usar("proa", "um_prato_de_comida")
	await _esperar_cenas()

	print("\n-- 2. a defesa do Baratie --")
	ok("aceita (Zeff)", prog.aceitar_missao("a_defesa_do_baratie"))
	await _esperar_chegada("proa")
	ok("1ª leva: 4 piratas, sem chefe (%d)" % arco.inimigos.size(), arco.leva == 1 and arco.inimigos.size() == 4 and _chefes().is_empty())
	ok("inimigos em cima do convés", arco.inimigos.all(func(p) -> bool: return p.global_position.y > 1.8 and p.global_position.y < 4.0))
	for p in arco.inimigos.duplicate():
		await _derrubar(p)
	for i in 120:
		await create_timer(0.1).timeout
		if arco.leva == 2 and not arco.inimigos.is_empty():
			break
	ok("2ª leva traz o Pearl (%d inimigos)" % arco.inimigos.size(), arco.leva == 2 and arco.inimigos.size() == 4 and _chefes().size() == 1)
	if _chefe() != null:
		await _derrubar(_chefe())
	ok("Pearl caído conta", prog.estado_da_missao("a_defesa_do_baratie") == Missoes.PRONTA and prog.entregar_missao("a_defesa_do_baratie"))

	for d: Array in [["o_comandante_gin", "leste", "Gin", 25.0], ["o_don_krieg", "oeste", "Don Krieg", -25.0]]:
		print("\n-- %s --" % d[2])
		await create_timer(0.5).timeout
		ok("aceita", prog.aceitar_missao(d[0]))
		await _esperar_chegada(d[1])
		var chefe := _chefe()
		ok("%s na plataforma" % d[2], chefe != null and absf(chefe.global_position.x - (5000.0 + float(d[3]))) < 11.0 and chefe.global_position.y > 1.8)
		if chefe != null:
			await _derrubar(chefe)
		ok("%s caído conta" % d[2], prog.estado_da_missao(d[0]) == Missoes.PRONTA and prog.entregar_missao(d[0]))

	print("\n-- 5. rumo ao All Blue --")
	await _esperar_cenas()
	ok("aceita (Zeff)", prog.aceitar_missao("rumo_ao_all_blue"))
	await _usar("pier", "rumo_ao_all_blue")
	ok("o Sanji é do bando", prog.tem_recrutado("sanji"))

	print("\nBARATIE_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
