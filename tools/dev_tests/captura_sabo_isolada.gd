extends SceneTree
## Enquadra a cena real em cenário simples para avaliar passageiro e barco.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	var mundo := Node3D.new()
	root.add_child(mundo)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.74, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.8
	ambiente.environment = env
	mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-55, -30, 0)
	mundo.add_child(luz)
	var agua := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(200, 200)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.13, 0.38, 0.53)
	plano.material = material
	agua.mesh = plano
	mundo.add_child(agua)
	var lugares := LugaresDeHistoria.new()
	lugares.biblioteca = BibliotecaDeModelos.padrao()
	mundo.add_child(lugares)
	var planos := lugares._planos_sabo(Vector3(0, 4, 0))
	lugares.cena.set_process(false)
	if not lugares.cena.tocar(planos):
		push_error("Não foi possível iniciar a cena")
		quit(1)
		return
	lugares.cena._process(3.6)
	lugares.cena._process(1.95)
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var caminho := "res://art_src/validation/correcao_gameplay_dawn/sabo_cena_isolada.png"
	var erro := img.save_png(caminho)
	print("CAPTURA_SABO: ", caminho, " status=", erro)
	quit(0 if erro == OK else 1)
