extends SceneTree

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var cena := Node3D.new()
	root.add_child(cena)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, -35, 0)
	luz.light_energy = 1.3
	cena.add_child(luz)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.72, 0.78, 0.86)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.68, 0.72)
	env.ambient_light_energy = 0.8
	ambiente.environment = env
	cena.add_child(ambiente)
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(20, 20)
	chao.mesh = plano
	cena.add_child(chao)
	var camera := Camera3D.new()
	cena.add_child(camera)
	camera.position = Vector3(3, 2.8, 7)
	camera.look_at(Vector3(0, 1.15, 0), Vector3.UP)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.8
	camera.current = true
	var animacoes: Array[AnimationPlayer] = []
	for par in [["res://vermelho.glb", -1.0], ["res://apoio_vermelho.glb", 1.0]]:
		var modelo := (load(par[0]) as PackedScene).instantiate() as Node3D
		cena.add_child(modelo)
		modelo.position.x = par[1]
		animacoes.append(modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer)
	for clipe in ["walk"]:
		for passo in 16:
			var tempo := float(passo) * 2.0 / 16.0
			for anim in animacoes:
				anim.play(clipe)
				anim.seek(tempo, true)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/codex_piratas_godot/comparar_%02d.png" % passo)
	print("CAPTURAS_CONCLUIDAS")
	quit()
