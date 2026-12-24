extends SceneTree
# ============================================================================
#  LITTLE_GARDEN, do começo ao fim, no jogo (headless). docs/LITTLE_GARDEN_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_little_garden_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["o_banquete_pre_historico", "o_duelo_de_elbaf", "a_cera_do_mr_3", "a_paz_dos_gigantes", "rumo_a_drum"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDeLittleGarden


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
	var arq := "user://test_little_garden_arco.json"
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
	arco = cena.get("arco_de_little_garden")

	print("\n-- a tabela e a ilha --")
	var anterior := "rumo_a_alabasta"
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and str(Missoes.dados(m).get("depois_de", "")) == anterior and Missoes.dados(m)["ilha"] == Ilhas.DECIMA_SEGUNDA
		anterior = m
	ok("5 missões em cadeia", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("Whiskey Peak libera a rota", Missoes.dados("rumo_a_alabasta").get("premio", "") == "ilha_decima_segunda" and prog.desbloqueios.has("ilha_decima_segunda"))
	prog.missoes["rumo_a_alabasta"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("rumo_a_alabasta") and prog.desbloqueios["ilha_decima_segunda"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_decima_segunda"] == true)
	cena.call("ir_a_ilha", Ilhas.DECIMA_SEGUNDA)
	await create_timer(14.0).timeout
	await _ir(Vector3(7500, 14, 1200 + 70), 90)
	await create_timer(3.0).timeout
	var n := _npc("npc_vivi")
	ok("Vivi no mapa e dá missão", n != null and n.loja() != null)

	print("\n-- 1. o banquete --")
	ok("aceita", prog.aceitar_missao("o_banquete_pre_historico"))
	await _usar("campo", "o_banquete_pre_historico")
	await _esperar_cenas()

	print("\n-- 2. o duelo --")
	ok("aceita", prog.aceitar_missao("o_duelo_de_elbaf"))
	await _esperar_chegada("vale")
	ok("dois gigantes (%d)" % arco.inimigos.size(), arco.inimigos.size() == 2)
	ok("Dorry e Brogy com os corpos próprios", ["pi_dorry_ref", "pi_brogy_ref"].all(func(id: String) -> bool:
		return arco.inimigos.any(func(p) -> bool: return p.modelo_visual_id == id and p.player_de_animacao() != null)))
	for i in 6:
		arco.podar_inimigos()
		if arco.inimigos.is_empty():
			break
		await _derrubar(arco.inimigos[0])
		await create_timer(0.3).timeout
	ok("os dois contam", prog.estado_da_missao("o_duelo_de_elbaf") == Missoes.PRONTA and prog.entregar_missao("o_duelo_de_elbaf"))

	print("\n-- 3. Mr. 3 --")
	await create_timer(2.0).timeout
	ok("aceita", prog.aceitar_missao("a_cera_do_mr_3"))
	await _esperar_chegada("pantano")
	var chefe := _chefe()
	ok("Mr. 3 aparece", chefe != null)
	ok("Mr. 3 com o corpo próprio", chefe != null and chefe.modelo_visual_id == "pi_mr_3_ref" and chefe.player_de_animacao() != null)
	if chefe != null:
		await _derrubar(chefe)
	ok("conta", prog.estado_da_missao("a_cera_do_mr_3") == Missoes.PRONTA and prog.entregar_missao("a_cera_do_mr_3"))

	print("\n-- 4/5. paz e partida --")
	await create_timer(0.5).timeout
	ok("aceita paz", prog.aceitar_missao("a_paz_dos_gigantes"))
	await _usar("campo", "a_paz_dos_gigantes")
	await _esperar_cenas()
	ok("aceita partida", prog.aceitar_missao("rumo_a_drum"))
	await _usar("pier", "rumo_a_drum")

	print("\nLITTLE_GARDEN_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
