extends "res://tools/dev_tests/test_golpes_proprios.gd"
## Fotos dos golpes próprios pelo CAMINHO REAL (tecla → AkumaNativa), numa folha por fruta. Janela fora da tela: tools/dev_tests/run_captura_golpes.sh [fruta ...]
## Saída: art_src/validation/golpes_proprios/<fruta>.png (um quadro por tecla, na ordem Z X C V B N).
const SAIDA := "res://art_src/validation/golpes_proprios/"
## fruta -> tecla -> [instante da foto, instante de soltar (-1 = não se segura)]
const CURTOS := {"neko_neko_leopard": ["Z", "V", "B"], "neko_neko_sabertiger": ["Z", "X"], "batto_batto": ["Z", "B"],
	"ryu_ryu_pachycephalosaurus": ["Z", "X", "C"]}
const MOMENTOS := {
	"aro_aro": {"Z": [0.55, 0.3], "X": [0.55, -1]},
	"supa_supa": {"Z": [0.4, -1], "X": [0.7, 1.2], "C": [0.45, -1], "V": [0.5, -1]},
	"batto_batto": {"Z": [0.8, -1], "X": [0.8, -1], "C": [1.1, -1], "F": [1.8, -1]},
	"imu": {"Z": [1.18, 1.0], "X": [0.42, 0.0], "C": [0.95, 0.0], "V": [1.5, 0.0], "F": [0.9, 0.0]},
	"the_world": {"M1": [0.14, -1], "Z": [0.3, -1], "X": [0.3, -1], "C": [1.3, -1], "V": [1.6, -1], "G": [1.25, -1]},
	"magicians_red": {"M1": [0.16, -1], "Z": [0.5, -1], "X": [0.9, -1], "C": [0.95, -1], "V": [1.6, -1], "F": [0.4, -1]},
	"silver_chariot": {"M1": [0.1, -1], "Z": [0.3, -1], "X": [0.3, -1], "C": [1.3, -1], "V": [1.2, -1]},
	"emperor": {"M1": [0.12, -1], "Z": [0.9, -1], "X": [0.75, -1], "C": [0.67, -1], "V": [1.9, -1], "F": [0.22, -1]},
	"sex_pistols": {"M1": [0.16, -1], "Z": [0.4, -1], "X": [0.6, -1], "C": [0.35, -1], "V": [1.9, -1], "F": [0.2, -1]},
	"cream": {"M1": [0.14, -1], "Z": [0.5, -1], "X": [1.3, -1], "C": [0.9, -1], "V": [2.4, -1], "F": [0.25, -1]},
	"white_album": {"M1": [0.16, -1], "Z": [0.45, -1], "X": [0.85, -1], "C": [0.5, -1], "V": [1.1, -1], "F": [0.35, -1]},
	"aerosmith": {"M1": [0.2, -1], "Z": [0.7, -1], "X": [1.1, -1], "C": [1.05, -1], "V": [2.6, -1], "F": [0.5, -1]},
	"star_platinum": {"M1": [0.14, -1], "Z": [0.36, -1], "X": [1.3, -1], "C": [0.8, -1], "V": [1.6, -1], "F": [0.3, -1]},
	"hierophant_green": {"M1": [0.13, -1], "Z": [0.5, -1], "X": [0.3, -1], "C": [1.2, -1], "V": [1.7, -1], "F": [0.2, -1]},
	"bomu_bomu": {"Z": [0.24, -1], "X": [0.36, -1], "C": [0.5, -1], "V": [1.02, -1]},
	"bisu_bisu": {"Z": [0.3, -1], "X": [1.2, -1], "C": [0.8, -1], "V": [1.3, -1]},
	"gomu_gomu": {"Z": [0.27, -1], "X": [0.7, 1.0], "C": [0.38, -1], "V": [0.8, -1], "F": [0.3, -1]},
	"hito_hito_daibutsu": {"Z": [0.3, -1], "X": [0.5, -1], "C": [0.8, -1], "V": [0.95, -1]},
	"horo_horo": {"Z": [0.5, -1], "X": [0.65, -1], "C": [0.55, -1], "V": [1.6, -1]},
	"kage_kage": {"Z": [0.4, -1], "X": [0.65, -1], "C": [0.22, -1], "V": [1.2, -1]},
	"nikyu_nikyu": {"Z": [0.18, -1], "X": [0.8, 1.0], "C": [0.08, -1], "V": [0.7, -1]},
	"ope_ope": {"Z": [0.2, -1], "X": [0.42, -1], "C": [0.14, -1], "V": [0.62, -1], "F": [0.28, -1]},
	"soru_soru": {"Z": [0.34, -1], "X": [0.74, -1], "C": [0.7, -1], "V": [0.76, -1]},
	"tori_tori_phoenix": {"Z": [0.2, -1], "X": [0.4, -1], "C": [1.2, -1], "V": [1.0, -1]},
	"uta_uta": {"Z": [0.45, -1], "X": [0.36, -1], "C": [0.9, -1], "V": [1.6, -1]},
	"neko_neko_leopard": {"Z": [0.2, -1], "X": [0.4, -1], "C": [0.85, -1], "V": [0.8, 0.65], "B": [0.58, -1]},
	"neko_neko_sabertiger": {"Z": [0.22, -1], "X": [0.55, 1.3], "C": [0.55, -1], "V": [0.6, -1]},
	"uo_uo_seiryu": {"Z": [0.38, -1], "X": [0.6, -1], "C": [1.0, -1], "V": [1.3, 2.0], "B": [1.0, -1], "N": [1.9, 1.5]},
	"ryu_ryu_brachiosaurus": {"Z": [1.05, -1], "X": [0.7, -1], "C": [1.0, -1], "V": [0.4, -1]},
	"ryu_ryu_pachycephalosaurus": {"Z": [0.4, -1], "X": [0.82, 0.7], "C": [0.7, -1]},
	"ryu_ryu_pteranodon": {"Z": [0.72, -1], "X": [1.0, 1.4]},
	"inu_inu_wolf": {"Z": [0.15, -1], "X": [0.2, -1], "C": [0.45, -1], "V": [0.8, -1]},
	"inu_inu_okuchi_no_makami": {"Z": [0.15, -1], "X": [0.2, -1], "C": [0.45, -1], "V": [0.8, -1]},
}

var camera: Camera3D


func boneco(frente: float, aside := 0.0) -> void:
	var a := alvo(frente, aside)
	var m := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.4
	cap.height = 1.7
	m.mesh = cap
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.45, 0.5)
	m.material_override = mat
	a.add_child(m)


func rodar() -> void:
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_golpes.json")
	root.get_node("GameFlow").start_story()
	Golpes = load("res://src/combat/akumas/golpes/registro.gd")
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for def in McConquistas.definicoes().values():
		if def != null:
			for criterio in def.criterios:
				avancos.award(def, criterio)
	jogador.set_meta("damage_immune", true)
	var hud := current_scene.get("_hud") as CanvasLayer
	if hud != null:
		hud.visible = false
	var pedidas := OS.get_cmdline_user_args()
	camera = Camera3D.new()
	current_scene.add_child(camera)
	camera.fov = 62
	var primeira := true
	for f: String in MOMENTOS:
		if not pedidas.is_empty() and not (f in pedidas):
			continue
		await equipar(f)
		if primeira:
			primeira = false
			jogador.global_position = Vector3(0.0, 1.6, -24.0)
			await quadros(40)
			base = jogador.global_position
			solo = c.pe()
		d = s._horizontal()
		lado = Vector3(-d.z, 0.0, d.x)
		var fotos: Array[Image] = []
		for t: String in MOMENTOS[f]:
			var m: Array = MOMENTOS[f][t]
			await preparar()
			var colado := false
			var curto: bool = AkumaRegras.GOLPES[f][t].get("nome", "") != "" and f in CURTOS and t in CURTOS[f]
			var perto_de := 3.3 if curto else 4.0                 # golpe curto: o alvo na distância do clique
			boneco(1.2 if colado else perto_de, 0.0 if colado else mira_ao_lado(perto_de))
			boneco(8.0, mira_ao_lado(8.0) + 1.0)
			await quadros(3)
			camera.current = true
			camera.global_position = solo - lado * 7.5 + d * 1.0 + Vector3.UP * 3.2
			camera.look_at(solo + d * 4.0 + Vector3.UP * 1.2, Vector3.UP)
			if OS.get_environment("SOP_PERTO") == "1":          # conferir a pose: de lado, rente ao personagem
				camera.global_position = solo + lado * 2.4 + d * 2.2 + Vector3.UP * 1.3
				camera.look_at(solo + d * 0.3 + Vector3.UP * 0.9, Vector3.UP)
				if t == MOMENTOS[f].keys()[0]:
					await RenderingServer.frame_post_draw
					var parado := root.get_texture().get_image()
					parado.resize(640, 360)
					parado.convert(Image.FORMAT_RGB8)
					fotos.append(parado)                        # o primeiro quadro da folha é o corpo PARADO, para comparar
			if OS.get_environment("SOP_SEQ") == "1":            # MOVIMENTO: oito instantes do golpe, de lado, uma linha por tecla
				camera.global_position = solo - lado * 6.0 + d * 1.2 + Vector3.UP * 2.0
				camera.look_at(solo + d * 1.2 + Vector3.UP * 1.6, Vector3.UP)
				usar(t)
				var agora := 0.0
				var solto := false
				for i in 8:
					var quando := lerpf(0.08, maxf(float(m[0]) + 0.35, float(m[1]) + 0.2), i / 7.0)
					await esperar(quando - agora)
					agora = quando
					if not solto and m[1] >= 0.0 and agora >= m[1]:
						solto = true
						s.soltar(t)
					camera.current = true
					await RenderingServer.frame_post_draw
					var q := root.get_texture().get_image()
					q.resize(640, 360)
					q.convert(Image.FORMAT_RGB8)
					q = q.get_region(Rect2i(160, 0, 360, 360))
					q.resize(240, 240)
					fotos.append(q)
				await esperar(1.0)
				continue
			usar(t)
			var soltar_em: float = m[1]
			var passado := 0.0
			if soltar_em >= 0.0 and soltar_em < m[0]:
				await esperar(soltar_em)
				s.soltar(t)
				passado = soltar_em
			await esperar(m[0] - passado)
			camera.current = true
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.resize(640, 360)
			img.convert(Image.FORMAT_RGB8)
			fotos.append(img)
			if soltar_em >= m[0]:
				await esperar(soltar_em - m[0])
				s.soltar(t)
			await esperar(1.0)
			print("FOTO ", f, " ", t)
		if OS.get_environment("SOP_SEQ") == "1":
			var tira := Image.create_empty(240 * 8, 240 * (fotos.size() / 8), false, Image.FORMAT_RGB8)
			for i in fotos.size():
				tira.blit_rect(fotos[i], Rect2i(0, 0, 240, 240), Vector2i((i % 8) * 240, (i / 8) * 240))
			tira.save_png(ProjectSettings.globalize_path(SAIDA + f + "_seq.png"))
			continue
		var folha := Image.create_empty(640 * mini(3, fotos.size()), 360 * ceili(fotos.size() / 3.0), false, Image.FORMAT_RGB8)
		for i in fotos.size():
			folha.blit_rect(fotos[i], Rect2i(0, 0, 640, 360), Vector2i((i % 3) * 640, (i / 3) * 360))
		folha.save_png(ProjectSettings.globalize_path(SAIDA + f + ("_perto" if OS.get_environment("SOP_PERTO") == "1" else "") + ".png"))
	print("CAPTURA_GOLPES OK")
	quit(0)
