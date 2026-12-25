extends SceneTree
## Captura (08/11/2026): a conta de captura dos jogos Pokémon (Ger. III/IV) e o estoque de cartas (04/12/2026: sem recarga, loja de cartas).
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_probabilidade_de_captura.gd
var total := 0
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	falhas += 0 if c else 1
	print(("  ✅ " if c else "  ❌ ") + m)

func rodar() -> void:
	await process_frame
	var P := ProbabilidadeDeCaptura
	print("-- fórmula: a = (3·HPmax − 2·HP)·taxa·bola / (3·HPmax) --")
	ok(P.valor_a(1.0, 45.0) == 15.0, "vida cheia, taxa 45: a = 15")
	ok(P.valor_a(0.5, 45.0) == 30.0, "metade da vida, taxa 45: a = 30")
	ok(P.valor_a(0.5, 45.0, 2.0) == 60.0, "Ultra Ball (2×) dobra: a = 60 (o exemplo da calculadora do Dragonfly Cave)")
	ok(P.valor_a(0.0, 45.0) == 45.0, "vida em 1 ponto ≈ 0: a = taxa")
	ok(P.valor_a(1.0, 3.0) == 1.0, "nunca cai de 1")
	ok(P.valor_a(0.0, 255.0) == 255.0, "taxa 255 com vida mínima: 255 (garantida)")
	print("\n-- chance por bola (4 chacoalhadas) --")
	ok(is_equal_approx(P.chance(255.0), 1.0), "a = 255: captura garantida")
	ok(absf(P.chance(127.5) - 0.5) < 0.001, "a = 127,5: 50 %")
	ok(P.chance(15.0) < P.chance(30.0) and P.chance(30.0) < P.chance(60.0), "mais a, mais chance")
	var n := 20000
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var acertos := 0
	for i in n:
		if P.sortear(60.0, rng)["capturou"]:
			acertos += 1
	ok(absf(float(acertos) / n - P.chance(60.0)) < 0.015, "o sorteio converge para a chance (%.3f contra %.3f)" % [float(acertos) / n, P.chance(60.0)])
	var s: Dictionary = P.sortear(1.0, rng)
	ok(int(s["chacoalhadas"]) >= 0 and int(s["chacoalhadas"]) <= 4, "chacoalhadas entre 0 e 4")
	print("\n-- raridade pela dificuldade --")
	ok(P.faixa_do_xp(1.0)["nome"] == "comum" and P.faixa_do_xp(1.0)["taxa"] == 255, "coelho (XP 1): comum, 255")
	ok(P.faixa_do_xp(12.0)["nome"] == "incomum", "vaca (12): incomum")
	ok(P.faixa_do_xp(60.0)["nome"] == "raro" and P.faixa_do_xp(60.0)["taxa"] == 45, "búfalo (60): raro, 45")
	ok(P.faixa_do_xp(100.0)["nome"] == "muito raro", "100: muito raro")
	ok(P.faixa_do_xp(405.0)["nome"] == "lendário" and P.faixa_do_xp(405.0)["taxa"] == 3, "gorila (405): lendário, 3")
	var chance_comum := P.chance(P.valor_a(0.5, 255.0))
	var chance_lendario := P.chance(P.valor_a(0.5, 3.0))
	ok(absf(chance_comum - 2.0 / 3.0) < 0.01 and chance_lendario < 0.02, "raridade pesa: comum a meia vida = %d %%, lendário = %.1f %%" % [roundi(chance_comum * 100.0), chance_lendario * 100.0])
	# 04/12/2026 (pedido do dono): a pokébola virou CARTA DE CAPTURA, sem recarga; mais cartas só na `LojaDeCartas`.
	print("\n-- estoque: 3 de início, SEM recarga, compra na loja de cartas --")
	var prog := ProgressaoDoPersonagem.new()
	var c: Node = load("res://src/historia/captura/captura_de_inimigos.gd").new()
	c.progressao = prog
	root.add_child(c)
	c._process(0.1)
	ok(c.quantidade() == 3, "começa com 3 cartas (%d)" % c.quantidade())
	ok(c.gastar() and c.quantidade() == 2, "gastar tira 1")
	for i in 40:
		c._process(30.0)                 # 20 min de jogo
	ok(c.quantidade() == 2, "20 min depois continua com 2: não há recarga (%d)" % c.quantidade())
	ok(not c.has_method("segundos_para_recarga") and not c.has_method("_recarregar"), "a recarga saiu do código")
	prog.gravar_dados("pokebolas", {"n": 2, "relogio": 299.0})          # save antigo, com o relógio da recarga
	c._process(5.0)
	ok(c.quantidade() == 2, "save antigo com relógio não recarrega")
	for i in 2:
		c.gastar()
	ok(c.quantidade() == 0 and not c.gastar(), "zerou: não dá para atirar")
	var loja = load("res://src/historia/npcs/loja_de_cartas.gd").new()
	var linhas: Array = loja.linhas(prog, null)
	ok(linhas.size() == 2 and linhas.all(func(l): return not l["botoes"][0]["ativo"]), "loja de cartas: 2 ofertas, apagadas sem moedas")
	ok(loja.executar(prog, null, "comprar", "carta_1").begins_with("Sem moedas") and c.quantidade() == 0, "sem moedas não compra")
	prog.ouro = 55
	ok(loja.executar(prog, null, "comprar", "carta_1").contains("agora 1") and prog.ouro == 45 and c.quantidade() == 1, "1 carta por 10 (sobrou %d)" % prog.ouro)
	ok(loja.executar(prog, null, "comprar", "carta_5").contains("agora 6") and prog.ouro == 0 and c.quantidade() == 6, "maço de 5 por 45 (tem %d)" % c.quantidade())
	c.dar(500)
	ok(c.quantidade() == CapturaDeInimigos.MAXIMO_DE_BOLAS, "teto de %d" % CapturaDeInimigos.MAXIMO_DE_BOLAS)
	prog.ouro = 1000
	ok(loja.executar(prog, null, "comprar", "carta_1").contains("máximo") and prog.ouro == 1000, "no teto a loja não cobra")
	var salvo := prog.para_dict()
	ok(int((salvo["sistemas"]["pokebolas"] as Dictionary)["n"]) == CapturaDeInimigos.MAXIMO_DE_BOLAS, "o estoque vai no save")
	print("\n-- visual: carta na mão, em voo e na animação --")
	var carta := CartaDeCapturaVisual.montar()
	var malhas := carta.find_children("*", "MeshInstance3D", true, false)
	ok(malhas.size() == 19 and carta.find_child("Casco", true, false) != null, "a bola é um cubo com 12 arestas e um núcleo em cada face (%d peças)" % malhas.size())
	var mao: Node3D = c._montar_cubo()
	ok(mao.name == "CartaNaMao" and mao.find_child("CartaDeCaptura", true, false) != null, "na mão é a carta")
	var voo: Node3D = load("res://src/historia/captura/pokebola_arremessada.gd").new()
	root.add_child(voo)
	ok(voo.name == "CartaArremessada" and voo.find_child("CartaDeCaptura", true, false) != null, "em voo é a carta")
	voo.queue_free()
	var anim: Node3D = load("res://src/historia/captura/animacao_de_captura.gd").new()
	root.add_child(anim)
	ok(anim.find_child("CartaDeCaptura", true, false) != null, "na animação de captura é a carta")
	anim.queue_free()
	carta.free()
	mao.free()
	ok(ItensDoJogo.nome("pokebola").begins_with("Bola de captura") and str(ItensDoJogo.ICONES["pokebola"]).ends_with("bola_de_captura.svg"), "nome e ícone do item: carta de captura")
	print("\nPROBABILIDADE_DE_CAPTURA %d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
