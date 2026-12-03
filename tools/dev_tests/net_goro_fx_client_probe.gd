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
	for i in 1800:
		await physics_frame
		for no in current_scene.get_children():
			if not conhecidos.has(no.get_instance_id()):
				novos[no.get_instance_id()] = String(no.get_class())
	print("CONVIDADO: nós de efeito novos = %d  %s" % [novos.size(), str(novos.values().slice(0, 12))])
	ok(novos.size() >= 3, "CONVIDADO: os efeitos base da Goro chegaram pela rede (>= 3 nós novos)")
	print("net_goro_fx_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
