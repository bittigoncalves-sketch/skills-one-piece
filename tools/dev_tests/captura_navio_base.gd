extends SceneTree
## Fotos do pacote de 17/12 (bola, selvagens, navio, porão, perigos) no jogo. Precisa de display: weston headless + vulkan.
## Grava em $SOP_FOTOS (ou /tmp).
var cam: Camera3D

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func foto(nome: String, de: Vector3, para: Vector3) -> void:
	if cam == null:
		cam = Camera3D.new()
		cam.far = 3000.0
		current_scene.add_child(cam)
	cam.global_position = de
	cam.look_at(para)
	cam.make_current()
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var pasta := OS.get_environment("SOP_FOTOS") if OS.get_environment("SOP_FOTOS") != "" else "/tmp"
	root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	print("FOTO ", nome)

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display"); quit(1); return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://captura_navio.json")
	DirAccess.remove_absolute("user://captura_navio.json")
	root.get_node("GameFlow").start_story()
	for i in 20000:
		await physics_frame
		if current_scene != null and current_scene.get_node_or_null("Mar/Perigos") != null: break
	await quadros(600)
	var cena: Node = current_scene
	var j: CharacterBody3D = cena.jogador_local()
	var prog = cena.progressao
	var chao := j.global_position
	# 1. os cinco selvagens lado a lado
	var dir: Node = cena.get_node("PersonagensSelvagens")
	dir.set_process(false)
	var frente := -j.global_basis.z
	var lado := j.global_basis.x
	var i := 0
	for id in ["zoro", "nami", "helmeppo", "dadan", "rika"]:
		var s: Node3D = dir.nascer(id, chao + frente * 7.0 + lado * (i - 2) * 1.8)
		if s != null:
			s.set_physics_process(false)
		i += 1
	await quadros(30)
	await foto("1_selvagens", chao + Vector3.UP * 2.6 - frente * 0.5, chao + frente * 7.0 + Vector3.UP)
	# 2. a bola na mão e em voo
	var Visual: GDScript = load("res://src/historia/captura/carta_de_captura_visual.gd")
	var bola: Node3D = Visual.montar(1.5, 0.35)
	cena.add_child(bola)
	bola.global_position = chao + frente * 3.0 + Vector3.UP * 3.5
	bola.rotation = Vector3(0.5, 0.7, 0.2)
	for n in get_nodes_in_group("alvo_de_golpe"):
		if n.has_meta("personagem_selvagem"):
			n.get_child(0).rotation.y = PI                          # de frente para a foto
	await foto("1b_de_frente", chao + Vector3.UP * 1.8 + frente * 2.2, chao + frente * 7.0 + Vector3.UP)
	await foto("2_bola", bola.global_position + Vector3(0.45, 0.25, 0.6), bola.global_position)
	bola.free()
	for n in get_nodes_in_group("alvo_de_golpe"):
		if n.has_meta("personagem_selvagem"): n.free()
	# 3. o navio com vida e companheiros
	var nav = cena.get_node("PoraoDoNavio").navegacao
	prog.barcos["galeao_pirata"] = {"nome": "teste"}
	print("lancar: '", nav.lancar("galeao_pirata"), "'")
	await quadros(60)
	var barco: Node3D = nav.barco_do_jogador("galeao_pirata")
	if barco == null:
		print("sem barco"); quit(1); return
	var R: GDScript = load("res://src/historia/tripulantes/recrutamento.gd")
	for nome in ["zoro", "nami", "dadan"]:
		var id: String = R.gravar_humano(prog, "pi_%s_ref" % nome, nome.capitalize(), 300.0, {})
		R.entrar_na_tripulacao(prog, id)
		var rec: Dictionary = prog.dados_de("recrutas")
		rec[load("res://src/historia/navios/tripulacao.gd").tripulante_de(id)]["perfil"] = nome
		prog.sistemas["recrutas"] = rec
	barco.take_damage(300.0)
	j.global_position = barco.global_position + Vector3.UP * (barco.altura_conves + 1.5)
	await quadros(300)
	var b := barco.global_position
	await foto("3_navio", b + Vector3(42, 24, 42), b + Vector3.UP * 14)
	await foto("4_conves", j.global_position + Vector3(6, 4, 6), j.global_position)
	# 4. porão
	var porao: Node = cena.get_node("PoraoDoNavio")
	porao.hud.abrir_loja(porao)
	await quadros(20)
	await foto("5_porao", b + Vector3(30, 18, 30), b + Vector3.UP * 6)
	porao.hud.fechar_loja()
	# 5. perigos
	var perigos: Node = cena.get_node("Mar/Perigos")
	perigos.set_physics_process(false)
	var navio: Node3D = perigos.surgir("pirata", barco)
	navio.global_position = b + Vector3(0, 0, -34)
	await quadros(10)
	var tiro: Node3D = navio.atirar(barco)
	await quadros(45)
	await foto("6_pirata", b + Vector3(38, 20, 8), b + Vector3(0, 5, -20))
	navio.free()
	var onda: Node3D = perigos.surgir("tsunami", barco)
	onda.set_physics_process(false)
	onda.global_position = b - onda.rumo * 30.0
	var de_lado: Vector3 = onda.rumo.cross(Vector3.UP)
	print("onda=", onda.global_position, " barco=", b, " visivel=", onda.is_visible_in_tree(), " filhos=", onda.get_child_count())
	await foto("7_tsunami", b + de_lado * 75.0 + Vector3.UP * 22, b - onda.rumo * 15.0 + Vector3.UP * 5)
	onda.free()
	var vento: Node3D = perigos.surgir("furacao", barco)
	vento.set_physics_process(false)
	vento.global_position = b + Vector3(0, 0, -45)
	print("vento=", vento.global_position, " filhos=", vento.get_child_count())
	await foto("8_furacao", b + Vector3(30, 24, 30), b + Vector3(0, 14, -45))
	await foto("9_furacao_perto", vento.global_position + Vector3(38, 20, 38), vento.global_position + Vector3.UP * 14)
	quit(0)
