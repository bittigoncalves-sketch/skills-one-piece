extends SceneTree
## A/B do material da águia da Hie (precisa de display): atual · sem emissão · sem sombreamento. Grava /tmp/hie_aguia_ab.png
func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(1200, 500)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.45, 0.62, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.85, 0.95)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	vp.add_child(sol)
	var variantes := [["atual", 0.35, false], ["sem_emissao", 0.0, false], ["sem_sombra", 0.0, true]]
	for i in variantes.size():
		var m := HieVisual.modelo("hie_aguia", "aguia_de_gelo", 0.8)
		vp.add_child(m)
		m.position = Vector3((i - 1) * 4.4, 0, 0)
		var mat := HieVisual.material("aguia_de_gelo", Color.WHITE, float(variantes[i][1]))
		if bool(variantes[i][2]):
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for mi: Node in m.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).material_override = mat
		m.rotation_degrees.x = 25.0                     # inclinada para ver as asas de cima
	var cam := Camera3D.new()
	cam.fov = 50
	vp.add_child(cam)
	cam.global_position = Vector3(0, 6.5, 5.0)
	cam.look_at(Vector3(0, 0, 0))
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/hie_aguia_ab.png")
	print("CAPTURA /tmp/hie_aguia_ab.png")
	quit(0)
