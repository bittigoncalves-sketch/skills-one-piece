extends SceneTree
# Custo de NAVEGAR (19/12/2026): quadro no mar aberto e engasgos ao longo da rota entre ilhas, no mapa real, com progresso de teste.
# Com GPU (weston headless serve): mede quadro e GPU. Com --headless: só CPU (engasgos de carga).  -- --modo=4 (batata)
const P := "user://medir_navegacao.json"
func _init() -> void:
	_r.call_deferred()
func _r() -> void:
	await process_frame
	var modo_grafico := 4
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--modo="):
			modo_grafico = int(a.trim_prefix("--modo="))
	var tem_gpu := DisplayServer.get_name() != "headless"
	PerfilGrafico._lido = true
	PerfilGrafico.modo = modo_grafico
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://mapas/historia/baseplate.json")
	modo.set("progresso_forcado", P)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(P))
	var per = load("res://src/historia/progressao.gd").carregar(P)
	per.corpo = "masculino"
	per.salvar(P)
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	for i in 6000:
		j = get_first_node_in_group("player")
		if j != null:
			break
		await process_frame
	for i in 400:
		await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var oc: Node = current_scene.find_child("Oceano*", true, false)
	print("NAV bases=%d terras=%d" % [oc.bases.size(), oc.terras.size()])
	for t: Dictionary in oc.terras:
		print("NAV terra %s pos=%s tam=%s" % [t.id, (t.posicao as Vector3).snappedf(1), (t.tamanho as Vector3).snappedf(1)])
	var t0 := Time.get_ticks_usec()
	for i in 2000:
		oc.superficie_em(814.0 + i * 0.1, 0.0)
	print("NAV superficie_em=%.1f us" % ((Time.get_ticks_usec() - t0) / 2000.0))
	j.set_meta("damage_immune", true)
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	# mar aberto parado
	j.global_position = Vector3(814, oc.nivel + 2.0, 0)
	j.set_physics_process(false)
	j.set("_yaw", -PI / 2.0)
	j.call("_update_pivot")
	for i in 200:
		await process_frame
	var soma := 0.0
	var gpu := 0.0
	var prim := 0.0
	t0 = Time.get_ticks_usec()
	for i in 200:
		await process_frame
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		prim += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	soma = (Time.get_ticks_usec() - t0) / 200000.0
	print("NAV mar_aberto quadro=%.2f ms gpu=%.2f ms prim=%.0f" % [soma, gpu / 200.0, prim / 200.0])
	if tem_gpu:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("NAVFOTO"))
	if tem_gpu:
		quit()
		return
	# rota em trechos; cada passada desliga um suspeito (nomes dos filhos da cena)
	print("NAV filhos=%s" % str(current_scene.get_children().map(func(n): return str(n.name))))
	var passadas: Array = [""]
	passadas.append_array(OS.get_environment("NAVOFF").split(",", false))
	for fora: String in passadas:
		var no: Node = current_scene.find_child(fora, true, false) if fora != "" else null
		if fora != "" and no == null:
			print("NAV sem no ", fora)
			continue
		if no != null:
			no.process_mode = Node.PROCESS_MODE_DISABLED
		for parado in [true, false]:
			var piores := []
			var n := 0
			var x := 1150.0 if parado else 1200.0
			var antes := Time.get_ticks_usec()
			var total := 0.0
			for i in 600:
				if not parado:
					x += 1.6
				j.global_position = Vector3(x, oc.nivel + 2.0, 60)
				await process_frame
				var agora := Time.get_ticks_usec()
				var ms := (agora - antes) / 1000.0
				antes = agora
				total += ms
				if ms > 30.0:
					piores.append(snappedf(ms, 1))
					n += 1
			piores.sort()
			piores.reverse()
			print("NAV sem=[%s] %s media=%.1f ms engasgos>30=%d %s" % [fora, "parado" if parado else "andando", total / 600.0, n, str(piores.slice(0, 5))])
		if no != null:
			no.process_mode = Node.PROCESS_MODE_INHERIT
	quit()
