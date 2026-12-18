extends SceneTree
## Status com pontos (17/12/2026): base fixa, pontos por nível, tetos, reset, save e dano.
##   godot --headless --path . -s tools/dev_tests/test_status_do_jogador.gd
var falhas := 0


func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c:
		falhas += 1


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	await process_frame
	var P: GDScript = load("res://src/historia/progressao.gd")
	var S: GDScript = load("res://src/historia/status_do_jogador.gd")
	var p = P.new()
	ok(p.valor_do_status("combate") == 10.0 and p.valor_do_status("fruta") == 10.0 and p.hp_maximo() == 100 and p.energia_maxima() == 100, "nível 1: combate 10, fruta 10, vida 100, energia 100")
	ok(p.pontos_livres() == 0 and p.gastar_pontos("vida", 5) == 0, "nível 1 não tem pontos")
	p.nivel = 11
	ok(p.pontos_livres() == 30, "3 pontos por nível (30 no nível 11)")
	ok(p.gastar_pontos("combate", 10) == 10 and p.gastar_pontos("vida", 999) == 20, "gasta só o saldo")
	ok(p.valor_do_status("combate") == 12.0 and p.hp_maximo() == 140 and p.pontos_livres() == 0, "combate 12 e vida 140")
	var q = P.de_dict(p.para_dict())
	ok(q.pontos_em("combate") == 10 and q.pontos_em("vida") == 20, "os pontos sobrevivem ao save")
	var d: Dictionary = p.para_dict()
	d["pontos_de_status"] = {"combate": 9999, "vida": 9999, "inventado": 5}
	var sujo = P.de_dict(d)
	ok(sujo.pontos_gastos() == 30 and sujo.pontos_em("inventado") == 0, "save adulterado não passa do saldo do nível")
	p.resetar_pontos()
	ok(p.pontos_livres() == 30 and p.hp_maximo() == 100, "reset devolve todos os pontos")
	p.nivel = 1500
	ok(p.gastar_pontos("combate", 99999) == 1500 and p.gastar_pontos("combate", 1) == 0, "teto de 1500 pontos por status")
	ok(is_equal_approx(p.fator_do_status("combate"), 31.0), "combate no teto = ×31")
	p.gastar_pontos("fruta", 1500)
	p.gastar_pontos("vida", 1500)
	ok(p.gastar_pontos("energia", 1500) == 0 if p.pontos_livres() == 0 else p.pontos_em("energia") < 1500, "no nível 1500 não dá para encher os 4")
	p.xp = 0
	p.ganhar_xp(2000000000)
	ok(p.nivel == 1500, "nível máximo 1500")
	ok(is_equal_approx(S.fator_de_inimigo(1500), 23.485), "inimigo 1500 = ×23,5 (pontos divididos)")

	var atacante := Node3D.new()
	atacante.set_meta("fator_combate", 3.0)
	atacante.set_meta("fator_tecnica", 4.0)
	var F: GDScript = load("res://src/historia/fator_de_tecnica.gd")
	ok(F.de(atacante) == 4.0 and F.de(Node3D.new()) == 1.0, "técnica usa o fator da fruta; sem meta vale 1")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
