extends SceneTree
## Porão do navio (17/12/2026): guardar/pegar itens e companheiros ao lado do barco; afunda junto.
var ok_n := 0
var falhas := 0

func ok(c: bool, m: String) -> void:
	if c: ok_n += 1
	else:
		falhas += 1
		print("  ❌ " + m)

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_porao.json")
	DirAccess.remove_absolute("user://test_porao.json")
	root.get_node("GameFlow").start_story()
	for i in 900: await physics_frame
	var cena: Node = current_scene
	var porao: Node = cena.get_node("PoraoDoNavio")
	var prog = cena.progressao
	var j: Node3D = cena.jogador_local()
	ok(porao.navio_perto() == "" and porao.pode_chamar(), "sem navio não há porão e o grupo atende de qualquer lugar")
	var nav = porao.navegacao
	var bib = nav._bib
	var id := ""
	for m in bib.ids():
		if not bib.ficha_de_navio(m).is_empty() and bib.categorias_do_modelo(m).has("navios"):
			id = m
			break
	prog.barcos[id] = {"nome": "teste"}
	var erro: String = nav.lancar(id)
	ok(erro.is_empty(), "lança o barco %s (%s)" % [id, erro])
	for i in 30: await physics_frame
	var barco: Node3D = nav.barco_do_jogador(id)
	if barco == null:
		print("PORAO ok=%d falhas=%d" % [ok_n, falhas + 1]); quit(1); return
	j.global_position = barco.global_position + Vector3.UP * (barco.altura_conves + 1.0)
	ok(porao.navio_perto() == id, "a bordo, o porão é o deste navio (%s)" % porao.navio_perto())
	prog.inventario.slots[10] = InventarioMinecraft.nova("minecraft:iron_ingot", 7)
	var antes: int = prog.inventario.contar("minecraft:iron_ingot")
	ok(porao.guardar(10) == "Guardado no porão" and prog.inventario.contar("minecraft:iron_ingot") == antes - 7, "guarda 7 ferros")
	ok(porao.itens(id).size() == 1, "um lote no porão")
	var linhas: Array = porao.loja().linhas(prog, bib)
	ok(linhas.any(func(l): return str(l.detalhe) == "no porão"), "a janela lista o porão")
	porao.hud.abrir_loja(porao)
	await process_frame
	ok(porao.hud.loja_aberta(), "a janela abre")
	porao.hud.fechar_loja()
	ok(porao.pegar(0) == "Pegou do porão" and prog.inventario.contar("minecraft:iron_ingot") == antes and porao.itens(id).is_empty(), "pega de volta")
	# 18/12/2026: E abre a mochila com a grade do navio ao lado, sem o painel de textos
	ok(porao.interagir(), "E perto do navio abre o inventário")
	for i in 8: await process_frame
	var grade: Control = porao.hud._grade_do_navio
	ok(grade.is_visible_in_tree() and porao.hud._mochila.is_visible_in_tree() and not porao.hud._inventario.is_visible_in_tree(), "mochila e navio lado a lado, sem o painel da direita")
	prog.inventario.cursor = InventarioMinecraft.nova("minecraft:iron_ingot", 3)
	grade.clicar(0, false)
	ok(prog.inventario.cursor.isEmpty() and porao.itens(id).size() == 1, "item preso ao mouse vai para o navio")
	grade.clicar(0, false)
	ok(InventarioMinecraft.id_de(prog.inventario.cursor) == "minecraft:iron_ingot" and porao.itens(id).is_empty(), "clique pega do navio no mouse")
	grade.clicar(0, false)
	grade.clicar(0, true)
	ok(porao.itens(id).is_empty() and prog.inventario.cursor.isEmpty(), "botão direito manda direto para a mochila")
	porao.hud.central().fechar()
	for i in range(9, 45):
		if not prog.inventario.pilha(i).isEmpty() and porao.pode_guardar(prog.inventario.pilha(i)): porao.guardar(i)
	ok(prog.inventario.contar("jogo:luta") == 1, "o item fixo não sai da mochila")
	ok(not porao.itens(id).is_empty(), "há itens no porão antes do naufrágio")
	j.global_position = barco.global_position + Vector3(300, 40, 300)
	ok(porao.navio_perto() == "" and not porao.pode_chamar() and porao.pegar(0) == "", "longe do navio não se pega nem se chama")
	nav._barco_afundou(barco)
	ok(porao.itens(id).is_empty() and not prog.barcos.has(id), "o porão afunda junto")
	print("PORAO ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
