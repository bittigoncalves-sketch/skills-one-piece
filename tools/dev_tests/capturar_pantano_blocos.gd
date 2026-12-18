extends SceneTree
# Pântano Negro nos BLOCOS (09/12/2026): as colunas infectadas seguem o relevo, a água fica de fora, e a zona vale nos blocos e acima deles.
var ok_n := 0
var falhas := 0
func ok(c: bool, m: String) -> void:
	if c:
		ok_n += 1
		print("PASS ", m)
	else:
		falhas += 1
		print("FAIL ", m)

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	TiposDeBloco.iniciar()
	var raiz := Node3D.new()
	root.add_child(raiz)
	current_scene = raiz
	var g := GradeVoxel.new()
	raiz.add_child(g)
	# chão: topo em y-célula 10 para x<0 (lado A) e 13 para x>=0 (degrau de 3); água num trecho x 6..9
	for x in range(-30, 31):
		for z in range(-30, 31):
			var topo := 13 if x >= 0 else 10
			for y in range(5, topo + 1):
				g.definir(Vector3i(x, y, z), TiposDeBloco.TERRA)
			if x >= 6 and x <= 9:
				for y in range(11, topo + 1):
					g.definir(Vector3i(x, y, z), TiposDeBloco.AR)
				g.definir(Vector3i(x, 10, z), TiposDeBloco.AGUA)
	g.esperar_tudo()
	await physics_frame
	await physics_frame
	var dono := CharacterBody3D.new()
	raiz.add_child(dono)
	dono.global_position = Vector3(0.5 * GradeVoxel.BLOCO + 0.2, 14.0 * GradeVoxel.BLOCO, 0.4)
	var P = load("res://src/combat/akumas/yami_pantano.gd")
	var pn = P.criar(dono, false, 7)
	for i in 150:
		await physics_frame
	var cam := Camera3D.new()
	raiz.add_child(cam)
	cam.current = true
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.5, 0.65, 0.85)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	env.environment = e
	raiz.add_child(env)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	raiz.add_child(sol)
	var B := GradeVoxel.BLOCO
	var dir := OS.get_cmdline_user_args()[0]
	var vistas := [[Vector3(-14, 22, 22), Vector3(0, 11 * B, 0)], [Vector3(-9, 10.4, 9), Vector3(2, 12.6, 0)]]
	for v in vistas.size():
		cam.global_position = vistas[v][0]
		cam.look_at(vistas[v][1])
		await physics_frame
		await physics_frame
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png("%s/pantano_blocos_%d.png" % [dir, v])
	print("CAPTURA_PANTANO ok colunas=", pn._colunas.size())
	quit(0)
