extends SceneTree
## Galeria dos efeitos dos pacotes usados pelos Stands (`efeitos_prontos.gd`): cada um em três instantes, ao lado de um boneco de 1,7 m.
## flock /tmp/sop_godot.lock env SOP_SCRIPT=captura_efeitos_prontos.gd bash tools/dev_tests/run_captura_golpes.sh
const INSTANTES := [0.02, 0.14, 0.4]
const P := Vector3(0, 1.1, 0)

func _initialize() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	await process_frame
	var E = load("res://src/combat/akumas/stands/efeitos_prontos.gd")
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color("7fa8cf")
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color.WHITE
	amb.environment.ambient_light_energy = 0.6
	amb.environment.glow_enabled = true
	cena.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50, 30, 0)
	cena.add_child(sol)
	var chao := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = WorldBoundaryShape3D.new()
	chao.add_child(forma)
	var piso := MeshInstance3D.new()
	piso.mesh = PlaneMesh.new()
	piso.mesh.size = Vector2(60, 60)
	piso.material_override = StandardMaterial3D.new()
	piso.material_override.albedo_color = Color("6f8a55")
	chao.add_child(piso)
	cena.add_child(chao)
	var corpo := MeshInstance3D.new()
	corpo.mesh = CapsuleMesh.new()
	corpo.mesh.radius = 0.4
	corpo.mesh.height = 1.7
	corpo.position = Vector3(0, 0.85, -0.5)
	cena.add_child(corpo)
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.look_at_from_position(Vector3(2.8, 2.2, 3.6), Vector3(0, 0.9, 0))
	cam.make_current()
	var lista := {
		"soco": func(): E.acerto(self, P, Vector3.RIGHT, Color("a97bff"), 0, 1.0), "soco_forte": func(): E.acerto(self, P, Vector3.RIGHT, Color("a97bff"), 1, 1.9),
		"bala_corpo": func(): E.bala(self, P, Vector3.RIGHT, true), "bala_chao": func(): E.bala(self, Vector3(1, 0, 0), Vector3.UP, false),
		"clarao": func(): E.clarao(self, P, Vector3.RIGHT, 1.4), "clarao_pesado": func(): E.clarao(self, P, Vector3.RIGHT, 2.4),
		"gelo": func(): E.gelo(self, Vector3(1, 0, 0), 1.5), "gelo_grande": func(): E.gelo(self, Vector3.ZERO, 3.0),
		"fogo": func(): E.fogo(self, P, 1.6), "trevas": func(): E.trevas(self, P, Vector3.RIGHT, 2.2), "poeira": func(): E.poeira(self, Vector3.ZERO, 5.0)}
	var folha := Image.create(3 * 426, lista.size() * 240, false, Image.FORMAT_RGB8)
	for i in 20:
		await process_frame
	var l := 0
	for nome in lista:
		lista[nome].call()          # a primeira vez compila os shaders
		await create_timer(1.0).timeout
		while E.vivos() > 0:
			await process_frame
		lista[nome].call()
		var ini := Time.get_ticks_msec()
		var c := 0
		for q in INSTANTES:
			while Time.get_ticks_msec() - ini < q * 1000.0:
				await process_frame
			await RenderingServer.frame_post_draw
			var f := root.get_texture().get_image()
			f.resize(426, 240)
			f.convert(Image.FORMAT_RGB8)
			folha.blit_rect(f, Rect2i(0, 0, 426, 240), Vector2i(c * 426, l * 240))
			c += 1
		while E.vivos() > 0:
			await process_frame
		print("FOTO ", nome)
		l += 1
	folha.save_png("res://art_src/validation/golpes_proprios/efeitos_prontos.png")
	print("CAPTURA_GOLPES OK")
	quit()
