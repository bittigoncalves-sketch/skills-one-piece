extends SceneTree
## Foto das copas com e sem pixels (janela oculta: tools/dev_tests/run_captura_folhas.sh).
const SAIDA := "res://art_src/validation/folhas_pixels"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	_rodar.call_deferred()


func _arvore(forma: String, pixels: bool, x: float) -> Node3D:
	var d: Array = ArvoreVoxel._ARENA[forma]
	var cel := ArvoreVoxel.celulas(forma, d[0], d[1], d[2])
	var m := ArvoreVoxel.construir(cel, AABB(), ArvoreVoxel.TAMANHO, Transform3D.IDENTITY, pixels)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	var verde := Color("4f9d3a")
	var cores := {"tronco": Color("7a5230"), "copa": verde, "copa_clara": verde.lightened(0.14), "copa_escura": verde.darkened(0.16),
		"corte": Color("7a5230"), "coco_verde": Color("7ac143"), "coco_seco": Color("4a2f1a")}
	for i in m.get_surface_count():
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cores[m.surface_get_name(i)]
		mat.roughness = 1.0
		m.surface_set_material(i, mat)
	mi.position = Vector3(x, 0, 0)
	return mi


func _rodar() -> void:
	var chao := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(40, 40)
	chao.mesh = pl
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color("5c8f3a")
	chao.material_override = cm
	root.add_child(chao)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, -30, 0)
	root.add_child(sol)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("a8c8e8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.75, 0.8)
	root.add_child(env)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	var n := 0
	for forma in ["carvalho", "salgueiro"]:
		for k in root.get_children():
			if k is MeshInstance3D and k != chao:
				k.queue_free()
		var a := _arvore(forma, false, -3.2)
		var b := _arvore(forma, true, 3.2)
		root.add_child(a)
		root.add_child(b)
		cam.position = Vector3(0, 3.6, 13.0)
		cam.look_at(Vector3(0, 3.0, 0))
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s_sem_e_com.png" % [SAIDA, forma]))
		print("FOTO ", forma)
		# perto
		cam.position = Vector3(3.2, 4.0, 6.0)
		cam.look_at(Vector3(3.2, 3.8, 0))
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s_perto.png" % [SAIDA, forma]))
		a.queue_free()
		b.queue_free()
		n += 1
	print("CAPTURA_FOLHAS OK")
	quit(0)
