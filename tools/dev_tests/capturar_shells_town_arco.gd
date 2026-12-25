extends SceneTree
# ============================================================================
#  Fotos do arco do Capitão Morgan (Shells Town, fase B, 04/12/2026): Coby no cais, Rika e a mãe na praça, o Zoro na cruz,
#  o Helmeppo com os marinheiros, o Morgan. Tela oculta (weston headless + Xwayland :98 + lavapipe).
#    DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_shells_town_arco.gd -- <pasta>
# ============================================================================
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
var saida := ""
var j: Node3D


func _init() -> void:
	_executar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(nome: String) -> void:
	for i in 600:                                   # a cena de entrega de missão cobre a tela: espera acabar
		if not CenaCinematografica.alguma_rodando(self):
			break
		await q(1)
	await q(4)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join(nome + ".png"))
	print("foto: ", saida.path_join(nome + ".png"))


func mirar(alvo: Vector3, pitch := -0.08) -> void:
	for i in 60:
		var d := alvo - j.global_position
		j.call("aplicar_mira", atan2(-d.x, -d.z), pitch, 1.0 / 60.0, 20.0)
		await q(1)


func diante(alvo: Node3D, metros: float, pitch := -0.08, lado := Vector3(0, 0, 1)) -> void:
	j.global_position = alvo.global_position + lado.normalized() * metros + Vector3.UP
	j.set("velocity", Vector3.ZERO)
	await q(30)
	await mirar(alvo.global_position + Vector3.UP * 1.2, pitch)
	await q(40)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_shells_arco"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arq := "user://capturar_shells_arco.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 20000:
		await q(1)
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await q(240)
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var arco: ArcoDoMorgan = cena.get("arco_do_morgan")
	j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	prog.missoes["a_partida"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	cena.call("ir_a_ilha", Ilhas.QUARTA)
	await q(600)
	var npcs := {}
	for n in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if is_instance_valid(n) and n.tipo in ["npc_coby", "npc_rika", "npc_mae_da_rika"]:
			npcs[n.tipo] = n
	await diante(npcs["npc_coby"], 4.0, -0.08, Vector3(0, 0, -1))
	await foto("1_coby_no_cais")
	await diante(npcs["npc_rika"], 5.0, -0.08, Vector3(0, 0, 1))
	await foto("2_rika_e_a_mae")
	# construções da folha S4/S1 do Codex (05/12/2026): o restaurante (porta virada para a praça, +X) e a fachada do quartel
	var rest := ArcoDoMorgan.CENTRO + Vector3(-22, 0, 136)
	j.global_position = rest + Vector3(15, 12, 4)
	await q(90)
	await mirar(rest + Vector3(0, 3.0, 0), -0.1)
	await foto("2b_restaurante")
	var quartel := ArcoDoMorgan.CENTRO + Vector3(0, 0, -118)
	j.global_position = quartel + Vector3(-18, 25, 62)
	await q(150)
	await mirar(quartel + Vector3(0, 12.0, 0), 0.05)
	await foto("2c_quartel")
	prog.aceitar_missao("o_cacador_preso")
	j.global_position = arco.cruz.global_position + Vector3(0, 20, 30)
	await q(200)
	await diante(arco.cruz, 5.0, 0.0, Vector3(0.6, 0, 1))
	await foto("3_zoro_na_cruz")
	for m in ["o_cacador_preso", "os_bolinhos_da_rika"]:
		prog.missoes[m] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.aceitar_missao("as_espadas_do_zoro")
	var base := ArcoDoMorgan.CENTRO + Vector3(ArcoDoMorgan.BASE.x, 10, ArcoDoMorgan.BASE.y)
	j.global_position = base + Vector3(0, 0, 20)
	await q(120)
	j.global_position = base + Vector3(10, 0, 34)
	await mirar(base + Vector3(0, -8, 14), -0.12)
	await q(30)
	await foto("4_helmeppo_e_marinheiros")
	for p in arco.inimigos:
		p.queue_free()
	arco.inimigos.clear()
	prog.missoes["as_espadas_do_zoro"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.aceitar_missao("o_capitao_morgan")
	arco.zoro_solto = true
	j.global_position = base + Vector3(0, 0, 120)
	await q(30)
	j.global_position = base + Vector3(10, 0, 34)
	await q(120)
	await mirar(base + Vector3(0, -8, 14), -0.12)
	await q(30)
	await foto("5_capitao_morgan")
	var de_pe: Node3D = arco.estatua
	if de_pe != null:
		j.global_position = de_pe.global_position + Vector3(-8, 3, 14)
		await q(30)
		await mirar(de_pe.global_position + Vector3.UP * 5.0, 0.05)
		await foto("5b_estatua_de_pe")
	for p in arco.inimigos:
		p.queue_free()
	arco.inimigos.clear()
	prog.missoes["o_capitao_morgan"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	await q(150)
	var est: Node3D = arco.estatua
	j.global_position = est.global_position + Vector3(-9, 3, 16)
	await q(30)
	await mirar(est.global_position + Vector3(0, 1.0, 5.0), -0.15)
	await foto("6_estatua_caida")
	print("CAPTURA_ARCO ok")
	quit(0)
