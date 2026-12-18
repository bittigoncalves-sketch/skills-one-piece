extends SceneTree
## Colocar bancada/fogueira/fornalha/baú (16/12/2026): prévia válida (verde) ou inválida (vermelha), coloca só se válida, recolher devolve o item.
var ok := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func confere(c: bool, m: String) -> void:
	if c: ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)
func rodar() -> void:
	await process_frame
	TiposDeBloco.iniciar()
	var g := GradeVoxel.new()
	root.add_child(g)
	for x in range(-2, 14):
		for z in range(-2, 8):
			g.definir(Vector3i(x, 0, z), TiposDeBloco.PEDRA)
	var prog := ProgressaoDoPersonagem.new()
	var clique := CliqueDeBlocos.new()
	root.add_child(clique)
	clique.montar(null, prog)
	var tag := ItensDeOficio.tag("bancada")
	prog.inventario.slots[InventarioMinecraft.HOTBAR_INI] = InventarioMinecraft.nova(tag, 2)
	prog.inventario.selecionado = 0
	var mira := {"tipo": &"bloco", "celula": Vector3i(4, 0, 3), "normal": Vector3i(0, 1, 0), "grade": g, "y_na_face": 1.0}
	# 1. chão livre: prévia VÁLIDA (verde) e visível
	clique.avancar_com(mira, 0.016, false, false)
	confere(clique.colocador.ultimo_valido, "chão livre: prévia válida")
	var previa := clique.colocador.get_node("PreviaDoObjeto") as MeshInstance3D
	confere(previa != null and previa.visible and (previa.material_override as StandardMaterial3D).albedo_color == ColocadorDeObjetos.COR_VALIDA, "prévia verde")
	# 2. botão direito coloca e gasta 1
	clique.avancar_com(mira, 0.016, false, true)
	clique.avancar_com(mira, 0.016, false, false)
	confere(root.get_child_count() > 0 and get_nodes_in_group(ObjetoColocado.GRUPO).size() == 1, "bancada colocada")
	confere(prog.inventario.contar(tag) == 1, "gastou 1 da pilha (%d)" % prog.inventario.contar(tag))
	# 3. no mesmo lugar: prévia VERMELHA e o clique não coloca
	clique.avancar_com(mira, 0.016, false, false)
	confere(not clique.colocador.ultimo_valido and (previa.material_override as StandardMaterial3D).albedo_color == ColocadorDeObjetos.COR_INVALIDA, "sobre outro objeto: vermelha")
	clique.avancar_com(mira, 0.016, false, true)
	clique.avancar_com(mira, 0.016, false, false)
	confere(get_nodes_in_group(ObjetoColocado.GRUPO).size() == 1 and prog.inventario.contar(tag) == 1, "vermelha não coloca nem gasta")
	# 4. dentro de bloco sólido (bloco na frente): inválida
	g.definir(Vector3i(8, 1, 3), TiposDeBloco.PEDRA)
	var dentro := {"tipo": &"bloco", "celula": Vector3i(8, 0, 3), "normal": Vector3i(0, 1, 0), "grade": g, "y_na_face": 1.0}
	clique.avancar_com(dentro, 0.016, false, false)
	confere(not clique.colocador.ultimo_valido, "dentro de bloco sólido: inválida")
	# 5. sem apoio (ar embaixo): inválida
	var sem_apoio := {"tipo": &"bloco", "celula": Vector3i(5, 5, 3), "normal": Vector3i(0, 1, 0), "grade": g, "y_na_face": 1.0}
	g.definir(Vector3i(5, 5, 3), TiposDeBloco.AR)
	clique.avancar_com(sem_apoio, 0.016, false, false)
	confere(not clique.colocador.ultimo_valido, "sem apoio: inválida")
	# 6. recolher devolve o item; baú com conteúdo não sai
	var obj := get_nodes_in_group(ObjetoColocado.GRUPO)[0] as ObjetoColocado
	confere(clique.recolher(obj) and prog.inventario.contar(tag) == 2, "recolher devolve a bancada")
	var bau := ObjetoColocado.criar("bau", Vector3(1, 0, 1), 0.0)
	bau.guardar("minecraft:stick", 3)
	confere(not clique.recolher(bau), "baú cheio não é recolhido")
	confere(bau.tirar("minecraft:stick", 5) == 3 and bau.conteudo.is_empty(), "tirar do baú")
	# 7. a mão sem objeto de ofício esconde a prévia
	prog.inventario.slots[InventarioMinecraft.HOTBAR_INI] = InventarioMinecraft.vazia()
	clique.avancar_com(mira, 0.016, false, false)
	confere(not previa.visible, "sem item: prévia some")
	# 8. cabana: prévia 5×5×4, constrói blocos na grade, porta de frente para o jogador
	var tag_cabana := ItensDeOficio.tag("cabana")
	prog.inventario.slots[InventarioMinecraft.HOTBAR_INI] = InventarioMinecraft.nova(tag_cabana, 1)
	var mira_c := {"tipo": &"bloco", "celula": Vector3i(8, 0, 4), "normal": Vector3i(0, 1, 0), "grade": g, "y_na_face": 1.0}
	g.definir(Vector3i(8, 1, 3), TiposDeBloco.AR)
	clique.avancar_com(mira_c, 0.016, false, false)
	confere(clique.colocador.ultimo_valido and previa.visible, "cabana: chão livre, prévia válida")
	clique.avancar_com(mira_c, 0.016, false, true)
	clique.avancar_com(mira_c, 0.016, false, false)
	confere(prog.inventario.contar(tag_cabana) == 0, "cabana gastou o item")
	var tipo_em := func(x: int, y: int, z: int) -> int: return TiposDeBloco.tipo_de(g.obter(Vector3i(x, y, z)))
	var madeira := 0
	for x in range(5, 12):
		for y in range(1, 6):
			for z in range(1, 8):
				if tipo_em.call(x, y, z) != TiposDeBloco.AR:
					madeira += 1
	confere(madeira >= 40, "cabana escreveu blocos na grade (%d)" % madeira)
	var canto := Vector3i(6, 1, 2)
	confere(tipo_em.call(canto.x, 1, canto.z) == TiposDeBloco.TRONCO or tipo_em.call(canto.x + 4, 1, canto.z) == TiposDeBloco.TRONCO, "tem tronco no canto")
	# a segunda cabana no mesmo lugar não cabe
	prog.inventario.slots[InventarioMinecraft.HOTBAR_INI] = InventarioMinecraft.nova(tag_cabana, 1)
	clique.avancar_com(mira_c, 0.016, false, false)
	confere(not clique.colocador.ultimo_valido, "cabana em cima de cabana: vermelha")
	# 9. bote sem porto: avisa e NÃO gasta o item
	var avisos: Array[String] = []
	clique.avisou.connect(func(t: String) -> void: avisos.append(t))
	prog.inventario.slots[InventarioMinecraft.HOTBAR_INI] = InventarioMinecraft.nova(ItensDeOficio.tag("bote"), 1)
	clique.avancar_com(mira, 0.016, false, true)
	clique.avancar_com(mira, 0.016, false, false)
	confere(prog.inventario.contar(ItensDeOficio.tag("bote")) == 1 and avisos.size() == 1, "bote sem porto não some do inventário (%s)" % str(avisos))
	print("COLOCADOR_DE_OBJETOS ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
