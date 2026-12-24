extends SceneTree
# ============================================================================
#  LOGUETOWN, do começo ao fim, no jogo (headless). docs/LOGUETOWN_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_loguetown_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["as_novas_espadas", "onde_o_rei_morreu", "a_vinganca_do_buggy", "a_espadachim_da_marinha", "a_tempestade"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDeLoguetown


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
	var arq := "user://test_loguetown_arco.json"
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
	arco = cena.get("arco_de_loguetown")

	print("\n-- a tabela e a ilha --")
	var anterior := ""
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and str(Missoes.dados(m).get("depois_de", "")) == anterior and Missoes.dados(m)["ilha"] == Ilhas.NONA
		anterior = m
	ok("5 missões em cadeia", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("o Arlong Park libera a rota", Missoes.dados("a_navegadora").get("premio", "") == "ilha_nona" and prog.desbloqueios.has("ilha_nona"))
	prog.missoes["a_navegadora"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("a_navegadora") and prog.desbloqueios["ilha_nona"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_nona"] == true)
	cena.call("ir_a_ilha", Ilhas.NONA)
	await create_timer(12.0).timeout
	await _ir(Vector3(3050, 14, 1200 + 70), 90)
	await create_timer(3.0).timeout
	await _ir(Vector3(3050 - 70, 14, 1200 + 24), 90)
	await create_timer(2.0).timeout
	var n := _npc("npc_ipponmatsu")
	ok("Ipponmatsu no mapa e dá missão", n != null and n.loja() != null)

	print("\n-- 1. as espadas --")
	ok("aceita", prog.aceitar_missao("as_novas_espadas"))
	await _usar("loja", "as_novas_espadas")
	await _esperar_cenas()
	print("\n-- 2. o cadafalso --")
	ok("aceita", prog.aceitar_missao("onde_o_rei_morreu"))
	await _usar("cadafalso", "onde_o_rei_morreu")
	await _esperar_cenas()

	print("\n-- 3. Buggy e Alvida --")
	ok("aceita", prog.aceitar_missao("a_vinganca_do_buggy"))
	await _esperar_chegada("praca")
	ok("dois chefes (%d)" % _chefes().size(), _chefes().size() == 2)
	ok("em terra firme", _chefes().all(func(p) -> bool: return p.global_position.y > 0.0 and p.global_position.y < 14.0))
	if _chefes().size() == 2:
		await _derrubar(_chefes()[0])
		await create_timer(0.5).timeout
		ok("caiu um: o outro continua de pé", _chefes().size() == 1)
		await _derrubar(_chefes()[0])
	ok("os dois contam", prog.estado_da_missao("a_vinganca_do_buggy") == Missoes.PRONTA and prog.entregar_missao("a_vinganca_do_buggy"))

	print("\n-- 4. Tashigi --")
	await create_timer(0.5).timeout
	ok("aceita", prog.aceitar_missao("a_espadachim_da_marinha"))
	await _esperar_chegada("beco")
	var chefe := _chefe()
	ok("Tashigi aparece em terra", chefe != null and chefe.global_position.y > 0.0 and chefe.global_position.y < 14.0)
	if chefe != null:
		await _derrubar(chefe)
	ok("conta", prog.estado_da_missao("a_espadachim_da_marinha") == Missoes.PRONTA and prog.entregar_missao("a_espadachim_da_marinha"))

	print("\n-- 5. a tempestade --")
	await create_timer(0.5).timeout
	ok("aceita", prog.aceitar_missao("a_tempestade"))
	await _esperar_chegada("praca")
	ok("Smoker aparece", _chefe() != null)
	if _chefe() != null:
		var s := _chefe()
		ok("Smoker nasce com o corpo próprio, 1,2x a altura do jogador (%s, %.2f m)" % [s.modelo_visual_id, s.altura_base], s.modelo_visual_id == "pi_smoker_ref" and absf(s.altura_base - 2.46) < 0.02)
	await _usar("pier", "a_tempestade")
	await create_timer(0.5).timeout
	ok("o Smoker some", _chefes().is_empty())

	print("\nLOGUETOWN_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
