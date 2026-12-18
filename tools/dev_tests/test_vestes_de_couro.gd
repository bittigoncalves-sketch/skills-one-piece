extends SceneTree
## Roupas como armadura de couro (16/12/2026): slots ↔ aparência, defesa, nomes. (O remonte visual do corpo é do jogo rodando.)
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
	var I := InventarioMinecraft
	var p := ProgressaoDoPersonagem.new()
	p.aparencia["roupa"] = "casaco"
	p.aparencia["calca"] = "escura"
	var visuais: Array = []
	p.vestes_mudaram.connect(func(v: bool) -> void: visuais.append(v))
	p.sincronizar_vestes()
	confere(I.id_de(p.inventario.pilha(I.ARMADURA_INI + 1)) == "veste:roupa:casaco", "a roupa vestida ocupa o slot do peito")
	confere(I.id_de(p.inventario.pilha(I.ARMADURA_INI + 2)) == "veste:calca:escura", "a calça ocupa o slot das pernas")
	confere(p.inventario.pilha(I.ARMADURA_INI).isEmpty() and p.inventario.pilha(I.ARMADURA_INI + 3).isEmpty(), "sem chapéu/sapato: slots vazios")
	confere(p.pontos_de_couro() == 5, "couro: peitoral 3 + calça 2 = 5 (%d)" % p.pontos_de_couro())
	confere(RegrasDeItens.peca_de_armadura("veste:roupa:casaco") == 1 and RegrasDeItens.peca_de_armadura("veste:sapatos:tenis") == 3, "slot certo por categoria")
	confere(RegrasDeItens.nome("veste:roupa:casaco") == "Casaco de capitão (couro)", "nome: " + RegrasDeItens.nome("veste:roupa:casaco"))
	confere(RegrasDeItens.limite("veste:roupa:casaco") == 1, "veste empilha 1")
	# tirar a peça: clique no slot (vai para o cursor) → a roupa volta ao original
	visuais.clear()
	p.inventario.clique(I.ARMADURA_INI + 1, 0)
	confere(p.aparencia["roupa"] == "original" and visuais == [true], "tirar o casaco tira a roupa do personagem")
	confere(I.id_de(p.inventario.cursor) == "veste:roupa:casaco" and p.pontos_de_couro() == 2, "o casaco fica na mão e a defesa cai para 2")
	# guardar na mochila e recolocar no slot
	p.inventario.clique(I.MOCHILA_INI, 0)
	confere(p.inventario.contar("veste:roupa:casaco") == 1, "guardado na mochila")
	p.inventario.clique(I.MOCHILA_INI, 0)
	p.inventario.clique(I.ARMADURA_INI + 1, 0)
	confere(p.aparencia["roupa"] == "casaco" and p.pontos_de_couro() == 5, "recolocar no slot veste de novo")
	# descartar: tira de vez
	p.inventario.clique(I.ARMADURA_INI + 2, 0)
	confere(p.aparencia["calca"] == "original", "calça tirada")
	p.inventario.descartar_cursor()
	p.sincronizar_vestes()
	confere(p.aparencia["calca"] == "original" and p.inventario.contar("veste:calca:escura") == 0, "descartada, não volta")
	# defesa de verdade
	var A: GDScript = load("res://src/historia/atributos_mine_piece.gd")
	var sem: float = A.dano_recebido(20.0, 1)
	var com: float = A.dano_recebido(20.0, 1, 7.0)
	confere(com < sem, "armadura de couro reduz o dano (%.2f → %.2f)" % [sem, com])
	# categorias sem veste não são tocadas por item de ferro
	var q := ProgressaoDoPersonagem.new()
	q.inventario.slots[I.ARMADURA_INI + 1] = I.nova("minecraft:iron_chestplate", 1)
	q.aparencia["roupa"] = "camisa"
	q.sincronizar_vestes()
	confere(I.id_de(q.inventario.pilha(I.ARMADURA_INI + 1)) == "minecraft:iron_chestplate", "peitoral de ferro no slot não é sobrescrito pela roupa")
	print("VESTES ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
