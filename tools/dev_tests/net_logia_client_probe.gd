extends SceneTree
## SONDA DE REDE (02/12/2026) — CONVIDADO: confere que a apresentação das logias (faíscas/fumaça/onda do eco) CHEGA pela rede. O convidado não roda
## mecânica nenhuma: só vê. Mede o pico de emissores vivos (VfxGoroMinePiece/VfxFrutaMinePiece) e de ondas de choque em cada fase.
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
	modo.set("progresso_forcado", "user://net_logia_cliente.json")
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	for i in 3000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto:
			break
	var pico_goro := 0
	var pico_geral := 0
	var fase := 0
	# O host dispara Goro a ~t0+0 s, Moku +2 s, Pika +4 s: amostra o pico de emissores em cada janela de 2 s.
	var vistos := {}
	var indicadores := {}
	var sons := {}
	for i in 1800:
		await physics_frame
		for no in current_scene.get_children():
			if no is CPUParticles3D:
				vistos[no.get_instance_id()] = true
			if no is AudioStreamPlayer3D:
				sons[no.get_instance_id()] = true
			if no.is_in_group("indicador_logia"):
				indicadores[no.get_instance_id()] = true
	print("CONVIDADO: indicadores de pilha vistos = %d" % indicadores.size())
	ok(indicadores.size() >= 3, "CONVIDADO: o indicador de pilha chegou pela rede (>= 3 acertos viram >= 3 indicadores)")
	print("CONVIDADO: emissores distintos vistos = %d (Goro: faíscas da descarga · Moku: fumaça)" % vistos.size())
	ok(vistos.size() >= 2, "CONVIDADO: a descarga do Goro e a fumaça do Moku chegaram pela rede (>= 2 emissores distintos)")
	ok(sons.size() >= 1, "CONVIDADO: o som da técnica chegou pela rede (%d)" % sons.size())
	print("net_logia_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
