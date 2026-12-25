extends SceneTree
## Foto das 15 variantes (+ jogador de referência) lado a lado: art_src/validation/variantes_humanoides/<frente|costas>.png
## DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json godot --display-driver x11 --path . --script tools/mine_piece/capturar_variantes.gd
func _init() -> void:
	_r.call_deferred()


func _r() -> void:
	await process_frame
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, 25, 0)
	root.add_child(luz)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.7, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	root.add_child(env)
	var ref := NpcDaIlha.new()
	ref.tipo = "npc_comida"
	ref.position = Vector3(-1.8, 0, 0)
	root.add_child(ref)
	var fichas := ["pirate", "marine", "bandit"]
	for r in 3:
		for i in 5:
			var p := PersonagemMinePiece.new()
			p.set_meta("semente_da_variante", i)
			p.montar(DadosEastBlue.ficha(fichas[r]), "")
			p.position = Vector3((r * 5 + i) * 1.5, 0, 0)
			p.rotation.y = 0.0
			root.add_child(p)
			p.set_physics_process(false)
			if p.cerebro != null:
				p.cerebro.set_physics_process(false)
	await process_frame
	await process_frame
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 24.0
	root.add_child(cam)
	cam.current = true
	cam.position = Vector3(10.0, 1.2, 30)
	cam.look_at(Vector3(10.0, 1.2, 0), Vector3.UP)
	DirAccess.make_dir_recursive_absolute("res://art_src/validation/variantes_humanoides")
	root.size = Vector2i(2400, 700)
	for nome in ["frente", "costas"]:
		if nome == "costas":
			cam.position = Vector3(10.0, 1.2, -30)
			cam.look_at(Vector3(10.0, 1.2, 0), Vector3.UP)
		for k in 6:
			await process_frame
		root.get_texture().get_image().save_png("res://art_src/validation/variantes_humanoides/%s.png" % nome)
	quit()
