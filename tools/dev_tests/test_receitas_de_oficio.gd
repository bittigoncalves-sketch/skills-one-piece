extends SceneTree
## Receitas da bancada/fornalha e itens de ofício (16/12/2026).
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
	TiposDeBloco.iniciar()
	var inv := InventarioMinecraft.new()
	var tora := ReceitasDeOficio.tora()
	var todas := ReceitasDeOficio.todas()
	confere(todas.size() == 11, "11 receitas (%d)" % todas.size())
	# nenhuma ferramenta/espada de madeira ou pedra (decisão do dono)
	for r in todas:
		var s := str(r.saida)
		confere(not (s.contains("wooden") or s.contains("stone_") or s.contains("_pickaxe") or s.contains("_axe") or s.contains("_sword")), "sem ferramenta/espada em receita: " + s)
	confere(ReceitasDeOficio.por_id("fornalha").entradas.has(ReceitasDeOficio.pedra()), "fornalha pede pedra")
	# faltando ingrediente: nada é gasto
	var gravetos := ReceitasDeOficio.por_id("gravetos")
	confere(not ReceitasDeOficio.fabricar(inv, gravetos), "sem tora não fabrica")
	inv.inserir(InventarioMinecraft.nova(tora, 64))
	inv.inserir(InventarioMinecraft.nova(tora, 20))
	inv.inserir(InventarioMinecraft.nova("minecraft:stick", 10))
	confere(ReceitasDeOficio.fabricar(inv, gravetos) and inv.contar("minecraft:stick") == 14 and inv.contar(tora) == 83, "1 tora → 4 gravetos")
	for id in ["fogueira", "bau", "cabana", "bote"]:
		confere(ReceitasDeOficio.fabricar(inv, ReceitasDeOficio.por_id(id)), "fabrica " + id)
	confere(inv.contar(ItensDeOficio.tag("bau")) == 1 and inv.contar(ItensDeOficio.tag("bote")) == 1, "baú e bote na mochila")
	# armadura exige lingote; fornalha produz
	var capacete := ReceitasDeOficio.por_id("capacete_de_ferro")
	confere(not ReceitasDeOficio.pode(inv, capacete), "armadura sem lingote não sai")
	inv.inserir(InventarioMinecraft.nova("minecraft:raw_iron", 5))
	inv.inserir(InventarioMinecraft.nova(tora, 10))
	for i in 5:
		ReceitasDeOficio.fabricar(inv, ReceitasDeOficio.por_id("lingote_de_ferro"))
	confere(inv.contar("minecraft:iron_ingot") == 5 and inv.contar("minecraft:raw_iron") == 0, "5 minérios → 5 lingotes")
	confere(ReceitasDeOficio.fabricar(inv, capacete) and inv.contar("minecraft:iron_helmet") == 1 and inv.contar("minecraft:iron_ingot") == 0, "capacete de ferro")
	confere(RegrasDeItens.nome(ItensDeOficio.tag("bancada")) == "Bancada de trabalho" and RegrasDeItens.limite(ItensDeOficio.tag("cabana")) == 1, "nome e limite")
	confere(RegrasDeItens.icone(ItensDeOficio.tag("fogueira")) != null and RegrasDeItens.icone("minecraft:iron_ingot") != null, "ícones existem")
	# janelas: bancada, baú e mestre ferreiro
	var prog := ProgressaoDoPersonagem.new()
	prog.inventario.inserir(InventarioMinecraft.nova(tora, 5))
	var bancada := LojaDeEstacao.new("bancada")
	var ls := bancada.linhas(prog, null)
	confere(ls.size() == 10, "bancada lista 10 receitas (%d)" % ls.size())
	var l_grav: Dictionary = ls.filter(func(d): return d.id == "gravetos")[0]
	confere(l_grav.botoes[0].ativo and l_grav.textura != null, "gravetos: botão ativo e ícone")
	var l_cab: Dictionary = ls.filter(func(d): return d.id == "cabana")[0]
	confere(not l_cab.botoes[0].ativo and str(l_cab.detalhe).contains("falta"), "cabana: falta madeira, botão desligado")
	confere(bancada.executar(prog, null, "fabricar", "gravetos").contains("fabricado") and prog.inventario.contar("minecraft:stick") == 4, "executar fabrica")
	var o_bau := ObjetoColocado.criar("bau", Vector3.ZERO, 0.0)
	var loja_bau := LojaDoBau.new(o_bau)
	loja_bau.executar(prog, null, "guardar", "g|minecraft:stick")
	confere(o_bau.conteudo.get("minecraft:stick", 0) == 4 and prog.inventario.contar("minecraft:stick") == 0, "guardar no baú")
	loja_bau.executar(prog, null, "pegar", "p|minecraft:stick")
	confere(o_bau.conteudo.is_empty() and prog.inventario.contar("minecraft:stick") == 4, "pegar do baú")
	var ferreiro := LojaDoMestreFerreiro.new()
	confere(ferreiro.linhas(prog, null).size() == 4, "ferreiro vende 4 coisas")
	prog.ouro = 50
	confere(ferreiro.executar(prog, null, "comprar", "minecraft:iron_pickaxe").begins_with("Sem moedas"), "sem moedas não compra (picareta 60)")
	prog.ouro = 400
	for id in ["minecraft:iron_pickaxe", "minecraft:iron_axe", "oficio:martelo_de_ferro", "minecraft:iron_sword"]:
		ferreiro.executar(prog, null, "comprar", id)
	confere(prog.ouro == 400 - 60 - 60 - 90 - 100 and prog.inventario.contar("oficio:martelo_de_ferro") == 1, "comprou as 4 (ouro %d)" % prog.ouro)
	confere(ferreiro.executar(prog, null, "comprar", "minecraft:iron_axe") == "Você já tem esta", "não compra duas vezes")
	for n in ["wooden_pickaxe", "stone_pickaxe", "wooden_sword", "stone_sword", "wooden_axe", "stone_axe"]:
		confere(not ferreiro.oferta("minecraft:" + n).has("id"), "ferreiro não vende " + n)
	# ferramentas de ferro aceleram só o que devem
	var pedra_v := TiposDeBloco.valor(TiposDeBloco.PEDRA)
	var tora_v := TiposDeBloco.valor(TiposDeBloco.TRONCO)
	var terra_v := TiposDeBloco.valor(TiposDeBloco.TERRA)
	var minerio_v := TiposDeBloco.valor(BlocosExtras.id_de("minerio_de_ferro"))
	var mao_pedra := ItensDeBloco.tempo_com_item(pedra_v, "")
	confere(mao_pedra > ItensDeBloco.tempo_de_quebra(pedra_v), "pedra à mão é mais lenta (%.1f s)" % mao_pedra)
	confere(is_equal_approx(ItensDeBloco.tempo_com_item(pedra_v, "minecraft:iron_pickaxe"), ItensDeBloco.tempo_de_quebra(pedra_v) / 6.0), "picareta ÷6 na pedra")
	confere(ItensDeBloco.tempo_com_item(minerio_v, "minecraft:iron_pickaxe") < ItensDeBloco.tempo_com_item(minerio_v, ""), "picareta no minério")
	confere(is_equal_approx(ItensDeBloco.tempo_com_item(tora_v, "minecraft:iron_axe"), ItensDeBloco.tempo_de_quebra(tora_v) / 6.0), "machado ÷6 na tora")
	confere(is_equal_approx(ItensDeBloco.tempo_com_item(tora_v, "minecraft:iron_pickaxe"), ItensDeBloco.tempo_com_item(tora_v, "")), "picareta não ajuda na tora")
	confere(is_equal_approx(ItensDeBloco.tempo_com_item(terra_v, "minecraft:iron_axe"), ItensDeBloco.tempo_com_item(terra_v, "")), "machado não ajuda na terra")
	var laje_v := TiposDeBloco.valor(TiposDeBloco.LAJE_BASE + TiposDeBloco.PEDRA)
	confere(ItensDeBloco.tempo_com_item(laje_v, "oficio:martelo_de_ferro") < ItensDeBloco.tempo_com_item(laje_v, ""), "martelo na laje")
	# itens de madeira/pedra não existem
	for n in ["wooden_pickaxe", "stone_pickaxe", "wooden_sword", "stone_sword", "wooden_axe", "stone_axe", "wooden_shovel", "stone_hoe"]:
		confere(RegrasDeItens.e_excluido("minecraft:" + n), "excluído: " + n)
	for n in ["iron_pickaxe", "iron_sword", "stick", "stone", "stone_bricks", "wooden_door", "oak_planks"]:
		confere(not RegrasDeItens.e_excluido("minecraft:" + n), "continua existindo: " + n)
	var inv2 := InventarioMinecraft.new()
	confere(inv2.inserir(InventarioMinecraft.nova("minecraft:wooden_sword", 1)).isEmpty() and inv2.contar("minecraft:wooden_sword") == 0, "inserir descarta espada de madeira")
	var velho := InventarioMinecraft.de_dict({"slots": {"36": {"id": "minecraft:stone_pickaxe", "n": 1, "d": 0}, "37": {"id": "minecraft:iron_axe", "n": 1, "d": 0}}, "sel": 0})
	confere(velho.contar("minecraft:stone_pickaxe") == 0 and velho.contar("minecraft:iron_axe") == 1, "save antigo: some a de pedra, fica a de ferro")
	var g22: Array = []
	for i in 4:
		g22.append(InventarioMinecraft.vazia())
	g22[0] = InventarioMinecraft.nova("minecraft:oak_planks", 1)
	g22[2] = InventarioMinecraft.nova("minecraft:oak_planks", 1)
	confere(ReceitasMinecraft.achar(g22).get("id", "") == "minecraft:stick", "grade 2×2 ainda faz gravetos")
	print("RECEITAS_DE_OFICIO ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
