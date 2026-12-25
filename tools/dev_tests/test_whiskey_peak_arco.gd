extends SceneTree
# ============================================================================
#  WHISKEY_PEAK, do começo ao fim, no jogo (headless). docs/WHISKEY_PEAK_PLANO.md
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_whiskey_peak_arco.gd
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CADEIA := ["as_boas_vindas", "os_cacadores_da_madrugada", "os_agentes_da_ordem", "o_pedido_da_princesa", "rumo_a_alabasta"]

var oks := 0
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDeWhiskeyPeak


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
	var arq := "user://test_whiskey_peak_arco.json"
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
	arco = cena.get("arco_de_whiskey_peak")

	print("\n-- a tabela e a ilha --")
	var anterior := ""
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and str(Missoes.dados(m).get("depois_de", "")) == anterior and Missoes.dados(m)["ilha"] == Ilhas.DECIMA_PRIMEIRA
		anterior = m
	ok("5 missões em cadeia", em_ordem)
	ok("o arco existe no Modo História", arco != null)
	ok("o Cabo Gêmeo libera a rota", Missoes.dados("o_log_pose").get("premio", "") == "ilha_decima_primeira" and prog.desbloqueios.has("ilha_decima_primeira"))
	prog.missoes["o_log_pose"] = {"estado": Missoes.PRONTA, "abates": 1}
	ok("entregar liga o desbloqueio", prog.entregar_missao("o_log_pose") and prog.desbloqueios["ilha_decima_primeira"] == true)
	prog.salvar(arq)
	ok("o desbloqueio sobrevive ao save", ProgressaoDoPersonagem.carregar(arq).desbloqueios["ilha_decima_primeira"] == true)
	cena.call("ir_a_ilha", Ilhas.DECIMA_PRIMEIRA)
	await create_timer(12.0).timeout
	await _ir(Vector3(6700, 14, 1200 + 70), 90)
	await create_timer(3.0).timeout
	await _ir(Vector3(6700, 14, 1200 + 30), 90)
	await create_timer(2.0).timeout
	for t in ["npc_igaram", "npc_vivi"]:
		var n := _npc(t)
		ok("%s no mapa e dá missão" % t, n != null and n.loja() != null)

	print("\n-- 1. a festa --")
	ok("aceita", prog.aceitar_missao("as_boas_vindas"))
	await _usar("festa", "as_boas_vindas")
	await _esperar_cenas()

	print("\n-- 2. os caçadores --")
	ok("aceita", prog.aceitar_missao("os_cacadores_da_madrugada"))
	await _esperar_chegada("rua")
	ok("primeira leva de 4 (%d)" % arco.inimigos.size(), arco.inimigos.size() == 4)
	ok("em terra firme", arco.inimigos.all(func(p) -> bool: return p.global_position.y > 0.0 and p.global_position.y < 14.0))
	for i in 24:
		arco.podar_inimigos()
		if prog.estado_da_missao("os_cacadores_da_madrugada") == Missoes.PRONTA:
			break
		if arco.inimigos.is_empty():
			await create_timer(2.5).timeout
			await _esperar_chegada("rua")
		else:
			await _derrubar(arco.inimigos[0])
			await create_timer(0.2).timeout
	ok("os onze contam", prog.estado_da_missao("os_cacadores_da_madrugada") == Missoes.PRONTA and prog.entregar_missao("os_cacadores_da_madrugada"))

	print("\n-- 3. Mr. 5 --")
	await create_timer(2.5).timeout
	ok("aceita", prog.aceitar_missao("os_agentes_da_ordem"))
	await _esperar_chegada("rua")
	var chefe := _chefe()
	ok("Mr. 5 aparece", chefe != null)
	ok("Mr. 5 com o corpo próprio", chefe != null and chefe.modelo_visual_id == "pi_mr_5_ref")
	if chefe != null:
		await _derrubar(chefe)
	ok("conta", prog.estado_da_missao("os_agentes_da_ordem") == Missoes.PRONTA and prog.entregar_missao("os_agentes_da_ordem"))

	print("\n-- 4. a princesa --")
	await create_timer(0.5).timeout
	ok("aceita", prog.aceitar_missao("o_pedido_da_princesa"))
	await _usar("princesa", "o_pedido_da_princesa")
	await _esperar_cenas()
	print("\n-- 5. a partida --")
	ok("aceita", prog.aceitar_missao("rumo_a_alabasta"))
	await _usar("pier", "rumo_a_alabasta")

	print("\nWHISKEY_PEAK_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
