extends SceneTree
## Anfitrião parado no mapa real, à espera do convidado de net_historia_conversa_client_probe.gd.
func _init() -> void:
	rodar.call_deferred()

func _liberar(j) -> void:                     # técnicas do mod saem por conquista (como em test_flor_de_buda)
	var avancos = load("res://src/minecraft/mc_entidade.gd").de(j).conquistas_do_jogador()
	for d in load("res://src/minecraft/mc_conquistas.gd").definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)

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
		if i % 300 == 299 and current_scene != null:          # o gelo e as técnicas de chão leem isto na cópia do convidado
			for j in current_scene.get_node("Players").get_children():
				if j.name != &"1":
					print("CHAO copia is_on_floor=%s pisando=%s era_do_gelo=%s" % [j.is_on_floor(), j.pisando(), load("res://src/combat/hie/hie_era.gd").new()._no_chao(j)])
		if current_scene != null:
			for j in current_scene.get_node("Players").get_children():
				if j.name == &"1": continue
				if OS.get_environment("SOP_CONQUISTAS") == "1" and not j.has_meta("sonda_liberado"):
					j.set_meta("sonda_liberado", true)
					_liberar(j)
				for t in j.find_children("*", "Node", true, false):
					if (t.name == "FlorDeBuda" or t.name == "ZushiFujitora") and t.get("ativo") == true: print("ATIVO %s" % t.name)
		var n: int = root.multiplayer.get_peers().size()
		entrou = entrou or n > 0
		if entrou and n == 0: break
	print("net_historia_conversa_host_probe: fim (convidado entrou=%s)" % entrou)
	quit(0 if entrou else 1)
