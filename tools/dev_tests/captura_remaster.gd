extends SceneTree
## Fotos reais (renderizador necessário) do pirata/marinheiro/navio do remaster.
func _foto(no: Node3D, nome: String, cam: Vector3, alvo: Vector3, tam := Vector2i(480, 480)) -> void:
	var vp := SubViewport.new()
	vp.size = tam
	vp.own_world_3d = true
	vp.transparent_bg = false
	root.add_child(vp)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.45, 0.62, 0.82)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.82, 0.9)
	env.environment = e
	vp.add_child(env)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-40, -30, 0)
	vp.add_child(luz)
	vp.add_child(no)
	var c := Camera3D.new()
	vp.add_child(c)
	c.position = cam
	c.look_at(alvo)
	c.current = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("SAIDA"), nome])
	vp.queue_free()
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	for id in ["pi_pirate_m_ref", "pi_pirate_f_ref", "pi_marine_m_ref", "pi_marine_f_ref"]:
		var q := PersonagemMinePiece.new()
		q.montar(DadosEastBlue.ficha("pirate" if "pirate" in id else "marine").duplicate(true), id)
		var vp_no := Node3D.new()
		vp_no.add_child(q)
		var anim := q.player_de_animacao()
		var nome := "punch_right" if anim.has_animation("punch_right") else "punch"
		print(id, " clipe=", nome, " dur=", anim.get_animation(nome).length)
		anim.play(nome)
		anim.seek(anim.get_animation(nome).length * 0.45, true)
		anim.pause()
		await _foto(vp_no, id + "_soco", Vector3(3.2, 1.3, -3.2), Vector3(0, 1.0, 0))
	quit()
