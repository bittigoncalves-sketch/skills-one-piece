extends SceneTree
## SONDA DE REDE DO AVISO VERMELHO — LADO CONVIDADO (12/12/2026). Suba DEPOIS do host (net_aviso_host_probe.gd).
## Confere: o convidado VÊ o disco do inimigo do host (nó "AvisoDoHost" na raiz do mapa), no lugar certo, enchendo pelo relógio local, e ele some depois.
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
	modo.set("progresso_forcado", "user://coop_cliente_aviso.json")
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	for i in 1800:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado"):
			break
	ok(current_scene != null and current_scene.is_in_group("modo_historia_convidado"), "CONVIDADO: a cena do convidado abriu")
	var raiz: Node3D = current_scene.raiz_do_mapa
	var visto: Node = null
	var enchimento_max := 0.0
	var posicao_ok := false
	var limite := Time.get_ticks_msec() + 120000
	while Time.get_ticks_msec() < limite and visto == null:
		await physics_frame
		for n in raiz.get_children():
			if n.name.begins_with("AvisoDoHost"):
				visto = n
				break
	ok(visto != null, "CONVIDADO: viu o disco vermelho do host")
	if visto != null:
		posicao_ok = absf(visto.get("centro").x - 4.0) < 0.1 and absf(visto.get("raio") - 3.0) < 0.1 and int(visto.get("forma")) == 0
		ok(posicao_ok, "CONVIDADO: o disco veio no lugar e no tamanho do host (centro %s, raio %s)" % [str(visto.get("centro")), str(visto.get("raio"))])
		var t0 := Time.get_ticks_msec()
		while is_instance_valid(visto) and Time.get_ticks_msec() - t0 < 5000:
			await physics_frame
			if is_instance_valid(visto):
				enchimento_max = maxf(enchimento_max, float(visto.get("_enchimento")))
		ok(enchimento_max > 0.9, "CONVIDADO: o disco encheu até o golpe (máx %.2f)" % enchimento_max)
		ok(not is_instance_valid(visto) or visto.is_queued_for_deletion(), "CONVIDADO: o disco sumiu depois do golpe")
	for i in 300:
		await physics_frame
	print("net_aviso_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
