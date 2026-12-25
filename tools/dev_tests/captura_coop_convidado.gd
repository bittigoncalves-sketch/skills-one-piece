extends SceneTree
## Foto REAL da cena do CONVIDADO no co-op do Modo História (30/11/2026). Precisa de display (weston headless + vulkan, como `captura_suna_nova.gd`) e de um ANFITRIÃO rodando:
##   godot --headless --path . --script tools/dev_tests/net_historia_real_host_probe.gd        (primeiro; porta 24565)
##   weston --backend=headless --renderer=gl --socket=wayland-coop --width=1280 --height=720 &
##   WAYLAND_DISPLAY=wayland-coop godot --display-driver wayland --rendering-driver vulkan --path . --script tools/dev_tests/captura_coop_convidado.gd
## Grava /tmp/coop_convidado_*.png.
func _init() -> void:
	rodar.call_deferred()

func foto(nome: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("/tmp/coop_convidado_%s.png" % nome)
	print("CAPTURA /tmp/coop_convidado_%s.png" % nome)

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display (não rode em --headless)")
		quit(1)
		return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://coop_cliente_foto.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", OS.get_environment("SOP_FRUTA") if OS.get_environment("SOP_FRUTA") != "" else "")      # SOP_FRUTA=suna_suna: o convidado leva a Suna e a captura mostra a técnica
	root.get_node("GameFlow").join_room("127.0.0.1")
	for i in 40000:
		await physics_frame
		if current_scene != null and current_scene.get("pronto") == true:
			break
	print("convidado pronto: ", current_scene != null and current_scene.get("pronto") == true)
	for i in 900:
		await physics_frame
	await foto("1_chegada")
	var eu: Node3D = current_scene.jogador_local()
	if eu != null:
		print("convidado em ", eu.global_position)
	var esp: EspelhoDeEntidades = current_scene.get_node_or_null("EspelhoDeEntidades")
	if esp != null:
		print("entidades conhecidas: %d (marcadores %d)" % [esp.alvos_conhecidos().size(), esp.quantos_marcadores()])
	for i in 300:
		await physics_frame
	await foto("2_depois")
	for i in 900:                                      # espera o convidado pousar: no ar o Z vira a BALA de areia, no chão é a LÂMINA
		if eu != null and eu.is_on_floor():
			break
		await physics_frame
	print("convidado no chão: ", eu != null and eu.is_on_floor(), " y=", eu.global_position.y if eu != null else "-")
	var ctrl = eu.get_node_or_null("FrutaMinePiece") if eu != null else null
	if ctrl != null:
		var tecla := "tecla_" + (OS.get_environment("SOP_TECLA").to_lower() if OS.get_environment("SOP_TECLA") != "" else "z")
		ctrl._pedir(tecla, true)
		for i in 60:
			await physics_frame
		await foto("3_segurando")
		ctrl._pedir(tecla, false)
		for k in 8:                                        # a lâmina anda a 28 m/s: um quadro a cada ~6 físicos
			for i in 6:
				await physics_frame
			await foto("4_disparo_%d" % k)
	quit(0)
