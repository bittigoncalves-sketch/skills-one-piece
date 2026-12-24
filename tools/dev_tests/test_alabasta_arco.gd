extends SceneTree
# ============================================================================
#  ALABASTA, do começo ao fim, no jogo (headless). docs/ALABASTA_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_alabasta_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["a_terra_seca", "o_palhaco_do_deserto", "a_lamina_do_deserto", "o_cassino_do_crocodile", "o_homem_da_areia", "a_liberdade_de_alabasta"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDeAlabasta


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
	while is_instance_valid(alvo) and not alvo.has_meta("arco_caiu") and golpes < 600:      # Crocodile (32 mil de vida, 10 barras com 1 s de imunidade) pede ~350 golpes; 200 era o teto do teste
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
	var arq := "user://test_alabasta_arco.json"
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
	arco = cena.get("arco_de_alabasta")

	print("\n-- a tabela e a ilha --")
	var anterior := "rumo_a_alabasta_de_novo"
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and str(Missoes.dados(m).get("depois_de", "")) == anterior and Missoes.dados(m)["ilha"] == Ilhas.DECIMA_QUARTA
		anterior = m
	ok("6 missões em cadeia", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("Drum libera a rota", Missoes.dados("rumo_a_alabasta_de_novo").get("premio", "") == "ilha_decima_quarta" and prog.desbloqueios.has("ilha_decima_quarta"))
	prog.missoes["rumo_a_alabasta_de_novo"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("rumo_a_alabasta_de_novo") and prog.desbloqueios["ilha_decima_quarta"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_decima_quarta"] == true)
	cena.call("ir_a_ilha", Ilhas.DECIMA_QUARTA)
	await create_timer(14.0).timeout
	await _ir(Vector3(9100, 14, 1200 + 70), 90)
	await create_timer(3.0).timeout
	var n := _npc("npc_vivi")
	ok("Vivi no mapa e dá missão", n != null and n.loja() != null)

	print("\n-- 1. a seca --")
	ok("aceita", prog.aceitar_missao("a_terra_seca"))
	await _usar("vila", "a_terra_seca")
	await _esperar_cenas()

	for trio: Array in [["o_palhaco_do_deserto", "vila", "Mr. 2"], ["a_lamina_do_deserto", "deserto", "Mr. 1"], ["o_homem_da_areia", "cassino", "Crocodile"]]:
		print("\n-- %s --" % trio[2])
		await create_timer(1.5).timeout
		if trio[0] == "o_homem_da_areia":
			ok("aceita o cassino", prog.aceitar_missao("o_cassino_do_crocodile"))
			await _usar("cassino", "o_cassino_do_crocodile")
			await _esperar_cenas()
		ok("aceita %s" % trio[0], prog.aceitar_missao(trio[0]))
		await _esperar_chegada(trio[1])
		var chefe := _chefe()
		ok("%s aparece" % trio[2], chefe != null)
		if chefe != null:
			var corpo: String = {"Mr. 2": "pi_bon_clay_ref", "Mr. 1": "pi_mr_1_ref", "Crocodile": "pi_crocodile_ref"}.get(trio[2], "")
			ok("%s com o corpo próprio (%s)" % [trio[2], chefe.modelo_visual_id], corpo == "" or chefe.modelo_visual_id == corpo)
			await _derrubar(chefe)
		ok("%s conta" % trio[2], prog.estado_da_missao(trio[0]) == Missoes.PRONTA and prog.entregar_missao(trio[0]))

	print("\n-- o palácio --")
	ok("aceita", prog.aceitar_missao("a_liberdade_de_alabasta"))
	await _usar("palacio", "a_liberdade_de_alabasta")

	print("\nALABASTA_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
