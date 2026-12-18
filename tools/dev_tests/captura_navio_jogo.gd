extends SceneTree
## Navio básico no JOGO real (precisa de renderizador): embarca, assume o leme, acelera, vira. Grava fotos do que o jogador vê.
var p: Node3D
func _tecla(c: Key, d: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = c
	ev.keycode = c
	ev.pressed = d
	Input.parse_input_event(ev)
func _foto(n: String) -> void:
	for i in 3: await physics_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SAIDA") + "/navio_%s.png" % n)
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_navio_jogo.json")
	get_root().get_node("GameFlow").start_story()
	for i in 150: await physics_frame
	p = get_first_node_in_group("player")
	var nav = current_scene.get("_navegacao")
	nav.janela = null
	p.set_meta("damage_immune", true)
	var bib := MapaMontador.biblioteca_em_uso()
	var b: CharacterBody3D = load("res://src/historia/navios/barco.gd").new()
	print("configura=", b.configurar(bib, "navio_base", bib.tamanho_padrao("navio_base")))
	var onde := Vector3(300, 0, 0)
	b.position = Vector3(onde.x, AguaDoMundo.superficie_em(onde.x, onde.z) + 0.6, onde.z)
	current_scene.add_child(b)
	nav.barcos.append(b)
	for i in 60: await physics_frame
	var conves: Vector3 = b.ponto_no_conves_livre()
	if is_nan(conves.x): conves = b.leme.global_position
	p.global_position = conves + Vector3.UP * 0.9
	for i in 40: await physics_frame
	await _foto("1_no_convez")
	p.global_position = b.leme.global_position + Vector3.UP * 0.85 + b.global_basis.z * 1.0
	for i in 20: await physics_frame
	_tecla(KEY_Y, true); await physics_frame; _tecla(KEY_Y, false)
	for i in 30: await physics_frame
	print("pilotando=", p.get_meta("pilotando", false), " ativo=", nav.ativo())
	await _foto("2_no_leme")
	var p0 := b.global_position
	_tecla(KEY_W, true)
	for i in 240: await physics_frame
	await _foto("3_acelerando")
	_tecla(KEY_D, true)
	for i in 150: await physics_frame
	_tecla(KEY_D, false); _tecla(KEY_W, false)
	await _foto("4_virando")
	print("andou=", snappedf(b.global_position.distance_to(p0), 0.1), " m")
	quit()
