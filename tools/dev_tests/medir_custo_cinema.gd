extends "res://tools/dev_tests/test_golpes_proprios.gd"
## CUSTO DA CAMADA DE CINEMA na placa (janela fora da tela): o mesmo quadro sem e com a carga de 8 jogadores atacando.
##   SOP_SCRIPT=medir_custo_cinema.gd bash tools/dev_tests/run_captura_golpes.sh

const Cinema = preload("res://src/combat/apresentacao/apresentacao_de_golpe.gd")


func medir(carregar: bool) -> Array:
	var vp := root.get_viewport_rid()
	var gpu: Array[float] = []
	var cpu: Array[float] = []
	for i in 360:
		if carregar:
			if i % 20 == 0:                               # rajada contínua: os tetos (16 fitas, 4 impactos, 2 luzes) ficam cheios
				for j in 4:
					var onde: Vector3 = jogador.global_position + d * 3.0 + lado * (j - 1.5) + Vector3.UP * 0.3
					Cinema.acerto(jogador, onde, true)
				Cinema.rastros(jogador, 0.5)
				Cinema.rastros(jogador, 0.5)
				Cinema.clarao(jogador, "neko_neko_leopard")
			var modelo := jogador.get("_char_model") as Node3D
			for nome in ["UpperArm_R", "UpperArm_L"]:          # braços girando para as fitas terem comprimento
				var junta := modelo.find_child(nome, true, false) as Node3D
				junta.rotation.x = sin(i * 0.4) * 2.0
		await process_frame
		if i >= 60:
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	gpu.sort()
	cpu.sort()
	var n := gpu.size()
	return [gpu[n / 2], gpu[int(n * 0.95)], cpu[n / 2], cpu[int(n * 0.95)]]


func rodar() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://custo_cinema.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	jogador.set_meta("damage_immune", true)
	await equipar("neko_neko_leopard")
	await quadros(120)
	d = s._horizontal()
	lado = Vector3(-d.z, 0.0, d.x)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await medir(false)                                       # aquecimento
	for volta in 2:
		var sem := await medir(false)
		var com := await medir(true)
		await esperar(1.5)
		print("CUSTO volta %d: sem gpu p50=%.2f p95=%.2f cpu p50=%.2f p95=%.2f | com gpu p50=%.2f p95=%.2f cpu p50=%.2f p95=%.2f (ms)" % [volta, sem[0], sem[1], sem[2], sem[3], com[0], com[1], com[2], com[3]])
	print("CAPTURA_GOLPES OK")
	quit(0)
