extends SceneTree
## Verifica os pontos de nascimento da fauna com a Dawn e NPCs reais carregados.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://teste_spawn_dawn_mapa.json")
	modo.set("ilha_de_teste", PopulacaoDeAnimais.ILHA_DAWN)
	root.get_node("GameFlow").start_story()
	var pop: PopulacaoDeAnimais = null
	for i in 3600:
		await physics_frame
		if current_scene != null:
			pop = current_scene.get("_animais") as PopulacaoDeAnimais
		if pop != null and pop.animais.any(func(a: AnimalDaIlha) -> bool: return str(a.get_meta("ilha", "")) == PopulacaoDeAnimais.ILHA_DAWN):
			break
	if pop == null:
		push_error("população não carregou")
		quit(1)
		return
	# Permite que todas as áreas deferidas sejam povoadas.
	for i in 10:
		await physics_frame
	var npcs: Array[Node] = get_nodes_in_group("npc").filter(func(n: Node) -> bool: return n is NpcDaIlha and not (n as NpcDaIlha).missao().is_empty())
	var total := 0
	var falhas := 0
	for a in pop.animais:
		if not is_instance_valid(a) or str(a.get_meta("ilha", "")) != PopulacaoDeAnimais.ILHA_DAWN or not a.vivo():
			continue
		total += 1
		for npc in npcs:
			var p := (npc as Node3D).global_position
			var d := Vector2(a.ponto_de_origem.x - p.x, a.ponto_de_origem.z - p.z).length()
			if d < PopulacaoDeAnimais.DISTANCIA_DE_NPC_DE_MISSAO:
				falhas += 1
				print("FALHA: %s nasceu a %.2f m de %s" % [a.name, d, npc.name])
	print("SPAWN_DAWN_MAPA: %d animais, %d NPCs de missão, %d violações" % [total, npcs.size(), falhas])
	quit(0 if total >= 10 and npcs.size() >= 4 and falhas == 0 else 1)
