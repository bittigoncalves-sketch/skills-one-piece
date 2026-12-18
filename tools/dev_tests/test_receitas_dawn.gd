extends SceneTree
## RECEITAS DA FOGUEIRA e VENDA NA MAKINO (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md fase V3) — só regras, sem cena.
##   godot --headless --path . --script tools/dev_tests/test_receitas_dawn.gd
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
const LojaDaFogueira := preload("res://src/historia/dawn/receitas/loja_da_fogueira.gd")
const LojaDoBar := preload("res://src/historia/dawn/loja_do_bar.gd")
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ ") + texto)
	if not cond:
		falhas += 1


func rodar() -> void:
	for prato: String in ReceitasDaIlha.RECEITAS:
		ok(Provisoes.ITENS.has(prato), "o prato %s existe nas Provisões" % prato)
		var na_barra: bool = prato in Provisoes.COMIDAS_NA_BARRA or prato in Provisoes.BEBIDAS_NA_BARRA
		ok(na_barra, "%s está numa barra (come/bebe)" % prato)
		for item: String in ReceitasDaIlha.RECEITAS[prato]:
			ok(Provisoes.ITENS.has(item), "ingrediente %s de %s existe" % [item, prato])
	var prog := ProgressaoDoPersonagem.new()
	var est: Dictionary = Provisoes.estado(prog).estoque
	ok(ReceitasDaIlha.quantas(prog, "torta_de_amora") == 0, "sem amoras não sai torta")
	ok(ReceitasDaIlha.falta(prog, "torta_de_amora") == {"amora": 4, "pao": 1}, "diz o que falta (%s)" % str(ReceitasDaIlha.falta(prog, "torta_de_amora")))
	Provisoes.guardar(prog, "amora", 9)
	Provisoes.guardar(prog, "pao", 1)
	ok(ReceitasDaIlha.quantas(prog, "torta_de_amora") == 1, "9 amoras + 1 pão = 1 torta (o pão limita)")
	ok(ReceitasDaIlha.cozinhar(prog, "torta_de_amora"), "cozinha a torta")
	ok(int(est.get("amora", 0)) == 5 and int(est.get("pao", 0)) == 0 and int(est.get("torta_de_amora", 0)) == 1,
		"gasta 4 amoras e o pão, guarda a torta (amora %d, pão %d, torta %d)" % [est.get("amora", 0), est.get("pao", 0), est.get("torta_de_amora", 0)])
	ok(not ReceitasDaIlha.cozinhar(prog, "torta_de_amora") and int(est.get("amora", 0)) == 5, "sem pão não cozinha e não gasta nada (tudo ou nada)")
	# Fogueira na janela de loja
	var fog := LojaDaFogueira.new()
	var linhas := fog.linhas(prog, null)
	ok(linhas.size() == ReceitasDaIlha.RECEITAS.size(), "a fogueira lista as %d receitas" % linhas.size())
	ok(linhas.all(func(l: Dictionary) -> bool: return not bool(l["botoes"][0]["ativo"])), "sem ingredientes, todo botão 'Cozinhar' fica apagado")
	Provisoes.guardar(prog, "cogumelo_marrom", 2)
	Provisoes.guardar(prog, "agua_potavel", 1)
	ok(fog.executar(prog, null, "cozinhar", "ensopado_de_cogumelos").begins_with("Ensopado de cogumelos pronto"), "a fogueira cozinha o ensopado")
	ok(fog.executar(prog, null, "cozinhar", "tonico_do_lume").begins_with("Falta:"), "sem cogumelo-lume avisa o que falta")
	# Comer o prato cura
	ok(is_equal_approx(Provisoes.cura_de("tonico_do_lume"), 1.0) and is_equal_approx(Provisoes.cura_de("cha_de_ervas"), 0.3), "tônico do lume cura 100 %, chá 30 %")
	# Venda na Makino
	var bar := LojaDoBar.new()
	var ids := bar.linhas(prog, null).map(func(l: Dictionary) -> String: return str(l["id"]))
	ok("venda_amora" in ids and "venda_ensopado_de_cogumelos" in ids and not "venda_pao" in ids,
		"a Makino compra o que você tem e se vende (amora, ensopado), não o que não tem")
	var ouro := prog.ouro
	var aviso := bar.executar(prog, null, "vender_tudo", "venda_amora")
	ok(int(est.get("amora", 0)) == 0 and prog.ouro == ouro + 5, "vende as 5 amoras por 5 moedas (%s)" % aviso)
	print("test_receitas_dawn: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
