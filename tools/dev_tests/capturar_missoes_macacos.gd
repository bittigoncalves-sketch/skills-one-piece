extends SceneTree
# ============================================================================
#  ILHA DOS MACACOS — foto (04/12/2026): rastreador + losangos com 3 missões em andamento (só uma pode aparecer).
#    DISPLAY=:1 "$(./find_godot.sh)" --path . --script tools/dev_tests/capturar_missoes_macacos.gd -- <pasta>
#  ⚠️ Abre janela na tela (sem Xvfb): só com o dono avisado.
# ============================================================================

var saida := ""


func _init() -> void:
	_executar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_macacos"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arquivo := "user://capturar_missoes_macacos.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arquivo)
	var pe := ProgressaoDoPersonagem.carregar(arquivo)
	pe.corpo = "masculino"
	pe.salvar(arquivo)
	root.get_node("GameFlow").start_story()
	for i in 6000:                       # com janela, a carga é bem mais lenta que no headless
		await q(1)
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.get("progressao") != null and current_scene.get("_hud") != null:
			break
	await q(200)
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	cena.call("ir_a_ilha", "ilha_dos_macacos")
	for i in 6000:
		await q(1)
		if prog.estado_da_missao("rei_da_selva") == "aceita":
			break
	await q(300)
	prog.aceitar_missao("cesto_de_bananas")
	prog.aceitar_missao("os_quatro_totens")
	await q(60)
	for i in 2:
		await RenderingServer.frame_post_draw
		var img := root.get_viewport().get_texture().get_image()
		var nome := saida.path_join("4_macacos_uma_missao_%d.png" % i)
		img.save_png(nome)
		print("foto: ", nome)
		var j: Node3D = get_first_node_in_group("player")
		j.set("_yaw", float(j.get("_yaw")) + PI)       # vira a câmera: os alvos vão para a lateral
		await q(30)
	quit(0)
