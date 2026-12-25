extends SceneTree
# ============================================================================
#  Vitrine dos personagens de Shells Town (05/12/2026) pelas folhas do Codex: Coby, Rika, mãe da Rika, Zoro de pé e Zoro amarrado na cruz.
#  Sem o Modo História (rápido). Tela oculta: weston headless + Xwayland :98 + lavapipe.
#    DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_personagens_shells_town.gd -- <pasta>
# ============================================================================
var saida := ""


func _init() -> void:
	_rodar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(cam: Camera3D, de: Vector3, para: Vector3, nome: String) -> void:
	cam.global_position = de
	cam.look_at(para)
	await q(6)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join(nome + ".png"))
	print("foto: ", nome)


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://vitrine_shells"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var mundo := Node3D.new()
	root.add_child(mundo)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.78, 0.8, 0.84)
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color(0.75, 0.75, 0.78)
	amb.environment.ambient_light_energy = 0.7
	mundo.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	sol.light_energy = 1.1
	mundo.add_child(sol)
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(40, 40)
	chao.mesh = plano
	var mc := StandardMaterial3D.new()
	mc.albedo_color = Color(0.55, 0.6, 0.5)
	chao.material_override = mc
	mundo.add_child(chao)
	var x := -4.5
	for tipo in ["npc_coby", "npc_rika", "npc_mae_da_rika"]:
		var n := NpcDaIlha.new()
		n.tipo = tipo
		mundo.add_child(n)
		n.global_position = Vector3(x, 0, 0)
		x += 2.2
	var zoro := VisualDoZoro.montar(mundo, true)
	zoro.global_position = Vector3(x, 0, 0)
	var bib := BibliotecaDeModelos.padrao()
	var cruz := bib.instanciar("st_cruz_execucao") if bib.tem("st_cruz_execucao") else Node3D.new()
	mundo.add_child(cruz)
	cruz.global_position = Vector3(x + 3.5, 0, 0.3)
	cruz.rotation.y = PI          # a frente da cruz (e do Zoro) para −Z, como os NPCs
	var amarrado := VisualDoZoro.montar(mundo, false)
	amarrado.global_position = cruz.global_position + Vector3(0, ArcoDoMorgan.ZORO_NA_CRUZ.y, -ArcoDoMorgan.ZORO_NA_CRUZ.z)
	VisualDoZoro.amarrar(amarrado, true)
	var cam := Camera3D.new()
	cam.fov = 40
	mundo.add_child(cam)
	cam.make_current()
	await q(60)
	await foto(cam, Vector3(-0.5, 1.6, -9.0), Vector3(-0.5, 1.1, 0), "1_todos_frente")
	await foto(cam, Vector3(-4.5, 2.0, -2.6), Vector3(-4.5, 1.7, 0), "2_coby_rosto")
	await foto(cam, Vector3(-1.2, 1.6, -4.2), Vector3(-1.2, 1.1, 0), "3_rika_e_mae")
	await foto(cam, Vector3(x + 1.8, 1.9, -6.5), Vector3(x + 1.8, 1.5, 0), "4_zoro_de_pe_e_amarrado")
	await foto(cam, Vector3(x + 4.6, 2.2, -3.2), Vector3(x + 3.5, 2.0, 0), "5_zoro_amarrado_perto")
	await foto(cam, Vector3(x - 2.5, 1.7, 2.6), Vector3(x, 1.3, 0), "6_zoro_costas")
	print("VITRINE_SHELLS ok")
	quit(0)
