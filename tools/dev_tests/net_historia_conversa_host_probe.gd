extends SceneTree
## Anfitrião parado no mapa real, à espera do convidado de net_historia_conversa_client_probe.gd.
func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://coop_host_conversa.json")
	if OS.get_environment("SOP_MAPA_BASE") == "1": modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	var prog = load("res://src/historia/progressao.gd").carregar("user://coop_host_conversa.json")
	prog.corpo = "masculino"
	prog.salvar("user://coop_host_conversa.json")
	root.get_node("GameFlow").create_room_historia()
	var entrou := false
	for i in 36000:
		await physics_frame
		var n: int = root.multiplayer.get_peers().size()
		entrou = entrou or n > 0
		if entrou and n == 0: break
	print("net_historia_conversa_host_probe: fim (convidado entrou=%s)" % entrou)
	quit(0 if entrou else 1)
