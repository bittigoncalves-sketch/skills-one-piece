extends SceneTree
## Custo da grama no jogo real (janela oculta, GL por software = referência RELATIVA, não a GPU do usuário):
##   GRAMA=0 tools/dev_tests/run_medir_grama.sh   e   tools/dev_tests/run_medir_grama.sh
func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_grama.json")
	root.get_node("GameFlow").start_story()
	var jogador: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 240000
	while jogador == null and Time.get_ticks_msec() < limite:
		await physics_frame
		jogador = get_first_node_in_group("player")
	if jogador == null:
		print("MEDIR_GRAMA sem jogador")
		quit(1)
		return
	jogador.set_meta("damage_immune", true)
	for i in 700:
		await physics_frame
	var cam := Camera3D.new()
	cam.fov = 60.0
	root.add_child(cam)
	cam.current = true
	var base := jogador.global_position
	cam.global_position = base + Vector3(0, 2.2, 6.0)
	cam.look_at(base + Vector3(0, 0.2, -4.0))
	for i in 60:
		await process_frame
	var n := 240
	var t0 := Time.get_ticks_usec()
	var pior := 0.0
	var ult := t0
	for i in n:
		await process_frame
		var agora := Time.get_ticks_usec()
		pior = maxf(pior, (agora - ult) / 1000.0)
		ult = agora
	var ms := (Time.get_ticks_usec() - t0) / 1000.0 / n
	var prim := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var chamadas := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var objetos := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	var vram := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0
	var tufos := 0
	for g in get_nodes_in_group(GradeVoxel.GRUPO):
		for no in (g as GradeVoxel)._nos.values():
			var mm := (no as Node).get_node_or_null("Malha/Grama") as MultiMeshInstance3D
			if mm != null:
				tufos += mm.multimesh.instance_count
	print("MEDIR_GRAMA ligada=%s quadro=%.2f ms (pior %.1f) triângulos=%d chamadas=%d objetos=%d vram=%.0f MB tufos_em_memória=%d" % [GramaInterativa.ligada, ms, pior, prim, chamadas, objetos, vram, tufos])
	quit(0)
