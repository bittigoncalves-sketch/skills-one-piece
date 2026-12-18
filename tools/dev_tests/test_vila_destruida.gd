extends SceneTree
## Vila destruída (17/12/2026): missões livres, barril no Pescador, e sair sem vencer o Buggy apaga a vila (no mapa real, save de teste).
var falhas := 0
var Vila: GDScript
const SAVE := "user://test_vila_destruida.json"

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c: falhas += 1

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func npcs_da_vila() -> Array:
	return get_nodes_in_group("npc").filter(func(n): return is_instance_valid(n) and not n.is_queued_for_deletion() \
		and Vector2(n.global_position.x, n.global_position.z).length() < 370.0 and n.visible)

func construcoes(cena: Node) -> int:
	var total := 0
	for p: Dictionary in cena._streaming.particao["ilha_inicial"]:
		if not Vila.sobrevive(p) and cena._raiz_do_mapa.has_node(NodePath(str(p.id))):
			total += 1
	return total

func entrar() -> Node:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", SAVE)
	root.get_node("GameFlow").start_story()
	await quadros(900)
	return current_scene

func rodar() -> void:
	await process_frame
	Vila = load("res://src/historia/vila_destruida.gd")
	var Alvida: GDScript = load("res://src/historia/alvida/regras_da_alvida.gd")
	var M: GDScript = load("res://src/historia/missoes/missoes.gd")
	for id in ["desafio_dos_copos", "resgate_do_bau", "alvida_no_navio"]:
		ok(not M.dados(id).has("depois_de"), "%s não exige missão anterior" % id)
	DirAccess.remove_absolute(SAVE)
	var cena := await entrar()
	var prog = cena.progressao
	var j: Node3D = cena.jogador_local()
	j.set_meta("damage_immune", true)
	ok(Alvida.pode_comecar(prog), "o barril está disponível desde o começo")
	var pescador = cena._npcs.npcs.filter(func(n): return is_instance_valid(n) and n.tipo == "npc_pescador")
	ok(not pescador.is_empty(), "há Pescador na vila")
	if not pescador.is_empty():
		var linhas: Array = pescador[0].loja().linhas(prog, MapaMontador.biblioteca_em_uso())
		ok(linhas.any(func(l): return str(l.nome) == "Barril da Alvida"), "o Pescador oferece o barril na loja")
	var antes_npcs := npcs_da_vila().size()
	var antes_casas := construcoes(cena)
	ok(antes_npcs > 3 and antes_casas > 20, "vila de pé: %d NPCs, %d construções" % [antes_npcs, antes_casas])
	ok(not Vila.esta(prog), "entrar no jogo não destrói nada")
	# vai para a segunda ilha sem vencer o Buggy
	cena.vila.ao_chegar("ilha_inicial")
	cena.ir_a_ilha("ilha_dos_macacos")
	await quadros(900)
	ok(Vila.esta(prog), "chegar a outra ilha sem vencer o Buggy destrói a vila")
	cena.ir_a_ilha("ilha_inicial")
	await quadros(1200)
	ok(npcs_da_vila().is_empty(), "nenhum NPC na vila (%s)" % str(npcs_da_vila().map(func(n): return n.name)))
	ok(construcoes(cena) == 0, "nenhuma casa, plantação ou cais (%d)" % construcoes(cena))
	ok(cena._raiz_do_mapa.get_child_count() > 100, "a natureza continua")
	ok(prog.barcos.has("boat"), "sobra um bote no save")
	# recarregar o save mantém
	cena = await entrar()
	prog = cena.progressao
	ok(Vila.esta(prog) and npcs_da_vila().is_empty() and construcoes(cena) == 0, "ao reabrir o save a vila continua destruída")
	var bote = cena._navegacao.barco_do_jogador("boat")
	ok(bote != null, "o bote está na água")
	if bote != null:
		ok(bote.global_position.distance_to(Vila.CAIS_DO_BOTE) < 60.0, "ao lado do antigo cais (%.0f m)" % bote.global_position.distance_to(Vila.CAIS_DO_BOTE))
	# 18/12/2026: renasce onde era a vila, com o bote perto e a bússola nos Macacos
	j = cena.jogador_local()
	ok(Vector2(j.ponto_de_renascimento.x, j.ponto_de_renascimento.z).distance_to(Vector2(Vila.RENASCER.x, Vila.RENASCER.z)) < 1.0, "renasce no porto da vila (%s)" % str(j.ponto_de_renascimento))
	if bote != null:
		var perto := Vector2(bote.global_position.x, bote.global_position.z).distance_to(Vector2(Vila.RENASCER.x, Vila.RENASCER.z))
		ok(perto < 60.0, "bote a %.0f m de onde se renasce" % perto)
	var bussolas := cena.find_children("Bussola*", "Control", true, false).filter(func(b): return b.visible and b.get("_rotulo").text.begins_with("Ilha dos Macacos"))
	ok(not bussolas.is_empty(), "bússola apontando a Ilha dos Macacos")
	# quem venceu o Buggy não perde nada
	var p2 = load("res://src/historia/progressao.gd").new()
	p2.sistemas["desafio_buggy"] = {"fase": "copos_certo"}
	var v = Vila.new()
	v.progressao = p2
	v.ao_chegar("ilha_inicial")
	v.ao_chegar("ilha_dos_macacos")
	ok(not Vila.esta(p2), "com o Buggy vencido, sair não destrói")
	print("RESULTADO: %d falha(s)" % falhas)
	DirAccess.remove_absolute(SAVE)
	quit(1 if falhas > 0 else 0)
