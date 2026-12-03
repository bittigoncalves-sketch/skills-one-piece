extends SceneTree
## SONDA DE REDE (02/12/2026) — HOST: os efeitos base da Goro (raio do céu, relâmpago, faíscas, clarão) nascem no servidor e chegam ao convidado.
##   godot --headless --path . --script tools/dev_tests/net_goro_fx_host_probe.gd &   ;  ...net_goro_fx_client_probe.gd (depois do host)
var falhas := 0
func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1
func _init() -> void:
	rodar.call_deferred()
func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://net_goro_host.json")
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	var convidado := ""
	for i in 40000:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_child_count() >= 2:
			for n in jogadores.get_children():
				if n.name != &"1":
					convidado = str(n.name)
			if convidado != "":
				break
	ok(convidado != "", "HOST: o convidado entrou")
	var pc = jogadores.get_node_or_null(convidado)
	var goro = null
	for i in 900:
		await physics_frame
		goro = load("res://src/combat/goro_mine_piece/goro_goro_mine_piece.gd").de(pc)
		if goro != null:
			break
	ok(goro != null, "HOST: o convidado tem a Goro Goro equipada")
	for i in 300:
		await physics_frame
	var base: Vector3 = (pc as Node3D).global_position
	goro.fx_raio_do_ceu(base + Vector3(3, 0, 0))
	for i in 20:
		await physics_frame
	goro.fx_relampago(base + Vector3(0, 1, 0), base + Vector3(4, 1, 0))
	for i in 20:
		await physics_frame
	goro.fx_faiscas(base + Vector3(0, 1, 2), 20, 1.0)
	for i in 20:
		await physics_frame
	goro.fx_clarao(base + Vector3(0, 1, 3), 1.5)
	await create_timer(5.0).timeout
	print("net_goro_fx_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
