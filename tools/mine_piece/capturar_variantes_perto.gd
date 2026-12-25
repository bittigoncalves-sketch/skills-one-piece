extends SceneTree
## Fotos de perto: 3 fileiras (uma por ficha, jogador de referência à esquerda) e a sequência de recarga do mosquete.
func _init() -> void:
	_r.call_deferred()


func _montar(x: float, ficha: String, semente: int) -> PersonagemMinePiece:
	var p := PersonagemMinePiece.new()
	p.set_meta("semente_da_variante", semente)
	p.montar(DadosEastBlue.ficha(ficha), "")
	p.position = Vector3(x, 0, 0)
	root.add_child(p)
	p.set_physics_process(false)
	if p.cerebro != null:
		p.cerebro.set_physics_process(false)
	return p


func _foto(nome: String, cam: Camera3D, centro: Vector3, de_frente := true) -> void:
	cam.position = centro + Vector3(0, 0.1, -30 if de_frente else 30)
	cam.look_at(centro, Vector3.UP)


func _r() -> void:
	await process_frame
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-30, 200, 0)
	root.add_child(luz)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.7, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.85, 0.85, 0.85)
	root.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(cam)
	cam.current = true
	root.size = Vector2i(1800, 520)
	DirAccess.make_dir_recursive_absolute("res://art_src/validation/variantes_humanoides")
	var ref := NpcDaIlha.new()
	ref.tipo = "npc_comida"
	ref.position = Vector3(2.0, 0, 0)       # de frente (câmera em −Z) o X invertido: jogador à esquerda
	root.add_child(ref)
	var corpos := {}
	for f in ["pirate", "marine", "bandit"]:
		for i in 5:
			var p := _montar(-float(i) * 1.5, f, i)       # x negativo: a câmera de −Z vê x crescente à esquerda
			p.rotation.y = 0.0
			corpos["%s%d" % [f, i]] = p
			p.visible = false
	cam.size = 3.2
	for f in ["pirate", "marine", "bandit"]:
		for i in 5:
			(corpos["%s%d" % [f, i]] as Node3D).visible = true
		for k in 4:
			await process_frame
		_foto(f, cam, Vector3(-3.0, 1.1, 0))
		cam.size = 3.2
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("res://art_src/validation/variantes_humanoides/perto_%s.png" % f)
		for i in 5:
			(corpos["%s%d" % [f, i]] as Node3D).visible = false
	# recarga do mosquete: 5 instantes do clipe no mesmo corpo (bandit_m3) em 5 posições
	var fotos := [0.0, 0.3, 0.6, 1.05, 1.8]
	var recarga: Array[PersonagemMinePiece] = []
	for k in fotos.size():
		var p := _montar(-float(k) * 1.5, "bandit", 2)
		var ap := p.player_de_animacao()
		AnimacaoDoMosquete.instalar(ap)
		ap.play(AnimacaoDoMosquete.RECARREGAR)
		ap.seek(fotos[k], true)
		ap.pause()
		recarga.append(p)
	for k in 6:
		await process_frame
	_foto("recarga", cam, Vector3(-3.0, 1.1, 0))
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("res://art_src/validation/variantes_humanoides/recarga_mosquete.png")
	quit()
