extends SceneTree
## Fluxo completo no jogo real: vendedor → loja → comprar o Navio básico (2.500) → ele atraca no cais → embarcar → Y → navegar. Fotos em SAIDA.
const VENDEDOR := "npc_vendedor_barcos"
func _q(n: int) -> void:
	for i in n: await physics_frame
func _foto(n: String) -> void:
	await _q(3)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SAIDA") + "/compra_%s.png" % n)
func _tecla(c: Key, d: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = c
	ev.keycode = c
	ev.pressed = d
	Input.parse_input_event(ev)
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "user://test_compra_navio.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_compra_navio.json"))
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await physics_frame
		if get_first_node_in_group("player") != null and i > 150: break
	await _q(60)
	var m = current_scene
	var prog: ProgressaoDoPersonagem = m.get("progressao")
	var nav = m.get("_navegacao")
	nav.janela = null
	var npcs: NpcsDaIlha = m.get("_npcs")
	var p: Node3D = get_first_node_in_group("player")
	p.set_meta("damage_immune", true)
	var v: NpcDaIlha = null
	for n in npcs.npcs:
		if n.tipo == VENDEDOR and (v == null or n.global_position.distance_to(p.global_position) < v.global_position.distance_to(p.global_position)):
			v = n
	print("vendedor=", v != null)
	p.global_position = v.global_position + v.global_basis.z * -2.0 + Vector3.UP
	await _q(20)
	prog.ganhar_ouro(2500)
	print("interagir=", npcs.interagir())
	await _q(20)
	await _foto("1_loja")
	var bib := MapaMontador.biblioteca_em_uso()
	var aviso: String = v.loja().executar(prog, bib, "comprar", "navio_base")
	print("compra=", aviso, " ouro=", prog.ouro, " possui=", prog.barcos.has("navio_base"))
	await _q(40)
	var b = nav.barco_do_jogador("navio_base")
	print("atracado=", b != null)
	if b == null: quit(); return
	_tecla(KEY_ESCAPE, true); await physics_frame; _tecla(KEY_ESCAPE, false)
	await _q(20)
	await _foto("2_atracado")
	var conves: Vector3 = b.ponto_no_conves_livre()
	p.global_position = (conves if conves.is_finite() else b.leme.global_position) + Vector3.UP * 0.9
	await _q(40)
	p.global_position = b.leme.global_position + Vector3.UP * 0.85 + b.global_basis.z * 1.0
	await _q(20)
	_tecla(KEY_Y, true); await physics_frame; _tecla(KEY_Y, false)
	await _q(30)
	print("pilotando=", p.get_meta("pilotando", false))
	await _foto("3_leme")
	var p0: Vector3 = b.global_position
	_tecla(KEY_W, true)
	await _q(300)
	await _foto("4_navegando")
	_tecla(KEY_W, false)
	print("andou=", snappedf(b.global_position.distance_to(p0), 0.1), " m")
	quit()
