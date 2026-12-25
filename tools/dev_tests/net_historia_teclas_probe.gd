extends SceneTree
## Z, X, C e F de TODAS as frutas: uma linha "TEC fruta Z.. X.. C.. F.." por fruta (energia gasta / nós de efeito criados).
## SOP_SOLO=1 roda no jogo solo; sem isso entra como convidado. As duas saídas têm de concordar.
func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func tecla(codigo: int) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = p
		Input.parse_input_event(e)
		await quadros(4)

func _liberar(j) -> void:                     # técnicas do mod saem por conquista (como em test_flor_de_buda)
	var avancos = load("res://src/minecraft/mc_entidade.gd").de(j).conquistas_do_jogador()
	for d in load("res://src/minecraft/mc_conquistas.gd").definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)

func rodar() -> void:
	var solo := OS.get_environment("SOP_SOLO") == "1"
	var arquivo := "user://coop_teclas_%s.json" % ("solo" if solo else "convidado")
	DirAccess.remove_absolute(arquivo)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", arquivo)
	var prog = load("res://src/historia/progressao.gd").carregar(arquivo)
	prog.corpo = "masculino"
	prog.salvar(arquivo)
	if solo:
		change_scene_to_file("res://src/historia/ModoHistoria.tscn")
	else:
		root.get_node("GameFlow").join_room("127.0.0.1", int(OS.get_environment("SOP_PORTA")))
	for i in 7200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null \
				and (solo or current_scene.get("pronto") == true): break
	var c = current_scene
	await quadros(180)
	var p = c.progressao
	var eu = c.jogador_local()
	var casa: Vector3 = eu.global_position
	var lista: Array = load("res://src/combat/frutas_mine_piece/catalogo.gd").ids()
	lista.append_array(["suna_suna", "mera_mera", "goro_goro", "hie_hie", "moku_moku", "pika_pika", "magu_magu", "gura_gura", "yami_yami", "kira_kira", "bara_bara", "mochi_mochi", "susu_susu", "mero_mero", "atsu_atsu"])
	if not OS.get_environment("SOP_FRUTAS").is_empty(): lista = Array(OS.get_environment("SOP_FRUTAS").split(","))
	var espera := int(OS.get_environment("SOP_ESPERA")) if not OS.get_environment("SOP_ESPERA").is_empty() else 120
	if OS.get_environment("SOP_CONQUISTAS") == "1": _liberar(eu)
	for fruta in lista:
		if not p.comer_fruta(fruta): continue
		p.item_ativo = "fruta"
		p.mudou.emit()
		await quadros(45)
		if str(eu.current_fruit_id) != fruta:
			print("TEC %s nao_equipou" % fruta)
			continue
		var linha: String = "TEC " + str(fruta)
		var todas := {"Z": KEY_Z, "X": KEY_X, "C": KEY_C, "F": KEY_F, "J": KEY_J, "K": KEY_K, "L": KEY_L}
		var ordem := OS.get_environment("SOP_TECLAS") if not OS.get_environment("SOP_TECLAS").is_empty() else "ZXCF"
		for par in Array(ordem.split("")).map(func(l): return [l, todas[l]]):
			eu.global_position = casa
			eu.health = eu.get("max_health") if eu.get("max_health") != null else 100.0
			eu.energy = eu.get("max_energy") if eu.get("max_energy") != null else 100.0
			if not OS.get_environment("SOP_ENERGIA").is_empty():          # técnicas caríssimas (Zushi): energia de teste
				eu.max_energy = float(OS.get_environment("SOP_ENERGIA"))
				eu.energy = eu.max_energy
			await quadros(20)                      # a energia é dele e vai replicada ao anfitrião: o pedido não pode chegar antes dela
			var antes: float = eu.energy
			var menor := antes
			var nos := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			var novos := 0
			await tecla(par[1])
			for i in 75:
				await physics_frame
				menor = minf(menor, eu.energy)
				for n in eu.find_children("*", "Node", true, false):
					if (n.name == "FlorDeBuda" or n.name == "ZushiFujitora") and n.get("ativo") == true and solo: print("ATIVO %s" % n.name)
				novos = maxi(novos, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - nos)
			linha += " %s=%d/%d" % [par[0], 1 if menor < antes - 1.0 else 0, 1 if novos >= 3 else 0]
			await quadros(espera)
		print(linha)
	print("TEC fim")
	quit()
