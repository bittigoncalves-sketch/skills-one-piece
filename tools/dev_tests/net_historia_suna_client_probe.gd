extends SceneTree
## SONDA DO CO-OP (30/11/2026) — CONVIDADO da Suna: leva a suna_suna, espera nascer e pede a técnica Z. Suba DEPOIS do host (net_historia_suna_host_probe.gd).
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	if OS.get_environment("SOP_REAL") != "1":                    # SOP_REAL=1: o anfitrião roda o mapa REAL (net_historia_real_v_host_probe.gd)
		modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", OS.get_environment("SOP_FRUTA") if OS.get_environment("SOP_FRUTA") != "" else "suna_suna")
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565      # SOP_PORTA: conecta pelo proxy de rede simulada (tools/rede)
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	for i in 3000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto:
			break
	var eu = null
	for i in 600:
		await physics_frame
		eu = current_scene.jogador_local()
		if eu != null and eu.perfil_de_frutas != null:
			break
	ok(eu != null and eu.perfil_de_frutas != null, "CONVIDADO: nasceu com a Suna equipada")
	for i in 300:                                                 # o anfitrião monta o anel de inimigos
		await physics_frame
	var ctrl = eu.get_node_or_null("FrutaMinePiece")               # o controlador de fruta do mod (traz a Suna nova); a tecla vai ao servidor por `_pedir`
	ok(ctrl != null, "CONVIDADO: o controlador da fruta está no jogador dele")
	var tecla := "tecla_" + (OS.get_environment("SOP_TECLA").to_lower() if OS.get_environment("SOP_TECLA") != "" else "z")
	ctrl._pedir(tecla, true)                                       # segura a tecla (Z por padrão; SOP_TECLA=X/C/V)
	for i in 60:
		await physics_frame
	ctrl._pedir(tecla, false)                                      # solta: dispara a lâmina (o servidor roda e dá o dano)
	print("CONVIDADO: pediu o Z da Suna nova pelo controlador (apertar, segurar 1 s, soltar)")
	for i in 1200:
		await physics_frame
	print("net_historia_suna_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
