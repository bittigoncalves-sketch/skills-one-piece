extends SceneTree
## SONDA DE REDE DO AVISO VERMELHO — LADO HOST (12/12/2026). Suba ESTE primeiro (porta 24565), depois net_aviso_client_probe.gd:
##   godot --headless --path . --script tools/dev_tests/net_aviso_host_probe.gd
## Cria a sala do Modo História, espera o convidado e dispara um disco vermelho de aviso (o mesmo caminho dos inimigos); o convidado confere que o viu.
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
	modo.set("progresso_forcado", "user://coop_host_aviso.json")
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	for i in 1800:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_node_or_null("1") != null:
			break
	print("HOST: esperando o convidado...")
	for i in 36000:
		await physics_frame
		if jogadores != null and jogadores.get_child_count() >= 2:
			break
	ok(jogadores != null and jogadores.get_child_count() >= 2, "HOST: o convidado entrou")
	for i in 600:                                                # o convidado monta a cena e o espelho dele
		await physics_frame
	for rodada in 3:                                             # 3 avisos (o 1º pode chegar antes de o convidado terminar de montar)
		var disco := AvisosDeTecnica.aviso_de_disco(current_scene.get_tree(), Vector3(4.0, 0.1, -8.0 - rodada), 3.0, 0.6)
		ok(disco != null, "HOST: disco de aviso %d criado e difundido" % rodada)
		for i in 150:
			await physics_frame
		if is_instance_valid(disco):
			disco.queue_free()
	for i in 600:
		await physics_frame
	print("net_aviso_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
