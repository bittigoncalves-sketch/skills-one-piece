extends SceneTree
## ARMEIRO DA VILA (26/11/2026): vende mosquete, pólvora e balas. Roda com --headless.
##   A. itens: pilhas `arsenal:*` com limite, nome e ícone (imagens do Codex) pelo `RegrasDeItens`;
##   B. loja: 3 linhas por preço; comprar cobra e guarda o pacote; sem moedas ou mochila cheia não cobra;
##   C. mapa real: a banca e UM armeiro vivo na Ilha Inicial, junto da banca, com tamanho próximo ao do jogador.
var _ok_n := 0
var _falhas := 0


func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
	else:
		_falhas += 1
	print(("  OK: " if c else "  FALHOU: ") + msg)


func _initialize() -> void:
	ItensDoRemaster.preco_de_teste = 0          # o teste confere os preços normais
	_rodar.call_deferred()


func _rodar() -> void:
	# ---- A
	for id: String in ItensDePolvora.IDS:
		var tag := ItensDePolvora.tag(id)
		_ok(RegrasDeItens.limite(tag) == int(ItensDePolvora.LIMITES[id]), "%s: limite de pilha %d" % [id, RegrasDeItens.limite(tag)])
		_ok(RegrasDeItens.nome(tag) == ItensDePolvora.NOMES[id], "%s: nome \"%s\"" % [id, RegrasDeItens.nome(tag)])
		var tex := RegrasDeItens.icone(tag)
		_ok(tex != null and tex.get_width() == 64, "%s: ícone 64×64 do Codex carrega" % id)
	# ---- B
	var loja := preload("res://src/historia/npcs/loja_do_armeiro.gd").new()
	var prog := ProgressaoDoPersonagem.new()
	var linhas: Array[Dictionary] = loja.linhas(prog, BibliotecaDeModelos.padrao())
	_ok(linhas.size() == 3, "a loja tem 3 linhas (mosquete, pólvora, bala): %s" % str(linhas.map(func(l): return l["id"])))
	_ok(linhas.map(func(l): return int(l["preco"])) == [10, 12, 80], "ordenadas por preço (bala 10, pólvora 12, mosquete 80)")
	_ok(linhas.all(func(l): return not bool(l["botoes"][0]["ativo"])), "sem moedas: Comprar desativado")
	_ok(loja.executar(prog, null, "comprar", "mosquete").begins_with("Sem moedas") and prog.inventario.contar("arsenal:mosquete") == 0, "sem moedas: recusa e não entrega")
	prog.ouro = 200
	_ok(loja.executar(prog, null, "comprar", "mosquete").contains("comprado") and prog.ouro == 120 and prog.inventario.contar("arsenal:mosquete") == 1, "mosquete: cobra 80 e guarda 1 (ouro %d)" % prog.ouro)
	loja.executar(prog, null, "comprar", "polvora")
	loja.executar(prog, null, "comprar", "bala")
	_ok(prog.inventario.contar("arsenal:polvora") == 10 and prog.inventario.contar("arsenal:bala") == 10 and prog.ouro == 98, "pólvora e bala vêm em pacotes de 10 (ouro %d)" % prog.ouro)
	for i in 6:
		loja.executar(prog, null, "comprar", "bala")
	var maior := 0
	for sl: McItem.Pilha in prog.inventario.slots:
		if InventarioMinecraft.id_de(sl) == "arsenal:bala":
			maior = maxi(maior, sl.quantidade)
	_ok(prog.inventario.contar("arsenal:bala") == 70 and maior == 64, "as balas empilham até 64 por slot (70 no total, maior pilha %d)" % maior)
	# mochila cheia: enche com mosquetes (pilha de 1) e confere que não cobra
	var cheia := ProgressaoDoPersonagem.new()
	cheia.ouro = 9999
	var inv := cheia.inventario
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
		if inv.slots[i].isEmpty():
			inv.slots[i] = InventarioMinecraft.nova("arsenal:mosquete", 1)
	var antes := cheia.ouro
	_ok(loja.executar(cheia, null, "comprar", "bala").begins_with("Mochila cheia") and cheia.ouro == antes, "mochila cheia: recusa e NÃO cobra")
	# ---- C
	var lido := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	var mapa: Dictionary = lido["mapa"]
	var banca: Dictionary = {}
	var peca_npc: Dictionary = {}
	for p: Dictionary in mapa["pecas"]:
		if p["id"] == "vila_banca_armeiro_1":
			banca = p
		elif p["id"] == "vila_npc_armeiro":
			peca_npc = p
	_ok(not banca.is_empty() and not peca_npc.is_empty(), "o mapa tem a banca e a peça do armeiro")
	if not banca.is_empty() and not peca_npc.is_empty():
		var d := Vector2((banca["posicao"] as Vector3).x - (peca_npc["posicao"] as Vector3).x, (banca["posicao"] as Vector3).z - (peca_npc["posicao"] as Vector3).z).length()
		_ok(d < 2.5, "o armeiro fica atrás do balcão (%.1f m do centro da banca)" % d)
	var mundo := Node3D.new()
	root.add_child(mundo)
	var raiz := MapaMontador.montar(mundo, mapa)
	var npcs := NpcsDaIlha.new()
	npcs.progressao = ProgressaoDoPersonagem.new()
	mundo.add_child(npcs)
	npcs.ligar_no_mapa(raiz, mapa, BibliotecaDeModelos.padrao())
	await process_frame
	await process_frame
	var armeiros: Array = npcs.npcs.filter(func(n): return n.tipo == "npc_armeiro")
	_ok(armeiros.size() == 1, "um armeiro vivo no mapa (%d)" % armeiros.size())
	if armeiros.size() == 1:
		var h := _altura(armeiros[0].get_node("Corpo"))
		var h_ref := 1.51        # corpo do jogador (medido por `test_npcs_tamanho_do_jogador.gd`)
		_ok(h / h_ref >= 0.9 and h / h_ref <= 1.12, "armeiro com o tamanho do jogador (%.2f m = %.2f×)" % [h, h / h_ref])
	print("ARMEIRO %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)


func _altura(n: Node) -> float:
	var lo := 1e9
	var hi := -1e9
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		# Só o corpo (`Geo_*`), como o `NpcDaIlha`: o rig pendura armas escondidas (Buki) que a árvore do mapa pode mostrar na medição.
		if mi.mesh == null or not mi.is_visible_in_tree() or not str(mi.name).begins_with("Geo_"):
			continue
		var a: AABB = mi.global_transform * mi.mesh.get_aabb()
		lo = minf(lo, a.position.y)
		hi = maxf(hi, a.end.y)
	return hi - lo
