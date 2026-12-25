extends SceneTree
## Curva de XP até 1500 e faixas de nível por ilha (17/12/2026).
##   godot --headless --path . -s tools/dev_tests/test_curva_de_xp.gd
var falhas := 0


class Bicho extends Node3D:
	var max_health := 100.0
	var health := 100.0
	var nivel := 1
	var ficha := {}


func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c:
		falhas += 1


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	await process_frame
	var X: GDScript = load("res://src/historia/curva_de_xp.gd")
	var I: GDScript = load("res://src/historia/ilhas/ilhas.gd")
	var P: GDScript = load("res://src/historia/progressao.gd")
	var M: GDScript = load("res://src/historia/missoes/missoes.gd")

	var p = P.new()
	ok(p.xp_necessario() == 625, "nível 1 → 2: 625 XP")
	ok(p.previa_do_abate(1) == 25, "comum de nível 1 dá 25 XP (25 abates por nível)")
	for n in [1, 10, 500, 1499]:
		p.nivel = n
		p.xp = 0
		for i in 24:
			p.ganhar_xp_de_abate(n)
		ok(p.nivel == n, "nível %d: 24 comuns ainda não sobem" % n)
		p.ganhar_xp_de_abate(n)
		ok(p.nivel == n + 1, "nível %d: o 25º sobe" % n)
	p.nivel = 100
	p.xp = 0
	ok(p.previa_do_abate(100, X.CHEFE) == p.xp_necessario(), "chefe do mesmo nível = um nível inteiro")
	ok(p.previa_do_abate(89) < p.previa_do_abate(90) / 5, "mais de 10 abaixo: 10 %")
	ok(p.previa_do_abate(500) == p.previa_do_abate(110), "muito acima conta como nível + 10")
	ok(X.moedas_de_abate(1, X.COMUM) == 1 and X.moedas_de_abate(1000, X.COMUM) == 51 and X.moedas_de_abate(100, X.CHEFE) == 150, "moedas pelo nível do inimigo")
	p.nivel = 1500
	ok(p.previa_do_abate(1500) == 0, "no 1500 o abate não soma")

	# todo nível de 1 a 1500 cabe na rota principal, sem buraco
	var rota := [I.INICIAL, I.MACACOS, I.COMERCIO, I.QUARTA, I.QUINTA, I.SEXTA, I.SETIMA, I.OITAVA, I.NONA, I.DECIMA, I.DECIMA_PRIMEIRA, I.DECIMA_SEGUNDA,
		I.DECIMA_TERCEIRA, I.DECIMA_QUARTA, I.DECIMA_QUINTA, I.DECIMA_SEXTA, I.DECIMA_SETIMA, I.DECIMA_OITAVA, I.DECIMA_NONA, I.VIGESIMA, I.VIGESIMA_PRIMEIRA, I.VIGESIMA_SEGUNDA]
	var fim := 1
	var continua := true
	for id in rota:
		var f: Vector2i = I.niveis(id)
		continua = continua and f.x == fim and f.y > f.x
		fim = f.y
	ok(continua and fim == 1500, "22 ilhas da rota cobrem 1 → 1500 em sequência")
	ok(I.TABELA.keys().all(func(id): return I.niveis(id) != Vector2i.ZERO), "toda ilha cadastrada tem faixa")
	var dados: Dictionary = M.dados("o_capitao_morgan")
	ok(int(dados.xp) == X.de_missao(100, 3), "missão da 4ª ilha = 3 níveis a partir do 100 (%d XP)" % int(dados.xp))
	ok(int(M.dados("treino").xp) == 0, "missão sem XP continua sem XP")
	ok(int(M.dados("rei_da_selva").xp) == X.de_missao(30, 1), "opcional = 1 nível")

	# inimigos: comum preso na faixa, chefe no topo
	var N: GDScript = load("res://src/historia/nivel_dos_inimigos.gd")
	var cena := Node3D.new()
	root.add_child(cena)
	var nivel = N.new()
	p.nivel = 1
	nivel.ligar(p, {I.COMERCIO: Rect2(-100, -100, 200, 200)})
	cena.add_child(nivel)
	var comum := Bicho.new()
	var chefe := Bicho.new()
	chefe.ficha = {"chefe": true}
	var no_mar := Bicho.new()
	for b in [comum, chefe, no_mar]:
		cena.add_child(b)
	no_mar.position = Vector3(5000, 0, 0)
	ok(nivel.ajustar(comum) == 60, "jogador 1 na Dawn: comum no mínimo (60)")
	ok(nivel.ajustar(chefe) == 100, "chefe no topo da faixa (100)")
	ok(nivel.ajustar(no_mar) == 1, "no mar segue o jogador")
	p.nivel = 80
	ok(nivel.ajustar(comum) == 79, "dentro da faixa segue o jogador − 1")
	p.nivel = 1000
	ok(nivel.ajustar(comum) == 100, "acima da faixa fica no topo (100)")
	ok(comum.max_health > 100.0, "a vida sobe com o nível (%.0f)" % comum.max_health)
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
