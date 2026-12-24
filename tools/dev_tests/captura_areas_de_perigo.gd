extends SceneTree
## Fotos das áreas de perigo (LISTA 6): cada forma, cor e símbolo, em três momentos da carga, num chão em degraus.
##   flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_golpes.sh (com SOP_SCRIPT=captura_areas_de_perigo.gd)   → art_src/validation/areas_de_perigo/
const PASTA := "res://art_src/validation/areas_de_perigo/"


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var Aviso: GDScript = load("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
	var N: Dictionary = Aviso.Nivel
	var S: Dictionary = Aviso.Simbolo
	var cena := Node3D.new()
	root.add_child(cena)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color("8fc4ea")
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color.WHITE
	amb.environment.ambient_light_energy = 0.5
	cena.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-55, 35, 0)
	sol.shadow_enabled = true
	cena.add_child(sol)
	var terra := StandardMaterial3D.new()
	terra.albedo_color = Color("6e4a34")
	var grama := StandardMaterial3D.new()
	grama.albedo_color = Color("6aa845")
	for x in range(-24, 25):
		for z in range(-16, 17):
			var alto := 1.0 if x % 24 > 3 and x % 24 < 7 and z > -2 else (0.5 if (x * 7 + z * 3) % 23 == 0 else 0.0)
			var b := MeshInstance3D.new()
			var m := BoxMesh.new()
			m.size = Vector3(1, 1, 1)
			b.mesh = m
			b.material_override = grama if (x + z) % 9 == 0 else terra
			b.position = Vector3(x, alto - 0.5, z)
			cena.add_child(b)
	var boneco := MeshInstance3D.new()
	boneco.mesh = BoxMesh.new()
	boneco.mesh.size = Vector3(0.6, 1.8, 0.4)
	var casos := [
		["disco", N.PESADO, S.GARRAS], ["disco", N.DEVASTADOR, S.GARRAS], ["disco", N.PESADO, S.FLOCO], ["disco", N.PESADO, S.ALVO],
		["disco", N.PROTECAO, S.ESCUDO], ["disco", N.PESADO, S.ENERGIA], ["anel", N.MEDIO, 0], ["cone", N.PESADO, 0],
		["faixa", N.PESADO, 0], ["xis", N.MEDIO, 0], ["meia_lua", N.LEVE, 0], ["hexagono", N.ESPECIAL, 0]]
	var avisos := []
	for i in casos.size():
		var a: MeshInstance3D = Aviso.new()
		cena.add_child(a)
		var c := Vector3((i % 4) * 12.0 - 18.0, 0.0, (i / 4) * 11.0 - 11.0)
		a.vestir(Aviso.estilo_de(casos[i][1], casos[i][2]))
		match casos[i][0]:
			"disco": a.disco(c, 4.6)
			"anel": a.anel(c, 2.0, 4.6)
			"cone": a.cone(c + Vector3(0, 0, -4), Vector3.BACK, 8.5, 0.6)
			"faixa": a.faixa(c + Vector3(-5, 0, 0), c + Vector3(5, 0, 0), 3.4)
			"xis": a.xis(c, Vector3.FORWARD, 9.0, 2.2)
			"meia_lua": a.meia_lua(c + Vector3(0, 0, -1), Vector3.BACK, 5.0)
			"hexagono": a.hexagono(c, 4.2)
		avisos.append(a)
		var h: MeshInstance3D = boneco.duplicate()
		h.position = c + Vector3(1.6, 0.9, 1.2)
		cena.add_child(h)
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.fov = 52
	cam.look_at_from_position(Vector3(0, 27, 27), Vector3(0, 0, 2))
	cam.make_current()
	for f: float in [0.1, 0.55, 0.92]:
		for i in 14:
			for a in avisos:
				a.preencher(f)
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(PASTA + "todas_%02d.png" % int(f * 100))
		print("FOTO ", f)
	cam.look_at_from_position(Vector3(-6, 2.6, -1.5), Vector3(-6, 0.0, -11))      # altura de quem joga
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(PASTA + "altura_do_jogador.png")
	print("FOTO jogador")
	quit()
