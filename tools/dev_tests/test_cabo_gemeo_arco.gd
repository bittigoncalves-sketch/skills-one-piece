extends SceneTree
# ============================================================================
#  CABO_GEMEO, do começo ao fim, no jogo (headless). docs/CABO_GEMEO_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_cabo_gemeo_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["o_guardiao_do_farol", "os_cacadores_de_baleia", "a_promessa_a_laboon", "o_log_pose"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDoCaboGemeo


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
	var arq := "user://test_cabo_gemeo_arco.json"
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
	arco = cena.get("arco_do_cabo_gemeo")

	print("\n-- a tabela e a ilha --")
	var anterior := ""
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and str(Missoes.dados(m).get("depois_de", "")) == anterior and Missoes.dados(m)["ilha"] == Ilhas.DECIMA
		anterior = m
	ok("4 missões em cadeia", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("Loguetown libera a rota", Missoes.dados("a_tempestade").get("premio", "") == "ilha_decima" and prog.desbloqueios.has("ilha_decima"))
	prog.missoes["a_tempestade"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("a_tempestade") and prog.desbloqueios["ilha_decima"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_decima"] == true)
	cena.call("ir_a_ilha", Ilhas.DECIMA)
	await create_timer(12.0).timeout
	await _ir(Vector3(5900, 14, 1200 + 60), 90)
	await create_timer(3.0).timeout
	await _ir(Vector3(5900 - 58, 14, 1200 + 10), 90)
	await create_timer(2.0).timeout
	var n := _npc("npc_crocus")
	ok("Crocus no mapa e dá missão", n != null and n.loja() != null)

	ok("a Laboon está no mar, lisa", is_instance_valid(arco.baleia) and str(arco.get("_modelo_da_baleia")) == "cg_laboon")

	print("\n-- 1. o farol --")
	ok("aceita", prog.aceitar_missao("o_guardiao_do_farol"))
	await _usar("farol", "o_guardiao_do_farol")
	await _esperar_cenas()

	print("\n-- 2. os caçadores --")
	ok("aceita", prog.aceitar_missao("os_cacadores_de_baleia"))
	await _esperar_chegada("costa")
	ok("três inimigos (%d)" % arco.inimigos.size(), arco.inimigos.size() == 3)
	ok("Mr. 9 com o corpo próprio", _chefe() != null and _chefe().modelo_visual_id == "pi_mr_9_ref" and _chefe().player_de_animacao() != null)
	ok("em terra firme", arco.inimigos.all(func(p) -> bool: return p.global_position.y > 0.0 and p.global_position.y < 14.0))
	for i in 3:
		arco.podar_inimigos()
		if not arco.inimigos.is_empty():
			await _derrubar(arco.inimigos[0])
			await create_timer(0.4).timeout
	ok("os três contam", prog.estado_da_missao("os_cacadores_de_baleia") == Missoes.PRONTA and prog.entregar_missao("os_cacadores_de_baleia"))

	print("\n-- 3. a promessa --")
	await create_timer(0.5).timeout
	ok("aceita", prog.aceitar_missao("a_promessa_a_laboon"))
	await _usar("costa", "a_promessa_a_laboon")
	await _esperar_cenas()
	ok("a Laboon ganhou a bandeira", str(arco.get("_modelo_da_baleia")) == "cg_laboon_pintada")
	print("\n-- 4. o Log Pose --")
	ok("aceita", prog.aceitar_missao("o_log_pose"))
	await _usar("pier", "o_log_pose")

	print("\nCABO_GEMEO_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
