extends SceneTree
# ============================================================================
#  ORANGE TOWN — o arco do Buggy, do começo ao fim, no jogo (headless). docs/ORANGE_TOWN_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_orange_town_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["a_ladra_do_mapa", "a_loja_do_chouchou", "o_canhao_do_buggy", "o_palhaco", "rumo_a_syrup"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDoBuggy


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


func _derrubar(alvo: Node) -> void:
	var golpes := 0
	while is_instance_valid(alvo) and not alvo.has_meta("arco_caiu") and golpes < 600:   # chefe com 10 barras e 1 s imune por barra: 200 golpes não bastam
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
	var arq := "user://test_orange_town_arco.json"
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
	arco = cena.get("arco_do_buggy")

	print("\n-- a tabela e a ilha --")
	var anterior := "a_despedida_do_coby"
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and Missoes.dados(m)["depois_de"] == anterior and Missoes.dados(m)["ilha"] == Ilhas.QUINTA
		anterior = m
	ok("5 missões em cadeia depois de Shells Town", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("a despedida do Coby libera a rota", Missoes.dados("a_despedida_do_coby").get("premio", "") == "ilha_quinta" and prog.desbloqueios.has("ilha_quinta"))
	prog.missoes["a_despedida_do_coby"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar a despedida liga o desbloqueio", prog.entregar_missao("a_despedida_do_coby") and prog.desbloqueios["ilha_quinta"] == true)
	prog.salvar(arq)
	var relido := ProgressaoDoPersonagem.carregar(arq)
	ok("o desbloqueio sobrevive ao save", relido.desbloqueios["ilha_quinta"] == true)
	cena.call("ir_a_ilha", Ilhas.QUINTA)
	await create_timer(12.0).timeout
	await _ir(Vector3(3750, 8, -1050 + 70), 60)
	await create_timer(3.0).timeout
	for t in ["npc_nami_ot", "npc_boodle"]:
		var n := _npc(t)
		ok("%s no mapa e dá missão" % t, n != null and n.loja() != null)
	ok("o jogador fica no chão da ilha (y %.1f)" % j.global_position.y, j.global_position.y > -1.0 and j.global_position.y < 20.0)

	print("\n-- 1. a ladra do mapa --")
	ok("aceita (Nami)", prog.aceitar_missao("a_ladra_do_mapa"))
	await _ir(Vector3(3750, 8, -1050 - 74), 90)
	ok("chão medido no mirante (y %.1f)" % arco.ponto("mirante").y, arco.ponto("mirante").y > -1.0 and arco.ponto("mirante").y < 12.0)
	await _ir(arco.ponto("mirante") + Vector3(0, 1.0, 0), 10)
	ok("dica: \"%s\"" % arco.dica(), arco.dica().contains("espiar"))
	ok("E → conta e toca a cena", arco.interagir() and arco.cena.rodando())
	arco.cena.pular()
	await q(10)
	ok("pronta e entregue", arco._objetos.is_empty() and prog.entregar_missao("a_ladra_do_mapa"))

	print("\n-- 2. a loja do Chouchou --")
	ok("aceita (Boodle)", prog.aceitar_missao("a_loja_do_chouchou"))
	await _esperar_chegada("loja")
	var mohji := _chefe()
	ok("nascem Mohji, Richie e 3 piratas (%d)" % arco.inimigos.size(), mohji != null and arco.inimigos.size() == 5)
	ok("o Chouchou guarda a loja", arco._chouchou != null)
	ok("Richie com o corpo próprio", arco.inimigos.any(func(p) -> bool: return p.modelo_visual_id == "pi_richie_ref" and p.player_de_animacao() != null))
	if mohji != null:
		ok("Mohji no chão (y %.1f)" % mohji.global_position.y, absf(mohji.global_position.y - arco.ponto("loja").y) < 4.0)
		await _derrubar(mohji)
	ok("Mohji caído conta", prog.estado_da_missao("a_loja_do_chouchou") == Missoes.PRONTA and prog.entregar_missao("a_loja_do_chouchou"))

	print("\n-- 3. o canhão --")
	ok("aceita (Boodle)", prog.aceitar_missao("o_canhao_do_buggy"))
	await _esperar_chegada("canhao")
	var cabaji := _chefe()
	ok("Cabaji e 4 piratas no canhão (%d)" % arco.inimigos.size(), cabaji != null and arco.inimigos.size() == 5)
	ok("o canhão está montado", arco._canhao != null)
	for p in arco.inimigos:                      # só o canhão: o bando parado, para medir a bala sozinha
		p.process_mode = Node.PROCESS_MODE_DISABLED
	await create_timer(1.5).timeout
	j.set("health", float(j.get("max_health")))   # vida cheia (a barra é 100; com 32 da escala antiga a bala matava e o arco reiniciava)
	await _ir(arco.ponto("canhao") + Vector3(0, 1.0, 14.0), 60)
	await _esperar_cenas()                       # a cutscene de entrega de missão deixa o jogador imune
	j.set_meta("damage_immune", false)
	var vida: float = j.get("health")
	arco.disparar(j.global_position)
	ok("o tiro marca a área antes", arco.bala_no_ar)
	await create_timer(ArcoDoBuggy.AVISO_DA_BALA + 0.4).timeout
	ok("parado na marca, toma o dano (%.0f → %.0f)" % [vida, float(j.get("health"))], float(j.get("health")) < vida and not arco.bala_no_ar)
	j.set("health", vida)
	var alvo := j.global_position
	arco.disparar(alvo)
	await _ir(alvo + Vector3(12, 1.0, 0), 2)
	var antes: float = j.get("health")
	await create_timer(ArcoDoBuggy.AVISO_DA_BALA + 0.4).timeout
	ok("saindo da marca, não toma o dano da bala (%.1f → %.1f)" % [antes, float(j.get("health"))], float(j.get("health")) >= antes - 0.05)
	j.set_meta("damage_immune", true)
	j.set("health", vida)
	for p in arco.inimigos:
		p.process_mode = Node.PROCESS_MODE_INHERIT
	if cabaji != null:
		await _derrubar(cabaji)
		print("DIAG cabaji valido=%s vida=%s/%s caiu=%s" % [is_instance_valid(cabaji), cabaji.get("health") if is_instance_valid(cabaji) else -1, cabaji.get("max_health") if is_instance_valid(cabaji) else -1, is_instance_valid(cabaji) and cabaji.has_meta("arco_caiu")])
	ok("Cabaji caído conta", prog.estado_da_missao("o_canhao_do_buggy") == Missoes.PRONTA and prog.entregar_missao("o_canhao_do_buggy"))
	await create_timer(1.0).timeout
	ok("sem Cabaji, o canhão cala", not arco.bala_no_ar)

	print("\n-- 4. o palhaço --")
	ok("aceita (Nami)", prog.aceitar_missao("o_palhaco"))
	await _esperar_chegada("circo")
	var buggy := _chefe()
	ok("o Buggy e 5 piratas no picadeiro (%d)" % arco.inimigos.size(), buggy != null and arco.inimigos.size() == 6)
	if buggy != null:
		ok("vida do Buggy escalada pelo nível (%.0f)" % float(buggy.ficha["vida"]),
			is_equal_approx(float(buggy.ficha["vida"]), ArcoDeIlha.vida_de_chefe("", 150.0 * ArcoDoBuggy.VIDA_BUGGY)))
		await _derrubar(buggy)
	ok("Buggy caído conta", prog.estado_da_missao("o_palhaco") == Missoes.PRONTA and prog.entregar_missao("o_palhaco"))
	await create_timer(1.5).timeout
	ok("a Nami entra na tripulação", prog.tem_recrutado("nami"))

	print("\n-- 5. rumo à Vila Syrup --")
	ok("aceita (Boodle)", prog.aceitar_missao("rumo_a_syrup"))
	await _ir(arco.ponta_do_pier + Vector3(0, 1.0, 0), 60)
	ok("dica: \"%s\"" % arco.dica(), arco.dica().contains("partir"))
	ok("E → a partida, com quem fica na cena (%d)" % arco._objetos.size(), arco.interagir() and arco._objetos.size() >= 3)
	arco.cena.pular()
	await q(10)
	ok("pronta e entregue: o arco termina", arco._objetos.is_empty() and prog.entregar_missao("rumo_a_syrup"))

	print("\nORANGE_TOWN_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
