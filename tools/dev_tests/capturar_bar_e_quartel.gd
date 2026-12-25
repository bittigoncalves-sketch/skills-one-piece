extends SceneTree
# ============================================================================
#  Fotos de Shells Town, fase A (04/12/2026, docs/SHELLS_TOWN_PLANO.md): chegada, porto e navio, praça, rua até o platô, portão e quartel,
#  pátio, e duas vistas do alto (câmera própria). Sem janela na tela do dono: rodar na tela oculta (weston headless + Xwayland :98 + lavapipe).
#    DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_shells_town.gd -- <pasta>
# ============================================================================
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const C := Vector3(3000, 0, -800)
var saida := ""
var j: Node3D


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


func mirar(alvo: Vector3, pitch := -0.08) -> void:
	for i in 60:
		var d := alvo - j.global_position
		j.call("aplicar_mira", atan2(-d.x, -d.z), pitch, 1.0 / 60.0, 20.0)
		await q(1)


## Põe o jogador num ponto local (x, z) da ilha, no chão, olhando para outro ponto local.
func ver(de: Vector2, para: Vector2, pitch := -0.05, nome := "") -> void:
	j.global_position = C + Vector3(de.x, 60, de.y)
	j.set("velocity", Vector3.ZERO)
	await q(90)
	await mirar(C + Vector3(para.x, j.global_position.y, para.y), pitch)
	await q(40)
	print("  %s: jogador em %s" % [nome, j.global_position])
	await foto(nome)


func do_alto(pos: Vector3, alvo: Vector3, nome: String) -> void:
	var cam := Camera3D.new()
	cam.far = 3000.0
	root.add_child(cam)
	cam.global_position = C + pos
	cam.look_at(C + alvo)
	cam.make_current()
	await q(30)
	await foto(nome)
	cam.queue_free()
	await q(2)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_shells_town"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arq := "user://capturar_shells_town.json"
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
	j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", Ilhas.QUARTA)
	await q(900)
	print("  chegada: ", j.global_position)
	await foto("1_chegada")
	# Interiores por câmera própria (a física deixaria o jogador no telhado): bar (piso ~2,7) e salão do quartel (piso ~8,4)
	await do_alto(Vector3(-30.5, 4.6, 111.0), Vector3(-37.5, 3.4, 107.0), "int_bar_zoro")
	await do_alto(Vector3(-31.0, 4.6, 104.5), Vector3(-37.5, 3.6, 112.0), "int_bar_balcao")
	await do_alto(Vector3(0, 10.2, -96.0), Vector3(0, 9.4, -124.0), "int_quartel_salao")
	await do_alto(Vector3(-12, 10.2, -122.0), Vector3(-28, 9.6, -122.0), "int_quartel_espadas")
	print("CAPTURA_BAR_QUARTEL ok")
	quit(0)
