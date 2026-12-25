extends SceneTree
## Fotos do Stand no renderizador real (rode por `run_captura_ocean_man.sh`, tela invisível). OM_CENAS="clipe:quadro:distância[:lado],..."; OM_SAIDA=pasta.
const Palco := preload("res://src/combat/akumas/ocean_man/palco.gd")

func _initialize() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color("8fb7d6")
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color.WHITE
	amb.environment.ambient_light_energy = 0.5
	mundo.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 35, 0)
	sol.shadow_enabled = true
	mundo.add_child(sol)
	var chao := MeshInstance3D.new()
	chao.mesh = PlaneMesh.new()
	(chao.mesh as PlaneMesh).size = Vector2(80, 80)
	chao.material_override = StandardMaterial3D.new()
	(chao.material_override as StandardMaterial3D).albedo_color = Color("6f8f5a")
	mundo.add_child(chao)
	var cam := Camera3D.new()
	cam.fov = 50.0
	mundo.add_child(cam)
	cam.current = true
	Contorno.criar(mundo)          # o mesmo do jogo: é ele que escurecia as gotas
	var n := 0
	for cena in OS.get_environment("OM_CENAS").split(",", false):
		var c := cena.split(":")
		var palco: Node3D = Palco.criar(mundo)
		palco.posicionar(Vector3.ZERO, Vector3.FORWARD)
		palco.tocar(c[0])
		if c[0].begins_with("V_"):          # em volta do dono, como no jogo
			palco.recentra = 6.3
			palco.punho_perto = 2.1
		if c[0].begins_with("F_") and not OS.has_environment("OM_ANTES"):
			palco.para_baixo = true
			palco.guardar_repouso()
			palco.aguas_claras()
		if c[0][0] in ["F", "G"]:
			palco.ir_para(float(c[1]) / 30.0)
		else:
			palco.passo(float(c[1]) / 30.0)
		if OS.has_environment("OM_TRANSP"):          # como o companheiro era até 23/12/2026
			palco.com_efeitos = false
			palco.passo(0.0)
			for m: GeometryInstance3D in palco.find_children("*", "GeometryInstance3D", true, false):
				m.transparency = float(OS.get_environment("OM_TRANSP"))
		if c[0].begins_with("F_"):          # a cauda de verdade, numa curva
			var cauda: Node = load("res://src/combat/akumas/ocean_man/corrente_dagua.gd").new()
			palco.add_child(cauda)
			for i in 40:
				var u := (39 - i) * 0.24
				cauda.passo(Vector3(0.012 * u * u, 4.45, u), 1.0 / 60.0)
			palco.posicionar(Vector3(0, 4, 0), Vector3.FORWARD)
			palco.voar(0.0)
		var alvo: Vector3 = palco.stand.global_position + Vector3.UP * 1.4
		var ang := deg_to_rad(float(c[3]) if c.size() > 3 else 155.0)
		cam.look_at_from_position(alvo + Vector3(sin(ang), 0.25, cos(ang)) * float(c[2]), alvo)
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/om_%02d.png" % [OS.get_environment("OM_SAIDA"), n])
		print("CAPTURA ", n, " ", cena)
		n += 1
		palco.free()
	quit(0)
