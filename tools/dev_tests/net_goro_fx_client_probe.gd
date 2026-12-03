extends SceneTree
## SONDA DE REDE (02/12/2026) — CONVIDADO com a Goro: conta nós de efeito NOVOS na cena enquanto o host dispara raio do céu, relâmpago, faíscas e clarão.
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
	modo.set("progresso_forcado", "user://net_goro_cliente.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", load("res://src/combat/goro_mine_piece/goro_goro_mine_piece.gd").ID)
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou")
	for i in 3000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto:
			break
	var conhecidos := {}
	for no in current_scene.get_children():
		conhecidos[no.get_instance_id()] = true
	var novos := {}
	var janela_max := 0.0
	var aviso := ""
	var G = load("res://src/combat/goro_mine_piece/goro_goro_mine_piece.gd")
	var eu = current_scene.get_node_or_null("Players/%d" % root.multiplayer.get_unique_id())
	for i in 1800:
		if current_scene == null or not current_scene.is_in_group("modo_historia_convidado"):
			break
		await physics_frame
		if not is_instance_valid(eu) and current_scene != null:
			eu = current_scene.get_node_or_null("Players/%d" % root.multiplayer.get_unique_id())
		var g = G.de(eu) if is_instance_valid(eu) else null
		if g != null and g.mamaragan > janela_max:
			janela_max = g.mamaragan
			aviso = g.avisos()
		if current_scene == null:
			break
		for no in current_scene.get_children():
			if not conhecidos.has(no.get_instance_id()):
				novos[no.get_instance_id()] = String(no.get_class())
	print("CONVIDADO: nós de efeito novos = %d  %s" % [novos.size(), str(novos.values().slice(0, 12))])
	if OS.get_environment("SOP_RAIGO") != "":
		print("CONVIDADO: janela do Raigo vista = %.1f s, HUD '%s'" % [janela_max, aviso])
		ok(janela_max > 15.0 and aviso.contains("Raigo"), "CONVIDADO: a MINHA HUD mostra o Raigo liberado depois do meu V")
	ok(novos.size() >= 3, "CONVIDADO: os efeitos base da Goro chegaram pela rede (>= 3 nós novos)")
	print("net_goro_fx_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
