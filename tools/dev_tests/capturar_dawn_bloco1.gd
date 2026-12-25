extends SceneTree
# ============================================================================
#  Fotos do bloco 1 da Dawn (04/12/2026): o prefeito, o bando da Dadan, o píer com o marcador e o Senhor dos Mares surgindo.
#  Sem janela na tela do dono: rodar na tela oculta (weston headless + Xwayland :98 + lavapipe; ver memória da vila inicial).
#    DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_dawn_bloco1.gd -- <pasta>
# ============================================================================
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
var saida := ""


func _init() -> void:
	_executar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(nome: String) -> void:
	await q(4)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join(nome + ".png"))
	print("foto: ", saida.path_join(nome + ".png"))


func mirar(j: Node3D, alvo: Vector3, pitch := -0.08) -> void:
	for i in 60:
		var d := alvo - j.global_position
		j.call("aplicar_mira", atan2(-d.x, -d.z), pitch, 1.0 / 60.0, 20.0)
		await q(1)


func diante(j: Node3D, n: Node3D, metros: float, pitch := -0.1) -> void:
	var frente := -n.global_basis.z
	j.global_position = n.global_position + Vector3(frente.x, 0, frente.z).normalized() * metros + Vector3.UP
	j.set("velocity", Vector3.ZERO)
	await q(30)
	await mirar(j, n.global_position + Vector3.UP * 1.2, pitch)
	await q(60)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_dawn_bloco1"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arq := "user://capturar_dawn_bloco1.json"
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
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", Ilhas.COMERCIO)
	await q(900)                                         # a ilha monta aos poucos (streaming)
	var tipos := {}
	for n in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if is_instance_valid(n) and n.tipo in ["npc_woop_slap", "npc_dadan", "npc_dogra", "npc_magra"]:
			tipos[n.tipo] = n
	await diante(j, tipos["npc_woop_slap"], 4.0)
	await foto("1_prefeito_woop_slap")
	await diante(j, tipos["npc_dadan"], 6.5, -0.05)
	await foto("2_bando_da_dadan")
	prog.missoes["o_bandido_higuma"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.missoes["recado_do_prefeito"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.missoes["trabalho_da_dadan"] = {"estado": Missoes.ENTREGUE, "abates": 3}
	prog.aceitar_missao("a_partida")
	var sm: SenhorDosMares = cena.get("senhor_dos_mares")
	j.global_position = sm.ponta + Vector3(0, 1, -40)
	j.set("velocity", Vector3.ZERO)
	await q(300)
	await mirar(j, sm.ponta + Vector3.UP, -0.05)
	await q(30)
	await foto("3_pier_com_marcador")
	j.global_position = sm.ponta + Vector3(0, 1, -4)
	j.set("velocity", Vector3.ZERO)
	await q(20)
	await mirar(j, sm.ponto_no_mar + Vector3.UP * 6.0, 0.05)
	await q(150)
	await foto("4_senhor_dos_mares_surge")
	await q(240)
	await foto("5_senhor_dos_mares_ataca")
	print("CAPTURA_DAWN_BLOCO1 ok, fera viva: ", sm.viva())
	quit(0)
