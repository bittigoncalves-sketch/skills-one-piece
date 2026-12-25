extends SceneTree
## Fotos da grama interativa na ilha inicial (janela oculta: tools/dev_tests/run_captura_grama.sh).
var saida := "res://art_src/validation/grama_interativa"
var vento_fase := false


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0 and not a[0].begins_with("--"):
		saida = a[0]
	vento_fase = "--vento" in a
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saida))
	_rodar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await physics_frame


func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [saida, nome]))
	print("FOTO ", nome)


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://captura_grama.json")
	root.get_node("GameFlow").start_story()
	var jogador: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 240000
	while jogador == null and Time.get_ticks_msec() < limite:
		await physics_frame
		jogador = get_first_node_in_group("player")
	if jogador == null:
		print("CAPTURA_GRAMA sem jogador")
		quit(1)
		return
	await q(600)
	jogador.set_meta("damage_immune", true)
	await q(120)
	var cam := Camera3D.new()
	cam.fov = 60.0
	root.add_child(cam)
	cam.current = true
	var base := jogador.global_position
	print("jogador em ", base, " tufos: ", _contar_tufos())
	# visão geral: câmera alta olhando o chão em volta do jogador
	cam.global_position = base + Vector3(0, 7.0, 9.0)
	cam.look_at(base + Vector3(0, 0.0, -2.0))
	await q(8)
	await foto("1_visao_geral")
	# X da Mochi (23/12/2026): a grama some numa faixa de 18 m e volta
	GramaInterativa.abrir_clareira(base + Vector3(0, -0.9, 0), base + Vector3(0, -0.9, -18), 3.0, 5.0)
	await q(20)
	await foto("6_clareira_aberta")
	await q(330)
	await foto("6_clareira_fechada")
	if OS.has_environment("SO_CLAREIRA"):
		print("CAPTURA_GRAMA OK")
		quit(0)
		return
	# horizonte: a grama distante (cartões) deve continuar o gramado dos tufos sem corte visível
	cam.global_position = base + Vector3(0, 2.6, 4.0)
	cam.look_at(base + Vector3(-30.0, 0.8, -60.0))
	await q(8)
	await foto("1b_horizonte")
	# rente ao chão, jogador parado
	cam.global_position = base + Vector3(1.8, 1.0, 3.2)
	cam.look_at(base + Vector3(0, 0.35, 0))
	await q(8)
	await foto("2_rente_parado")
	# anda em linha reta: a grama dobra e deixa trilha
	var dir := Vector3(0, 0, -1)
	for i in 36:
		jogador.global_position += dir * 0.32
		await q(2)
	var fim := jogador.global_position
	cam.global_position = fim + Vector3(2.4, 1.2, 3.6)
	cam.look_at(fim + Vector3(0, 0.3, 1.5))
	await q(3)
	await foto("3_trilha_andando")
	await q(90)
	await foto("4_grama_voltando")
	if vento_fase:
		cam.global_position = fim + Vector3(0, 1.1, 5.0)
		cam.look_at(fim + Vector3(0, 0.2, 0))
		VentoDaGrama.definir(0.0, 0.0, 2.4)
		await q(20)
		await foto("5_calmaria")
		VentoDaGrama.definir(0.0, 0.8, 2.4)
		await q(20)
		await foto("5_vento_a")
		await q(18)
		await foto("5_vento_b")
	print("CAPTURA_GRAMA OK")
	quit(0)


func _contar_tufos() -> int:
	var n := 0
	for g in get_nodes_in_group(GradeVoxel.GRUPO):
		for no in (g as GradeVoxel)._nos.values():
			var mm := (no as Node).get_node_or_null("Malha/Grama") as MultiMeshInstance3D
			if mm != null:
				n += mm.multimesh.instance_count
	return n
