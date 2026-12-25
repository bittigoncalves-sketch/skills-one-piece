extends SceneTree
# Fotos da CUTSCENE DA PRISÃO DO ZORO no bar (09/12/2026), no jogo real de Shells Town, tela oculta (weston + Xwayland :98 + lavapipe):
#   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_cutscene_bar.gd -- <pasta>
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
var saida := ""


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(nome: String) -> void:
	await q(2)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join(nome + ".png"))
	print("foto: ", nome)


func _init() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_cutscene_bar"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arq := "user://capturar_cutscene_bar.json"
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
	prog.missoes["a_partida"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.ilhas_visitadas.append(Ilhas.COMERCIO)
	cena.call("ir_a_ilha", Ilhas.QUARTA)
	await q(900)
	prog.aceitar_missao("o_cacador_preso")
	var arco = cena.get("arco_do_morgan")
	var porta: Vector3 = arco.bar + Vector3(4.2, 12.0, 0)
	j.global_position = porta
	j.set("velocity", Vector3.ZERO)
	await q(240)
	print("DBG dica=", arco.dica(), " bar=", arco.bar)
	var ok: bool = arco.interagir()
	print("DBG interagiu=", ok, " rodando=", arco.cena.rodando(), " objetos=", arco._objetos.size())
	for k in 6:
		await q(40)
		await foto("cutscene_bar_%d" % k)
	print("CAPTURA_CUTSCENE_BAR ok")
	quit(0)
