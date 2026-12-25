extends SceneTree

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var cena := Node3D.new()
	root.add_child(cena)
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.position = Vector3(0, 12, 28)
	cam.look_at(Vector3(0, 1, 0), Vector3.UP)
	cam.current = true
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, -35, 0)
	cena.add_child(luz)
	for arquivo in ["original", "vermelho", "paleta_vermelho", "pbr_vermelho"]:
		var grupo := Node3D.new()
		cena.add_child(grupo)
		var recurso := load("res://%s.glb" % arquivo) as PackedScene
		for i in 30:
			var npc := recurso.instantiate() as Node3D
			grupo.add_child(npc)
			npc.position = Vector3((i % 6 - 2.5) * 2.1, 0, (i / 6 - 2) * 2.3)
			var anim := npc.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if anim != null: anim.play("idle")
		for i in 30: await process_frame
		var draw := 0.0
		var prim := 0.0
		var inicio := Time.get_ticks_usec()
		for i in 120:
			await RenderingServer.frame_post_draw
			draw += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			prim += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		var tempo := (Time.get_ticks_usec() - inicio) / 1000.0 / 120.0
		print("MEDICAO ", arquivo, " n=30 draw=", draw / 120, " primitivas=", prim / 120, " ms_quadro=", tempo)
		grupo.queue_free()
		for i in 10: await process_frame
	quit()
