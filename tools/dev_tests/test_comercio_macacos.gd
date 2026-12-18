extends SceneTree
## B13 (05/12/2026, jogadores de teste): na vila da Ilha dos Macacos há um VENDEDOR DE CARTAS (a mesma loja da Vila Inicial) e um RECRUTADOR
## que vende companheiros (pirata/marinheiro básicos) por moedas. No mapa real: os dois NPCs existem na vila, a loja certa abre, a compra
## cobra, grava o recruta, põe na tripulação e o companheiro tem corpo visível; sem moedas ou com a tripulação cheia, recusa sem cobrar.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_comercio_macacos.gd
const P := preload("res://src/historia/tripulantes/provisoes.gd")
var _falhas := 0


func ok(rotulo: String, cond: bool) -> void:
	print(("  ok  " if cond else "  FALHA  ") + rotulo)
	if not cond:
		_falhas += 1


func _init() -> void:
	_rodar.call_deferred()


func _malhas(no: Node) -> int:
	var n := 0
	for m in no.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).mesh != null and (m as MeshInstance3D).is_visible_in_tree():
			n += 1
	return n


func _rodar() -> void:
	var arq := "user://test_comercio_macacos.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null: break
	var cena = current_scene
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", "ilha_dos_macacos")
	await create_timer(25.0).timeout
	var cartas: NpcDaIlha = null
	var recrutador: NpcDaIlha = null
	for n in get_nodes_in_group("npc"):
		if n is NpcDaIlha and str(cena.call("Ilhas_ilha_em", n.global_position)) == "ilha_dos_macacos":
			if n.tipo == "npc_vendedor_cartas": cartas = n
			# 16/12/2026: todo cais ganhou uma cópia do recrutador (`NpcsDoCais`, nome "Cais_*"); a que importa aqui é a ORIGINAL, na vila.
			if n.tipo == "npc_recrutador" and not str(n.name).begins_with("Cais_"): recrutador = n
	ok("vendedor de cartas na Ilha dos Macacos", cartas != null)
	ok("recrutador na Ilha dos Macacos", recrutador != null)
	if cartas == null or recrutador == null:
		quit(1)
		return
	ok("os dois ficam na vila, perto da Cozinheira (centro das missões)", cartas.global_position.distance_to(recrutador.global_position) < 8.0)
	ok("vendedor de cartas usa a MESMA loja da Vila Inicial", cartas.loja() != null and cartas.loja().get_script().resource_path.ends_with("loja_de_cartas.gd"))
	ok("recrutador tem corpo desenhado", _malhas(recrutador) > 0)
	var loja := recrutador.loja()
	ok("recrutador abre a loja de companheiros e conta como vendedor (localizador)", loja != null and loja.get_script().resource_path.ends_with("loja_do_recrutador.gd") and loja.vende())
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var bib := MapaMontador.biblioteca_em_uso()
	prog.ouro = 250
	var membros0: int = P.estado(prog).membros.size()
	var linhas: Array = loja.linhas(prog, bib)
	ok("2 ofertas (pirata 100, marinheiro 100)", linhas.size() == 2 and int(linhas[0]["preco"]) == 100 and int(linhas[1]["preco"]) == 100)
	var aviso: String = loja.executar(prog, bib, "comprar", "pirata")
	print("  aviso: " + aviso)
	ok("comprar o pirata cobra 100", prog.ouro == 150)
	ok("o pirata entra na tripulação", P.estado(prog).membros.size() == membros0 + 1)
	var id: String = str(P.estado(prog).membros.keys().back())
	var chave := Tripulacao.tripulante_de(id)
	var ficha := Tripulacao.ficha_recrutada(prog, chave)
	ok("recruta gravado com um corpo próprio de pirata (%s)" % str(ficha.get("modelo")), str(ficha.get("modelo", "")).contains("pirate"))
	var corpo := TripulanteHumano.new()
	cena.add_child(corpo)
	corpo.montar(chave, bib, ficha)
	await process_frame
	ok("o companheiro comprado tem corpo visível (%d malhas)" % _malhas(corpo), _malhas(corpo) > 0)
	corpo.queue_free()
	loja.executar(prog, bib, "comprar", "marinheiro")
	ok("comprar o marinheiro cobra 100 (sobram 50)", prog.ouro == 50 and P.estado(prog).membros.size() == membros0 + 2)
	var sem: String = loja.executar(prog, bib, "comprar", "pirata")
	ok("sem moedas: recusa e não cobra (%s)" % sem, prog.ouro == 50 and P.estado(prog).membros.size() == membros0 + 2)
	ok("o botão fica desligado sem moedas (50 < 100)", not bool((loja.linhas(prog, bib)[0]["botoes"] as Array)[0]["ativo"]))
	prog.ouro = 100000
	while P.estado(prog).membros.size() < P.MAX_MEMBROS:
		loja.executar(prog, bib, "comprar", "pirata")
	var ouro_cheio := prog.ouro
	var cheio: String = loja.executar(prog, bib, "comprar", "pirata")
	ok("tripulação cheia (%d): recusa e não cobra (%s)" % [P.MAX_MEMBROS, cheio], prog.ouro == ouro_cheio and cheio.contains("cheia"))
	var ouro_c := prog.ouro
	cartas.loja().executar(prog, bib, "comprar", "carta_1")
	var preco_carta := int(load("res://src/historia/npcs/loja_de_cartas.gd").OFERTAS[0]["preco"])      # 06/12/2026: era 40, hoje 4; lê da loja, não repete o número
	ok("o vendedor de cartas daqui vende (−%d)" % preco_carta, prog.ouro == ouro_c - preco_carta)
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", "")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	print("\nCOMERCIO_MACACOS %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)
